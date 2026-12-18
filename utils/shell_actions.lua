local M = {}

local function sh_quote(str)
    return "'" .. tostring(str):gsub("'", [['"'"']]) .. "'"
end

local function sh_cmd_str(script)
    return "sh -c " .. sh_quote(script)
end

local function sh_cmd(script)
    return hl.dsp.exec_cmd(sh_cmd_str(script))
end

local function fuzzel_dmenu_cmd(prompt)
    return string.format(
        [[fuzzel_args=""; [ -r "$HOME/.config/hypr/theme/fuzzel.args" ] && fuzzel_args="$(cat "$HOME/.config/hypr/theme/fuzzel.args")"; eval "set -- $fuzzel_args"; fuzzel "$@" --dmenu --prompt=%s]],
        sh_quote(prompt)
    )
end

local function save_screenshot_script(pre_capture, grim_args)
    return string.format([[
        dir="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
        mkdir -p "$dir"
        file="$dir/$(date +%%Y-%%m-%%d_%%H-%%M-%%S).png"
        %s
        grim %s "$file" || exit 1
        wl-copy < "$file"
        notify-send -u low -a 'Shell' -i "$file" 'Screenshot saved' "$file"
    ]], pre_capture, grim_args)
end

--- Build a clipboard action via cliphist and fuzzel.
--- @param mode '"pick"'|'"delete"'
function M.clipboard(mode)
    if mode == "delete" then
        return sh_cmd(string.format([[
            sel="$(cliphist list | %s)"
            [ -n "$sel" ] || exit 0
            printf '%%s\n' "$sel" | cliphist delete
            notify-send -u low -a 'Shell' 'Clipboard' 'Deleted selected entry'
        ]], fuzzel_dmenu_cmd("Delete Clip > ")))
    end

    return sh_cmd(string.format([[
        sel="$(cliphist list | %s)"
        [ -n "$sel" ] || exit 0
        printf '%%s\n' "$sel" | cliphist decode | wl-copy
    ]], fuzzel_dmenu_cmd("Clipboard > ")))
end

--- Build a screenshot action via grim, slurp, wl-copy, and swappy.
--- @param mode '"full"'|'"freeze"'|'"region"'
function M.screenshot(mode)
    if mode == "region" then
        return sh_cmd([[
            geom="$(slurp)"
            [ -n "$geom" ] || exit 0
            grim -g "$geom" - | swappy -f -
        ]])
    end

    if mode == "freeze" then
        return sh_cmd(save_screenshot_script([[
            if command -v wayfreeze >/dev/null 2>&1; then
                wayfreeze --hide-cursor &
                wf_pid=$!
                trap 'kill "$wf_pid" 2>/dev/null || true' EXIT
                sleep 0.1
            fi
            geom="$(slurp)"
            [ -n "$geom" ] || exit 0
        ]], '-g "$geom"'))
    end

    return sh_cmd(save_screenshot_script("", ""))
end

--- Toggle screen recording via gpu-screen-recorder.
--- @param opts table|nil `{ sound = boolean, region = boolean }`
function M.record(opts)
    opts = opts or {}
    local audio_flag = opts.sound and "-a default_output" or ""
    local capture_setup = opts.region
        and [[
            geom="$(slurp -f '%wx%h+%x+%y')"
            [ -n "$geom" ] || exit 0
            target_args="-w region -region $geom"
        ]]
        or [[
            target_args="-w screen"
        ]]

    return sh_cmd(string.format([[
        if pgrep -x gpu-screen-recorder >/dev/null 2>&1; then
            pkill -INT -x gpu-screen-recorder
            exit 0
        fi

        %s
        dir="${XDG_VIDEOS_DIR:-$HOME/Videos}/Recordings"
        mkdir -p "$dir"
        file="$dir/$(date +%%Y-%%m-%%d_%%H-%%M-%%S).mp4"

        notify-send -u low -a 'Shell' 'Recording started' "$file"
        # shellcheck disable=SC2086
        gpu-screen-recorder $target_args -c mp4 -f 60 %s -o "$file"
        status=$?
        if [ "$status" -eq 0 ] || [ "$status" -eq 130 ]; then
            notify-send -u low -a 'Shell' 'Recording saved' "$file"
        else
            notify-send -u critical -a 'Shell' 'Recording failed' "gpu-screen-recorder exited with status $status"
        fi
    ]], capture_setup, audio_flag))
end

--- Control MPRIS media players via playerctl.
--- @param action '"play-pause"'|'"next"'|'"previous"'|'"stop"'
function M.media(action)
    return hl.dsp.exec_cmd("playerctl " .. action)
end

local function osd_ipc_call(args)
    return string.format(
        'quickshell ipc -p "$HOME/.config/quickshell/shell.qml" --any-display call osd %s >/dev/null 2>&1 || true',
        args
    )
end

--- Adjust display backlight via brightnessctl and notify the notch OSD.
--- @param delta string e.g. `"5%+"` or `"5%-"`
function M.brightness(delta)
    return sh_cmd(string.format([[
        brightnessctl set %s >/dev/null || exit 1
        pct="$(brightnessctl -m | awk -F, 'NR==1 { gsub(/%%/, "", $4); print $4 }')"
        %s
    ]], sh_quote(delta), osd_ipc_call('brightness "${pct:-0}"')))
end

--- Adjust PipeWire sink/source volume or mute state via wpctl and notify the notch OSD.
--- @param action '"up"'|'"down"'|'"mute"'|'"mic-mute"'
--- @param opts table|nil `{ step = number, max = number }`
function M.volume(action, opts)
    opts = opts or {}
    local step = tonumber(opts.step) or 5
    local max_pct = tonumber(opts.max) or 100

    local target = "@DEFAULT_AUDIO_SINK@"
    local osd_kind = "volume"
    local wpctl_cmd

    if action == "up" then
        wpctl_cmd = string.format(
            "wpctl set-mute @DEFAULT_AUDIO_SINK@ 0 && wpctl set-volume -l %.2f @DEFAULT_AUDIO_SINK@ %d%%+",
            max_pct / 100,
            step
        )
    elseif action == "down" then
        wpctl_cmd = string.format(
            "wpctl set-mute @DEFAULT_AUDIO_SINK@ 0 && wpctl set-volume @DEFAULT_AUDIO_SINK@ %d%%-",
            step
        )
    elseif action == "mute" then
        wpctl_cmd = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
    elseif action == "mic-mute" then
        target = "@DEFAULT_AUDIO_SOURCE@"
        osd_kind = "mic"
        wpctl_cmd = "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"
    else
        error("Unsupported volume action: " .. tostring(action))
    end

    return sh_cmd(string.format([[
        %s >/dev/null || exit 1
        out="$(wpctl get-volume %s)"
        vol="${out#Volume: }"
        muted=0
        case "$vol" in
            *"[MUTED]"*)
                muted=1
                vol="${vol%% *}"
                ;;
        esac
        %s
    ]], wpctl_cmd, target, osd_ipc_call(osd_kind .. ' "${vol:-0}" "$muted"')))
end

local function ensure_awww_daemon_snippet()
    return [[
        if ! pgrep -x awww-daemon >/dev/null 2>&1; then
            awww-daemon >/dev/null 2>&1 &
        fi

        for _ in 1 2 3 4 5 6 7 8 9 10; do
            awww query >/dev/null 2>&1 && break
            sleep 0.2
        done
    ]]
end

--- Start awww-daemon on login and restore the cached or saved wallpaper.
function M.wallpaper_restore_cmd()
    return sh_cmd_str(ensure_awww_daemon_snippet() .. [[
        state="${XDG_STATE_HOME:-$HOME/.local/state}/hypr/wallpaper"
        if ! awww restore >/dev/null 2>&1 && [ -s "$state" ]; then
            img="$(cat "$state")"
            [ -f "$img" ] && awww img "$img" --transition-type none
        fi
    ]])
end

--- Pick a wallpaper from Pictures/Wallpapers (or Pictures) and persist it via awww.
function M.wallpaper()
    return sh_cmd(string.format([[
        pics="${XDG_PICTURES_DIR:-$HOME/Pictures}"
        set --
        for d in "$pics/Wallpapers" "$HOME/Wallpapers" "$pics"; do
            [ -d "$d" ] && set -- "$@" "$d"
        done
        [ "$#" -gt 0 ] || exit 0

        img="$(find "$@" -maxdepth 3 -type f \
            \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' -o -iname '*.gif' -o -iname '*.bmp' -o -iname '*.avif' \) \
            2>/dev/null | awk '!seen[$0]++' | sort | %s)"
        [ -n "$img" ] && [ -f "$img" ] || exit 0
    ]], fuzzel_dmenu_cmd("Wallpaper > ")) .. ensure_awww_daemon_snippet() .. [[
        awww img "$img" --transition-type fade --transition-duration 0.6 || exit 1

        state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/hypr"
        mkdir -p "$state_dir"
        printf '%s\n' "$img" > "$state_dir/wallpaper"
        notify-send -u low -a 'Shell' -i "$img" 'Wallpaper updated' "$img"
    ]])
end

--- Sync generated theme files with Theme.qml on startup.
function M.theme_sync_cmd()
    return 'python3 "$HOME/.config/hypr/utils/apply_theme.py" --sync'
end

--- Pick and apply a theme from Theme.qml via fuzzel.
function M.theme()
    return sh_cmd(string.format([[
        script="$HOME/.config/hypr/utils/apply_theme.py"
        sel="$(python3 "$script" --list | %s)"
        [ -n "$sel" ] || exit 0
        python3 "$script" "$sel"
    ]], fuzzel_dmenu_cmd("Theme > ")))
end

--- Launch the configured terminal, applying generated foot theme flags when using foot.
--- @param cmd string
function M.terminal(cmd)
    if cmd == "foot" then
        return sh_cmd([[
            if [ -r "$HOME/.config/hypr/theme/foot.args" ]; then
                foot_args="$(cat "$HOME/.config/hypr/theme/foot.args")"
                eval "set -- $foot_args"
                exec foot "$@"
            fi
            exec foot
        ]])
    end
    return hl.dsp.exec_cmd(cmd)
end

return M
