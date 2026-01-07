(async function(){
  // Called whenever a window is attempting to close
  const windowClosingCallback = async function(windowId) {
    // "Close" the window by minimizing it via native messaging (hyprctl command)
    try {
      await messenger.runtime.sendNativeMessage("thunderbird_notify", {
        command: "hypr-minimize",
        args: [
          "--type",
          "minimize",
          "--class",
          "org.mozilla.Thunderbird",
        ]
      });
    } catch (error) {
      console.error("Native messaging failed:", error);
    }
    // Window stays locked and open - just moved to workspace 9
  };

  // Listen for window close attempts
  await messenger.ex_windows.onClosing.addListener(windowClosingCallback);

  // Lock all existing and new windows
  const windowRegistrationListener = async function(windowInfo) {
    if (windowInfo.id && windowInfo.type === "normal") {
      await messenger.ex_windows.lockWindow(windowInfo.id);
    }
  }
  
  await messenger.windows.onCreated.addListener(windowRegistrationListener);
  const windowInfos = await messenger.windows.getAll()
  for (let windowInfo of windowInfos) {
    await windowRegistrationListener(windowInfo);
  }
})().catch(console.error)
