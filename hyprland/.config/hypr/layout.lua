-- ~/.config/hypr/layout.lua

-- Desktop workspace assignments are optional and independent of display geometry.
if package.searchpath("workspaces-local", package.path) then
	require("workspaces-local")
end

hl.config({
	-- See https://wiki.hypr.land/Configuring/Dwindle-Layout/
	dwindle = {
		-- pseudotile = true, -- bound to mainMod + P below instead
		preserve_split = true,
	},

	-- See https://wiki.hypr.land/Configuring/Master-Layout/
	master = {
		new_status = "master",
	},

	-- hyprscrolling plugin layout (see plugins.lua for the plugin block)
	scrolling = {
		column_width = 0.5,
		explicit_column_widths = "0.5, 0.75, 1.0",
		fullscreen_on_one_column = true,
		focus_fit_method = 1,
	},

	misc = {
		force_default_wallpaper = 0, -- 0 or 1 to disable the anime mascot wallpapers
		disable_hyprland_logo = true,
	},
})
