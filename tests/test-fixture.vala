/*
* Test-only stand-ins for Annotator (Application.vala) and MainWindow
* (MainWindow.vala), so the canvas tests can build a real Editor, Canvas,
* CanvasItems and CanvasToolbar without the application or its main window.
*
* IMPORTANT: when building the test executable, do NOT compile Application.vala
* or MainWindow.vala -- these classes replace them.  Both are in the global
* namespace on purpose so that the real files below Editor (Canvas.vala,
* CanvasItems.vala, CanvasToolbar.vala, ToolProperties.vala, ...) compile
* unchanged against them.
*
* Only the members that those files actually use are provided.  If valac
* reports a missing member when you build, add it here.
*/

using Gtk;

//-------------------------------------------------------------
// Replaces Application.vala.  Provides the static settings object
// (CanvasToolbar and CanvasItems read it) and nothing else.
public class Annotator : Gtk.Application {

  public const string static_version = "3.0.0";

  public static GLib.Settings settings;

  public Annotator () {
    Object(
      application_id: "io.github.phase1geo.annotator.tests",
      flags: ApplicationFlags.NON_UNIQUE
    );
  }

  public static string get_home_dir() {
    var dir = GLib.Path.build_filename( Environment.get_user_data_dir(), "annotator" );
    Utils.create_dir( dir );
    return( dir );
  }

}

//-------------------------------------------------------------
// Replaces MainWindow.vala.  Does what the real constructor does that
// the Editor chain depends on: create the sticker set, then the Editor.
public class MainWindow : Gtk.ApplicationWindow {

  private Editor            _editor;
  private StickerSet        _sticker_set;
  private SList<FileFilter> _image_filters;

  public Editor editor {
    get {
      return( _editor );
    }
  }
  public StickerSet sticker_set {
    get {
      return( _sticker_set );
    }
  }
  public SList<FileFilter> image_filters {
    get {
      return( _image_filters );
    }
  }

  public signal void theme_changed( bool dark );

  public MainWindow( Gtk.Application app ) {

    Object( application: app );

    _image_filters = new SList<FileFilter>();
    _sticker_set   = new StickerSet();

    // The Editor creates the Canvas (and with it CanvasItems/ToolProperties)
    // and the CanvasToolbar, which wires selection_changed to the selector button
    _editor = new Editor( this );

    child = _editor;

  }

  public void notification( string msg, string detail ) {
    stdout.printf( "%s: %s\n", msg, detail );
  }

}
