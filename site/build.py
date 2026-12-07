#!/usr/bin/env python3
"""Render the documentation source with Pandoc and check internal links."""

from __future__ import annotations

import argparse
import html
import json
import re
import shutil
import subprocess
import sys
import textwrap
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote, urljoin, urlparse


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "src" / "content" / "docs"
SITE = ROOT / "site"
PUBLIC = ROOT / "public"
SITE_ORIGIN = "https://zov-lang.pages.dev"


def load_navigation() -> list[dict]:
    return json.loads((SITE / "navigation.json").read_text(encoding="utf-8"))


def route_for(source: Path) -> str:
    relative = source.relative_to(SOURCE).with_suffix("")
    if relative.as_posix() == "index":
        return "/"
    return "/" + relative.as_posix().strip("/") + "/"


def generated_route_for(source: Path, generated_root: Path) -> str:
    relative = source.relative_to(generated_root).with_suffix("")
    if relative.as_posix() == "index":
        return "/api/"
    return "/api/" + relative.as_posix().strip("/") + "/"


def metadata_and_body(source: str, fallback_title: str) -> tuple[str, str, str]:
    if not source.startswith("---\n"):
        return fallback_title, "Zov programming language documentation", source
    end = source.find("\n---\n", 4)
    if end < 0:
        raise ValueError("unterminated YAML front matter")
    metadata = source[4:end]
    title_match = re.search(r"^title:\s*(.*?)\s*$", metadata, flags=re.MULTILINE)
    description_match = re.search(r"^description:\s*(.*?)\s*$", metadata, flags=re.MULTILINE)
    title = title_match.group(1).strip().strip("\"'") if title_match else fallback_title
    description = description_match.group(1).strip().strip("\"'") if description_match else "Zov programming language documentation"
    return title, description, source[end + 5 :]


def markdown_from_mdx(source: str) -> str:
    """Convert the small Starlight component set used here to plain Markdown."""
    source = re.sub(r"^import .*?;\s*$", "", source, flags=re.MULTILINE)

    def aside(match: re.Match) -> str:
        label = match.group(1).capitalize()
        body = textwrap.dedent(match.group(2)).strip("\n")
        lines = [line.rstrip() for line in body.splitlines()]
        while lines and not lines[0].strip():
            lines.pop(0)
        while lines and not lines[-1].strip():
            lines.pop()
        quoted = "\n".join("> " + line for line in lines)
        return f"> **{label}.**\n>\n{quoted}\n"

    source = re.sub(
        r'<Aside\s+type="([^"]+)">\s*(.*?)\s*</Aside>',
        aside,
        source,
        flags=re.DOTALL,
    )

    def steps(match: re.Match) -> str:
        body = match.group(1).strip("\n")
        return "\n" + body + "\n"

    source = re.sub(r"<Steps>\s*(.*?)\s*</Steps>", steps, source, flags=re.DOTALL)

    def tab(match: re.Match) -> str:
        label = html.unescape(match.group(1))
        body = textwrap.dedent(match.group(2)).strip("\n")
        return f"\n### {label}\n\n{body}\n"

    source = re.sub(
        r'<TabItem\s+label="([^"]+)">(.*?)</TabItem>',
        tab,
        source,
        flags=re.DOTALL,
    )
    source = re.sub(r"</?Tabs>", "", source)

    def card(match: re.Match) -> str:
        title = html.unescape(match.group(1))
        body = textwrap.dedent(match.group(2)).strip("\n")
        return f"\n### {title}\n\n{body}\n"

    source = re.sub(r'<Card\s+title="([^"]+)"[^>]*>(.*?)</Card>', card, source, flags=re.DOTALL)
    source = re.sub(r"</?CardGrid(?:\s+[^>]*)?>", "", source)

    def link_card(match: re.Match) -> str:
        attrs = dict(re.findall(r'([\w-]+)="([^"]*)"', match.group(0)))
        title = html.unescape(attrs.get("title", "Read more"))
        description = html.unescape(attrs.get("description", ""))
        href = html.unescape(attrs.get("href", "#"))
        return f"\n**[{title}]({href})** — {description}\n"

    source = re.sub(r"<LinkCard\b[^>]*/\s*>", link_card, source)
    remaining = re.search(r"</?(?:Aside|Card|CardGrid|LinkCard|Tabs|TabItem|Steps)\b", source)
    if remaining:
        raise ValueError(f"unconverted Starlight component: {remaining.group(0)}")
    source = re.sub(
        r"^(#{1,6}\s+16\. Formalization status)\s*$",
        r"\1 {#16-formalization-status}",
        source,
        flags=re.MULTILINE,
    )
    return source.strip() + "\n"


