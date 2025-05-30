using Toybox.WatchUi as Ui;
using Toybox.Communications as Comm;
using Toybox.Application as App;
using Toybox.System as Sys;
using Toybox.Lang;

class PodcastListDelegate extends Ui.BehaviorDelegate {

    private var _view;
    private var _serverUrl;
    private var _apiToken;
    private var _podcastLibraryId;
    private var _episodes as Lang.Array<Lang.Dictionary>?; // Store fetched episodes

    function initialize(view as PodcastListView) {
        BehaviorDelegate.initialize();
        _episodes = [];
        _view = view;
    }

    // Called when a menu item is selected
    function onMenuItem(item) {
        var episodeId = item as Lang.String; // The ID we stored in MenuItem
        Sys.println("Selected episode ID: " + episodeId);

        if (_episodes != null) {
            for (var i = 0; i < _episodes.size(); i++) {
                var ep = _episodes[i] as Lang.Dictionary;
                if (ep.get("id").equals(episodeId)) {
                    var libraryItemId = ep.get("libraryItemId") as Lang.String;
                    var episodeTitle = ep.get("title") as Lang.String;
                    var podcastTitle = ep.get("podcastTitle") as Lang.String;
                    if (libraryItemId != null) {
                        fetchPlaybackInfo(libraryItemId, episodeId, episodeTitle, podcastTitle);
                    } else {
                        _view.showError("Missing libraryItemId for episode " + episodeId);
                    }
                    return;
                }
            }
        }
        _view.showError("Episode data not found for ID " + episodeId);
    }
    
