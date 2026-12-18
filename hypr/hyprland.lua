-- ┌──────────────────────────────────────────────────────────────────────┐
-- │  N I G H T S H I F T  ·  Hyprland 0.57 config                        │
-- │                                                                      │
-- │  Hyprland 0.56+ only reads Lua. You don't need to know Lua to edit   │
-- │  this file: every setting is `name = value`, every keybind is one    │
-- │  `bind("KEYS", action, "description")` line. Save the file, then     │
-- │  press SUPER+R (or run `hyprctl reload`). Check it with:             │
-- │    Hyprland --verify-config -c ~/.config/hypr/hyprland.lua           │
-- └──────────────────────────────────────────────────────────────────────┘

local HOME     = os.getenv("HOME")
local NS       = HOME .. "/.config/nightshift"      -- link to ~/dotfiles-nightshift
local SCRIPTS  = NS .. "/scripts"

-- Apps -------------------------------------------------------------------
local terminal    = "kitty"
local launcher    = "pkill -x rofi || rofi -show drun"   -- pressing it again closes rofi
local fileManager = "kitty --class yazi -e yazi"
local lock        = "pidof hyprlock || hyprlock"           -- direct: works even if hypridle is not running
local browser     = "firefox"                       -- also the system default for links (install.sh sets it)

-- Palette (same as themes/colors.md) -------------------------------------
local C = {
    bg      = "080b12", bg2 = "101522", surface = "151b29",
    purple  = "a855f7", green = "39ff14", cyan = "00e5ff",
    text    = "d8dee9", muted = "8491a5", border = "6d28d9",
    error   = "ff4d6d", warning = "facc15",
}
local function rgba(hex, alpha) return "rgba(" .. hex .. (alpha or "ff") .. ")" end

-- ══ MONITOR ══════════════════════════════════════════════════════════════
-- Laptop panel: 1920x1080 @ 144 Hz. Any other screen: preferred mode, placed automatically.
hl.monitor({ output = "eDP-2", mode = "1920x1080@144", position = "0x0", scale = 1 })
hl.monitor({ output = "",      mode = "preferred",     position = "auto", scale = 1 })

-- ══ ENVIRONMENT ══════════════════════════════════════════════════════════
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "gtk3")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("SDL_VIDEODRIVER", "wayland,x11")
hl.env("TERMINAL", terminal)
hl.env("BROWSER", browser)                                -- apps that read $BROWSER

-- ══ AUTOSTART ════════════════════════════════════════════════════════════
-- Only what has to stay running. Everything else (launcher, lock, menus,
-- screenshots) starts when you press its key.
hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE")
    hl.exec_cmd("swaync")                                   -- notifications (start first)
    hl.exec_cmd("waybar")                                   -- bar
    hl.exec_cmd(SCRIPTS .. "/wallpaper.sh restore")         -- swaybg
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
    hl.exec_cmd("hypridle")                                 -- auto lock / screen off
    hl.exec_cmd("wl-paste --watch cliphist store")          -- clipboard history
    hl.exec_cmd(SCRIPTS .. "/overview.sh --daemon")         -- SUPER+D workspace overview, kept warm
end)

-- ══ INPUT ════════════════════════════════════════════════════════════════
hl.config({
    input = {
        kb_layout    = "us",
        repeat_delay = 250,          -- ms before a held key repeats
        repeat_rate  = 35,           -- repeats per second
        numlock_by_default = true,
        follow_mouse = 1,            -- focus follows the mouse
        sensitivity  = 0,
        touchpad = {
            natural_scroll       = true,
            disable_while_typing = true,
            clickfinger_behavior = true,
            scroll_factor        = 0.7,
        },
    },
})
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- ══ LOOK ═════════════════════════════════════════════════════════════════
-- Performance first: no blur, no shadow. One subtle purple glow on the focused
-- window only. To turn the glow off: decoration.glow.enabled = false.
hl.config({
    general = {
        gaps_in     = 4,
        gaps_out    = 8,
        border_size = 2,
        col = {
            active_border   = { colors = { rgba(C.purple), rgba(C.cyan) }, angle = 45 },
            inactive_border = rgba(C.surface, "cc"),
        },
        resize_on_border = true,
        layout = "dwindle",
    },
    decoration = {
        rounding         = 6,
        rounding_power   = 2,
        active_opacity   = 1.0,
        inactive_opacity = 1.0,
        dim_inactive     = true,
        dim_strength     = 0.06,
        blur   = { enabled = false },
        shadow = { enabled = false },
        glow   = {
            enabled        = true,
            range          = 8,
            render_power   = 3,
            color          = rgba(C.purple, "55"),
            color_inactive = rgba(C.bg, "00"),
        },
    },
    animations = { enabled = true },
    dwindle = { preserve_split = true },
    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        force_default_wallpaper  = 0,
        background_color         = rgba(C.bg),
        mouse_move_enables_dpms  = true,
        key_press_enables_dpms   = true,
        focus_on_activate        = true,
        vrr = 0,
    },
    binds = { workspace_back_and_forth = true },
})

