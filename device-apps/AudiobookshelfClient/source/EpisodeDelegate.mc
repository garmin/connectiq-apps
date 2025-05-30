using Toybox.WatchUi as Ui;
using Toybox.System as Sys;
using Toybox.Communications as Comm;
using Toybox.Media as Media;
using Toybox.Application as App;
using Toybox.Lang;

class EpisodeDelegate extends Ui.BehaviorDelegate {
    private var _view as EpisodeView;
    private var _episodeData as Dictionary; // Contains episodeId, directAudioUrl, titles etc.
    private var _contentRef as Media.ContentRef?;

    function initialize(view as EpisodeView, episodeData as Dictionary) {
        BehaviorDelegate.initialize();
        _view = view;
        _episodeData = episodeData;
        _contentRef = null; // Initialize contentRef
    }

    function onShow() {
        var episodeTitle = _episodeData.get("episodeTitle") as String;
        var podcastTitle = _episodeData.get("podcastTitle") as String;
        _view.setEpisodeDetails(episodeTitle, podcastTitle);
        // Check if already downloaded? For now, always assume ready to download.
        // A more robust app would check Media.getContent(contentRef)
    }
    
    // Handle button clicks (assuming one main action button)
    // or specific tap zones if using a more complex layout.
    // For Menu2 behavior, onSelect is used. For a simple view, onTap or onKey.
    // Let's assume a tap on the button area or a general select action.
    function onSelect() { // Or a more specific input like onTap if not using Menu/Menu2
        handleAction();
        return true;
    }
    
    // For devices with touch screen, this could be more specific
    function onTap(clickEvent as Ui.ClickEvent) {
        // Crude check: if tap is in lower half of screen, assume button press
        if (clickEvent.getCoordinates()[1] > Ui.screenHeight / 2) {
            handleAction();
            return true;
        }
        return false;
    }

    private function handleAction() {
        var currentState = _view._currentState; // Accessing internal state for simplicity here

        switch (currentState) {
            case EpisodeView.STATE_READY_TO_DOWNLOAD:
            case EpisodeView.STATE_ERROR: // Allow retry
                startDownload();
                break;
            case EpisodeView.STATE_DOWNLOADED:
                playEpisode();
                break;
            case EpisodeView.STATE_DOWNLOADING:
                // Maybe cancel download? For now, do nothing.
                Sys.println("Already downloading.");
                break;
        }
    }

    function startDownload() {
        var episodeId = _episodeData.get("episodeId") as String;
        var directAudioUrl = _episodeData.get("directAudioUrl") as String;
        var episodeTitle = _episodeData.get("episodeTitle") as String;
        var podcastTitle = _episodeData.get("podcastTitle") as String;

        if (episodeId == null || directAudioUrl == null) {
            _view.setState(EpisodeView.STATE_ERROR, "Missing episode data for download.");
            return;
        }

        _view.setState(EpisodeView.STATE_DOWNLOADING, null);
        _contentRef = new Media.ContentRef(episodeId, Media.CONTENT_TYPE_AUDIO);

        var metadata = new Media.ContentMetadata();
        metadata.title = episodeTitle;
        metadata.subtitle = podcastTitle;
        // metadata.albumArt = could be a Rez.Drawables.LauncherIcon or a downloaded image ref

        Sys.println("Starting download from: " + directAudioUrl + " for ID: " + episodeId);

        var requestOptions = {
            :method => Comm.HTTP_REQUEST_METHOD_GET,
            // Using :responseType => Comm.HTTP_RESPONSE_CONTENT_TYPE_AUDIO might be problematic
            // if the server doesn't set the exact Content-Type header.
            // It's often safer to download as FIT (binary) and then save.
            // However, let's try AUDIO first as per Garmin's audio provider sample structure.
            // If issues, change to HTTP_RESPONSE_CONTENT_TYPE_FIT_FILE
            // and ensure server sends appropriate content-type or handle it.
            :responseType => Comm.HTTP_RESPONSE_CONTENT_TYPE_AUDIO, 
            :context => { "contentRef" => _contentRef, "metadata" => metadata }
        };
        
        // Add token if URL is relative (though it should be absolute from playManifest)
        // For direct audio URLs from ABS, they are typically signed and don't need bearer token.
        // var headers = {};
        // if (!directAudioUrl.startsWith(_episodeData.get("serverUrl"))) {
        //     // If it's a relative URL not caught before, or needs auth (unlikely for the contentUrl)
        //      headers = {"Authorization" => "Bearer " + _episodeData.get("apiToken")};
        // }
        // requestOptions[:headers] = headers;


        Comm.makeWebRequest(directAudioUrl, {}, requestOptions, method(:onAudioDownloaded));
    }

    function onAudioDownloaded(responseCode as Lang.Number, data, context as Lang.Dictionary) {
        var currentContentRef = context.get("contentRef") as Media.ContentRef;
        var metadata = context.get("metadata") as Media.ContentMetadata;

        Sys.println("Download response: " + responseCode);

        if (responseCode == 200) {
            if (data != null) {
                try {
                    Media.saveContent(data, currentContentRef, metadata);
                    _view.setState(EpisodeView.STATE_DOWNLOADED, null);
                    Sys.println("Audio saved successfully for " + currentContentRef.getId());
                } catch (e instanceof Media.MediaException) {
                    Sys.println("MediaException saving: " + e.getErrorMessage());
                    _view.setState(EpisodeView.STATE_ERROR, "Save failed: " + e.getErrorMessage());
                } catch (e) {
                    Sys.println("Exception saving: " + e.getErrorMessage());
                     _view.setState(EpisodeView.STATE_ERROR, "Save failed.");
                }
            } else {
                _view.setState(EpisodeView.STATE_ERROR, "No data from download.");
                Sys.println("Download successful (200) but data is null.");
            }
        } else {
            _view.setState(EpisodeView.STATE_ERROR, "Download Err: " + responseCode);
            Sys.println("Download failed. Code: " + responseCode + " Data: " + data);
        }
    }

    function playEpisode() {
        if (_contentRef == null) {
            _view.setState(EpisodeView.STATE_ERROR, "No content to play.");
            return;
        }
        try {
            Sys.println("Attempting to play: " + _contentRef.getId());
            Media.play(_contentRef);
        } catch (e instanceof Media.MediaException) {
            Sys.println("MediaException playing: " + e.getErrorMessage());
            _view.setState(EpisodeView.STATE_ERROR, Rez.Strings.ErrorPlayingEpisode + e.getErrorMessage());
        } catch (e) {
            Sys.println("Exception playing: " + e.getErrorMessage());
             _view.setState(EpisodeView.STATE_ERROR, Rez.Strings.ErrorPlayingEpisode);
        }
    }
    
    function onBack() {
        // If downloading, consider cancelling? For now, just pop.
        if (_view._currentState == EpisodeView.STATE_DOWNLOADING) {
            // Ideally, cancel the web request if possible. ConnectIQ doesn't offer direct cancel.
            Sys.println("Exiting view while download is in progress.");
        }
        Ui.popView(Ui.SLIDE_DOWN);
        return true;
    }
}