def render_navigation(groups: list[dict], current_route: str) -> tuple[str, str]:
    rendered = []
    section = "Documentation"
    for group in groups:
        items = []
        for label, route in group["items"]:
            active = route == current_route
            if active:
                section = group["title"]
            current = ' aria-current="page"' if active else ""
            items.append(f'<li><a href="{html.escape(route)}"{current}>{html.escape(label)}</a></li>')
        rendered.append(
            '<section class="sidebar-group">'
            f'<h2>{html.escape(group["title"])}</h2><ul>{"".join(items)}</ul></section>'
        )
    return "".join(rendered), section


class HeadingCollector(HTMLParser):
    def __init__(self) -> None:
        super().__init__()
        self.headings: list[tuple[int, str, str]] = []
        self._active: tuple[int, str, list[str]] | None = None

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        if tag not in {"h2", "h3", "h4"}:
            return
        attributes = dict(attrs)
        identifier = attributes.get("id")
        if identifier:
            self._active = (int(tag[1]), identifier, [])

    def handle_data(self, data: str) -> None:
        if self._active:
            self._active[2].append(data)

    def handle_endtag(self, tag: str) -> None:
        if self._active and tag == f"h{self._active[0]}":
            level, identifier, parts = self._active
            label = " ".join("".join(parts).split())
            self.headings.append((level, identifier, label))
            self._active = None


def render_toc(body: str) -> str:
    parser = HeadingCollector()
    parser.feed(body)
    if not parser.headings:
        return ""
    links = []
    for level, identifier, label in parser.headings:
        links.append(
            f'<li class="toc-level-{level}"><a href="#{html.escape(identifier)}">{html.escape(label)}</a></li>'
        )
    return '<p>On this page</p><ul>' + "".join(links) + "</ul>"


def strip_markdown(text: str) -> str:
    text = re.sub(r"```.*?```", " ", text, flags=re.DOTALL)
    text = re.sub(r"<[^>]+>", " ", text)
    text = re.sub(r"!?\[([^\]]+)\]\([^)]*\)", r"\1", text)
    text = re.sub(r"[`*_>#|]", " ", text)
    return " ".join(text.split())


def pandoc_html(markdown: str, pandoc: str) -> str:
    command = [
        pandoc,
        "--from=markdown+yaml_metadata_block+raw_html+fenced_code_attributes+header_attributes+pipe_tables+footnotes",
        "--to=html5",
        "--wrap=none",
        f"--syntax-definition={SITE / 'zov.xml'}",
        "--highlight-style=monochrome",
    ]
    completed = subprocess.run(
        command,
        input=markdown,
        text=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        cwd=ROOT,
        check=False,
    )
    if completed.returncode:
        raise RuntimeError(completed.stderr.strip() or "Pandoc failed")
    return completed.stdout


def make_page(template: str, title: str, description: str, route: str, source: Path, groups: list[dict], body: str) -> str:
    nav, section = render_navigation(groups, route)
    try:
        source_path = source.relative_to(SOURCE).as_posix()
        edit_link = f'<a class="edit-link" href="https://github.com/entropiee12/zov-docs/edit/main/src/content/docs/{html.escape(source_path, quote=True)}">Edit this page</a>'
    except ValueError:
        edit_link = '<span class="edit-link">Generated reference</span>'
    replacements = {
        "{{DESCRIPTION}}": html.escape(description, quote=True),
        "{{TITLE}}": html.escape(title),
        "{{SECTION}}": html.escape(section),
        "{{EDIT}}": edit_link,
        "{{NAV}}": nav,
        "{{TOC}}": render_toc(body),
        "{{BODY}}": body,
    }
    for marker, value in replacements.items():
        template = template.replace(marker, value)
    canonical = f'<link rel="canonical" href="{SITE_ORIGIN}{html.escape(route, quote=True)}">'
    template = template.replace('  <link rel="icon"', f"  {canonical}\n  <link rel=\"icon\"")
    return template


class PageLinks(HTMLParser):
    def __init__(self) -> None:
        super().__init__()
        self.links: list[str] = []
        self.ids: set[str] = set()

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        values = dict(attrs)
        if tag == "a" and values.get("href"):
            self.links.append(values["href"] or "")
        if values.get("id"):
            self.ids.add(values["id"] or "")


def output_file_for_url(output: Path, target_url: str) -> Path:
    parsed = urlparse(target_url)
    path = unquote(parsed.path)
    candidate = output / path.lstrip("/")
    if path.endswith("/"):
        return candidate / "index.html"
    if candidate.is_dir():
        return candidate / "index.html"
    return candidate


