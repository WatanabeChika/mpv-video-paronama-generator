-- original by Wanakachi
-- suitable for Windows operating systems

-- panorama export script for mpv
-- usage: "b" to mark start time, "B" to mark end time, "ctrl+b" to export panorama image for the marked segment.

require("mp.options")
local msg = require 'mp.msg'
local utils = require 'mp.utils'

local options = {
    exe_path = "path/to/your/panorama.exe", -- path to the panorama generation executable (Nuitka EXE)
    output_dir = "path/to/your/output",     -- directory to save the generated panorama images
    lossless = false,                       -- whether to use lossless output format (PNG) or not (JPG)
}

local mark_start = nil
local mark_end = nil

local function get_exe_path()
    if options.exe_path and options.exe_path ~= "" then
        return options.exe_path
    end
    
    mp.osd_message("Error: EXE path not set! Please configure 'exe_path' in the script options.", 5)
    msg.error("Panorama EXE path not configured. Please set 'exe_path' in the script options.")
    return nil
end

-- 1. mark start time
local function set_start_time()
    local time_pos = mp.get_property_number("time-pos")
    if not time_pos then return end
    
    mark_start = time_pos
    mp.osd_message(string.format("Panorama START marked at: %.2f s", mark_start), 3)
    msg.info(string.format("Panorama START marked at: %.2f s", mark_start))
end

-- 2. mark end time
local function set_end_time()
    local time_pos = mp.get_property_number("time-pos")
    if not time_pos then return end
    
    mark_end = time_pos
    mp.osd_message(string.format("Panorama END marked at: %.2f s", mark_end), 3)
    msg.info(string.format("Panorama END marked at: %.2f s", mark_end))
end

-- 3. execute export (shortcut: ctrl+b)
local function do_export()
    if not mark_start then
        mp.osd_message("Error: Start time not marked! Please press 'b' to mark.", 3)
        return
    end
    if not mark_end then
        mp.osd_message("Error: End time not marked! Please press 'B' to mark.", 3)
        return
    end

    -- If start time is greater than end time, swap them
    local s = mark_start
    local e = mark_end
    if s > e then
        s, e = e, s
    end

    local video_path = mp.get_property("path")
    if not video_path then
        mp.osd_message("Error: Unable to get current video path.", 3)
        return
    end

    if not video_path:match("^%a+:") then
        local working_dir = mp.get_property("working-directory")
        video_path = utils.join_path(working_dir, video_path)
    end

    -- Auto-generate output filename based on input video name and marked time segment
    local dir, _ = utils.split_path(video_path)
    local timestamp = os.date("%Y%m%d_%H%M%S")
    local output_name = string.format("video_panorama_%s.%s", timestamp, options.lossless and "png" or "jpg")
    local output_path = utils.join_path(options.output_dir, output_name)

    local exe_path = get_exe_path()
    if not exe_path then return end

    mp.osd_message(string.format("Starting panorama generation... Time segment: %.2f -> %.2f\nIt may take a few minutes... Please do not close the player", s, e), 8)
    msg.info(string.format("Triggering Nuitka EXE: %s", exe_path))
    msg.info(string.format("Params: video='%s', out='%s', start=%s, end=%s", video_path, output_path, tostring(s), tostring(e)))

    -- Asynchronously call the external executable to generate the panorama image
    -- and capture its output for logging and error handling.
    mp.command_native_async({
        name = "subprocess",
        playback_only = false,
        args = {
            exe_path,
            video_path,
            output_path,
            "--start", tostring(s),
            "--end", tostring(e)
        },
        capture_stdout = true,
        capture_stderr = true
    }, function(success, result, error)
        if success and result.status == 0 then
            mp.osd_message("Panorama export successful! Saved to: " .. options.output_dir, 5)
            msg.info("Panorama Success!\n" .. (result.stdout or ""))
            mark_start = nil
            mark_end = nil
        else
            mp.osd_message("Panorama export failed! Please press `~` to check the error logs.", 5)
            msg.error("Panorama Process Failed.")
            if error then msg.error("Error message: " .. error) end
            if result then
                if result.stderr and result.stderr ~= "" then msg.error("Stderr:\n" .. result.stderr) end
                if result.stdout and result.stdout ~= "" then msg.error("Stdout:\n" .. result.stdout) end
            end
        end
    end)
end

-- Key bindings
mp.add_key_binding("b", "set_pano_start", set_start_time)
mp.add_key_binding("B", "set_pano_end", set_end_time)
mp.add_key_binding("ctrl+b", "export_pano", do_export)