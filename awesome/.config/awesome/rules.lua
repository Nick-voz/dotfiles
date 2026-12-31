local awful = require("awful")
local beautiful = require("beautiful")
local gears = require("gears")
-- local ruled = require("ruled")

resize = function(c)
	local screen_geometry = c.screen.workarea
	local width = 0.6
	local height = 0.6
	c:geometry({
		width = screen_geometry.width * width,
		height = screen_geometry.height * height,
	})
	awful.placement.centered(c, { honor_workarea = true })
end

-- Password prompts (zenity askpass, polkit-gnome, pinentry/gcr-prompter):
-- keep their natural size and center them; resize would blow them up to
-- 60% of the screen. Keep re-centering when a prompt resizes (pinentry
-- adds an error line or a 2FA field after the first attempt).
local centered_prompts = setmetatable({}, { __mode = "k" })

local function center_password_dialog(c)
	centered_prompts[c] = true
	awful.placement.centered(c, { honor_workarea = true })
end

client.connect_signal("property::geometry", function(c)
	if not centered_prompts[c] then return end
	local g = c:geometry()
	local wa = c.screen.workarea
	local cx = wa.x + math.floor((wa.width - g.width) / 2)
	local cy = wa.y + math.floor((wa.height - g.height) / 2)
	if g.x ~= cx or g.y ~= cy then
		awful.placement.centered(c, { honor_workarea = true })
	end
end)

-- GIMP moves its dialogs to the position saved in sessionrc right after
-- map; recenter only during that initial window, not on later resizes.
local gimp_placing = setmetatable({}, { __mode = "k" })

local function place_gimp_dialog(c)
	resize(c)
	gimp_placing[c] = true
	gears.timer({
		timeout = 0.25,
		single_shot = true,
		autostart = true,
		callback = function()
			gimp_placing[c] = nil
		end,
	})
end

client.connect_signal("request::geometry", function(c, context)
	if context ~= "ewmh" or not gimp_placing[c] then return end
	resize(c)
end)

awful.rules.rules = {
	{
		rule = {},
		properties = {
			border_width = beautiful.border_width,
			border_color = beautiful.border_normal,
			focus = awful.client.focus.filter,
			raise = true,
			keys = clientkeys,
			buttons = clientbuttons,
			screen = awful.screen.preferred,
			placement = awful.placement.no_overlap + awful.placement.no_offscreen,
		},
	},

	{
		rule_any = {
			instance = {
				"DTA", -- Firefox addon DownThemAll.
				"copyq", -- Includes session name in class.
				"pinentry",
			},

			name = {
				"Event Tester",
			},
			role = {
				"pop-up",
			},
		},
		properties = { floating = true },
	},

	{
		rule_any = { class = { "firefox", "firefox-mcp" } },
		properties = { screen = 1, tag = "2" },
	},
	{
		rule_any = { class = { "Telegram", "discord", "Hyperbox", "zoom" } },
		properties = { screen = 1, tag = "3" },
	},
	{ rule = { name = "Steam" }, properties = { screen = 1, tag = "4" } },
	{ rule = { class = "steam" }, properties = { screen = 1, tag = "4" } },

	{ rule = { name = "obsidian" }, properties = { screen = 1, tag = "6" } },
	{ rule = { class = "superproductivity" }, properties = { screen = 1, tag = "6" } },

	{
		rule_any = { class = { "libreoffice", "libreoffice-writer", "Soffice", "soffice" } },
		properties = { screen = 1, tag = "5" },
	},
	{ rule_any = { class = { "Gimp", "gimp" } }, properties = { screen = 1, tag = "5" } },
	{
		rule_any = { class = { "Gimp", "gimp" } },
		except = { type = "normal" },
		properties = { floating = true },
		callback = place_gimp_dialog,
	},
	{ rule = { class = "btop" }, properties = { screen = 1, tag = "8" } },
	{
		rule_any = { class = { "Happ", "Throne" } },
		properties = { screen = 1, tag = "9" },
	},

	{
		rule_any = {
			class = {
				"pulsemixer",
				"Nm-connection-editor",
				"Network Connections",
				"Nm-applet",
				"Blueman-manager",
			},
		},
		properties = {
			floating = true,
			sticky = true,
			ontop = true,
			focus = true,
		},
		callback = resize,
	},
	{
		rule = { class = "firefox", role = "Dialog" },
		properties = { floating = true },
		callback = resize,
	},
	{
		rule = { class = "Soffice", type = "normal" },
		properties = { floating = false, maximized = true },
	},
	{
		rule = { class = "Soffice" },
		except = { type = "normal" },
		properties = { floating = true },
		callback = resize,
	},
	{ rule = { class = "LibreCAD" }, properties = { screen = 1, tag = "5" } },
	{
		rule = { class = "LibreCAD", type = "normal" },
		properties = { floating = false, maximized = true },
	},
	{
		rule = { class = "LibreCAD" },
		except = { type = "normal" },
		properties = { floating = true },
		callback = resize,
	},
	{ rule_any = { class = { "Blender", "blender" } }, properties = { screen = 1, tag = "5" } },
	{
		rule = { class = "Blender", name = "Blender %d+%.%d+%.%d+$" },
		properties = { floating = false, maximized = true },
	},
	{
		rule = { class = "Blender" },
		except = { name = "Blender %d+%.%d+%.%d+$" },
		properties = { floating = true },
		callback = resize,
	},
	{ rule = { class = "Xdg-desktop-portal-gtk" }, properties = { floating = true }, callback = resize },
	{ rule = { class = "tv" }, properties = { floating = true, focus = true }, callback = resize },
	{
		rule_any = { class = { "menu", "input" } },
		properties = {
			floating = true,
			sticky = true,
			above = true,
			skip_taskbar = true,
			hidden = true,
		},
		callback = resize,
	},
	{ rule = { class = "Throne", name = "Confirmation" }, properties = { floating = true }, callback = resize },
	{ rule = { class = "Throne", name = "url detected" }, properties = { floating = true }, callback = resize },
	{ rule = { class = "Throne", name = "Edit" }, properties = { floating = true }, callback = resize },
	{ rule = { class = "Throne", name = "Dialog" }, properties = { floating = true }, callback = resize },
	-- Password prompts: zenity askpass, polkit-gnome ("Authenticate"),
	-- pinentry (pinentry-gnome3 maps as class Gcr-prompter).
	{
		rule_any = {
			class = { "zenity", "Zenity", "Gcr-prompter", "gcr-prompter", "Pinentry", "pinentry" },
			instance = { "zenity", "gcr-prompter", "pinentry" },
		},
		properties = { floating = true, sticky = true, above = true, focus = true },
		callback = center_password_dialog,
	},
	{
		rule = { name = "Authenticate" },
		properties = { floating = true, sticky = true, above = true, focus = true },
		callback = center_password_dialog,
	},
}
