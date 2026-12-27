import {themes as prismThemes} from 'prism-react-renderer';

/** @type {import('@docusaurus/types').Config} */
const config = {
  title: 'Seoul UI',
  tagline: 'A violet Roblox UI library with a clean, WindUI-style API.',
  favicon: 'img/favicon.svg',

  url: 'https://seoul-hub.github.io',
  baseUrl: '/Seoul-UI/',
  organizationName: 'Seoul-Hub',
  projectName: 'Seoul-UI',
  deploymentBranch: 'gh-pages',
  trailingSlash: false,

  onBrokenLinks: 'throw',
  markdown: {
    hooks: {
      onBrokenMarkdownLinks: 'throw',
    },
  },

  i18n: {
    defaultLocale: 'en',
    locales: ['en'],
  },

  presets: [
    [
      'classic',
      {
        docs: {
          path: '../docs',
          exclude: ['**/README.md'],
          sidebarPath: './sidebars.js',
          // Docs live in ../docs, outside the website folder, so a
          // plain editUrl string would produce edit/main/../docs/...
          editUrl: ({docPath}) =>
            `https://github.com/Seoul-Hub/Seoul-UI/edit/main/docs/${docPath}`,
        },
        blog: false,
        theme: {
          customCss: './src/css/custom.css',
        },
      },
    ],
  ],

  themes: [
    [
      require.resolve('@easyops-cn/docusaurus-search-local'),
      {
        hashed: true,
        indexBlog: false,
        docsDir: '../docs',
        language: ['en'],
        highlightSearchTermsOnTargetPage: true,
        explicitSearchResultPath: true,
      },
    ],
  ],

  themeConfig: {
    image: 'img/showcase.svg',
    colorMode: {
      defaultMode: 'dark',
      disableSwitch: false,
      respectPrefersColorScheme: false,
    },
    navbar: {
      title: 'Seoul UI',
      logo: {
        alt: 'Seoul UI Logo',
        src: 'img/favicon.svg',
      },
      items: [
        {
          type: 'docSidebar',
          sidebarId: 'docs',
          position: 'left',
          label: 'Docs',
        },
        {to: '/docs/elements/dropdown', label: 'Elements', position: 'left'},
        {to: '/docs/themes', label: 'Themes', position: 'left'},
        {
          href: 'https://github.com/Seoul-Hub/Seoul-UI',
          label: 'GitHub',
          position: 'right',
        },
      ],
    },
    footer: {
      style: 'dark',
      links: [
        {
          title: 'Docs',
          items: [
            {label: 'Introduction', to: '/docs/introduction'},
            {label: 'Load Seoul UI', to: '/docs/load'},
            {label: 'Themes', to: '/docs/themes'},
          ],
        },
        {
          title: 'Elements',
          items: [
            {label: 'Dropdown', to: '/docs/elements/dropdown'},
            {label: 'Segmented', to: '/docs/elements/segmented'},
            {label: 'CardGrid', to: '/docs/elements/cardgrid'},
            {label: 'Pager', to: '/docs/elements/pager'},
          ],
        },
        {
          title: 'Project',
          items: [
            {label: 'GitHub', href: 'https://github.com/Seoul-Hub/Seoul-UI'},
            {label: 'Key System — Coming Soon', to: '/docs/key-system'},
          ],
        },
      ],
      copyright: `Seoul UI v0.1.0 beta · MIT License`,
    },
    prism: {
      theme: prismThemes.github,
      darkTheme: prismThemes.dracula,
      additionalLanguages: ['lua'],
    },
  },
};

export default config;