-- Short, light animations (all ≤ ~250 ms)
hl.curve("snap", { type = "bezier", points = { { 0.05, 0.7 }, { 0.1, 1 } } })
hl.animation({ leaf = "global",     enabled = true, speed = 4,   bezier = "snap" })
hl.animation({ leaf = "windowsIn",  enabled = true, speed = 3,   bezier = "snap", style = "popin 90%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2,   bezier = "snap", style = "popin 90%" })
hl.animation({ leaf = "border",     enabled = true, speed = 6,   bezier = "snap" })
hl.animation({ leaf = "fade",       enabled = true, speed = 3,   bezier = "snap" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3.5, bezier = "snap", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3, bezier = "snap", style = "slidevert" })

-- ══ WINDOW RULES ═════════════════════════════════════════════════════════
local function float_center(match, w, h)
    hl.window_rule({ match = match, float = true })
    hl.window_rule({ match = match, center = true })
    if w then hl.window_rule({ match = match, size = { w, h } }) end
end
-- Floating terminal (SUPER+SHIFT+Return), btop (SUPER+G), file manager, mixer
float_center({ class = "^(float|sysmon)$" },            "(monitor_w*0.6)",  "(monitor_h*0.65)")
float_center({ class = "^(yazi)$" },                    "(monitor_w*0.7)",  "(monitor_h*0.75)")
float_center({ class = "^(org.pulseaudio.pavucontrol|pavucontrol)$" }, "(monitor_w*0.45)", "(monitor_h*0.5)")
float_center({ class = "^(com.gabm.satty)$" })
-- File dialogs
for _, t in ipairs({ "^(Open File).*", "^(Select a File).*", "^(Open Folder).*", "^(Save As).*", "^(File Upload).*" }) do
    float_center({ title = t })
end
-- Password prompts stay on top
float_center({ class = "^(polkit-gnome-authentication-agent-1)$" })
hl.window_rule({ match = { class = "^(polkit-gnome-authentication-agent-1)$" }, pin = true })
-- Picture-in-picture: small, pinned, bottom right
local pip = "^([Pp]icture[-\\s]?[Ii]n[-\\s]?[Pp]icture)(.*)$"
hl.window_rule({ match = { title = pip }, float = true })
hl.window_rule({ match = { title = pip }, pin = true })
hl.window_rule({ match = { title = pip }, size = { "(monitor_w*0.25)", "(monitor_h*0.25)" } })
hl.window_rule({ match = { title = pip }, move = { "(monitor_w*0.74)", "(monitor_h*0.72)" } })
-- Apps may not maximize themselves (keeps tiling predictable)
hl.window_rule({ match = { class = ".*" }, suppress_event = "maximize" })
-- Pinned windows get a green border
hl.window_rule({ match = { pin = 1 }, border_color = rgba(C.green) })

-- Launcher, pickers and notifications appear instantly
hl.layer_rule({ match = { namespace = "rofi" },         no_anim = true })
hl.layer_rule({ match = { namespace = "nightshift-(overview|osd|clock|media)" }, no_anim = true })  -- animate themselves
hl.layer_rule({ match = { namespace = "selection" },    no_anim = true })
hl.layer_rule({ match = { namespace = "hyprpicker" },   no_anim = true })
hl.layer_rule({ match = { namespace = "swaync-control-center" }, animation = "slide right" })

-- ══ KEYBINDINGS ══════════════════════════════════════════════════════════
-- bind(keys, action, description). The description is what SUPER+/ shows.
local function bind(keys, action, desc, opts)
    opts = opts or {}
    opts.description = desc
    hl.bind(keys, action, opts)
end
local function run(cmd) return hl.dsp.exec_cmd(cmd) end
local media = { locked = true, repeating = true }

-- Apps
bind("SUPER + Return",         run(terminal),                        "Apps: Terminal (kitty)")
bind("SUPER + SHIFT + Return", run("kitty --class float"),           "Apps: Floating terminal")
-- Tap SUPER alone (press and release): app launcher. Tap again to close it.
bind("SUPER + SUPER_L",        run(launcher),                        "Apps: Launcher (tap SUPER)", { release = true })
bind("SUPER + SUPER_R",        run(launcher),                        "Apps: Launcher (tap SUPER)", { release = true })
bind("SUPER + E",              run(fileManager),                     "Apps: File manager (yazi)")
bind("SUPER + B",              run(browser),                         "Apps: Browser (Firefox)")
bind("SUPER + Space",          run(SCRIPTS .. "/web-search.sh"),      "Apps: Search the web (Firefox)")
bind("SUPER + G",              run("kitty --class sysmon -e btop"),  "Apps: System monitor (btop)")
bind("SUPER + A",              run("pavucontrol"),                   "Apps: Audio mixer (pavucontrol)")

-- Desktop tools
bind("SUPER + V",              run(SCRIPTS .. "/clipboard.sh"),         "Tools: Clipboard history")
bind("SUPER + SHIFT + S",      run(SCRIPTS .. "/screenshot.sh area"),   "Tools: Screenshot area → clipboard + file")
bind("Print",                  run(SCRIPTS .. "/screenshot.sh area"),   "Tools: Screenshot area")
bind("SHIFT + Print",          run(SCRIPTS .. "/screenshot.sh screen"), "Tools: Screenshot whole screen")
bind("SUPER + Print",          run(SCRIPTS .. "/screenshot.sh window"), "Tools: Screenshot active window")
bind("SUPER + SHIFT + E",      run(SCRIPTS .. "/screenshot.sh edit"),   "Tools: Screenshot area → annotate (satty)")
bind("SUPER + SHIFT + C",      run("hyprpicker -a"),                    "Tools: Color picker → clipboard")
bind("SUPER + W",              run(SCRIPTS .. "/wallpaper.sh pick"),    "Tools: Pick wallpaper")
bind("SUPER + I",              run(SCRIPTS .. "/system-info.sh"),       "Tools: System info")
bind("SUPER + N",              run("swaync-client -t -sw"),             "Tools: Sidebar (toggles, sliders, notifications)")
bind("SUPER + SHIFT + B",      run(SCRIPTS .. "/bluetooth.sh"),         "Tools: Bluetooth devices")
bind("SUPER + SHIFT + W",      run(SCRIPTS .. "/wifi.sh"),              "Tools: Wi-Fi networks")
bind("SUPER + SHIFT + N",      run("swaync-client -C"),                 "Tools: Dismiss all notifications")
bind("SUPER + SHIFT + M",      run(SCRIPTS .. "/qs-ipc.sh media toggle"), "Tools: Now-playing panel")
bind("SUPER + SHIFT + V",      run(SCRIPTS .. "/clipboard.sh wipe"),    "Tools: Clear clipboard history")
bind("SUPER + slash",          run(SCRIPTS .. "/keybinds.sh"),          "Tools: Show all keybinds")

-- Quick toggles: SUPER + ALT + letter (same switches as the SUPER+N sidebar)
local toggle = SCRIPTS .. "/toggle.sh "
bind("SUPER + ALT + N",        run(toggle .. "nightlight flip"),        "Toggle: Night light")
bind("SUPER + ALT + C",        run(toggle .. "caffeine flip"),          "Toggle: Caffeine (no auto lock / screen off)")
bind("SUPER + ALT + A",        run(toggle .. "airplane flip"),          "Toggle: Airplane mode (Wi-Fi + Bluetooth off)")
bind("SUPER + ALT + M",        run(toggle .. "mic flip"),               "Toggle: Mute microphone")
bind("SUPER + ALT + P",        run(toggle .. "power cycle"),            "Toggle: Power profile (saver → balanced → performance)")
bind("SUPER + ALT + D",        run("swaync-client -d"),                 "Toggle: Do not disturb")

-- Session
bind("SUPER + L",              run(lock),                               "Session: Lock screen")
bind("SUPER + Escape",         run(lock),                               "Session: Lock screen")
bind("SUPER + SHIFT + Escape", run(SCRIPTS .. "/powermenu.sh"),         "Session: Power menu")
-- all four modifiers + Delete: hard to hit by accident, so it shuts down without asking
bind("CTRL + SUPER + ALT + SHIFT + Delete", run("systemctl poweroff"), "Session: Shut down now (no confirm)")
bind("SUPER + R",              hl.dsp.reload_config(),                  "Session: Reload Hyprland config")
bind("SUPER + SHIFT + R",      run("pkill -x waybar; waybar & swaync-client -R -rs"), "Session: Restart bar + reload notifications")

-- Windows
bind("SUPER + Q",              hl.dsp.window.close(),                   "Window: Close")
bind("SUPER + SHIFT + Q",      hl.dsp.window.kill(),                    "Window: Force kill (frozen app)")
bind("SUPER + F",              hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }), "Window: Fullscreen")
bind("SUPER + M",              hl.dsp.window.fullscreen({ mode = "maximized",  action = "toggle" }), "Window: Maximize")
bind("SUPER + T",              hl.dsp.window.float({ action = "toggle" }), "Window: Toggle floating")
bind("SUPER + P",              hl.dsp.window.pin(),                     "Window: Pin (stay on all workspaces)")
bind("SUPER + O",              hl.dsp.layout("togglesplit"),            "Window: Flip split direction")
bind("SUPER + C",              hl.dsp.window.center(),                  "Window: Center (floating)")
bind("SUPER + U",              hl.dsp.focus({ urgent_or_last = true }), "Window: Jump to urgent / last window")
bind("ALT + Tab",              hl.dsp.window.cycle_next(),              "Window: Cycle windows on this workspace")

