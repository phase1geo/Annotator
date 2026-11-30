/*
* Tests that selecting a canvas item shows that item's CanvasItemProperties
* in the Selector toolbar button's right-click options popover, and that
* items whose tool has no properties never get a popover.
*
* How the code under test works (see CanvasToolButton.set_canvas_item):
*   - CanvasToolbar connects items.selection_changed to selector_button.set_canvas_item()
*   - the button builds a popover only if item.itype.tool().has_properties()
*   - the popover is parented to the button, so it is one of the button's GTK children
*
* Builds a real Editor (and so Canvas, CanvasItems and CanvasToolbar) through
* the stand-in MainWindow/Annotator in test-fixture.vala.
*/

using Gtk;

namespace AnnotatorTest {

  public class CanvasPropertiesPopoverTest : TestSuite {

    // Types that add_shape_item() can create without opening a file dialog
    // (STICKER and IMAGE are excluded because they prompt for a file)
    private const CanvasItemType[] ITEM_TYPES = {
      CanvasItemType.RECT,      CanvasItemType.OVAL,     CanvasItemType.STAR,
      CanvasItemType.TALK,      CanvasItemType.THINK,    CanvasItemType.LINE,
      CanvasItemType.ARROW,     CanvasItemType.MODERN_ARROW,
      CanvasItemType.TEXT,      CanvasItemType.BLUR,     CanvasItemType.MAGNIFIER,
      CanvasItemType.PENCIL,    CanvasItemType.SEQUENCE
    };

    private static MainWindow? _win = null;

    private Canvas           _canvas;
    private CanvasToolButton _selector;

    public CanvasPropertiesPopoverTest () {

      // One test per item type: the popover exists iff the type's tool has
      // properties, and when it exists it is the "Selected ... Properties" one
      foreach( var type in ITEM_TYPES ) {
        var t = type;
        add_test( "popover_for_%s".printf( t.to_string() ), () => test_popover_for_type( t ) );
      }

      add_test( "popover_is_for_selected_item_not_previous", test_switch_between_valid_items );
      add_test( "popover_controls_reflect_item_props",        test_controls_reflect_props );
      add_test( "popover_edits_write_to_item_props",          test_edits_write_through );
      add_test( "no_props_item_has_no_popover",               test_item_without_props );
      add_test( "valid_then_no_props_removes_popover",        test_valid_then_invalid );
      add_test( "no_props_then_valid_shows_popover",          test_invalid_then_valid );
      add_test( "repeated_selection_never_leaks_popovers",    test_no_popover_leak );
      add_test( "click_selection_shows_popover",              test_click_selection );
      add_test( "clear_selection_removes_popover",            test_clear_selection );
      add_test( "select_none_removes_popover",                test_select_null );

    }

    public override void setup () {
      Gtk.init();
      if( _win == null ) {
        _win = create_window();
        show_window( _win );
        load_test_image( canvas_of( _win ) );
      }
      _canvas   = canvas_of( _win );
      _selector = find_selector_button( _win );
      Assert.true( _selector != null );
      reset_canvas();
    }

    //-------------------------------------------------------------
    // Tests
    //-------------------------------------------------------------

    // The popover for a selected item exists iff its tool has properties
    private void test_popover_for_type( CanvasItemType type ) {

      var item = add_item( type );
      select_item( item );

      var pop  = options_popover();
      var tool = type.tool();

      if( tool.has_properties() ) {
        Assert.true( pop != null );
        Assert.string_compare( Utils.make_title( tool.selected_options_title() ), title_of( pop ) );
        Assert.true( item.props != null );
      } else {
        Assert.true( pop == null );
      }

    }

    // Selecting A then B must show B's popover only, and never A's
    private void test_switch_between_valid_items() {

      var rect = add_item( CanvasItemType.RECT );
      var text = add_item( CanvasItemType.TEXT );

      select_item( rect );
      Assert.string_compare( Utils.make_title( CanvasTool.SHAPE.selected_options_title() ), title_of( options_popover() ) );

      select_item( text );
      Assert.int_compare( 1, popover_count() );
      Assert.string_compare( Utils.make_title( CanvasTool.TEXT.selected_options_title() ), title_of( options_popover() ) );

    }

