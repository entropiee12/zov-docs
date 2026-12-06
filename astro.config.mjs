import { defineConfig } from 'astro/config';
import { readFileSync } from 'node:fs';
import starlight from '@astrojs/starlight';

const zovGrammar = JSON.parse(
  readFileSync(new URL('./grammars/zov.tmLanguage.json', import.meta.url), 'utf8')
);
const site = process.env.ASTRO_SITE ?? 'https://zov-lang.pages.dev';
const base = process.env.ASTRO_BASE ?? '/';

export default defineConfig({
  site,
  base,
  markdown: {
    shikiConfig: {
      langs: [zovGrammar],
    },
  },
  integrations: [starlight({
    title: 'Zov',
    description: 'Documentation for the Zov programming language and toolchain',
    social: [{ icon: 'github', label: 'GitHub', href: 'https://github.com/entropiee12/zov' }],
    editLink: { baseUrl: 'https://github.com/entropiee12/zov-docs/edit/main/' },
    sidebar: [
      { label: 'Start here', items: [{ slug: 'getting-started' }, { slug: 'toolchain' }, { slug: 'toolchain/editor-integrations' }, { slug: 'toolchain/architecture-audit' }, { slug: 'status' }] },
      { label: 'Language', items: [{ slug: 'language/overview' }, { slug: 'language/specification' }, { slug: 'language/ownership' }, { slug: 'language/standard-library' }] },
      { label: 'Releases', items: [{ slug: 'releases/changelog' }, { slug: 'releases/versions/0-10-0' }] },
      { label: 'About', items: [{ slug: 'about/ai-usage' }, { slug: 'about/contributing' }] },
    ],
  })],
});
