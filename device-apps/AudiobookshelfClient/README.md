# Audiobookshelf Client for Garmin

## Overview

This application allows Garmin watch users to connect to their Audiobookshelf server, browse, download, and play podcast episodes directly on their compatible Garmin device. It acts as an audio content provider, integrating with Garmin's media playback system.

## Features

*   **Connect to Audiobookshelf:** Securely log in to your personal Audiobookshelf server instance.
*   **Browse Recent Episodes:** View a list of the latest podcast episodes available on your server.
*   **Download Episodes:** Download selected podcast episodes directly to your Garmin device for offline listening.
*   **Play Episodes:** Play downloaded episodes using the Garmin device's built-in media player.

## Requirements

*   A Garmin watch compatible with Connect IQ audio content provider applications (e.g., Forerunner 645 Music, Forerunner 245 Music, Fenix 5 Plus series, Venu series, etc.). Users should verify their specific device's compatibility with audio apps.
*   An active Audiobookshelf server instance. For more information on Audiobookshelf, visit [audiobookshelf.org](https://www.audiobookshelf.org/).
*   The Garmin Connect mobile app (for syncing and settings management) and optionally Garmin Express desktop app (for firmware updates and app installation).

## Setup & Installation

### Building from Source (for developers)

**Prerequisites:**

*   Garmin Connect IQ SDK: Installed and configured. Download from the [Garmin Developer Portal](https://developer.garmin.com/connect-iq/sdk/).
*   Monkey C Compiler: Included with the SDK.
*   A Developer Key: Required for signing your application.

**Steps:**

1.  **Clone the Repository:**
    ```bash
    git clone <repository_url>
    cd <repository_name>/device-apps/AudiobookshelfClient
    ```
2.  **Compile the App:**
    Use the `monkeyc` command-line tool. You'll need your developer key.
    ```bash
    monkeyc -f monkey.jungle -o AudiobookshelfClient.prg -y <path_to_your_developer_key>.der
    ```
    This command will generate an `AudiobookshelfClient.prg` file, which is the compiled application.

### Sideloading the App (for users with the `.prg` file)

1.  Connect your Garmin device to your computer via USB.
2.  Navigate to the `GARMIN/APPS` directory on your device's storage.
3.  Copy the compiled `AudiobookshelfClient.prg` file into this `APPS` directory.
4.  Safely eject the device from your computer.
5.  The app should now be available on your watch.

## Configuration

1.  Open the "AudiobookshelfClient" app on your Garmin watch. (You might find it by navigating to your music controls and selecting "Manage Sources" or similar, depending on your watch model, then choosing "AudiobookshelfClient").
2.  The app will present a settings screen upon first launch or if not yet configured.
3.  **Server URL:** Enter the full URL of your Audiobookshelf server (e.g., `https://audiobookshelf.yourdomain.com`).
4.  **Username:** Enter your Audiobookshelf username.
5.  **Password:** Enter your Audiobookshelf password.
6.  Select the "Login" button on the watch screen.
7.  The app will display a status message indicating success or failure.

## Usage

1.  **Browse Episodes:** Once successfully configured and logged in, the app will display a list of your most recent podcast episodes.
2.  **Select Episode:** Scroll through the list and select an episode to view its details (title and podcast series name).
3.  **Download:** On the episode detail screen, select the "Download" option/button. The app will show download progress.
4.  **Play:** Once an episode is downloaded, the option to "Play" will become available. Selecting it will start playback through your device's media player.

## Troubleshooting

*   **Login Issues:**
    *   Double-check that the Server URL, Username, and Password are correct.
    *   Ensure your Audiobookshelf server is accessible from the internet (if your watch is connecting via phone data/Wi-Fi) or your local network (if watch is on same Wi-Fi).
    *   Verify the server URL starts with `http://` or `https://`.
*   **Download Issues:**
    *   Ensure your watch has sufficient free storage space.
    *   A stable Wi-Fi connection is generally required for downloading content directly on the watch. Check your watch's connectivity.
    *   Some Audiobookshelf server security configurations (like SSL certificates) might cause issues if not standard; ensure your server setup is compatible with typical HTTPS clients.
*   **No Podcast Library Found:**
    *   The app currently tries to find a podcast library by looking at your user's default library first, then by scanning for the first available podcast-type library. Ensure you have at least one library on your Audiobookshelf server designated for podcasts.

## Future Enhancements

*   User selection of a specific podcast library.
*   Saving and restoring playback position.
*   More detailed error messages and logging.
*   Ability to browse the full podcast library, not just recent episodes.
*   Search functionality for podcasts and episodes.
*   Displaying cover art.

## Contributing

Contributions are welcome! If you'd like to improve the app, please fork the repository and submit a pull request with your changes.

## License

This project is licensed under the MIT License - see the `LICENSE.md` file for details (assuming a `LICENSE.md` will be added to the root of the actual project repository).