    // The popover is bound to the *selected item's* properties: give two items
    // different Outline values and check the switch matches whichever is selected
    private void test_controls_reflect_props() {

      var rect = add_item( CanvasItemType.RECT );
      var text = add_item( CanvasItemType.TEXT );

      rect.props.outline = true;
      text.props.outline = false;

      select_item( rect );
      Assert.true( outline_switch( options_popover() ).active );

      select_item( text );
      Assert.false( outline_switch( options_popover() ).active );

      select_item( rect );
      Assert.true( outline_switch( options_popover() ).active );

    }

    // Editing a control changes the selected item's properties and no other item's
    private void test_edits_write_through() {

      var rect = add_item( CanvasItemType.RECT );
      var text = add_item( CanvasItemType.TEXT );

      rect.props.outline = true;
      text.props.outline = true;

      select_item( rect );
      outline_switch( options_popover() ).active = false;

      Assert.false( rect.props.outline );
      Assert.true( text.props.outline );

    }

    // An item whose tool has no properties (blur) must not get a popover
    private void test_item_without_props() {

      var blur = add_item( CanvasItemType.BLUR );

      select_item( blur );

      Assert.false( CanvasItemType.BLUR.tool().has_properties() );
      Assert.true( options_popover() == null );
      Assert.int_compare( 0, popover_count() );

    }

    // Moving from an item with properties to one without removes the old popover
    private void test_valid_then_invalid() {

      var rect = add_item( CanvasItemType.RECT );
      var blur = add_item( CanvasItemType.BLUR );

      select_item( rect );
      Assert.int_compare( 1, popover_count() );

      select_item( blur );
      Assert.int_compare( 0, popover_count() );

    }

    // Moving from an item without properties to one with them shows the popover
    private void test_invalid_then_valid() {

      var blur = add_item( CanvasItemType.BLUR );
      var star = add_item( CanvasItemType.STAR );

      select_item( blur );
      Assert.int_compare( 0, popover_count() );

      select_item( star );
      Assert.int_compare( 1, popover_count() );
      Assert.string_compare( Utils.make_title( CanvasTool.SHAPE.selected_options_title() ), title_of( options_popover() ) );

    }

    // However many times items are selected, at most one popover is parented to the button
    private void test_no_popover_leak() {

      var a = add_item( CanvasItemType.RECT );
      var b = add_item( CanvasItemType.OVAL );
      var c = add_item( CanvasItemType.BLUR );

      for( int i=0; i<5; i++ ) {
        select_item( a );
        Assert.int_compare( 1, popover_count() );
        select_item( b );
        Assert.int_compare( 1, popover_count() );
        select_item( c );
        Assert.int_compare( 0, popover_count() );
      }

    }

    // Selecting by clicking on the canvas (the real cursor_pressed path) shows the popover
    private void test_click_selection() {

      var rect = add_item( CanvasItemType.RECT );
      _canvas.items.clear_selection();
      Assert.int_compare( 0, popover_count() );

      Idle.add(() => {
        var x = rect.bbox.x + (rect.bbox.width  / 2);
        var y = rect.bbox.y + (rect.bbox.height / 2);

        _canvas.items.cursor_pressed( x, y, 1 );
        _canvas.items.cursor_released( x, y );

        Assert.true( _canvas.items.get_selected_item() == rect );
        Assert.int_compare( 1, popover_count() );

        return( false );
      });

    }

    // After the selection is cleared, the old item's popover must not linger.
    // NOTE: CanvasItems.clear_selection() does not emit selection_changed, so
    // I expect this test to FAIL against the current code (stale popover).
    private void test_clear_selection() {

      var rect = add_item( CanvasItemType.RECT );
      select_item( rect );
      Assert.int_compare( 1, popover_count() );

      _canvas.items.clear_selection();

      Assert.int_compare( 0, popover_count() );

    }

    // selection_changed( null ) removes the popover
    private void test_select_null() {

      var rect = add_item( CanvasItemType.RECT );
      select_item( rect );
      Assert.int_compare( 1, popover_count() );

      _canvas.items.selection_changed( null, "test" );

      Assert.int_compare( 0, popover_count() );

    }

    //-------------------------------------------------------------
    // Helpers (use only the real API)
    //-------------------------------------------------------------

    // Empties the canvas and resets the selector button's popover
    private void reset_canvas() {
      _canvas.items.add_mode = CanvasToolAddMode.CLASSIC;
      _canvas.items.clear();
      _canvas.items.selection_changed( null, "test-reset" );
    }

