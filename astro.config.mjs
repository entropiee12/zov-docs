import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';

export default defineConfig({
  site: 'https://entropiee12.github.io',
  base: '/zov-docs',
  integrations: [starlight({
    title: 'Zov',
    description: 'Documentation for the Zov programming language and toolchain',
    social: [{ icon: 'github', label: 'GitHub', href: 'https://github.com/entropiee12/zov' }],
    editLink: { baseUrl: 'https://github.com/entropiee12/zov-docs/edit/main/' },
    sidebar: [
      { label: 'Start here', items: [{ slug: 'getting-started' }, { slug: 'toolchain' }, { slug: 'toolchain/architecture-audit' }, { slug: 'status' }] },
      { label: 'Language', items: [{ slug: 'language/overview' }, { slug: 'language/specification' }, { slug: 'language/ownership' }, { slug: 'language/standard-library' }] },
      { label: 'Releases', items: [{ slug: 'releases/changelog' }] },
      { label: 'About', items: [{ slug: 'about/ai-usage' }, { slug: 'about/contributing' }] },
    ],
  })],
});
