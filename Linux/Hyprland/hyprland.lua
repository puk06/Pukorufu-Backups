------------------
---- SETTINGS ----
------------------

local terminal             = "kitty"
-- strata は ~/.local/bin にあり PATH に含まれないため絶対パスで指定
local fileManager          = os.getenv("HOME") .. "/.local/bin/strata"
local menu                 = "fuzzel"
local mainMod              = "ALT"
local resizeStepPercent    = 4
local wallpaper            = os.getenv("HOME") .. "/Pictures/Wallpapers/Wallpaper2.jpg"

-- 左右モニターの上下オフセット (px)。正でメインより下、負で上
local leftMonitorOffsetY   = 380
local rightMonitorOffsetY  = -440

------------------
---- MONITORS ----
------------------

-- 左: I-O Data LCD-MF225X (HDMI-A-1) 1920x1080 / 60Hz
hl.monitor({
    output   = "HDMI-A-1",
    mode     = "1920x1080@60",
    position = "0x" .. leftMonitorOffsetY,
    scale    = 1,
})

-- 中央 (メイン): Philips 34M2C3500L (DP-2) 3440x1440 / 180Hz
hl.monitor({
    output   = "DP-2",
    mode     = "3440x1440@180",
    position = "1920x0",
    scale    = 1,
})

-- 右: Philips 24M2N3200L (DP-1) 1920x1080 / 144Hz
hl.monitor({
    output   = "DP-1",
    mode     = "1920x1080@144",
    position = "5360x" .. rightMonitorOffsetY,
    scale    = 1,
})

-- デフォルトワークスペース (左: 3 / メイン: 1 / 右: 2)
hl.workspace_rule({ workspace = "3", monitor = "HDMI-A-1", default = true })
hl.workspace_rule({ workspace = "1", monitor = "DP-2",      default = true })
hl.workspace_rule({ workspace = "2", monitor = "DP-1",      default = true })

-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    -- タイトルバー
    hl.exec_cmd("hyprpm reload")
    
    -- ステータスバー
    hl.exec_cmd("pgrep -x wayle >/dev/null || wayle panel start")

    -- Polkit 認証エージェント
    hl.exec_cmd("systemctl --user start hyprpolkitagent")

    -- 壁紙 (hyprpaper)。起動を待ってから IPC で各モニターに設定する
    hl.exec_cmd(
        "sh -c 'pgrep -x hyprpaper >/dev/null || (hyprpaper >/dev/null 2>&1 &); "
        .. "i=0; while [ $i -lt 50 ]; do hyprctl hyprpaper listloaded >/dev/null 2>&1 && break; i=$((i+1)); sleep 0.1; done; "
        .. "hyprctl hyprpaper wallpaper \"HDMI-A-1," .. wallpaper .. ",cover\"; "
        .. "hyprctl hyprpaper wallpaper \"DP-2," .. wallpaper .. ",cover\"; "
        .. "hyprctl hyprpaper wallpaper \"DP-1," .. wallpaper .. ",cover\"'"
    )

    -- クリップボード履歴
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-----------------------------
---- LOOK, LAYOUT, INPUT ----
-----------------------------

hl.config({
    general = {
        gaps_in      = 5,
        gaps_out     = 20,
        border_size  = 5,
        resize_on_border = false,
        allow_tearing    = false,
        layout           = "dwindle",
        col = {
            active_border   = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },
    },
    decoration = {
        rounding       = 10,
        rounding_power = 2,
        active_opacity   = 1.0,
        inactive_opacity = 1.0,
        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = 0xee1a1a1a,
        },
        blur = {
            enabled  = true,
            size     = 3,
            passes   = 1,
            vibrancy = 0.1696,
        },
    },
    animations = {
        enabled = true,
    },
    dwindle = {
        preserve_split         = true,
        split_width_multiplier = 0.11, -- 小さいほど横分割になりやすい
    },
    master = {
        new_status = "master",
    },
    scrolling = {
        fullscreen_on_one_column = true,
    },
    misc = {
        force_default_wallpaper = -1,
        disable_hyprland_logo   = false,
    },
    layers = {
        allow_new_top_layers_over_existing_fullscreen = true,
    },
    input = {
        kb_layout   = "us",
        kb_variant  = "",
        kb_model    = "",
        kb_options  = "caps:none", -- CapsLock を無効化
        kb_rules    = "",
        follow_mouse = 0,          -- マウス移動でフォーカスを切り替えない
        sensitivity  = -0.85,
        accel_profile = adaptive,
        touchpad = {
            natural_scroll = false,
        },
    },
    plugin = {
        hyprbars = {
            bar_height    = 30,
            bar_text_size = 14,
            bar_text_font = "JetBrainsMono Nerd Font",
        },
        overview = {
            panelColor = "#1e1e2e",
            panelBorderColor = "#cba6f7",
            workspaceActiveBackground = "rgba(49, 50, 68, 0.8)",
            workspaceActiveBorder = "rgb(203, 166, 247)",
            onBottom = false,
            autoDrag = true,
        }
    },
})