-- Focus / move / resize: vim keys and arrow keys.
-- SUPER+L is the lock screen, so focus right is SUPER+Right (SHIFT/CTRL+L still move/resize).
local keys = { h = "l", j = "d", k = "u", l = "r", Left = "l", Down = "d", Up = "u", Right = "r" }
local resize = { l = { -40, 0 }, r = { 40, 0 }, u = { 0, -40 }, d = { 0, 40 } }
for key, dir in pairs(keys) do
    if key ~= "l" then
        bind("SUPER + " .. key,      hl.dsp.focus({ direction = dir }),       "Window: Focus " .. key)
    end
    bind("SUPER + SHIFT + " .. key,  hl.dsp.window.move({ direction = dir }), "Window: Move " .. key)
    bind("SUPER + CTRL + " .. key,
        hl.dsp.window.resize({ x = resize[dir][1], y = resize[dir][2], relative = true }),
        "Window: Resize " .. key, { repeating = true })
end
-- Monitors (external screen): focus / send window to the next one
bind("SUPER + period",          hl.dsp.focus({ monitor = "+1" }),       "Monitor: Focus next")
bind("SUPER + comma",           hl.dsp.focus({ monitor = "-1" }),       "Monitor: Focus previous")
bind("SUPER + SHIFT + period",  hl.dsp.window.move({ monitor = "+1" }), "Monitor: Send window to next")
bind("SUPER + SHIFT + comma",   hl.dsp.window.move({ monitor = "-1" }), "Monitor: Send window to previous")
bind("SUPER + mouse:272", hl.dsp.window.drag(),   "Window: Drag",   { mouse = true })
bind("SUPER + mouse:273", hl.dsp.window.resize(), "Window: Resize", { mouse = true })

