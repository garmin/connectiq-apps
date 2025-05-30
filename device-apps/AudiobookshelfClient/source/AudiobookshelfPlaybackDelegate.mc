using Toybox.Media as Media;
using Toybox.System as Sys;

class AudiobookshelfPlaybackDelegate extends Media.PlaybackDelegate {

    function initialize() {
        PlaybackDelegate.initialize();
    }

    function onPlaybackStateChanged(playbackState) {
        Sys.println("Playback state changed: " + playbackState);
        // Handle playback state changes (e.g., stopped, playing, paused)
        // This is where you might update UI or handle auto-play next etc.
    }

    function onPlaybackError(error) {
        Sys.println("Playback error: " + error);
        // Handle errors that occur during playback
    }

    function onPlaybackPositionChanged(position) {
        // Sys.println("Playback position: " + position);
        // Handle position changes (e.g., update a progress bar)
    }

    // This method was deprecated. Use onPlaybackStateChanged with PLAYBACK_STATE_ENDED.
    // function onPlaybackComplete() {
    //    Sys.println("Playback complete");
    // }
}
