project('hyprcontrol', 'c',
  version: '0.1.0',
  default_options: ['warning_level=3', 'c_std=c11']
)

gtk4_dep = dependency('gtk4')
layershell_dep = dependency('gtk4-layer-shell-0')

executable('hyprcontrol',
  'src/main.c',
  dependencies: [gtk4_dep, layershell_dep],
  install: true
)