-- Workspaces: SUPER+1..9,0 go, SUPER+SHIFT+1..9,0 send the window there
for i = 1, 10 do
    local key = tostring(i % 10)
    bind("SUPER + " .. key,         hl.dsp.focus({ workspace = i }),       "Workspace: Go to " .. i)
    bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }), "Workspace: Send window to " .. i)
end
-- SUPER+D: overview of all workspaces (grid with live window previews; quickshell/overview/)
bind("SUPER + D",       run(SCRIPTS .. "/overview.sh"), "Workspace: Overview of all workspaces")
-- Next / previous workspace (1 → 2 → 3 …, empty ones included)
bind("SUPER + ALT + l",           hl.dsp.focus({ workspace = "r+1" }),       "Workspace: Next")
bind("SUPER + ALT + h",           hl.dsp.focus({ workspace = "r-1" }),       "Workspace: Previous")
bind("SUPER + ALT + Right",       hl.dsp.focus({ workspace = "r+1" }),       "Workspace: Next")
bind("SUPER + ALT + Left",        hl.dsp.focus({ workspace = "r-1" }),       "Workspace: Previous")
bind("SUPER + Page_Down",         hl.dsp.focus({ workspace = "r+1" }),       "Workspace: Next")
bind("SUPER + Page_Up",           hl.dsp.focus({ workspace = "r-1" }),       "Workspace: Previous")
-- ...and take the focused window along
bind("SUPER + ALT + SHIFT + l",     hl.dsp.window.move({ workspace = "r+1" }), "Workspace: Move window to next")
bind("SUPER + ALT + SHIFT + h",     hl.dsp.window.move({ workspace = "r-1" }), "Workspace: Move window to previous")
bind("SUPER + ALT + SHIFT + Right", hl.dsp.window.move({ workspace = "r+1" }), "Workspace: Move window to next")
bind("SUPER + ALT + SHIFT + Left",  hl.dsp.window.move({ workspace = "r-1" }), "Workspace: Move window to previous")
bind("SUPER + Tab",         hl.dsp.focus({ workspace = "previous" }),         "Workspace: Last used (back and forth)")
bind("SUPER + mouse_down",  hl.dsp.focus({ workspace = "e+1" }),              "Workspace: Next")
bind("SUPER + mouse_up",    hl.dsp.focus({ workspace = "e-1" }),              "Workspace: Previous (scroll)")
bind("SUPER + S",           hl.dsp.workspace.toggle_special("scratch"),       "Workspace: Toggle scratchpad")
bind("SUPER + SHIFT + A",   hl.dsp.window.move({ workspace = "special:scratch" }), "Workspace: Send window to scratchpad")

