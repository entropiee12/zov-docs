#!/usr/bin/env python3
"""Regression tests for conservative CI path classification."""
import importlib.util
import subprocess
import tempfile
from pathlib import Path

SCRIPT = Path(__file__).with_name("classify-changes.py")
spec = importlib.util.spec_from_file_location("classifier", SCRIPT)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

with tempfile.TemporaryDirectory() as tmp:
    repo = Path(tmp)
    subprocess.run(["git", "init", "-q", str(repo)], check=True)
    subprocess.run(["git", "-C", str(repo), "config", "user.email", "ci@example.invalid"], check=True)
    subprocess.run(["git", "-C", str(repo), "config", "user.name", "CI Test"], check=True)
    (repo / "README.md").write_text("readme\n")
    (repo / "src/content/docs").mkdir(parents=True)
    (repo / "src/content/docs/page.djot").write_text("page\n")
    (repo / "src/content/meta").mkdir(parents=True)
    (repo / "src/content/meta/page.yaml").write_text("title: page\n")
    (repo / "main.zov").write_text("main\n")
    subprocess.run(["git", "-C", str(repo), "add", "."], check=True)
    subprocess.run(["git", "-C", str(repo), "commit", "-qm", "base"], check=True)
    base = subprocess.check_output(["git", "-C", str(repo), "rev-parse", "HEAD"], text=True).strip()

    # README and metadata are site-only.
    (repo / "README.md").write_text("updated\n")
    (repo / "src/content/meta/page.yaml").write_text("title: updated\n")
    subprocess.run(["git", "-C", str(repo), "add", "."], check=True)
    subprocess.run(["git", "-C", str(repo), "commit", "-qm", "safe docs"], check=True)
    safe_docs = subprocess.check_output(["git", "-C", str(repo), "rev-parse", "HEAD"], text=True).strip()
    assert module.classify(base, safe_docs, cwd=str(repo)) == (True, False)

    # Djot can contain runnable examples, so any page edit runs both jobs.
    (repo / "src/content/docs/page.djot").write_text("updated page\n")
    subprocess.run(["git", "-C", str(repo), "add", "."], check=True)
    subprocess.run(["git", "-C", str(repo), "commit", "-qm", "page edit"], check=True)
    head = subprocess.check_output(["git", "-C", str(repo), "rev-parse", "HEAD"], text=True).strip()
    assert module.classify(safe_docs, head, cwd=str(repo)) == (True, True)

    # Code and unclassified paths trigger both workflows.
    (repo / "main.zov").write_text("changed\n")
    subprocess.run(["git", "-C", str(repo), "commit", "-qam", "code"], check=True)
    code = subprocess.check_output(["git", "-C", str(repo), "rev-parse", "HEAD"], text=True).strip()
    assert module.classify(head, code, cwd=str(repo)) == (True, True)

    # Deletions fail closed to full CI.
    subprocess.run(["git", "-C", str(repo), "rm", "README.md"], check=True, stdout=subprocess.DEVNULL)
    subprocess.run(["git", "-C", str(repo), "commit", "-qm", "delete"], check=True)
    deleted = subprocess.check_output(["git", "-C", str(repo), "rev-parse", "HEAD"], text=True).strip()
    assert module.classify(code, deleted, cwd=str(repo)) == (True, True)

    # Unknown refs and failed diff commands also fail closed.
    assert module.classify("missing", deleted, cwd=str(repo)) == (True, True)
print("CI classifier tests passed")
