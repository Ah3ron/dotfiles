local env = hl.env

env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

env("GDK_BACKEND", "wayland,x11,*")
-- GTK 4.24+ uses ext_background_effect_manager_v1 and disables blur by
-- default, which kills Hyprland's blur for every GTK app (incl. Ghostty).
env("GDK_WAYLAND_DISABLE", "ext_background_effect_manager_v1")
env("QT_QPA_PLATFORM", "wayland;xcb")
env("SDL_VIDEODRIVER", "wayland")
env("CLUTTER_BACKEND", "wayland")

env("XDG_CURRENT_DESKTOP", "Hyprland")
env("XDG_SESSION_TYPE", "wayland")
env("XDG_SESSION_DESKTOP", "Hyprland")

env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
env("QT_QPA_PLATFORMTHEME", "qt6ct")