def check_links(output: Path, route_to_file: dict[str, Path]) -> list[str]:
    issues = []
    parsed_pages: dict[Path, PageLinks] = {}
    for page in route_to_file.values():
        parser = PageLinks()
        parser.feed(page.read_text(encoding="utf-8"))
        parsed_pages[page] = parser

    for route, page in route_to_file.items():
        parser = parsed_pages[page]
        page_url = urljoin(SITE_ORIGIN, route)
        for href in parser.links:
            target = urljoin(page_url, href)
            target_parts = urlparse(target)
            if target_parts.scheme not in {"http", "https"} or target_parts.netloc != urlparse(SITE_ORIGIN).netloc:
                continue
            target_file = output_file_for_url(output, target)
            if not target_file.is_file():
                issues.append(f"{route}: missing target {href}")
                continue
            fragment = unquote(target_parts.fragment)
            if fragment:
                target_parser = parsed_pages.get(target_file)
                if target_parser is None:
                    target_parser = PageLinks()
                    target_parser.feed(target_file.read_text(encoding="utf-8"))
                if fragment not in target_parser.ids:
                    issues.append(f"{route}: missing fragment #{fragment} in {href}")
    return issues


def check_pandoc_version(pandoc: str) -> None:
    try:
        result = subprocess.run([pandoc, "--version"], text=True, capture_output=True, check=False)
    except FileNotFoundError as error:
        raise FileNotFoundError(f"Pandoc was not found; install Pandoc 3.1 or newer: {pandoc}") from error
    match = re.search(r"^pandoc\s+(\d+)\.(\d+)", result.stdout, flags=re.MULTILINE)
    if result.returncode or not match:
        raise RuntimeError("could not determine the Pandoc version")
    if (int(match.group(1)), int(match.group(2))) < (3, 1):
        raise RuntimeError(f"Pandoc 3.1 or newer is required; found {match.group(1)}.{match.group(2)}")


def build(output: Path, pandoc: str, generated_api: Path) -> None:
    if not SOURCE.is_dir():
        raise FileNotFoundError(f"documentation source directory not found: {SOURCE}")
    output = output.resolve()
    repository = ROOT.resolve()
    if output == repository or repository not in output.parents:
        raise ValueError("build output must be a child directory of the repository")
    protected = [ROOT / ".git", ROOT / "src", ROOT / "site", ROOT / "public", ROOT / "generated"]
    if any(path.resolve() == output or path.resolve() in output.parents for path in protected):
        raise ValueError(f"build output overlaps a source or configuration directory: {output}")
    check_pandoc_version(pandoc)
    shutil.rmtree(output, ignore_errors=True)
    output.mkdir(parents=True)
    if PUBLIC.exists():
        shutil.copytree(PUBLIC, output, dirs_exist_ok=True)
    (output / "site").mkdir(exist_ok=True)
    shutil.copy2(SITE / "site.css", output / "site" / "site.css")
    shutil.copy2(SITE / "search.js", output / "site" / "search.js")

    template = (SITE / "template.html").read_text(encoding="utf-8")
    groups = load_navigation()
    if (generated_api / "index.md").is_file():
        groups.insert(2, {"title": "API reference", "items": [["Standard library API", "/api/"]]})
    route_to_file: dict[str, Path] = {}
    search_entries = []
    pages = [(path, route_for(path)) for path in sorted([*SOURCE.rglob("*.md"), *SOURCE.rglob("*.mdx")])]
    if generated_api.is_dir():
        pages.extend(
            (path, generated_route_for(path, generated_api))
            for path in sorted([*generated_api.rglob("*.md"), *generated_api.rglob("*.mdx")])
        )
    if not pages:
        raise RuntimeError("no Markdown documentation pages found")

    for source, route in pages:
        raw = source.read_text(encoding="utf-8")
        fallback = source.stem.replace("-", " ").title()
        title, description, markdown = metadata_and_body(raw, fallback)
        markdown = markdown_from_mdx(markdown)
        body = pandoc_html(markdown, pandoc)
        page = make_page(template, title, description, route, source, groups, body)
        page_path = output / route.lstrip("/") / "index.html" if route != "/" else output / "index.html"
        page_path.parent.mkdir(parents=True, exist_ok=True)
        page_path.write_text(page, encoding="utf-8")
        route_to_file[route] = page_path

        plain = strip_markdown(markdown)
        search_entries.append({"title": title, "url": route, "summary": description, "text": plain[:12000]})

    (output / "search-index.json").write_text(
        json.dumps(search_entries, ensure_ascii=False, separators=(",", ":")) + "\n",
        encoding="utf-8",
    )

    issues = check_links(output, route_to_file)
    if issues:
        raise RuntimeError("internal link validation failed:\n" + "\n".join(f"- {issue}" for issue in issues))
    print(f"Rendered {len(pages)} pages to {output}")
    print("Internal links and local fragments are valid")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=ROOT / "dist-pandoc")
    parser.add_argument("--pandoc", default="pandoc", help="Pandoc executable name or path")
    parser.add_argument("--generated-api", type=Path, default=ROOT / "generated" / "api")
    args = parser.parse_args()
    output = args.output if args.output.is_absolute() else ROOT / args.output
    generated_api = args.generated_api if args.generated_api.is_absolute() else ROOT / args.generated_api
    try:
        build(output, args.pandoc, generated_api)
    except (FileNotFoundError, RuntimeError, ValueError) as error:
        print(f"site build failed: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