------------------
---- ANIMATION ----
------------------

hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })
hl.curve("easy",           { type = "spring", mass = 1, stiffness = 238.1191, damping = 24.21279333 })

hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.1,  spring = "easy",         style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor",    enabled = true, speed = 7,    bezier = "quick" })

-----------------------
---- INPUT DEVICES ----
-----------------------

hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})

hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})

-- リサイズはウィンドウの分割位置によって効く向きが逆になるため、実際の変化を見て補正する
function resizeActive(widthPercent, heightPercent)
    return function()
        local win = hl.get_active_window()
        if not win then
            return
        end

        local function resizeAxis(axis, percent)
            if percent == 0 then
                return
            end

            local before = win.size[axis]
            local amount = math.max(1, math.floor(before * math.abs(percent) / 100))
            local signed = percent > 0 and amount or -amount

            local x, y = 0, 0
            if axis == "x" then
                x = signed
            else
                y = signed
            end

            hl.dispatch(hl.dsp.window.resize({ x = x, y = y, relative = true }))

            local after = win.size[axis]
            if after ~= before and (after > before) ~= (percent > 0) then
                hl.dispatch(hl.dsp.window.resize({ x = -2 * x, y = -2 * y, relative = true }))
            end
        end

        resizeAxis("x", widthPercent)
        resizeAxis("y", heightPercent)
    end
end

-- モニターの上下位置が大きくずれていると通常の方向移動でまたげないため、隣接モニターを探す
local function monitorInDirection(from, dir)
    local target

    for _, mon in ipairs(hl.get_monitors()) do
        if dir == "right" and mon.x >= from.x + from.width - 1 then
            if not target or mon.x < target.x then
                target = mon
            end
        elseif dir == "left" and mon.x + mon.width <= from.x + 1 then
            if not target or mon.x + mon.width > target.x + target.width then
                target = mon
            end
        end
    end

    return target
end

local function windowInDirection(win, dir)
    local winMonitor   = win.monitor
    local winWorkspace = win.workspace
    if not winMonitor or not winWorkspace then
        return false
    end

    local left   = win.at.x
    local top    = win.at.y
    local right  = left + win.size.x
    local bottom = top + win.size.y

    for _, other in ipairs(hl.get_windows()) do
        if other.address ~= win.address
            and other.monitor and other.monitor.name == winMonitor.name
            and other.workspace and other.workspace.addressable_name == winWorkspace.addressable_name
            and not other.floating
            and not other.hidden
            and (other.fullscreen or 0) == 0 then
            local oLeft   = other.at.x
            local oTop    = other.at.y
            local oRight  = oLeft + other.size.x
            local oBottom = oTop + other.size.y
            local overlaps = oBottom > top + 1 and oTop < bottom - 1

            if overlaps then
                if dir == "right" and oLeft >= right - 1 then
                    return true
                elseif dir == "left" and oRight <= left + 1 then
                    return true
                end
            end
        end
    end

    return false
end

function moveWindowInDirection(dir)
    local win = hl.get_active_window()
    if not win or not win.monitor then
        return
    end

    if windowInDirection(win, dir) then
        hl.dispatch(hl.dsp.window.move({ direction = dir }))
        return
    end

    local target = monitorInDirection(win.monitor, dir)
    if target then
        hl.dispatch(hl.dsp.window.move({ monitor = target.name, follow = true }))
    else
        hl.dispatch(hl.dsp.window.move({ direction = dir }))
    end
end

---------------------
---- KEYBINDINGS ----
---------------------

-- 起動
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + SPACE",  hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + E",      hl.dsp.exec_cmd(fileManager))
hl.bind("CTRL + SHIFT + escape", hl.dsp.exec_cmd("flatpak run io.missioncenter.MissionCenter"))

