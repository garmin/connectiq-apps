using Toybox.WatchUi as Ui;
using Toybox.Graphics as Gfx;
using Toybox.Communications as Comm; // For inputType constants

class AudiobookshelfSettingsView extends Ui.View {
    private var _serverUrlField;
    private var _usernameField;
    private var _passwordField;
    private var _statusLabel;

    function initialize() {
        View.initialize();
    }

    // Load your resources here
    function onLayout(dc) {
        setLayout(Rez.Layouts.SettingsLayout(dc));

        _serverUrlField = findDrawableById("serverUrlField");
        _usernameField = findDrawableById("usernameField");
        _passwordField = findDrawableById("passwordField");
        _statusLabel = findDrawableById("statusLabel");
        
        // Set initial text for status label if needed, or clear it
        _statusLabel.setText("");
    }

    // Called when this View is brought to the foreground. Restore
    // the state of this View and prepare it to be shown. This includes
    // loading resources into memory.
    function onShow() {
    }

    // Update the view
    function onUpdate(dc) {
        // Call the parent onUpdate function to redraw the layout
        View.onUpdate(dc);
    }

    // Called when this View is removed from the screen. Save the
    // state of this View here. This includes freeing resources from
    // memory.
    function onHide() {
    }

    function getHost() {
        return _serverUrlField.getText();
    }

    function getUsername() {
        return _usernameField.getText();
    }

    function getPassword() {
        return _passwordField.getText();
    }

    function setStatusText(text) {
        _statusLabel.setText(text);
        Ui.requestUpdate();
    }
}
