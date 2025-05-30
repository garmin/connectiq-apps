using Toybox.Application as App;
using Toybox.WatchUi as Ui;

class AudiobookshelfClientApp extends App.AudioContentProviderApp {

    function initialize() {
        AudioContentProviderApp.initialize();
    }

    // This method is called when the app is started.
    function onStart(state) {
        return false;
    }

    // This method is called when the app is stopped.
    function onStop(state) {
        return false;
    }

    // This method is called to get the initial view of the app.
    // For an AudioContentProviderApp, getSyncConfigurationView() is typically used
    // to present configuration to the user.
    function getInitialView() {
        // Check if already logged in
        var apiToken = App.Storage.getValue("apiToken");
        var serverUrl = App.Storage.getValue("serverUrl");

        if (apiToken != null && serverUrl != null) {
            // If logged in, proceed to the PodcastListView.
            var podcastListView = new PodcastListView();
            var podcastListDelegate = new PodcastListDelegate(podcastListView);
            // Trigger the onShow for the delegate to start fetching data.
            // Note: The system calls onShow automatically, but if we want to ensure
            // it's called before the view is fully transitioned, we could call it here.
            // However, standard practice is to let the system handle it.
            // podcastListDelegate.onShow(); 
            return [podcastListView, podcastListDelegate];
        } else {
            var settingsView = new AudiobookshelfSettingsView();
            return [settingsView, new AudiobookshelfSettingsDelegate(settingsView)];
        }
    }
    
    function getSyncConfigurationView() {
        var settingsView = new AudiobookshelfSettingsView();
        return [settingsView, new AudiobookshelfSettingsDelegate(settingsView)];
    }

    // This method is called to get the content delegate.
    function getContentDelegate() {
        // Return your content delegate instance here
        return null; 
    }

    // This method is called to get the sync delegate.
    function getSyncDelegate() {
        // Return your sync delegate instance here
        return null; 
    }

    // This method is called to get the playback delegate.
    function getPlaybackDelegate() {
        return new AudiobookshelfPlaybackDelegate(); 
    }
}
