/*
* Copyright (c) 2020-2026 (https://github.com/phase1geo/Annotator)
*
* This program is free software; you can redistribute it and/or
* modify it under the terms of the GNU General Public
* License as published by the Free Software Foundation; either
* version 2 of the License, or (at your option) any later version.
*
* This program is distributed in the hope that it will be useful,
* but WITHOUT ANY WARRANTY; without even the implied warranty of
* MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
* General Public License for more details.
*
* You should have received a copy of the GNU General Public
* License along with this program; if not, write to the
* Free Software Foundation, Inc., 51 Franklin Street, Fifth Floor,
* Boston, MA 02110-1301 USA
*
* Authored by: Trevor Williams <phase1geo@gmail.com>
*/

using Gtk;
using Gdk;
using GLib;

public class Annotator : Gtk.Application {

  public const string static_version      = "3.0.0";
  public const bool   force_startup_notes = false;

  private static bool       show_version   = false;
  public  static GLib.Settings settings;
  public  static bool          use_clipboard       = false;
  public  static bool          take_screenshot     = false;
  public  static bool          std_input           = false;

  private MainWindow appwin;

  public Annotator () {

    Object(
      application_id: "io.github.phase1geo.annotator",
      flags: ApplicationFlags.HANDLES_OPEN,
      version: static_version
    );

    Intl.setlocale( LocaleCategory.ALL, "" );
    Intl.bindtextdomain( GETTEXT_PACKAGE, LOCALEDIR );
    Intl.bind_textdomain_codeset( GETTEXT_PACKAGE, "UTF-8" );
    Intl.textdomain( GETTEXT_PACKAGE );

    Environment.set_application_name( _( "Annotator" ) );

    startup.connect( start_application );
    open.connect( open_files );

  }

  //-------------------------------------------------------------
  // First method called in the startup process
  private void start_application() {

    // Initialize the settings
    settings = new GLib.Settings( "io.github.phase1geo.annotator" );

    // Update the settings, if necessary
    SettingsUpdater.update( settings );

    // Add the application-specific icons
    weak IconTheme default_theme = IconTheme.get_for_display( Display.get_default() );
    // default_theme.add_resource_path( "/io/github/phase1geo/annotator/images" );
    default_theme.add_resource_path( "/io/github/phase1geo/annotator/images/images/icons/hicolor" );

    // Create the main window
    appwin = new MainWindow( this );
 
    // Show the release notes after an upgrade, if necessary
    Idle.add(() => {
      var release_notes = new ReleaseNotes( appwin );
      release_notes.startup();
      return( false );
    });

    // Attempt to paste from the clipboard
    if( std_input ) {
      if( !appwin.handle_standard_input() ) {
        stderr.printf( _( "\nERROR:  Unable to read image from standard input\n" ) );
        Process.exit( 1 );
      }
    } else if( use_clipboard ) {
      if( !AnnotatorClipboard.paste( appwin.editor, true ) ) {
        appwin.notification( _( "Image paste error" ), _( "Image does not exist on the clipboard" ) );
        Process.exit( 1 );
      }
    } else if( take_screenshot ) {
      appwin.do_screenshot();
    }

  }

  //-------------------------------------------------------------
  // Called whenever files need to be opened
  private void open_files( File[] files, string hint ) {
    foreach( File open_file in files ) {
      var file = open_file.get_path();
      appwin.notification( _( "Opening file" ), file );
      appwin.open_file( file );
    }
  }

  //-------------------------------------------------------------
  // Called if we have no files to open
  protected override void activate() {
  }

  //-------------------------------------------------------------
  // Parse the command-line arguments
  private void parse_arguments( ref unowned string[] args ) {

    var context = new OptionContext( "- Annotator Options" );
    var options = new OptionEntry[5];

    // Create the command-line options
    options[0] = {"version",        0,   0, OptionArg.NONE, ref show_version,    _( "Display version number." ), null};
    options[1] = {"use-clipboard",  0,   0, OptionArg.NONE, ref use_clipboard,   _( "Annotate clipboard image." ), null};
    options[2] = {"screenshot",     0,   0, OptionArg.NONE, ref take_screenshot, _( "Take and annotate a screenshot." ), null};
    options[3] = {"standard-input", 'i', 0, OptionArg.NONE, ref std_input,       _( "Uses image data from standard input" ), null};
    options[4] = {null};

    // Parse the arguments
    try {
      context.set_help_enabled( true );
      context.add_main_entries( options, null );
      context.parse( ref args );
    } catch( OptionError e ) {
      stdout.printf( "\nERROR: %s\n\n", e.message );
      stdout.printf( "    Run '%s --help' to see valid options\n\n", args[0] );
      Process.exit( 1 );
    }

    // If the version was specified, output it and then exit
    if( show_version ) {
      stdout.printf( version + "\n" );
      Process.exit( 0 );
    }

  }

  //-------------------------------------------------------------
  // Creates the home directory and returns it
  public static string get_home_dir() {
    var dir = GLib.Path.build_filename( Environment.get_user_data_dir(), "annotator" );
    Utils.create_dir( dir );
    return( dir );
  }

  //-------------------------------------------------------------
  // Main routine which gets everything started
  public static int main( string[] args ) {

    // Keep application from crashing if screenshot portal is used on Wayland displays
    // Environment.set_variable( "GDK_BACKEND", "x11", true );

    var app = new Annotator();
    app.parse_arguments( ref args );

    return( app.run( args ) );

  }

}