-- Volume, brightness, media (work on the lock screen too)
-- The volume pop-up follows PipeWire by itself; brightness tells it after changing.
local osd_brightness = " && " .. SCRIPTS .. "/qs-ipc.sh osd brightness"
bind("XF86AudioRaiseVolume",  run("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+"), "Media: Volume up",   media)
bind("XF86AudioLowerVolume",  run("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),        "Media: Volume down", media)
bind("XF86AudioMute",         run("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),       "Media: Mute",        { locked = true })
bind("XF86AudioMicMute",      run("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),     "Media: Mute mic",    { locked = true })
bind("XF86MonBrightnessUp",   run("brightnessctl -e4 -n2 set 5%+" .. osd_brightness), "Media: Brightness up",   media)
bind("XF86MonBrightnessDown", run("brightnessctl -e4 -n2 set 5%-" .. osd_brightness), "Media: Brightness down", media)
bind("XF86AudioPlay",         run("playerctl play-pause"), "Media: Play/pause", { locked = true })
bind("XF86AudioPause",        run("playerctl play-pause"), "Media: Play/pause", { locked = true })
bind("XF86AudioNext",         run("playerctl next"),       "Media: Next",       { locked = true })
bind("XF86AudioPrev",         run("playerctl previous"),   "Media: Previous",   { locked = true })

-- ══ MACHINE-LOCAL OVERRIDES ══════════════════════════════════════════════
-- Put changes for this laptop only in ~/.config/hypr/local.lua (git-ignored).
local f = io.open(HOME .. "/.config/hypr/local.lua", "r")
if f then f:close(); dofile(HOME .. "/.config/hypr/local.lua") end
