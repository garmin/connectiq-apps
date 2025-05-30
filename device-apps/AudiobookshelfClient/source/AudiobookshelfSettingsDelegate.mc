using Toybox.WatchUi as Ui;
using Toybox.Communications as Comm;
using Toybox.Application as App;
using Toybox.System as Sys;

class AudiobookshelfSettingsDelegate extends Ui.BehaviorDelegate {

    private var _view;

    function initialize(view) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onLogin() {
        _view.setStatusText(Rez.Strings.StatusLoggingIn);
        Ui.requestUpdate();

        var serverUrl = _view.getHost();
        var username = _view.getUsername();
        var password = _view.getPassword();

        // Basic validation
        if (serverUrl == null || serverUrl.equals("")) {
            _view.setStatusText(Rez.Strings.StatusLoginFailed + "Server URL is empty");
            return false;
        }
        if (username == null || username.equals("")) {
            _view.setStatusText(Rez.Strings.StatusLoginFailed + "Username is empty");
            return false;
        }
        if (password == null || password.equals("")) {
            _view.setStatusText(Rez.Strings.StatusLoginFailed + "Password is empty");
            return false;
        }

        var url = serverUrl + "/login";
        var params = {
            "username" => username,
            "password" => password
        };
        var options = {
            :method => Comm.HTTP_REQUEST_METHOD_POST,
            :headers => {
                "Content-Type" => Comm.REQUEST_CONTENT_TYPE_JSON
            },
            :responseType => Comm.HTTP_RESPONSE_CONTENT_TYPE_JSON
        };

        Comm.makeWebRequest(url, params, options, method(:onLoginResponse));
        return true;
    }

    function onLoginResponse(responseCode, data) {
        if (responseCode == 200) {
            if (data != null && data instanceof Dictionary) {
                var user = data.get("user");
                if (user != null && user instanceof Dictionary) {
                    var token = user.get("token");
                    if (token != null) {
                        App.Storage.setValue("apiToken", token);
                        App.Storage.setValue("serverUrl", _view.getHost());
                        _view.setStatusText(Rez.Strings.StatusLoginSuccessful);
                        Sys.println("Login successful. Token: " + token);
                        
                        // Navigate to PodcastListView
                        var podcastListView = new PodcastListView();
                        var podcastListDelegate = new PodcastListDelegate(podcastListView);
                        Ui.switchToView(podcastListView, podcastListDelegate, Ui.SLIDE_UP);

                    } else {
                        _view.setStatusText(Rez.Strings.StatusLoginFailed + "Token not found in response");
                    }
                } else {
                     _view.setStatusText(Rez.Strings.StatusLoginFailed + "User data not found in response");
                }
            } else {
                _view.setStatusText(Rez.Strings.StatusLoginFailed + "Invalid response format");
            }
        } else if (responseCode == Comm.BLE_HOST_UNREACHABLE) {
            _view.setStatusText(Rez.Strings.StatusHostNotReachable);
        } else if (responseCode == 401 || responseCode == 403) { // Unauthorized or Forbidden
            _view.setStatusText(Rez.Strings.StatusInvalidCredentials);
        }
        else {
            _view.setStatusText(Rez.Strings.StatusLoginFailed + "Err: " + responseCode);
            if (data != null) {
                Sys.println("Login failed. Data: " + data);
            } else {
                Sys.println("Login failed. No data. Response Code: " + responseCode);
            }
        }
        Ui.requestUpdate();
    }
}