    function fetchPlaybackInfo(libraryItemId as String, episodeId as String, episodeTitle as String, podcastTitle as String) {
        _view.showLoading(); // Or a specific "Fetching info..." message
         var tempView = new Ui.View();
         var tempDelegate = new Ui.BehaviorDelegate();
            tempView.onUpdate = function(dc) {
             dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
             dc.clear();
             dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
             dc.drawText(dc.getWidth()/2, dc.getHeight()/2, Graphics.FONT_MEDIUM, Rez.Strings.FetchingPlaybackInfo, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
         };
        Ui.pushView(tempView, tempDelegate, Ui.SLIDE_IMMEDIATE);


        var url = _serverUrl + "/api/items/" + libraryItemId + "/play/" + episodeId;
        var params = {
            "deviceInfo" => { "clientVersion" => "0.0.1-garmin" }, // Example client version
            "supportedMimeTypes" => ["audio/mpeg", "audio/m4a", "audio/mp3"]
        };
        var options = {
            :method => Comm.HTTP_REQUEST_METHOD_POST,
            :headers => {
                "Authorization" => "Bearer " + _apiToken,
                "Content-Type" => Comm.REQUEST_CONTENT_TYPE_JSON
            },
            :responseType => Comm.HTTP_RESPONSE_CONTENT_TYPE_JSON
        };

        var context = {
            "episodeId" => episodeId,
            "libraryItemId" => libraryItemId,
            "episodeTitle" => episodeTitle,
            "podcastTitle" => podcastTitle
        };

        Comm.makeWebRequest(url, params, options, method(:onReceivePlaybackInfo), context);
    }

    function onReceivePlaybackInfo(responseCode as Lang.Number, data as Null or Lang.Dictionary or Lang.String, context as Lang.Dictionary) {
        Ui.popView(Ui.SLIDE_IMMEDIATE); // Pop the "Fetching info..." view

        var episodeId = context.get("episodeId") as String;
        var libraryItemId = context.get("libraryItemId") as String;
        var episodeTitle = context.get("episodeTitle") as String;
        var podcastTitle = context.get("podcastTitle") as String;

        if (responseCode == 200) {
            if (data instanceof Lang.Dictionary) {
                var audioTracks = data.get("audioTracks") as Lang.Array<Lang.Dictionary>?;
                if (audioTracks != null && audioTracks.size() > 0) {
                    var contentUrl = audioTracks[0].get("contentUrl") as Lang.String?;
                    if (contentUrl != null) {
                        var directAudioUrl = contentUrl;
                        if (!contentUrl.startsWith("http")) {
                             directAudioUrl = _serverUrl + contentUrl; // Prepend server URL if relative
                        }
                        Sys.println("Playable URL: " + directAudioUrl);
                        
                        // Navigate to EpisodeView
                        var episodeView = new EpisodeView();
                        var episodeDelegate = new EpisodeDelegate(episodeView, {
                            "episodeId" => episodeId,
                            "libraryItemId" => libraryItemId,
                            "episodeTitle" => episodeTitle,
                            "podcastTitle" => podcastTitle,
                            "directAudioUrl" => directAudioUrl,
                            "serverUrl" => _serverUrl,
                            "apiToken" => _apiToken
                        });
                        Ui.switchToView(episodeView, episodeDelegate, Ui.SLIDE_UP);
                        return;
                    }
                }
                _view.showError("No audio tracks in play info");
            } else {
                _view.showError("Invalid play info format");
            }
        } else {
            _view.showError("Play info Err: " + responseCode);
        }
    }


    function onShow() { // Called when the view is shown
        _serverUrl = App.Storage.getValue("serverUrl");
        _apiToken = App.Storage.getValue("apiToken");

        if (_serverUrl == null || _apiToken == null) {
            _view.showError(Rez.Strings.LoginRequired);
            // Consider navigating back to login screen after a delay
            // Ui.switchToView(new AudiobookshelfSettingsView(), new AudiobookshelfSettingsDelegate(new AudiobookshelfSettingsView()), Ui.SLIDE_DOWN);
            return;
        }
        // If _episodes is empty, then fetch. Otherwise, user might be returning to the list.
        if (_episodes == null || _episodes.size() == 0) {
            _view.showLoading();
            fetchUserLibrariesAndThenEpisodes();
        }
    }

    function fetchUserLibrariesAndThenEpisodes() {
        var url = _serverUrl + "/api/me";
        var params = null; // No parameters needed
        var options = {
            :method => Comm.HTTP_REQUEST_METHOD_GET,
            :headers => {
                "Authorization" => "Bearer " + _apiToken
            },
            :responseType => Comm.HTTP_RESPONSE_CONTENT_TYPE_JSON
        };
        Comm.makeWebRequest(url, params, options, method(:onReceiveMe));
    }

    function onReceiveMe(responseCode as Lang.Number, data as Null or Lang.Dictionary or Lang.String) {
        if (responseCode == 200) {
            if (data instanceof Lang.Dictionary) {
                var user = data.get("user") as Lang.Dictionary?;
                if (user != null) {
                    var defaultLibraryId = user.get("userDefaultLibraryId") as Lang.String?;
                    // Sys.println("Default library ID: " + defaultLibraryId);
                    // For now, we'll try the default library.
                    // A more robust approach would be to check its type or scan all libraries.
                    if (defaultLibraryId != null) {
                        checkLibraryTypeAndFetchEpisodes(defaultLibraryId);
                        return;
                    }
                }
                // If no default library or user info, try fetching all libraries
                fetchAllLibrariesAndThenEpisodes();
            } else {
                _view.showError("User data error");
            }
        } else {
            _view.showError("'/api/me' Err: " + responseCode);
        }
    }
    
    function checkLibraryTypeAndFetchEpisodes(libraryId as String) {
        var url = _serverUrl + "/api/libraries/" + libraryId;
        var params = null;
        var options = {
            :method => Comm.HTTP_REQUEST_METHOD_GET,
            :headers => {
                "Authorization" => "Bearer " + _apiToken
            },
            :responseType => Comm.HTTP_RESPONSE_CONTENT_TYPE_JSON
        };
        Comm.makeWebRequest(url, params, options, method(:onReceiveLibraryDetails));
    }

    function onReceiveLibraryDetails(responseCode as Lang.Number, data as Null or Lang.Dictionary or Lang.String) {
        if (responseCode == 200) {
            if (data instanceof Lang.Dictionary) {
                var mediaType = data.get("mediaType") as String?;
                var libraryId = data.get("id") as String?;
                if (mediaType != null && mediaType.equals("podcast") && libraryId != null) {
                    _podcastLibraryId = libraryId;
                    fetchRecentEpisodes();
                    return;
                }
            }
            // If not a podcast library or data is invalid, try all libraries
            fetchAllLibrariesAndThenEpisodes();
        } else {
            // If fetching specific library failed, try all libraries
            fetchAllLibrariesAndThenEpisodes();
        }
    }

    function fetchAllLibrariesAndThenEpisodes() {
        var url = _serverUrl + "/api/libraries";
        var params = null;
        var options = {
            :method => Comm.HTTP_REQUEST_METHOD_GET,
            :headers => {
                "Authorization" => "Bearer " + _apiToken
            },
            :responseType => Comm.HTTP_RESPONSE_CONTENT_TYPE_JSON
        };
        Comm.makeWebRequest(url, params, options, method(:onReceiveAllLibraries));
    }

    function onReceiveAllLibraries(responseCode as Lang.Number, data as Null or Lang.Dictionary or Lang.String) {
        if (responseCode == 200) {
            if (data instanceof Lang.Dictionary) {
                 var libraries = data.get("libraries") as Lang.Array<Lang.Dictionary>?;
                 if (libraries != null) {
                    for (var i = 0; i < libraries.size(); i++) {
                        var library = libraries[i];
                        if (library instanceof Lang.Dictionary) {
                            var mediaType = library.get("mediaType") as Lang.String?;
                            var libraryId = library.get("id") as Lang.String?;
                            if (mediaType != null && mediaType.equals("podcast") && libraryId != null) {
                                _podcastLibraryId = libraryId;
                                fetchRecentEpisodes();
                                return;
                            }
                        }
                    }
                 }
            }
            _view.showError(Rez.Strings.NoPodcastLibrary);
        } else {
            _view.showError("'/api/libraries' Err: " + responseCode);
        }
    }

    function fetchRecentEpisodes() {
        if (_podcastLibraryId == null) {
            _view.showError(Rez.Strings.NoPodcastLibrary);
            return;
        }
        var url = _serverUrl + "/api/libraries/" + _podcastLibraryId + "/recent-episodes";
        var params = null; 
        var options = {
            :method => Comm.HTTP_REQUEST_METHOD_GET,
            :headers => {
                "Authorization" => "Bearer " + _apiToken
            },
            :responseType => Comm.HTTP_RESPONSE_CONTENT_TYPE_JSON
        };

        Comm.makeWebRequest(url, params, options, method(:onReceiveRecentEpisodes));
    }

    function onReceiveRecentEpisodes(responseCode as Lang.Number, data as Null or Lang.Dictionary or Lang.String) {
        if (responseCode == 200) {
            if (data instanceof Lang.Dictionary) {
                var episodesData = data.get("episodes") as Lang.Array<Lang.Dictionary>?;
                if (episodesData != null) {
                    var displayableEpisodes = [] as Lang.Array<Lang.Dictionary>;
                    _episodes = [] as Lang.Array<Lang.Dictionary>; // Clear previous episodes
                    for (var i = 0; i < episodesData.size(); i++) {
                        var episode = episodesData[i];
                        if (episode instanceof Lang.Dictionary) {
                            var title = episode.get("title") as Lang.String?;
                            var id = episode.get("id") as Lang.String?; // Episode ID
                            var libraryItemId = episode.get("libraryItemId") as Lang.String?; // Podcast Series ID
                            
                            var podcastInfo = episode.get("podcast") as Lang.Dictionary?;
                            var podcastTitle = "Unknown Podcast";
                            if(podcastInfo != null) {
                                var metadata = podcastInfo.get("metadata") as Lang.Dictionary?;
                                if (metadata != null) {
                                    var tempTitle = metadata.get("title") as Lang.String?;
                                    if (tempTitle != null) {
                                        podcastTitle = tempTitle;
                                    }
                                }
                            }
                            var epData = {
                                "title" => title,
                                "podcastTitle" => podcastTitle,
                                "id" => id,
                                "libraryItemId" => libraryItemId
                            };
                            _episodes.add(epData);
                            displayableEpisodes.add(epData); // Also add to the list for the view
                        }
                    }
                    _view.showPodcasts(displayableEpisodes);
                } else {
                     _view.showError("No 'episodes' field");
                     _episodes = [];
                }
            } else {
                 _view.showError("Invalid data format");
                 _episodes = [];
            }
        } else {
            _view.showError("'/recent-episodes' Err: " + responseCode);
            _episodes = [];
        }
    }
     // Handle back behavior to exit the app or go to a previous view
    function onBack() {
        // If episodes are loaded and list is shown, pop view.
        // Otherwise, if it's an error/loading screen, maybe exit app or go to settings.
        if (_episodes != null && _episodes.size() > 0) {
             Ui.popView(Ui.SLIDE_DOWN);
             return true;
        }
        // If no episodes (e.g. error state), exit the app.
        Sys.exit();
        return true; 
    }
}
