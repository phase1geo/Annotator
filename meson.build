project('io.github.phase1geo.annotator', ['vala', 'c'],
    version : '3.0.0',
    license: 'GPL-2.0-or-later',
)

add_project_arguments([
        '-DGETTEXT_PACKAGE="@0@"'.format(meson.project_name())
    ],
    language: 'c',
)

gnome = import('gnome')
i18n = import('i18n')

po_dir = join_paths(meson.project_source_root(), 'po')

gresource = gnome.compile_resources(
    'annotator-resources', 'data/' + meson.project_name() + '.gresource.xml',
    source_dir: 'data',
)

add_global_arguments('-DGETTEXT_PACKAGE="@0@"'.format (meson.project_name()), language:'c')

config_data = configuration_data()
config_data.set_quoted('LOCALEDIR', get_option('prefix') / get_option('localedir'))
config_data.set_quoted('GETTEXT_PACKAGE', meson.project_name())
config_file = configure_file(
    input: 'src/Config.vala.in',
    output: '@BASENAME@',
    configuration: config_data
)

sources = files()

subdir('data')
subdir('po')
subdir('src')

# Add the math library
cc = meson.get_compiler('c')
math_dep = cc.find_library('m', required: false)

add_project_arguments([
        '--vapidir=' + join_paths(meson.current_source_dir(), 'vapi')
        # '--disable-warnings'
    ],
    language: 'vala',
)

add_project_arguments(['-w'], language: 'c')

dependencies = [
    dependency('gobject-2.0'),
    dependency('glib-2.0'),
    dependency('gee-0.8'),
    dependency('granite-7'),
    dependency('gtk4'),
    dependency('libxml-2.0'),
    dependency('pangocairo'),
    dependency('libarchive'),
    dependency('libwebp'),
    dependency('webkitgtk-6.0'),
    math_dep
]

subdir('tests')

test_executable = executable(
  'annotator-regress',
  test_vala_sources,
  files(
    # Add files here
  ),
  dependencies: dependencies,
)

test(
  'annotator-regress',
  test_executable,
)

e = executable('io.github.phase1geo.annotator',
    sources,
    config_file,
    gresource,
    dependencies: dependencies,
    vala_args: [
        join_paths(meson.project_source_root(), 'vapi', 'libwebp.vapi')
    ],
    install : true
)

gnome.post_install(
    glib_compile_schemas: true,
    gtk_update_icon_cache: true,
    update_mime_database: true,
    update_desktop_database: true,
)

