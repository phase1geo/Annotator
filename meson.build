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
    'src/Editor.vala',
    'src/StickerSet.vala',
    'src/Canvas.vala',
    'src/CanvasPoint.vala',
    'src/CanvasItem.vala',
    'src/CanvasItemRotatable.vala',
    'src/CanvasItems.vala',
    'src/CanvasItemProperties.vala',
    'src/CanvasImage.vala',
    'src/CanvasImageInfo.vala',
    'src/CurrentItem.vala',
    'src/CanvasToolbar.vala',
    'src/CanvasToolButton.vala',
    'src/CustomItems.vala',
    'src/CustomItem.vala',
    'src/FormattedText.vala',
    'src/CanvasItemMenu.vala',
    'src/UndoTextBuffer.vala',
    'src/UndoTextItem.vala',
    'src/UndoBuffer.vala',
    'src/UndoItem.vala',
    'src/CanvasRect.vala',
    'src/ToolProperties.vala',
    'src/FormatBar.vala',
    'src/Export.vala',
    'src/Exports.vala',
    'src/ColorPicker.vala',
    'src/Clipboard.vala',
    'src/StickerWindow.vala',
    'src/Resizer.vala',
    'src/BufferSurface.vala',
    'src/Utils.vala',
    'src/canvas_items/CanvasItemText.vala',
    'src/canvas_items/CanvasItemGroup.vala',
    'src/canvas_items/CanvasItemImage.vala',
    'src/canvas_items/CanvasItemOval.vala',
    'src/canvas_items/CanvasItemArrow.vala',
    'src/canvas_items/CanvasItemBubble.vala',
    'src/canvas_items/CanvasItemSequence.vala',
    'src/canvas_items/CanvasItemRect.vala',
    'src/canvas_items/CanvasItemStar.vala',
    'src/canvas_items/CanvasItemLine.vala',
    'src/canvas_items/CanvasItemModernArrow.vala',
    'src/canvas_items/CanvasItemBlur.vala',
    'src/canvas_items/CanvasItemMagnifier.vala',
    'src/canvas_items/CanvasItemPencil.vala',
    'src/exports/ExportClipboard.vala',
    'src/exports/ExportPrint.vala',
    'src/exports/ExportWebP.vala',
    'src/exports/ExportPDF.vala',
    'src/exports/ExportSVG.vala',
    'src/exports/ExportPNG.vala',
    'src/exports/ExportImage.vala',
    'src/exports/ExportEditable.vala',
    'src/undo_actions/UndoTextMultiInsert.vala',
    'src/undo_actions/UndoImageChange.vala',
    'src/undo_actions/UndoItemBoxChange.vala',
    'src/undo_actions/UndoItemAdd.vala',
    'src/undo_actions/UndoItemsDelete.vala',
    'src/undo_actions/UndoItemGroup.vala',
    'src/undo_actions/UndoItemUngroup.vala',
    'src/undo_actions/UndoItemsFlatten.vala',
    'src/undo_actions/UndoItemChangeZPos.vala',
    'src/undo_actions/UndoItemTextResize.vala',
    'src/undo_actions/UndoTextInsert.vala',
    'src/undo_actions/UndoTextDelete.vala',
    'src/undo_actions/UndoTextReplace.vala',
    'src/undo_actions/UndoTextTagAdd.vala',
    'src/undo_actions/UndoTextTagRemove.vala',
    'src/undo_actions/UndoTextCommit.vala',
    'src/undo_actions/UndoItemSequenceNum.vala',
    'src/undo_actions/UndoItemPaste.vala',
    'src/undo_actions/UndoTextClearTags.vala',
    'src/undo_actions/UndoItemStarPoints.vala',
    'src/undo_actions/UndoItemBlur.vala',
    'src/undo_actions/UndoItemMagnifierZoom.vala',
    'src/undo_actions/UndoItemMagnifierFocus.vala',
    'src/undo_actions/UndoItemPropChange.vala',
    'src/undo_actions/UndoImageResize.vala',
  ),
  gresource,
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