    // Adds an item through the same path the toolbar uses
    private CanvasItem add_item( CanvasItemType type ) {
      _canvas.items.add_shape_item( type );
      var item = _canvas.items.get_selected_item();
      Assert.true( item != null );
      Assert.true( item.itype == type );
      return( item );
    }

    // Selects an item the same way CanvasItems.cursor_pressed() does:
    // sets the mode and then emits selection_changed
    private void select_item( CanvasItem item ) {
      _canvas.items.clear_selection();
      _canvas.items.set_item_mode( item, CanvasItemMode.CURRENT, "test" );
      _canvas.items.selection_changed( item, "test" );
    }

    // The selector button is the first widget appended to the toolbar
    private CanvasToolButton? find_selector_button( MainWindow root ) {
      var toolbar = find_widget( ((MainWindow)root).editor, typeof( CanvasToolbar ) );
      return( (toolbar == null) ? null : (toolbar.get_first_child() as CanvasToolButton) );
    }

    // Depth-first search of the widget tree
    private Widget? find_widget( Widget root, Type type ) {
      if( root.get_type().is_a( type ) ) {
        return( root );
      }
      for( var c = root.get_first_child(); c != null; c = c.get_next_sibling() ) {
        var found = find_widget( c, type );
        if( found != null ) {
          return( found );
        }
      }
      return( null );
    }

    // The options popover is parented to the button, so it appears in its child list
    private int popover_count() {
      var count = 0;
      for( var c = _selector.get_first_child(); c != null; c = c.get_next_sibling() ) {
        if( c is Popover ) {
          count++;
        }
      }
      return( count );
    }

    private Popover? options_popover() {
      for( var c = _selector.get_first_child(); c != null; c = c.get_next_sibling() ) {
        if( c is Popover ) {
          return( (Popover)c );
        }
      }
      return( null );
    }

    // Popover child is a Box whose first child is the title Label
    private string title_of( Popover pop ) {
      var lbl = pop.child.get_first_child() as Label;
      Assert.true( lbl != null );
      return( lbl.label );
    }

    // Finds the Switch that follows the "Outline" label in the popover's grid
    private Switch outline_switch( Popover pop ) {
      var grid = pop.child.get_first_child().get_next_sibling();
      for( var c = grid.get_first_child(); c != null; c = c.get_next_sibling() ) {
        var lbl = c as Label;
        if( (lbl != null) && (lbl.label == "Outline") ) {
          var sw = lbl.get_next_sibling() as Switch;
          Assert.true( sw != null );
          return( sw );
        }
      }
      assert_not_reached();
    }

    //-------------------------------------------------------------
    // Fixture
    //-------------------------------------------------------------

    // Builds the window through the test-only Annotator/MainWindow stand-ins in
    // test-fixture.vala.  Annotator.settings is normally set in the app's startup
    // handler; the TestRunner has already installed the compiled schema and the
    // in-memory GSettings backend by the time a test runs.
    private static Annotator? _app = null;

    private MainWindow create_window() {
      Annotator.settings = new GLib.Settings( "io.github.phase1geo.annotator" );
      _app = new Annotator();
      try {
        _app.register();
      } catch( Error e ) {
        error( "Unable to register application: %s", e.message );
      }
      return( new MainWindow( _app ) );
    }

    // Some items (text) look up the monitor their widget is on, which needs
    // a realized window with a GdkSurface.  Present the window and spin the main
    // loop until it is mapped (this needs a display: use xvfb-run in CI).
    private void show_window( MainWindow win ) {
      win.present();
      var ctx = MainContext.default();
      var end = get_monotonic_time() + (3 * TimeSpan.SECOND);
      while( !win.get_mapped() && (get_monotonic_time() < end) ) {
        if( !ctx.iteration( false ) ) {
          Thread.usleep( 1000 );
        }
      }
      Assert.true( win.get_mapped() );
    }

    // Items are positioned relative to the image (canvas.image.info), which is
    // null until an image is set, so give the canvas a blank one.  paste_image()
    // is the same path the app uses; with no listener on Editor.image_loaded in
    // the test window, it only sets the image and queues a redraw.
    private void load_test_image( Canvas canvas ) {
      var buf = new Gdk.Pixbuf( Gdk.Colorspace.RGB, true, 8, 800, 600 );
      buf.fill( (uint32)0xffffffff );
      canvas.paste_image( buf, false );
      Assert.true( canvas.image.info != null );
    }

    private Canvas canvas_of( MainWindow win ) {
      return( win.editor.canvas );
    }

  }

}