-- フォーカス移動
hl.bind(mainMod .. " + H",     hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + L",     hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + K",     hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + J",     hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- ウィンドウ移動
hl.bind(mainMod .. " + SHIFT + H",     function() moveWindowInDirection("left") end)
hl.bind(mainMod .. " + SHIFT + L",     function() moveWindowInDirection("right") end)
hl.bind(mainMod .. " + SHIFT + K",     hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + J",     hl.dsp.window.move({ direction = "down" }))
hl.bind(mainMod .. " + SHIFT + left",  function() moveWindowInDirection("left") end)
hl.bind(mainMod .. " + SHIFT + right", function() moveWindowInDirection("right") end)
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.move({ direction = "down" }))

-- ウィンドウのリサイズ
hl.bind(mainMod .. " + U", resizeActive(-resizeStepPercent, 0), { repeating = true })
hl.bind(mainMod .. " + P", resizeActive(resizeStepPercent, 0),  { repeating = true })
hl.bind(mainMod .. " + O", resizeActive(0, resizeStepPercent),  { repeating = true })
hl.bind(mainMod .. " + I", resizeActive(0, -resizeStepPercent), { repeating = true })

-- リサイズモード (Escape / Return / alt+r で終了)
hl.bind(mainMod .. " + R", hl.dsp.submap("resize"))
hl.define_submap("resize", function()
    hl.bind("H",     resizeActive(-resizeStepPercent, 0), { repeating = true })
    hl.bind("left",  resizeActive(-resizeStepPercent, 0), { repeating = true })
    hl.bind("L",     resizeActive(resizeStepPercent, 0),  { repeating = true })
    hl.bind("right", resizeActive(resizeStepPercent, 0),  { repeating = true })
    hl.bind("K",     resizeActive(0, resizeStepPercent),  { repeating = true })
    hl.bind("up",    resizeActive(0, resizeStepPercent),  { repeating = true })
    hl.bind("J",     resizeActive(0, -resizeStepPercent), { repeating = true })
    hl.bind("down",  resizeActive(0, -resizeStepPercent), { repeating = true })

    hl.bind("Escape", hl.dsp.submap("reset"))
    hl.bind("Return", hl.dsp.submap("reset"))
    hl.bind(mainMod .. " + R", hl.dsp.submap("reset"))
end)

-- レイアウト / ウィンドウ操作
hl.bind(mainMod .. " + V", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + SHIFT + Space", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + T",             hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ action = "toggle" }))
hl.bind(mainMod .. " + M", hl.dsp.window.move({ workspace = "special:minimized", follow = false }))
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.workspace.toggle_special("minimized"))
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.reload_config())

-- キーバインド一時停止
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.submap("pause"))
hl.define_submap("pause", function()
    hl.bind(mainMod .. " + SHIFT + P", hl.dsp.submap("reset"))
end)

-- ワークスペース
hl.bind(mainMod .. " + S", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + A", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + D", hl.dsp.focus({ workspace = "previous" }))

for i = 1, 9 do
    hl.bind(mainMod .. " + " .. i,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i, follow = true }))
end

hl.bind(mainMod .. " + SHIFT + A", hl.dsp.workspace.move({ monitor = "-" }))
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.workspace.move({ monitor = "+" }))
hl.bind(mainMod .. " + SHIFT + D", hl.dsp.workspace.move({ monitor = "-" }))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.workspace.move({ monitor = "+" }))

-- マウスでウィンドウ移動 / リサイズ
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- 音量 / 明るさ / メディアキー
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

-- スクリーンショット
hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd("grim -g \"$(slurp)\" - | wl-copy"))
hl.bind(mainMod .. " + F1", hl.dsp.exec_cmd("grim -o \"$(hyprctl -j monitors | jq -r '.[] | select(.focused) | .name')\" - | wl-copy"))

-- クリップボード履歴
hl.bind("SUPER + V", hl.dsp.exec_cmd("cliphist list | wofi --dmenu | cliphist decode | wl-copy"))

-- Hyprspace
hl.bind(mainMod .. " + TAB", function(arg)
    hl.plugin.overview.toggle(arg)
end)

----------------------
---- WINDOW RULES ----
----------------------

-- フローティングにするアプリ
hl.window_rule({ match = { class = "vhuit64" },     float = true, workspace = "3" })
hl.window_rule({ match = { class = ".*VIVEHub.*" }, float = true, workspace = "3" })
hl.window_rule({ match = { class = ".*wivrn.*" },   float = true, workspace = "3" })
hl.window_rule({ match = { class = "VRChat" },      float = true, workspace = "3", size = { 200, 200 } })

-- アプリからの最大化要求を無視
hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- XWayland のドラッグ不具合を回避
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },
    move  = "20 monitor_h-120",
    float = true,
})
