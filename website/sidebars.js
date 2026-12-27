const sidebars = {
  docs: [
    {
      type: 'category',
      label: 'Getting Started',
      collapsed: false,
      items: ['introduction', 'load', 'themes', 'window', 'key-system'],
    },
    {
      type: 'category',
      label: 'UI Structure',
      collapsed: false,
      items: ['tab', 'section', 'group', 'dialog', 'popup', 'notification', 'configs', 'icons'],
    },
    {
      type: 'category',
      label: 'Elements',
      collapsed: false,
      items: [
        'elements/dropdown',
        'elements/toggle',
        'elements/tracker',
        'elements/code',
        'elements/slider',
        'elements/button',
        'elements/input',
        'elements/keybind',
        'elements/information',
        'elements/paragraph',
        'elements/colorpicker',
        'elements/divider',
        'elements/segmented',
        'elements/cardgrid',
        'elements/pager',
      ],
    },
  ],
};

export default sidebars;
