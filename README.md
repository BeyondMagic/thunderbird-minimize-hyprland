# Thunderbird Minimize on Close (Hyprland)

Makes Thunderbird minimize instead of closing when you click the X button. **Only works on Hyprland.**

## How it works

When you click the close button, the extension:
1. Intercepts the close event
2. Calls the included `hypr-minimize` script 
3. The script moves Thunderbird to a special "minimized" workspace
4. Thunderbird stays open but hidden

You can still quit Thunderbird through File → Quit.

## Requirements

- **Hyprland window manager**
- **Nu shell** (for the minimize script)
- Thunderbird with extension support

## Installation

1. **Make the minimize script executable:**
   ```bash
   chmod +x hypr-minimize
   ```

2. **Install the native host:**
   ```bash
   ./install-native-host.sh
   ```

3. **Build and install the extension:**
   ```bash
   make xpi
   # Then install dist/minimizeonclose.xpi in Thunderbird
   ```
