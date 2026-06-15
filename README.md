# mpv-video-paronama-generator *for Windows*

![](example.jpg)

An automated video panorama stitching script designed for the mpv player. By simply marking the start and end timestamps with intuitive hotkeys, the script asynchronously invokes a high-performance image processing backend to align and blend video frames into a seamless, wide-angle panorama screenshot.

## ✨ Features

- **⚡ Fully Asynchronous**: Powered by mpv's native non-blocking subprocess execution. Heavy computational alignment runs entirely in the background—**no player freezing, no stuttering**.

- **⚙️ Centralized Configuration**: Easy-to-use `options` block allows users to specify custom output directories, enforce absolute executable paths, and toggle **lossless (PNG)** format output.

- **🎨 High-Quality Blending**: Utilizes OpenCV SIFT/ORB feature matching and homography estimation, combined with soft edge blending to seamlessly eliminate seams.

- **📅 Smart Naming**: Automatically saves outputs using a clean, timestamp-driven format: `video_panorama_YYYYMMDD_HHMMSS.[jpg/png]`.

## ⚠️ Important Note on Antivirus False Positives

**It is 100% safe to download!** The provided `.exe` backend is a standalone binary compiled from Python source code (via Nuitka). The original Python source code can be seen [here](https://github.com/WatanabeChika/scattered_scripts/blob/master/video_object_panorama.py).

Because of how these compiler tools pack the Python runtime, **browsers (like Chrome/Edge) or Windows Defender often flag the executable as an "unknown" or "malicious" file.** This is a widely known false positive issue in the Python compilation community. The program is open-source and entirely safe. Please select "Keep" when downloading or add it to your antivirus whitelist.

## 🔧 Installation & Configuration

1. Place `panorama.lua` into your mpv `scripts` directory.
2. Download the compiled `.exe` backend and place it anywhere on your PC.
3. **[CRITICAL]** Open `panorama.lua` with a text editor and modify the `options` table at the top of the file to match your environment:

```lua
local options = {
    -- [REQUIRED] Absolute path to the panorama generation executable (Nuitka EXE)
    exe_path = "C:/path/to/your/panorama.exe", 
    
    -- [REQUIRED] Directory to save the generated panorama images. Leave blank for video directory.
    output_dir = "C:/path/to/your/output_directory",  
    
    -- Whether to use lossless output format (true: PNG, false: JPG)
    lossless = false,                  
}
```

## ⌨️ Hotkeys & Usage

| Key | Description | OSD Message |
| --- | --- | --- |
| `b` | Mark the **Start Timestamp** | `Panorama: START marked at: ...` |
| `B` (Shift+b) | Mark the **End Timestamp** | `Panorama: END marked at: ...` |
| `Ctrl + b` | **Trigger Export** (Starts stitching) | `Starting panorama generation...` |

> **Note**: A green OSD notification (`Panorama export successful!`) will appear once the image is saved. The marking state resets automatically upon successful export, leaving it ready for your next capture immediately.