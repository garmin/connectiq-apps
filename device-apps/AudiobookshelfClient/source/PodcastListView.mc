// PodcastListView.mc
using Toybox.WatchUi as Ui;
using Toybox.Graphics as Gfx;
using Toybox.Lang;

// Using Menu2 for a scrollable list with sub-labels
class PodcastListView extends Ui.Menu2View {

    private var _statusMessage; // To display loading/error messages if menu is empty

    function initialize() {
        Menu2View.initialize({:title=>"Recent Episodes"});
        _statusMessage = "";
    }

    // Update the view
    function onUpdate(dc) {
        if (getMenu().size() == 0 && !_statusMessage.equals("")) {
            // If menu is empty and there's a status message, display it
            dc.setColor(Gfx.COLOR_BLACK, Gfx.COLOR_BLACK);
            dc.clear();
            dc.setColor(Gfx.COLOR_WHITE, Gfx.COLOR_TRANSPARENT);
            dc.drawText(
                dc.getWidth() / 2, 
                dc.getHeight() / 2, 
                Gfx.FONT_MEDIUM, 
                _statusMessage, 
                Gfx.TEXT_JUSTIFY_CENTER | Gfx.TEXT_JUSTIFY_VCENTER
            );
        } else {
            // Let Menu2View handle drawing the list
            Menu2View.onUpdate(dc);
        }
    }

    function showLoading() {
        _statusMessage = Rez.Strings.LoadingPodcasts;
        getMenu().removeAllItems();
        setTitle(Rez.Strings.LoadingPodcasts);
        Ui.requestUpdate();
    }

    function showPodcasts(episodes as Lang.Array<Lang.Dictionary>) {
        _statusMessage = ""; // Clear status message
        setTitle("Recent Episodes"); // Or a dynamic title
        var menu = getMenu();
        menu.removeAllItems();

        if (episodes.size() == 0) {
            _statusMessage = Rez.Strings.NoPodcastsFound;
        } else {
            for (var i = 0; i < episodes.size(); i++) {
                var episode = episodes[i];
                var title = episode.get("title") as String?;
                var podcastTitle = episode.get("podcastTitle") as String?;
                var id = episode.get("id") as String?; // Episode ID
                var libraryItemId = episode.get("libraryItemId") as String?; // Podcast series ID

                if (title == null) { title = "Unknown Episode"; }
                if (podcastTitle == null) { podcastTitle = "Unknown Podcast"; }

                // Store all necessary data in the item's ID or context
                var menuItem = new Ui.MenuItem(
                    title,          // Title
                    podcastTitle,   // Sub-Label
                    id,             // Identifier for the menu item (use episodeId)
                    {}              // Options dictionary
                );
                // It's better to store complex data in the delegate or pass via event
                // For now, we rely on the 'id' of MenuItem being the episodeId.
                // The delegate will need to find the full episode data based on this ID.
                menu.addItem(menuItem);
            }
        }
        Ui.requestUpdate();
    }

    function showError(message as Lang.String) {
        _statusMessage = Rez.Strings.ErrorFetchingPodcasts + message;
        getMenu().removeAllItems();
        setTitle("Error");
        Ui.requestUpdate();
    }
}
