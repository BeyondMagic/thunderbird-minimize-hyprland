const { ExtensionCommon } = ChromeUtils.importESModule(
    "resource://gre/modules/ExtensionCommon.sys.mjs");

this.ex_windows = class extends ExtensionCommon.ExtensionAPI {
  getAPI(context) {
    const extension = context.extension;
    let listeners = []; // callbacks for onClosing
    let lockedWindows = []; // DOM windows that have been locked

    // Called when a locked DOM window would close
    const onClosing = function(window) {
      for (let listener of listeners) {
        listener.async(extension.windowManager.getWrapper(window).id);
      }
    };

    // Close event handler for locked DOM windows
    const closeEventHandler = function(event) {
      event.preventDefault();
      onClosing(event.target);
    };

    // Locks a DOM window to intercept close attempts
    const lockWindow = function(window) {
      window.addEventListener("close", closeEventHandler, false);
      window.__minimize_on_close__originalClose = window.close;
      window.close = function() {
        onClosing(this);
      };
    };

    // Unlocks a DOM window
    const unlockWindow = function(window) {
      window.removeEventListener("close", closeEventHandler, false);
      window.close = window.__minimize_on_close__originalClose;
      delete window.__minimize_on_close__originalClose;
    }

    // Cleanup on extension shutdown
    context.callOnClose({
      close() {
        for (let window of lockedWindows) {
          unlockWindow(window);
        }
        lockedWindows = [];
      }
    });

    return {
      ex_windows: {
        lockWindow(windowId) {
          const window = extension.windowManager.get(windowId, context).window;
          lockWindow(window);
          lockedWindows.push(window);
        },

        onClosing: new ExtensionCommon.EventManager({
          context,
          name: "ex_windows.onClosing",
          register(fire) {
            listeners.push(fire);
            return function() {
              const index = listeners.indexOf(fire);
              if (index >= 0) {
                listeners.splice(index, 1);
              }
            };
          }
        }).api()
      }
    };
  }
};
