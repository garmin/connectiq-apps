using Toybox.WatchUi as Ui;
using Toybox.Graphics as Gfx;
using Toybox.Lang;

class EpisodeView extends Ui.View {
    private var _episodeTitleLabel;
    private var _podcastTitleLabel;
    private var _statusLabel;
    private var _actionButton; // Will be Download or Play

    private var _episodeTitle as String;
    private var _podcastTitle as String;

    enum UiState {
        STATE_INIT,
        STATE_FETCHING_INFO, // Handled by previous view now
        STATE_READY_TO_DOWNLOAD,
        STATE_DOWNLOADING,
        STATE_DOWNLOADED,
        STATE_ERROR
    }
    private var _currentState as UiState = STATE_INIT;

    function initialize() {
        View.initialize();
    }

    // Load your resources here
    function onLayout(dc) {
        // We will create drawables dynamically for now, or use a generic layout
        // if complex layouts are too much trouble for this step.
        // For simplicity, let's manually draw.
    }

    public function setEpisodeDetails(episodeTitle as String, podcastTitle as String) {
        _episodeTitle = episodeTitle;
        _podcastTitle = podcastTitle;
        setState(STATE_READY_TO_DOWNLOAD); // Initial state when view is shown with details
    }

    public function setState(newState as UiState, message as String?) {
        _currentState = newState;
        var statusText = "";
        var buttonText = "";

        switch (_currentState) {
            case STATE_READY_TO_DOWNLOAD:
                statusText = ""; // Or "Ready to download"
                buttonText = Rez.Strings.DownloadButtonLabel;
                break;
            case STATE_DOWNLOADING:
                statusText = Rez.Strings.DownloadingStatus;
                buttonText = Rez.Strings.DownloadingStatus; // Button might be disabled or show progress
                break;
            case STATE_DOWNLOADED:
                statusText = Rez.Strings.DownloadCompleteStatus;
                buttonText = Rez.Strings.PlayButtonLabel;
                break;
            case STATE_ERROR:
                statusText = message != null ? message : Rez.Strings.ErrorDownloadingEpisode;
                buttonText = Rez.Strings.DownloadButtonLabel; // Allow retry
                break;
        }
        
        // For manual drawing, we'll store these and use in onUpdate
        // If using layout XML, you'd update drawables here.
        _storedStatusText = statusText;
        _storedButtonText = buttonText;

        Ui.requestUpdate();
    }
    
    private var _storedStatusText = "";
    private var _storedButtonText = "";

    // Update the view
    function onUpdate(dc) {
        dc.setColor(Gfx.COLOR_BLACK, Gfx.COLOR_BLACK);
        dc.clear();

        var centerX = dc.getWidth() / 2;
        var currentY = 30;

        // Episode Title
        dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);
        if (_episodeTitle != null) {
             dc.drawText(centerX, currentY, Gfx.FONT_MEDIUM, _episodeTitle, Gfx.TEXT_JUSTIFY_CENTER);
        }
        currentY += Gfx.getFontHeight(Gfx.FONT_MEDIUM) + 5;

        // Podcast Title
        if (_podcastTitle != null) {
            dc.drawText(centerX, currentY, Gfx.FONT_SMALL, _podcastTitle, Gfx.TEXT_JUSTIFY_CENTER);
        }
        currentY += Gfx.getFontHeight(Gfx.FONT_SMALL) + 15;
        
        // Status Label
        dc.drawText(centerX, currentY, Gfx.FONT_XTINY, _storedStatusText, Gfx.TEXT_JUSTIFY_CENTER);
        currentY += Gfx.getFontHeight(Gfx.FONT_XTINY) + 15;

        // Button (simple rectangle with text)
        if (!_storedButtonText.equals("")) {
            var buttonWidth = 100;
            var buttonHeight = 30;
            var buttonX = centerX - (buttonWidth / 2);
            var buttonY = currentY;
            
            dc.setColor(Gfx.COLOR_DK_GRAY, Gfx.COLOR_TRANSPARENT);
            dc.fillRectangle(buttonX, buttonY, buttonWidth, buttonHeight);
            dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);
            dc.drawText(centerX, buttonY + buttonHeight/2 - Gfx.getFontHeight(Gfx.FONT_MEDIUM)/2, Gfx.FONT_MEDIUM, _storedButtonText, Gfx.TEXT_JUSTIFY_CENTER);
        }
    }

    function onHide() {
        // Clean up if necessary
    }
}
