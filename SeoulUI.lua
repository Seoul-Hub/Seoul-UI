--!nonstrict
--[[
    Seoul UI 0.1.0 beta
    A midnight-blue Roblox UI library with a clean,
    WindUI-style API.

    UI structure: Window / Tab / Tab Section / Group /
    Popup / Dialog / Notification.
    Elements: Dropdown / Toggle / Tracker / Divider / Code /
    Slider / Button / Input / Keybind / Information /
    Paragraph / Colorpicker / Segmented / CardGrid / Pager.
    Home is fixed built-in content only and does not
    accept Elements.

    Usage:
        local SeoulUI = loadstring(game:HttpGet(
            "https://raw.githubusercontent.com/Seoul-Hub/Seoul-UI/main/SeoulUI.lua"))()
        local Window = SeoulUI:CreateWindow({
            Title = "My Hub",
        })

    Loading this file only returns the SeoulUI table;
    it does not create a Window by itself. See
    Example.lua and docs/README.md.
    Key System is Coming Soon and is not available yet.

    MIT License. Icons are loaded at runtime from the
    lucide-roblox release (see README).
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local TextService = game:GetService("TextService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
-- Forward declaration: element builders above the
-- SeoulUI table reference the current Window.
local SeoulUI

-- Parent the GUI outside PlayerGui when possible so game
-- cutscenes (which hide/disable PlayerGui) cannot hide it.
local guiParent = playerGui
if typeof(gethui) == "function" then
	local ok, hui = pcall(gethui)
	if ok and typeof(hui) == "Instance" then guiParent = hui end
end
if guiParent == playerGui then
	local ok, coreGui = pcall(function() return game:GetService("CoreGui") end)
	if ok and coreGui then guiParent = coreGui end
end
-- Re-execute: if a previous execute left FPS Boost
-- changes applied, restore them before anything else
-- so the game never stays degraded with no UI to undo
-- it. The saved state lives in getgenv (see Settings).
do
	local env = nil
	if typeof(getgenv) == "function" then
		local okEnv, result = pcall(getgenv)
		if okEnv and typeof(result) == "table" then
			env = result
		end
	end
	local saved = env and env.__SeoulUIPerformanceSaved
	if typeof(saved) == "table" then
		env.__SeoulUIPerformanceSaved = nil
		if saved.connection then
			pcall(function()
				saved.connection:Disconnect()
			end)
		end
		local lighting = game:GetService("Lighting")
		pcall(function()
			lighting.GlobalShadows = saved.globalShadows
		end)
		pcall(function()
			lighting.EnvironmentDiffuseScale =
				saved.envDiffuse
			lighting.EnvironmentSpecularScale =
				saved.envSpecular
		end)
		for inst, props in pairs(saved.instances or {}) do
			for prop, value in pairs(props) do
				pcall(function() inst[prop] = value end)
			end
		end
		if saved.quality then
			pcall(function()
				UserSettings()
					:GetService("UserGameSettings")
					.SavedQualityLevel = saved.quality
			end)
		end
		if saved.renderQuality then
			pcall(function()
				settings().Rendering.QualityLevel =
					saved.renderQuality
			end)
		end
		if saved.terrain then
			local terrain = workspace:FindFirstChildOfClass(
				"Terrain")
			if terrain then
				for prop, value in pairs(saved.terrain) do
					pcall(function()
						terrain[prop] = value
					end)
				end
			end
		end
	end
end
local oldGui = guiParent:FindFirstChild("SeoulUI")
	or playerGui:FindFirstChild("SeoulUI")
if oldGui then oldGui:Destroy() end
-- Full-screen helpers live in their own ScreenGuis (see
-- Settings); clear leftovers from a previous execute too.
-- SeoulUIFpsCounter is legacy cleanup only: the FPS
-- Counter feature was removed, but an old execute may
-- still have its pill on screen.
for _, helperName in ipairs({
	"SeoulUIScreenOverlay", "SeoulUIFpsCounter",
}) do
	local oldHelper = guiParent:FindFirstChild(helperName)
		or playerGui:FindFirstChild(helperName)
	if oldHelper then oldHelper:Destroy() end
end

-- ============================================================
-- Theme API (WindUI-style AddTheme / Gradient / SetTheme,
-- Seoul UI visual). Midnight Blue is the default and is
-- pixel-identical to the pre-theme palette. A custom theme
-- is partial: tokens it does not set inherit Midnight Blue,
-- and close relatives of a set token (hover, bright accent,
-- sheet, welcome/window gradients) are derived from it so a
-- two-color theme still looks coherent. Semantic colors
-- (destructive red, success green, warning yellow, unread
-- dot, black/white screen) are NOT theme tokens and never
-- change with SetTheme.
-- ============================================================
local SEOUL_DEFAULT_THEME = {
	Name = "Midnight Blue",
	Accent = Color3.fromHex("#5278C4"),
	AccentBright = Color3.fromHex("#7FA2E0"),
	Background = Color3.fromHex("#070C18"),
	Sidebar = Color3.fromHex("#0C162E"),
	Header = Color3.fromHex("#070C18"),
	Tab = Color3.fromHex("#101D3A"),
	WindowTop = Color3.fromHex("#1C3058"),
	WindowMid = Color3.fromHex("#0E1A34"),
	Panel = Color3.fromHex("#121F3B"),
	PanelTop = Color3.fromHex("#1A2B50"),
	SheetTop = Color3.fromHex("#223A6B"),
	Sheet = Color3.fromHex("#172A4E"),
	Deep = Color3.fromHex("#0B1429"),
	Element = Color3.fromHex("#243A68"),
	Button = Color3.fromHex("#243A68"),
	ButtonHover = Color3.fromHex("#31548F"),
	Outline = Color3.fromHex("#36527F"),
	OutlineBright = Color3.fromHex("#4A6CA6"),
	Text = Color3.fromHex("#FFFFFF"),
	TextSoft = Color3.fromHex("#E0E7F5"),
	Muted = Color3.fromHex("#A9BCDD"),
	Dim = Color3.fromHex("#8FA3C4"),
	Icon = Color3.fromHex("#A2B5D6"),
	Toggle = Color3.fromHex("#5278C4"),
	ToggleOff = Color3.fromHex("#2E4674"),
	TagTop = Color3.fromHex("#5B7FD0"),
	WelcomeTop = Color3.fromHex("#2A4474"),
	WelcomeMid = Color3.fromHex("#16264A"),
	WelcomeBottom = Color3.fromHex("#0E1A36"),
	AvatarTop = Color3.fromHex("#DCE9FF"),
	AvatarMid = Color3.fromHex("#7FA0D8"),
	NotifTitle = Color3.fromHex("#B9C8E8"),
	Subtitle = Color3.fromHex("#A4B4D4"),
	Black = Color3.fromHex("#060A14"),
}
-- Built-in alternative: richer deep navy with an electric
-- blue accent and a fine cyan edge. Still midnight blue,
-- just more alive; Midnight Blue above stays untouched.
local SEOUL_MIDNIGHT_THEME = {
	Name = "Seoul Midnight",
	Accent = Color3.fromHex("#3570E8"),
	AccentBright = Color3.fromHex("#45D8F2"),
	Background = Color3.fromHex("#050B1D"),
	Sidebar = Color3.fromHex("#0A1531"),
	Header = Color3.fromHex("#050B1D"),
	Tab = Color3.fromHex("#10204A"),
	WindowTop = Color3.fromHex("#18346E"),
	WindowMid = Color3.fromHex("#0C1C42"),
	Panel = Color3.fromHex("#101F45"),
	PanelTop = Color3.fromHex("#1A3066"),
	SheetTop = Color3.fromHex("#20407F"),
	Sheet = Color3.fromHex("#162E63"),
	Deep = Color3.fromHex("#091638"),
	Element = Color3.fromHex("#203A75"),
	Button = Color3.fromHex("#203A75"),
	ButtonHover = Color3.fromHex("#2E529E"),
	Outline = Color3.fromHex("#35579C"),
	OutlineBright = Color3.fromHex("#527FD1"),
	Text = Color3.fromHex("#FFFFFF"),
	TextSoft = Color3.fromHex("#E6EEFF"),
	Muted = Color3.fromHex("#B4C7EE"),
	Dim = Color3.fromHex("#9AB0DA"),
	Icon = Color3.fromHex("#B0C6F5"),
	Toggle = Color3.fromHex("#3570E8"),
	ToggleOff = Color3.fromHex("#2A447E"),
	TagTop = Color3.fromHex("#5E9BFF"),
	WelcomeTop = Color3.fromHex("#24509E"),
	WelcomeMid = Color3.fromHex("#14306B"),
	WelcomeBottom = Color3.fromHex("#0A1B42"),
	AvatarTop = Color3.fromHex("#EAF6FF"),
	AvatarMid = Color3.fromHex("#6FC7F2"),
	NotifTitle = Color3.fromHex("#C9D9FF"),
	Subtitle = Color3.fromHex("#B4C6EC"),
	Black = Color3.fromHex("#03071A"),
}
-- Built-in alternative: deep violet surfaces with a clear
-- violet accent. Pink is only a whisper in the brightest
-- edge/avatar tokens; semantic colors stay fixed.
local SEOUL_VIOLET_THEME = {
	Name = "Seoul Violet",
	Accent = Color3.fromHex("#7C3AED"),
	AccentBright = Color3.fromHex("#C99CFF"),
	Background = Color3.fromHex("#0D0718"),
	Sidebar = Color3.fromHex("#170D2B"),
	Header = Color3.fromHex("#0D0718"),
	Tab = Color3.fromHex("#21123D"),
	WindowTop = Color3.fromHex("#33205C"),
	WindowMid = Color3.fromHex("#1B1033"),
	Panel = Color3.fromHex("#1D1236"),
	PanelTop = Color3.fromHex("#2A1B4D"),
	SheetTop = Color3.fromHex("#3B2768"),
	Sheet = Color3.fromHex("#2B1C4F"),
	Deep = Color3.fromHex("#120A24"),
	Element = Color3.fromHex("#34215E"),
	Button = Color3.fromHex("#34215E"),
	ButtonHover = Color3.fromHex("#4A2F82"),
	Outline = Color3.fromHex("#5B4390"),
	OutlineBright = Color3.fromHex("#8266B8"),
	Text = Color3.fromHex("#FFFFFF"),
	TextSoft = Color3.fromHex("#F1EAFE"),
	Muted = Color3.fromHex("#CDBCEC"),
	Dim = Color3.fromHex("#B7A6DE"),
	Icon = Color3.fromHex("#C4AEEB"),
	Toggle = Color3.fromHex("#7C3AED"),
	ToggleOff = Color3.fromHex("#46306F"),
	TagTop = Color3.fromHex("#8B5CF6"),
	WelcomeTop = Color3.fromHex("#4C2A85"),
	WelcomeMid = Color3.fromHex("#2A1850"),
	WelcomeBottom = Color3.fromHex("#170D30"),
	AvatarTop = Color3.fromHex("#F6EFFF"),
	AvatarMid = Color3.fromHex("#D8B4FE"),
	NotifTitle = Color3.fromHex("#DDD0FA"),
	Subtitle = Color3.fromHex("#C9B8EA"),
	Black = Color3.fromHex("#07040F"),
}
-- Public token name -> live palette field used by builders.
local SEOUL_TOKEN_FIELD = {
	Accent = "accent", AccentBright = "accentBright",
	Background = "bg", Sidebar = "side", Header = "head",
	Tab = "tab", WindowTop = "windowTop",
	WindowMid = "windowMid", Panel = "panel",
	PanelTop = "panelTop", SheetTop = "sheetTop",
	Sheet = "sheet", Deep = "deep", Element = "element",
	Button = "button", ButtonHover = "hover",
	Outline = "border", OutlineBright = "outlineBright",
	Text = "text", TextSoft = "textSoft", Muted = "muted",
	Dim = "dim", Icon = "icon", Toggle = "toggle",
	ToggleOff = "toggleOff", TagTop = "tagTop",
	WelcomeTop = "welcomeTop", WelcomeMid = "welcomeMid",
	WelcomeBottom = "welcomeBottom",
	AvatarTop = "avatarTop", AvatarMid = "avatarMid",
	NotifTitle = "notifTitle", Subtitle = "subtitle",
	Black = "black",
}
-- Live palette: builders read C.* at build/handler time, and
-- SetTheme mutates these fields in place, so hover/focus/
-- open handlers always use the active theme, never a stale
-- captured color. panel2/accent2 are legacy aliases kept in
-- sync for existing builders.
local C = {}
for token, field in pairs(SEOUL_TOKEN_FIELD) do
	C[field] = SEOUL_DEFAULT_THEME[token]
end
C.panel2 = C.element
C.accent2 = C.accent
local seoulThemes = {
	["Midnight Blue"] = SEOUL_DEFAULT_THEME,
	["Seoul Midnight"] = SEOUL_MIDNIGHT_THEME,
	["Seoul Violet"] = SEOUL_VIOLET_THEME,
}
local seoulThemeOrder = {
	"Midnight Blue", "Seoul Midnight", "Seoul Violet",
}
local seoulCurrentTheme = "Midnight Blue"
local seoulActiveTheme = SEOUL_DEFAULT_THEME
local seoulThemeListeners = {}
-- Every Color3 property assigned through mk() is registered
-- here; SetTheme translates its current value through the
-- old palette to the new one. Translating the CURRENT value
-- (not the build-time token) is what keeps state colors
-- correct: a focused field (AccentBright), a hovered button
-- (ButtonHover) or a selected row (Accent) follows the new
-- theme instead of snapping back to its build-time token.
-- Colors matching no old token (semantic red/green/yellow,
-- game thumbnails) are left untouched.
local seoulColorBindings = {}
local seoulGradientBindings = {}
local seoulAttrObjects = {}
local function seoulBindColor(obj, prop)
	table.insert(seoulColorBindings, { obj, prop })
end
local function seoulUnbindColor(obj, prop)
	for i = #seoulColorBindings, 1, -1 do
		local b = seoulColorBindings[i]
		if b[1] == obj and b[2] == prop then
			table.remove(seoulColorBindings, i)
		end
	end
end
local function seoulHex(color)
	return string.format("#%02X%02X%02X",
		math.floor(color.R * 255 + 0.5),
		math.floor(color.G * 255 + 0.5),
		math.floor(color.B * 255 + 0.5))
end
local function seoulParseColor(value)
	if typeof(value) ~= "string" and typeof(value) ~= "table"
		and typeof(value) ~= "nil" then
		-- A Color3 (checked by shape to keep the analyzer
		-- free of unknown-type noise without Roblox defs).
		local ok = pcall(function()
			return value.R + value.G + value.B
		end)
		if ok then return value end
		return nil
	end
	if typeof(value) == "string" then
		local ok, color = pcall(Color3.fromHex, value)
		if ok then return color end
	end
	if typeof(value) == "table" and value.__seoulGradient then
		return value.First
	end
	return nil
end
local function seoulLighten(color, amount)
	return color:Lerp(Color3.new(1, 1, 1), amount)
end
-- Resolve a partial custom theme against Midnight Blue,
-- deriving close relatives of explicitly set tokens.
local function seoulResolveTheme(def)
	local theme = {}
	for token in pairs(SEOUL_TOKEN_FIELD) do
		theme[token] = SEOUL_DEFAULT_THEME[token]
	end
	local set = {}
	for key in pairs(def) do
		if key ~= "Name" and not SEOUL_TOKEN_FIELD[key] then
			warn("[Seoul UI] AddTheme: unknown token \""
				.. tostring(key) .. "\" ignored")
		end
	end
	for token in pairs(SEOUL_TOKEN_FIELD) do
		if def[token] ~= nil then
			local color = seoulParseColor(def[token])
			if color then
				theme[token] = color
				set[token] = true
			else
				warn("[Seoul UI] AddTheme: token \"" .. token
					.. "\" needs a Color3 or \"#RRGGBB\""
					.. " string, keeping Midnight Blue value")
			end
		end
	end
	-- Accent gradient: first stop is the accent, last stop
	-- feeds the bright accent unless set explicitly.
	if typeof(def.Accent) == "table"
		and def.Accent.__seoulGradient then
		theme.AccentGradient = def.Accent
		if def.Accent.Last and not set.AccentBright then
			theme.AccentBright = def.Accent.Last
			set.AccentBright = true
		end
	end
	local function derive(token, source, amount)
		if not set[token] and set[source] then
			theme[token] = seoulLighten(theme[source], amount)
		end
	end
	derive("AccentBright", "Accent", 0.22)
	derive("TagTop", "Accent", 0.14)
	derive("AvatarMid", "Accent", 0.35)
	derive("AvatarTop", "Accent", 0.75)
	if not set.Toggle and set.Accent then
		theme.Toggle = theme.Accent
	end
	derive("ButtonHover", "Button", 0.16)
	derive("ToggleOff", "Element", 0.10)
	derive("PanelTop", "Panel", 0.10)
	derive("Sheet", "Panel", 0.16)
	derive("SheetTop", "Element", 0.06)
	derive("WelcomeMid", "Panel", 0.14)
	derive("WelcomeBottom", "Background", 0.08)
	derive("WelcomeTop", "Element", 0.14)
	derive("WindowMid", "Sidebar", 0.08)
	derive("WindowTop", "Element", 0.05)
	derive("Tab", "Sidebar", 0.07)
	derive("Deep", "Background", 0.06)
	derive("OutlineBright", "Outline", 0.20)
	derive("Icon", "Muted", 0.05)
	derive("NotifTitle", "Muted", 0.25)
	derive("Subtitle", "Muted", 0.08)
	if not set.Dim and set.Muted then
		theme.Dim = theme.Muted:Lerp(theme.Background, 0.25)
	end
	if not set.TextSoft and set.Text then
		theme.TextSoft = theme.Text:Lerp(theme.Muted, 0.15)
	end
	if not set.Header and set.Background then
		theme.Header = theme.Background
	end
	theme.Name = def.Name
	return theme
end
local function seoulApplyTheme(theme)
	-- Old palette snapshot for value translation.
	local oldByHex = {}
	for token, field in pairs(SEOUL_TOKEN_FIELD) do
		oldByHex[seoulHex(C[field])] = theme[token]
	end
	for token, field in pairs(SEOUL_TOKEN_FIELD) do
		C[field] = theme[token]
	end
	C.panel2 = C.element
	C.accent2 = C.accent
	seoulCurrentTheme = theme.Name
	seoulActiveTheme = theme
	for _, listener in ipairs(seoulThemeListeners) do
		local ok, err = pcall(listener, theme.Name, theme)
		if not ok then
			warn("[Seoul UI] OnThemeChanged error: "
				.. tostring(err))
		end
	end
	local alive = {}
	for _, binding in ipairs(seoulColorBindings) do
		local obj, prop = binding[1], binding[2]
		local ok = pcall(function()
			local current = obj[prop]
			if seoulParseColor(current) then
				local mapped = oldByHex[seoulHex(current)]
				if mapped then obj[prop] = mapped end
			end
		end)
		if ok and obj.Parent ~= nil then
			table.insert(alive, binding)
		end
	end
	seoulColorBindings = alive
	local aliveGradients = {}
	for _, grad in ipairs(seoulGradientBindings) do
		local ok = pcall(function()
			local stops = {}
			for _, kp in ipairs(grad.Color.Keypoints) do
				local mapped = oldByHex[seoulHex(kp.Value)]
					or kp.Value
				table.insert(stops,
					ColorSequenceKeypoint.new(kp.Time, mapped))
			end
			grad.Color = ColorSequence.new(stops)
		end)
		if ok and grad.Parent ~= nil then
			table.insert(aliveGradients, grad)
		end
	end
	seoulGradientBindings = aliveGradients
	for obj in pairs(seoulAttrObjects) do
		local ok = pcall(function()
			for _, attr in ipairs({
				"SeoulBaseColor", "SeoulHoverColor",
				"SeoulBaseStrokeColor",
				"SeoulHoverStrokeColor",
				"SeoulBaseTextColor",
			}) do
				local value = obj:GetAttribute(attr)
				if typeof(value) == "string" then
					local mapped = oldByHex[string.upper(value)]
					if mapped then
						obj:SetAttribute(attr, seoulHex(mapped))
					end
				end
			end
		end)
		if not ok or obj.Parent == nil then
			seoulAttrObjects[obj] = nil
		end
	end
end
function SeoulAddTheme(def)
	if typeof(def) ~= "table"
		or typeof(def.Name) ~= "string" or def.Name == "" then
		warn("[Seoul UI] AddTheme needs a Name")
		return false
	end
	if not seoulThemes[def.Name] then
		table.insert(seoulThemeOrder, def.Name)
	end
	seoulThemes[def.Name] = seoulResolveTheme(def)
	return true
end
function SeoulSetTheme(name)
	if typeof(name) == "table" then
		-- Partial custom theme table: register/update it
		-- first (an unnamed table becomes "Custom"), then
		-- apply it. Re-registering an already-known name
		-- refreshes it, so the table's values always win.
		local def = {}
		for k, v in pairs(name) do def[k] = v end
		if typeof(def.Name) ~= "string" or def.Name == "" then
			def.Name = "Custom"
		end
		SeoulAddTheme(def)
		name = def.Name
	end
	local theme = seoulThemes[name]
	if not theme then
		warn("[Seoul UI] Unknown theme: " .. tostring(name))
		return false
	end
	seoulApplyTheme(theme)
	return true
end
function SeoulGetTheme()
	local tokens = {}
	for token in pairs(SEOUL_TOKEN_FIELD) do
		tokens[token] = seoulActiveTheme[token]
	end
	if seoulActiveTheme.AccentGradient then
		tokens.AccentGradient = seoulActiveTheme.AccentGradient
	end
	return seoulCurrentTheme, tokens
end
function SeoulRemoveTheme(name)
	if name == "Midnight Blue" or name == "Seoul Midnight"
		or name == "Seoul Violet" then
		warn("[Seoul UI] Built-in theme cannot be removed: "
			.. tostring(name))
		return false
	end
	if name == seoulCurrentTheme then
		warn("[Seoul UI] Cannot remove the active theme: "
			.. tostring(name))
		return false
	end
	if not seoulThemes[name] then
		warn("[Seoul UI] Unknown theme: " .. tostring(name))
		return false
	end
	seoulThemes[name] = nil
	for i, existing in ipairs(seoulThemeOrder) do
		if existing == name then
			table.remove(seoulThemeOrder, i)
			break
		end
	end
	return true
end
-- Register a listener called as fn(themeName, tokens) after
-- every successful SetTheme. Returns an unsubscribe function.
function SeoulOnThemeChanged(fn)
	if typeof(fn) ~= "function" then
		warn("[Seoul UI] OnThemeChanged needs a function")
		return function() end
	end
	table.insert(seoulThemeListeners, fn)
	return function()
		for i, listener in ipairs(seoulThemeListeners) do
			if listener == fn then
				table.remove(seoulThemeListeners, i)
				break
			end
		end
	end
end
function SeoulGetThemes()
	local names = {}
	for _, name in ipairs(seoulThemeOrder) do
		table.insert(names, name)
	end
	return names
end
-- WindUI-style gradient value for Accent:
-- SeoulUI:Gradient({ ["0"] = { Color = ..., Transparency = 0 },
--   ["100"] = { Color = ..., Transparency = 0 } },
--   { Rotation = 45 })
function SeoulGradient(stops, opts)
	local parsed = {}
	for key, stop in pairs(stops or {}) do
		local at = tonumber(key)
		local color = typeof(stop) == "table"
			and seoulParseColor(stop.Color)
			or seoulParseColor(stop)
		if at and color then
			table.insert(parsed, { at = at / 100, color = color })
		end
	end
	table.sort(parsed, function(a, b) return a.at < b.at end)
	if #parsed == 0 then return nil end
	return {
		__seoulGradient = true,
		First = parsed[1].color,
		Last = parsed[#parsed].color,
		Rotation = (opts and opts.Rotation) or 0,
		Stops = parsed,
	}
end
local FONT = Enum.Font.Gotham
local FONTB = Enum.Font.GothamBold
local FONTM = Enum.Font.GothamMedium
-- Roblox's built-in monospace font, used by the Code
-- Element so indentation lines up like real code.
local FONTCODE = Enum.Font.Code

-- Auto-hide scrollbars: every ScrollingFrame made
-- through mk() registers here once. The thumb shows
-- ONLY while actually scrolling (CanvasPosition really
-- moving, wheel over the frame, drag/touch, or a press
-- on the scrollbar edge) and fades out ~2s after the
-- scrolling stops. Hovering or resting the mouse over
-- the page never shows it and never holds it: there is
-- deliberately no MouseEnter activity. Only
-- transparency is
-- animated, never ScrollBarThickness, so layout,
-- canvas and clipping never shift. The Section bar's
-- custom thumb joins the same registry through
-- seoulAttachScrollbarThumb. One coalesced timer
-- thread per frame (deadline-based, no polling loop
-- left running), and Destroying disconnects every
-- connection the entry owns; the central input
-- connections disconnect when the last frame dies.
local SEOUL_SCROLLBAR_IDLE = 2
local seoulScrollbarEntries = {}
local seoulScrollbarCentral = {}
local function seoulScrollbarFade(entry)
	entry.State = "hidden"
	if entry.Tween then entry.Tween:Cancel() end
	local fadeTween = TweenService:Create(entry.Obj,
		TweenInfo.new(0.3, Enum.EasingStyle.Quad,
			Enum.EasingDirection.Out),
		{ ScrollBarImageTransparency = 1 })
	entry.Tween = fadeTween
	fadeTween:Play()
	if entry.Thumb and not entry.Thumb.Parent then
		entry.Thumb = nil
	end
	if entry.Thumb then
		if entry.ThumbTween then
			entry.ThumbTween:Cancel()
		end
		local thumbFade = TweenService:Create(
			entry.Thumb,
			TweenInfo.new(0.3, Enum.EasingStyle.Quad,
				Enum.EasingDirection.Out),
			{ BackgroundTransparency = 1 })
		entry.ThumbTween = thumbFade
		thumbFade:Play()
	end
end
local function seoulScrollbarShow(entry)
	if entry.Destroyed then return end
	entry.Deadline = os.clock() + SEOUL_SCROLLBAR_IDLE
	if entry.State ~= "shown" then
		entry.State = "shown"
		if entry.Tween then entry.Tween:Cancel() end
		local showTween = TweenService:Create(
			entry.Obj, TweenInfo.new(0.15),
			{ ScrollBarImageTransparency =
				entry.Resting })
		entry.Tween = showTween
		showTween:Play()
		if entry.Thumb and not entry.Thumb.Parent then
			entry.Thumb = nil
		end
		if entry.Thumb then
			if entry.ThumbTween then
				entry.ThumbTween:Cancel()
			end
			local thumbShow = TweenService:Create(
				entry.Thumb, TweenInfo.new(0.15),
				{ BackgroundTransparency =
					entry.ThumbResting })
			entry.ThumbTween = thumbShow
			thumbShow:Play()
		end
	end
	if not entry.TimerArmed then
		entry.TimerArmed = true
		task.spawn(function()
			while not entry.Destroyed do
				local waitFor = entry.Deadline
					- os.clock()
				if waitFor <= 0
					and not entry.Pressed then
					break
				end
				task.wait(math.min(
					math.max(waitFor, 0.05), 0.25))
			end
			entry.TimerArmed = false
			if not entry.Destroyed
				and entry.State == "shown"
				and not entry.Pressed
				and os.clock() >= entry.Deadline then
				seoulScrollbarFade(entry)
			end
		end)
	end
end
local function seoulScrollbarIsShown(scrollObj)
	local node = scrollObj
	while node do
		if node:IsA("GuiObject")
			and not node.Visible then
			return false
		end
		if node:IsA("ScreenGui")
			and not node.Enabled then
			return false
		end
		node = node.Parent
	end
	return true
end
local function seoulScrollbarPointerActivity(input,
	pressed)
	local pointer = input.Position
	for scrollObj, entry in pairs(
		seoulScrollbarEntries) do
		if not entry.Destroyed
			and seoulScrollbarIsShown(scrollObj) then
			local absPos = scrollObj.AbsolutePosition
			local absSize = scrollObj.AbsoluteSize
			local inside = pointer.X >= absPos.X
				and pointer.X
					<= absPos.X + absSize.X
				and pointer.Y >= absPos.Y
				and pointer.Y
					<= absPos.Y + absSize.Y
			if inside then
				if pressed then
					-- A press only counts on the
					-- scrollbar edge itself (right
					-- strip for Y, bottom for X).
					-- Clicking controls in the page
					-- must not summon or hold the
					-- bar; a drag-scroll still shows
					-- it through CanvasPosition.
					local dir = scrollObj.ScrollingDirection
					local onEdge = false
					if dir == Enum.ScrollingDirection.Y
						or dir == Enum.ScrollingDirection.XY then
						onEdge = pointer.X
							>= absPos.X + absSize.X - 18
					end
					if dir == Enum.ScrollingDirection.X
						or dir == Enum.ScrollingDirection.XY then
						onEdge = onEdge or pointer.Y
							>= absPos.Y + absSize.Y - 18
					end
					if onEdge then
						entry.Pressed = true
						seoulScrollbarShow(entry)
					end
				else
					-- Wheel over the frame.
					seoulScrollbarShow(entry)
				end
			end
		end
	end
end
local function seoulScrollbarEnsureCentral()
	if #seoulScrollbarCentral > 0 then return end
	table.insert(seoulScrollbarCentral,
		UIS.InputBegan:Connect(function(input)
			if input.UserInputType
					== Enum.UserInputType
						.MouseButton1
				or input.UserInputType
					== Enum.UserInputType.Touch then
				seoulScrollbarPointerActivity(input,
					true)
			end
		end))
	table.insert(seoulScrollbarCentral,
		UIS.InputEnded:Connect(function(input)
			if input.UserInputType
					== Enum.UserInputType
						.MouseButton1
				or input.UserInputType
					== Enum.UserInputType.Touch then
				for _, entry in pairs(
					seoulScrollbarEntries) do
					if entry.Pressed then
						entry.Pressed = false
						seoulScrollbarShow(entry)
					end
				end
			end
		end))
	-- A press released outside the window never sends
	-- InputEnded; focus loss clears it so the bar can
	-- never be held forever by a stuck Pressed flag.
	table.insert(seoulScrollbarCentral,
		UIS.WindowFocusReleased:Connect(function()
			for _, entry in pairs(
				seoulScrollbarEntries) do
				if entry.Pressed then
					entry.Pressed = false
					seoulScrollbarShow(entry)
				end
			end
		end))
	table.insert(seoulScrollbarCentral,
		UIS.InputChanged:Connect(function(input)
			if input.UserInputType
				== Enum.UserInputType.MouseWheel then
				seoulScrollbarPointerActivity(input)
			end
		end))
end
local function seoulScrollbarCleanup(entry)
	if entry.Destroyed then return end
	entry.Destroyed = true
	seoulScrollbarEntries[entry.Obj] = nil
	if entry.Tween then
		entry.Tween:Cancel()
		entry.Tween = nil
	end
	if entry.ThumbTween then
		entry.ThumbTween:Cancel()
		entry.ThumbTween = nil
	end
	for _, conn in ipairs(entry.Connections) do
		conn:Disconnect()
	end
	entry.Connections = {}
	if next(seoulScrollbarEntries) == nil then
		for _, conn in ipairs(
			seoulScrollbarCentral) do
			conn:Disconnect()
		end
		seoulScrollbarCentral = {}
	end
end
local function seoulRegisterScrollbar(scrollObj)
	if seoulScrollbarEntries[scrollObj] then return end
	scrollObj.ScrollBarThickness = 3
	scrollObj.ScrollBarImageColor3 = C.accent
	scrollObj.ScrollBarImageTransparency = 0.2
	local entry = {
		Obj = scrollObj,
		Resting = 0.2,
		LastCanvas = scrollObj.CanvasPosition,
		Thumb = nil, ThumbResting = 0.2,
		State = "shown", Deadline = 0,
		TimerArmed = false, Destroyed = false,
		Pressed = false,
		Tween = nil, ThumbTween = nil,
		Connections = {},
	}
	seoulScrollbarEntries[scrollObj] = entry
	seoulScrollbarEnsureCentral()
	local function onActivity()
		seoulScrollbarShow(entry)
	end
	-- Real movement only: layout refits that rewrite
	-- the same CanvasPosition (Tracker refresh, canvas
	-- refit on the Preview page) must not keep
	-- resetting the idle deadline.
	table.insert(entry.Connections, scrollObj
		:GetPropertyChangedSignal("CanvasPosition")
		:Connect(function()
			local pos = scrollObj.CanvasPosition
			if (pos - entry.LastCanvas).Magnitude > 0.5 then
				entry.LastCanvas = pos
				onActivity()
			end
		end))
	-- Becoming visible shows the bar briefly for
	-- discoverability, but only from hidden: repeated
	-- Visible toggles never extend a shown bar.
	table.insert(entry.Connections, scrollObj
		:GetPropertyChangedSignal("Visible")
		:Connect(function()
			if scrollObj.Visible
				and entry.State ~= "shown" then
				onActivity()
			end
		end))
	-- Opening an ancestor (Settings panel,
	-- Notifications sheet, Dropdown container)
	-- shows the bar briefly again.
	local ancestor = scrollObj.Parent
	while ancestor do
		if ancestor:IsA("GuiObject") then
			local watched = ancestor
			table.insert(entry.Connections, watched
				:GetPropertyChangedSignal("Visible")
				:Connect(function()
					if watched.Visible
						and entry.State ~= "shown"
						and seoulScrollbarIsShown(
							scrollObj) then
						onActivity()
					end
				end))
		end
		ancestor = ancestor.Parent
	end
	table.insert(entry.Connections,
		scrollObj.Destroying:Connect(function()
			seoulScrollbarCleanup(entry)
		end))
	-- Visible briefly on creation so scrollability is
	-- discoverable, then the idle fade takes over.
	seoulScrollbarShow(entry)
end
-- Custom thumbs (Section bar) fade with their frame.
local function seoulAttachScrollbarThumb(scrollObj,
	thumbObj)
	seoulRegisterScrollbar(scrollObj)
	local entry = seoulScrollbarEntries[scrollObj]
	if not entry then return end
	entry.Thumb = thumbObj
	entry.ThumbResting = thumbObj.BackgroundTransparency
	seoulScrollbarShow(entry)
end

local function mk(class, parent, props): any
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do o[k] = v end
	o.Parent = parent
	-- Theme binding: recolored live by SetTheme.
	for k, v in pairs(props or {}) do
		if seoulParseColor(v) then seoulBindColor(o, k) end
	end
	if class == "ScrollingFrame" then
		seoulRegisterScrollbar(o)
	end
	return o
end

local function corner(parent, r): any
	-- Reuse an existing UICorner instead of stacking a
	-- second one: Roblox may honor the first modifier,
	-- which made a radius-0 element root stay sharp even
	-- after a later corner(root, 18) call.
	local existing = parent:FindFirstChildOfClass("UICorner")
	if existing then
		existing.CornerRadius = UDim.new(0, r)
		return existing
	end
	return mk("UICorner", parent, { CornerRadius = UDim.new(0, r) })
end

local function stroke(parent, color, thickness, transparency): any
	return mk("UIStroke", parent, {
		Color = color or C.border,
		Thickness = thickness or 1,
		Transparency = transparency == nil and 0.05
			or transparency,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

local function gradient(parent, c1, c2, rot, c3): any
	-- UIGradient multiplies the base color, so the base must be white
	-- for the gradient colors to render as-is (not turn black)
	-- The white base must stay white under any theme, so it
	-- is unbound from theme recoloring.
	seoulUnbindColor(parent, "BackgroundColor3")
	parent.BackgroundColor3 = Color3.new(1, 1, 1)
	local seq = c3 and ColorSequence.new({
		ColorSequenceKeypoint.new(0, c1),
		ColorSequenceKeypoint.new(0.55, c2),
		ColorSequenceKeypoint.new(1, c3),
	}) or ColorSequence.new(c1, c2)
	local grad = mk("UIGradient", parent, {
		Color = seq,
		Rotation = rot or 0,
	})
	table.insert(seoulGradientBindings, grad)
	return grad
end

local function frame(parent, x, y, w, h, color, r): any
	local f = mk("Frame", parent, {
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
	})
	if r then corner(f, r) end
	return f
end

local function label(parent, text, x, y, w, h, size, font, color, align): any
	return mk("TextLabel", parent, {
		Text = text,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		BackgroundTransparency = 1,
		TextSize = size,
		Font = font or FONT,
		TextColor3 = color or C.text,
		TextXAlignment = align or Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
	})
end

-- Central hover gate: while a Popup is showing, every
-- hover outside the Popup is switched off. Registering
-- through seoulHover (instead of raw MouseEnter/Leave)
-- lets the gate clear a hover that was already active
-- when the Popup opened (e.g. Server Hop behind the
-- dim) and restore it when the last Popup closes.
-- Objects with the SeoulHoverExempt attribute (Popup
-- buttons, the minimize launcher) keep their hover.
local seoulHoverBlocked = false
local seoulHoverBlockSources = {}
local seoulHoverEntries = {}
local function seoulHover(obj, onEnter, onLeave)
	local entry = {
		Obj = obj, Enter = onEnter, Leave = onLeave,
		Hovered = false, Applied = false,
	}
	table.insert(seoulHoverEntries, entry)
	obj.MouseEnter:Connect(function()
		entry.Hovered = true
		if seoulHoverBlocked
			and obj:GetAttribute("SeoulHoverExempt") ~= true then
			return
		end
		entry.Applied = true
		onEnter()
	end)
	obj.MouseLeave:Connect(function()
		entry.Hovered = false
		if entry.Applied then
			entry.Applied = false
			onLeave()
		end
	end)
end
local function seoulSetHoverBlocked(blocked, source)
	-- Popup and the Colorpicker modal can overlap in
	-- either order; hover stays blocked until every
	-- modal source has released it.
	source = source or "Popup"
	if blocked then
		seoulHoverBlockSources[source] = true
	else
		seoulHoverBlockSources[source] = nil
	end
	local nextBlocked = next(seoulHoverBlockSources) ~= nil
	if seoulHoverBlocked == nextBlocked then return end
	seoulHoverBlocked = nextBlocked
	blocked = nextBlocked
	for i = #seoulHoverEntries, 1, -1 do
		local entry = seoulHoverEntries[i]
		if entry.Obj.Parent == nil then
			table.remove(seoulHoverEntries, i)
		elseif entry.Obj:GetAttribute("SeoulHoverExempt") ~= true then
			if blocked and entry.Applied then
				entry.Applied = false
				entry.Leave()
			elseif not blocked and entry.Hovered
				and not entry.Applied then
				entry.Applied = true
				entry.Enter()
			end
		end
	end
end

local function button(parent, text, x, y, w, h, size): any
	local b = mk("TextButton", parent, {
		Text = text,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = C.button,
		BorderSizePixel = 0,
		TextSize = size or 13,
		Font = FONTM,
		TextColor3 = C.text,
		AutoButtonColor = false,
	})
	corner(b, 10)
	stroke(b)
	seoulAttrObjects[b] = true
	-- One interaction language for every button()-built
	-- control (Dropdown field/rows, Segmented pills,
	-- Keybind, Colorpicker, Paragraph, Popup/Dialog,
	-- Home/Settings buttons): hover lifts the fill and
	-- brightens the outline, press lifts one step more,
	-- release/leave settles back. Colors come from the
	-- SeoulBase/SeoulHover attributes when the caller set
	-- them, so variants, locked (base == hover: no lift,
	-- no press) and close/Cancel red keep their meaning.
	-- Nothing moves: only colors tween, 0.15s in and out.
	local hovered, pressed = false, false
	local restingStroke, restingStrokeT = nil, nil
	local function baseColor()
		local hex = b:GetAttribute("SeoulBaseColor")
		return hex and Color3.fromHex(hex) or C.button
	end
	local function hoverColor()
		local hex = b:GetAttribute("SeoulHoverColor")
		return hex and Color3.fromHex(hex) or C.hover
	end
	local function settle()
		local target = pressed
			and hoverColor():Lerp(Color3.new(1, 1, 1), 0.10)
			or hovered and hoverColor() or baseColor()
		TweenService:Create(b, TweenInfo.new(0.12), {
			BackgroundColor3 = target,
		}):Play()
	end
	seoulHover(b, function()
		hovered = true
		local edgeObj = b:FindFirstChildOfClass("UIStroke")
		if edgeObj and restingStroke == nil then
			restingStroke = edgeObj.Color
			restingStrokeT = edgeObj.Transparency
		end
		settle()
		local hoverStroke =
			b:GetAttribute("SeoulHoverStrokeColor")
		if edgeObj then
			TweenService:Create(edgeObj,
				TweenInfo.new(0.15), {
					Color = hoverStroke
						and Color3.fromHex(hoverStroke)
						or C.outlineBright,
					Transparency = 0,
				}):Play()
		end
		local hoverText =
			b:GetAttribute("SeoulHoverTextColor")
		if hoverText then
			TweenService:Create(b, TweenInfo.new(0.15), {
				TextColor3 = Color3.fromHex(hoverText),
			}):Play()
		end
	end, function()
		hovered, pressed = false, false
		settle()
		local baseStroke =
			b:GetAttribute("SeoulBaseStrokeColor")
		local edgeObj = b:FindFirstChildOfClass("UIStroke")
		if edgeObj then
			TweenService:Create(edgeObj,
				TweenInfo.new(0.15), {
					Color = baseStroke
						and Color3.fromHex(baseStroke)
						or restingStroke or C.border,
					Transparency = baseStroke
						and (b:GetAttribute(
							"SeoulBaseStrokeTransparency")
							or 0.05)
						or restingStrokeT or 0.05,
				}):Play()
		end
		restingStroke, restingStrokeT = nil, nil
		local baseText =
			b:GetAttribute("SeoulBaseTextColor")
		if baseText then
			TweenService:Create(b, TweenInfo.new(0.15), {
				TextColor3 = Color3.fromHex(baseText),
			}):Play()
		end
	end)
	b.InputBegan:Connect(function(input)
		if input.UserInputType
			~= Enum.UserInputType.MouseButton1
			and input.UserInputType
				~= Enum.UserInputType.Touch then
			return
		end
		if seoulHoverBlocked
			and b:GetAttribute("SeoulHoverExempt") ~= true then
			return
		end
		-- Locked controls set base == hover; pressing
		-- them must not pretend they responded.
		if seoulHex(baseColor()) == seoulHex(hoverColor()) then
			return
		end
		pressed = true
		settle()
	end)
	b.InputEnded:Connect(function(input)
		if input.UserInputType
			~= Enum.UserInputType.MouseButton1
			and input.UserInputType
				~= Enum.UserInputType.Touch then
			return
		end
		if pressed then
			pressed = false
			settle()
		end
	end)
	return b
end

-- Lucide icons (ImageLabel) with a simple shape fallback
local Lucide = nil
-- Load icons in a side thread with a hard wait cap so a slow
-- or hanging HttpGet can never block the whole UI.
local lucideDone = false
task.spawn(function()
	pcall(function()
		local chunk = loadstring(game:HttpGet("https://github.com/latte-soft/lucide-roblox/releases/latest/download/lucide-roblox.luau"))
		if chunk then
			Lucide = chunk()
		end
	end)
	lucideDone = true
end)
local lucideWait = 0
while not lucideDone and lucideWait < 3 do
	task.wait(0.1)
	lucideWait += 0.1
end

local function icon(parent, name, x, y, size, color): any
	local asset = nil
	if Lucide and Lucide.GetAsset then
		local ok, res = pcall(function() return Lucide.GetAsset(name, 48) end)
		if ok then asset = res end
	end
	if asset and asset.Url then
		return mk("ImageLabel", parent, {
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(size, size),
			BackgroundTransparency = 1,
			Image = asset.Url,
			ImageRectOffset = asset.ImageRectOffset,
			ImageRectSize = asset.ImageRectSize,
			ImageColor3 = color or C.muted,
			ScaleType = Enum.ScaleType.Fit,
		})
	end
	-- Fallback: rounded box + first letter, so something always shows
	local f = frame(parent, x, y, size, size, C.panel2, math.max(3, math.floor(size / 4)))
	label(f, string.upper(string.sub(name, 1, 1)), 0, 0, size, size, math.floor(size * 0.55), FONTB, color or C.muted, Enum.TextXAlignment.Center)
	return f
end

-- Close/clear hover convention: EVERY X, close, clear, or
-- dismiss icon button uses this helper. Hover is the same
-- soft semantic red circle (never a theme token) with a
-- white glyph; leaving restores the caller's icon color.
-- Registration goes through seoulHover, so the Popup /
-- Colorpicker hover gate still applies unless the button
-- itself is explicitly SeoulHoverExempt (modal controls).
local SEOUL_CLOSE_HOVER_COLOR = Color3.fromHex("#9A3A4A")
local function seoulCloseCircle(parent, x, y, diameter, zIndex)
	local circle = frame(parent, x, y, diameter, diameter,
		SEOUL_CLOSE_HOVER_COLOR, diameter / 2)
	circle.BackgroundTransparency = 1
	if zIndex then circle.ZIndex = zIndex end
	return circle
end
local function seoulTweenIconColor(iconObj, color)
	if not iconObj then return end
	if iconObj:IsA("ImageLabel") then
		TweenService:Create(iconObj, TweenInfo.new(0.15),
			{ ImageColor3 = color }):Play()
	else
		local glyph = iconObj:FindFirstChildOfClass("TextLabel")
		if glyph then
			TweenService:Create(glyph, TweenInfo.new(0.15),
				{ TextColor3 = color }):Play()
		end
	end
end
local function seoulCloseHover(obj, circle, iconObj,
	baseIconColor, canHover)
	obj:SetAttribute("SeoulCloseHover", true)
	seoulHover(obj, function()
		if canHover and not canHover() then return end
		TweenService:Create(circle, TweenInfo.new(0.15),
			{ BackgroundTransparency = 0 }):Play()
		seoulTweenIconColor(iconObj, Color3.new(1, 1, 1))
	end, function()
		TweenService:Create(circle, TweenInfo.new(0.15),
			{ BackgroundTransparency = 1 }):Play()
		local color = typeof(baseIconColor) == "function"
			and baseIconColor() or baseIconColor
		seoulTweenIconColor(iconObj, color or C.icon)
	end)
end
-- Text-button form (e.g. a dropdown header "X"): the
-- generic button() hover reads these attributes, so the
-- same red/white close language applies without changing
-- the button's existing size, shape, or click behavior.
local SEOUL_CLOSE_HOVER_STROKE = Color3.fromHex("#C45A6E")
-- Marks a text button as close/Cancel: soft-red hover
-- background + red stroke + white text ONLY while
-- hovered. Resting background/stroke/text stay exactly
-- as the caller set them (base attrs captured here).
local function seoulCloseTextButtonHover(obj)
	obj:SetAttribute("SeoulCloseHover", true)
	obj:SetAttribute("SeoulHoverColor",
		seoulHex(SEOUL_CLOSE_HOVER_COLOR))
	obj:SetAttribute("SeoulHoverStrokeColor",
		seoulHex(SEOUL_CLOSE_HOVER_STROKE))
	obj:SetAttribute("SeoulHoverTextColor", "#FFFFFF")
	if not obj:GetAttribute("SeoulBaseStrokeColor") then
		local edgeObj = obj:FindFirstChildOfClass("UIStroke")
		if edgeObj then
			obj:SetAttribute("SeoulBaseStrokeColor",
				seoulHex(edgeObj.Color))
			obj:SetAttribute(
				"SeoulBaseStrokeTransparency",
				edgeObj.Transparency)
		end
	end
	if not obj:GetAttribute("SeoulBaseTextColor") then
		obj:SetAttribute("SeoulBaseTextColor",
			seoulHex(obj.TextColor3))
	end
end
local function seoulIsCloseTitle(title)
	local text = string.lower(tostring(title or ""))
	return text == "cancel" or text == "dismiss"
		or text == "close"
end

-- Dropdown row marker: circle-check-big on the right when
-- selected, empty circle when not. Applies to every dropdown.

local function rowCheck(row, selected)
	row.BackgroundColor3 = selected and C.accent or C.panel2
	row:SetAttribute("SeoulBaseColor",
		selected and seoulHex(C.accent) or seoulHex(C.element))
	row:SetAttribute("SeoulHoverColor",
		selected and seoulHex(C.tagTop) or seoulHex(C.hover))
	for _, child in ipairs(row:GetChildren()) do
		if child.Name == "RowCheck" then child:Destroy() end
	end
	local size = 18
	local x = row.Size.X.Offset - size - 14
	local y = math.max(0, (row.Size.Y.Offset - size) / 2)
	local marker = icon(row,
		selected and "circle-check-big" or "circle", x, y, size,
		selected and C.text
			or C.dim)
	marker.Name = "RowCheck"
	marker.ZIndex = row.ZIndex + 1
end


-- ============================================================
-- ELEMENTS (separate category from the UI structure:
-- Window / Tab / Tab Section / Group). Toggle, Dropdown,
-- Slider, Button, Input, Keybind, Paragraph,
-- Colorpicker, Segmented, CardGrid, Pager, Tracker,
-- and Code live here.
-- ============================================================
-- Element foundation: Flag registry + SafeCallback, shared
-- by every value element (Dropdown, Toggle, later Slider/
-- Input). Flag is optional; without it an element is never
-- registered for config. A duplicate Flag warns and is NOT
-- registered, so it can never silently overwrite the first
-- element. Config Save/Load arrives with the Window stage;
-- this registry is the foundation it will read.
SeoulFlagRegistry = {}
-- Set once the bottom-right notification system exists;
-- SeoulToggle Validate failures are shown through it.
SeoulNotify = nil
-- Forward-declared: the honest clipboard helper is
-- defined with the UI structure below (it is shared by
-- Home copy buttons and the Code Element), but Code
-- buttons created here must capture the same local.
local seoulCopyText: (string) -> boolean = function(_text)
	return false
end
-- Set by the Window Settings (Auto Save); called after a
-- flagged element changes through user input or Load.
SeoulFlagChanged = nil
function SeoulSafeCallback(fn, ...)
	if not fn then return end
	local ok, err = pcall(fn, ...)
	if not ok then
		warn("[Seoul UI] Callback error: " .. tostring(err))
	end
end
function SeoulRegisterFlag(element)
	if typeof(element.Flag) ~= "string"
		or element.Flag == "" then
		element.Flag = nil
		return
	end
	local existing = SeoulFlagRegistry[element.Flag]
	if existing and existing ~= element then
		warn("[Seoul UI] Duplicate Flag \""
			.. element.Flag
			.. "\": second element is not registered")
		return
	end
	SeoulFlagRegistry[element.Flag] = element
end
function SeoulUnregisterFlag(element)
	if element.Flag
		and SeoulFlagRegistry[element.Flag] == element then
		SeoulFlagRegistry[element.Flag] = nil
	end
end

-- Shared Element helpers. Every formal Element uses the
-- same icon shapes (Lucide / rbxassetid / numeric asset),
-- locked feedback, focus stroke, variant colors, and
-- wrapped-text measurement, so controls cannot drift
-- apart between Tabs.
local function seoulElementIcon(parent, value, x, y, size, color)
	if value == nil then return nil end
	if typeof(value) == "number" then
		return mk("ImageLabel", parent, {
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(size, size),
			BackgroundTransparency = 1,
			Image = "rbxassetid://" .. tostring(math.floor(value)),
			ScaleType = Enum.ScaleType.Fit,
		})
	end
	if typeof(value) == "string"
		and string.sub(value, 1, 13) == "rbxassetid://" then
		return mk("ImageLabel", parent, {
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(size, size),
			BackgroundTransparency = 1,
			Image = value,
			ScaleType = Enum.ScaleType.Fit,
		})
	end
	return icon(parent, tostring(value), x, y, size, color)
end
local function seoulLockedToast(title)
	if SeoulNotify then
		SeoulSafeCallback(SeoulNotify,
			"\"" .. tostring(title or "Element")
				.. "\" is locked.", "warning")
	end
end
local function seoulFlagChanged(element)
	if SeoulFlagChanged then
		SeoulSafeCallback(SeoulFlagChanged, element)
	end
end
local function seoulWrapLines(text, width, charW)
	local chars = math.max(8, math.floor(width / charW))
	local lines = 0
	for part in string.gmatch(tostring(text or "") .. "\n",
		"(.-)\n") do
		lines += math.max(1, math.ceil(#part / chars))
	end
	return math.max(1, lines)
end
local function seoulFocusStroke(obj, focused)
	local edge = obj and obj:FindFirstChildOfClass("UIStroke")
	if edge then
		TweenService:Create(edge, TweenInfo.new(0.15), {
			Color = focused and C.accentBright or C.border,
			Transparency = focused and 0 or 0.05,
		}):Play()
	end
end
local function seoulVariantColors(variant)
	if variant == "Primary" then
		-- Hover lifts to TagTop, not AccentBright:
		-- in Seoul Midnight AccentBright is cyan and
		-- a whole cyan button breaks the palette.
		return C.accent, C.tagTop, C.accentBright, C.text
	elseif variant == "Tertiary" then
		return C.deep, C.element, C.border, C.textSoft
	elseif variant == "Destructive" then
		return Color3.fromHex("#7A2E3A"),
			SEOUL_CLOSE_HOVER_COLOR,
			Color3.fromHex("#C45A6E"), C.text
	end
	return C.button, C.hover, C.outlineBright, C.text
end
local function seoulElementRoot(elementConfig, height)
	local parent = elementConfig.Parent
	local rootX = elementConfig.Position
		and elementConfig.Position.X.Offset or 0
	local rootY = elementConfig.Position
		and elementConfig.Position.Y.Offset or 0
	local rootWidth = math.max(160, elementConfig.Width or 336)
	local root = frame(parent, rootX, rootY, rootWidth,
		height, C.panel, 0)
	root.BackgroundTransparency = 1
	root.Active = false
	root.ZIndex = elementConfig.ZIndex or 1
	return root, rootX, rootY, rootWidth
end

-- SeoulToggle: one builder for every toggle, WindUI-style
-- config (Title/Desc/Icon/Value/Flag/Locked/Validate/
-- Callback), Seoul Hub visual exactly: row 56, chip 36x36
-- at x18 y+10, Lucide icon 24, title 15 bold x66 y+8,
-- desc 13 muted x66 y+30, pill 42x22 right y+17, white
-- knob 16, divider between rows, whole row clickable,
-- 0.18 tween, hover on the chip. Compact = the Home
-- Hide Name/Profile variant: icon only (no text),
-- 88x32 background, icon 18, smaller 36x20 pill with
-- 14px knob, and an invisible hit area expanded to
-- 96x40 so the touch target stays comfortable on
-- Android even though the visible toggle shrank.
-- Semantics: create never fires Callback;
-- a user click fires it; Set(value, fireCallback) only
-- fires when asked; Lock blocks clicks, never Set;
-- Validate(nextValue) may refuse a user click with
-- return false, "reason" (pill unchanged, reason shown
-- via SeoulNotify); Set is never validated, so config
-- Load can always switch a toggle on.
function SeoulToggle(config)
	local parent = config.Parent
	local x = config.Position and config.Position.X.Offset or 0
	local y = config.Position and config.Position.Y.Offset or 0
	local compact = config.Compact == true
	local iconOnly = compact and config.IconOnly == true
	local width = config.Width or (compact and 88 or 336)
	local baseZ = config.ZIndex or 1
	local self = {
		Type = "Toggle", Title = config.Title,
		Desc = config.Desc, Icon = config.Icon,
		Value = config.Value == true,
		Flag = config.Flag, Flags = config.Flags,
		Locked = config.Locked == true,
	}
	local objects = {}
	self.Objects = objects
	local function track(obj, dx, dy)
		table.insert(objects, { obj, dy, dx })
		return obj
	end
	local divider, chip, rowIcon, titleLabel, descLabel
	if compact then
		if config.Icon then
			rowIcon = track(icon(parent, config.Icon,
				x + 12, y + 7, 18,
				C.icon), 12, 7)
		end
		if not iconOnly then
			titleLabel = track(label(parent,
				config.Title or "",
				x + 36, y, config.TitleWidth or 58, 32, 13,
				FONTM, C.textSoft), 36, 0)
		end
	else
		if config.Divider then
			divider = track(frame(parent, x + 18, y - 1,
				width - 36, 1,
				C.border, 0), 18, -1)
			divider.BackgroundTransparency = 0.15
		end
		local textX = 18
		if config.Icon then
			textX = 66
			chip = track(frame(parent, x + 18, y + 10,
				36, 36, C.element, 12),
				18, 10)
			stroke(chip)
			if tonumber(config.Icon) then
				rowIcon = track(mk("ImageLabel", parent, {
					Position = UDim2.fromOffset(x + 24, y + 16),
					Size = UDim2.fromOffset(24, 24),
					BackgroundTransparency = 1,
					Image = "rbxassetid://"
						.. tostring(config.Icon),
					ScaleType = Enum.ScaleType.Fit,
				}), 24, 16)
			else
				rowIcon = track(icon(parent, config.Icon,
					x + 24, y + 16, 24,
					C.icon), 24, 16)
			end
		end
		titleLabel = track(label(parent, config.Title or "",
			x + textX, y + (config.Desc and 7 or 18),
			config.TitleWidth or 240, 20, 15, FONTB,
			C.text), textX, config.Desc and 7 or 18)
		descLabel = track(label(parent, config.Desc or "",
			x + textX, y + 29, config.DescWidth or 250,
			18, 13, FONT, C.muted), textX, 29)
	end
	local pillW = compact and 36 or 42
	local pillH = compact and 20 or 22
	local knobSize = compact and 14 or 16
	local knobOnX = pillW - knobSize - 3
	local pillX = compact and (width - pillW - 12)
		or width - 60
	local pillY = compact and 6 or 17
	local offColor = config.OffColor
		or C.toggleOff
	local pill = track(frame(parent, x + pillX, y + pillY,
		pillW, pillH, self.Value and C.toggle or offColor,
		math.floor(pillH / 2)), pillX, pillY)
	local knob = frame(pill, self.Value and knobOnX or 3, 3,
		knobSize, knobSize, C.text,
		knobSize)
	knob.Name = "ToggleKnob"
	stroke(pill, C.outlineBright, 1, 0.15)
	-- Compact hit area is expanded 4px on every side
	-- (96x40 for the 88x32 visible toggle) so shrinking
	-- the visual never shrinks the Android touch target.
	local hit = track(mk("TextButton", parent, {
		Text = "",
		Position = compact and UDim2.fromOffset(x - 4, y - 4)
			or UDim2.fromOffset(x + 18, y),
		Size = compact and UDim2.fromOffset(width + 8, 40)
			or UDim2.fromOffset(width - 36, 56),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
	}), compact and -4 or 18, compact and -4 or 0)
	for _, entry in ipairs(objects) do
		entry[1].ZIndex = baseZ
	end
	knob.ZIndex = baseZ + 5
	self.Pill, self.Knob, self.Hit = pill, knob, hit
	self.IconObject, self.Chip = rowIcon, chip
	self.TitleLabel, self.DescLabel = titleLabel, descLabel
	local function render(animate)
		local on = self.Value
		local color = on and C.toggle
			or (config.OffColor or C.toggleOff)
		local ksx = pill.AbsoluteSize.X / pillW
		local knobPos = UDim2.fromOffset(
			(on and knobOnX or 3) * ksx,
			(pill.AbsoluteSize.Y - knob.AbsoluteSize.Y) / 2)
		if animate then
			TweenService:Create(pill, TweenInfo.new(0.18), {
				BackgroundColor3 = color,
			}):Play()
			TweenService:Create(knob, TweenInfo.new(0.18), {
				Position = knobPos,
			}):Play()
		else
			pill.BackgroundColor3 = color
			knob.Position = knobPos
		end
	end
	function self:Set(value, fireCallback)
		self.Value = value == true
		render(false)
		if fireCallback then
			SeoulSafeCallback(config.Callback, self.Value)
			if SeoulFlagChanged then
				SeoulSafeCallback(SeoulFlagChanged, self)
			end
		end
	end
	function self:Toggle()
		self:Set(not self.Value, true)
	end
	function self:SetTitle(text)
		self.Title = text
		if titleLabel then titleLabel.Text = text end
	end
	function self:SetDesc(text)
		self.Desc = text
		if descLabel then descLabel.Text = text end
	end
	function self:SetPosition(newX, newY)
		x, y = newX, newY
		for _, entry in ipairs(objects) do
			entry[1].Position = UDim2.fromOffset(
				x + entry[3], y + entry[2])
		end
	end
	function self:SetWidth(newWidth)
		width = newWidth
		pillX = compact and (width - pillW - 12)
			or width - 60
		for _, entry in ipairs(objects) do
			if entry[1] == pill then entry[3] = pillX end
			if entry[1] == hit then
				entry[1].Size = compact
					and UDim2.fromOffset(width + 8, 40)
					or UDim2.fromOffset(width - 36, 56)
			end
			if divider and entry[1] == divider then
				entry[1].Size =
					UDim2.fromOffset(width - 36, 1)
			end
		end
		local labelX = config.Icon and 66 or 18
		if titleLabel and not compact then
			titleLabel.Size = UDim2.fromOffset(
				math.max(40, width - labelX - 72), 20)
		end
		if descLabel then
			descLabel.Size = UDim2.fromOffset(
				math.max(40, width - labelX - 72), 18)
		end
		self:SetPosition(x, y)
	end
	function self:SetVisible(visible)
		for _, entry in ipairs(objects) do
			entry[1].Visible = visible
		end
	end
	local function applyLockedVisual()
		if titleLabel then
			titleLabel.TextColor3 = self.Locked
				and C.muted or (compact and C.textSoft or C.text)
		end
		if descLabel then
			descLabel.TextColor3 = self.Locked
				and C.dim or C.muted
		end
		pill.BackgroundTransparency = self.Locked and 0.35 or 0
		knob.BackgroundTransparency = self.Locked and 0.3 or 0
		if rowIcon and not tonumber(config.Icon)
			and string.sub(tostring(config.Icon), 1, 13)
				~= "rbxassetid://" then
			seoulTweenIconColor(rowIcon,
				self.Locked and C.dim or C.icon)
		end
	end
	function self:Lock()
		self.Locked = true
		applyLockedVisual()
	end
	function self:Unlock()
		self.Locked = false
		applyLockedVisual()
	end
	-- One physical row can represent several settings
	-- (Auto Farm Wild/Enraged/Keeper): the registered
	-- Flag follows the setting currently shown.
	function self:SetFlag(flag)
		if self.Flag == flag then return end
		SeoulUnregisterFlag(self)
		self.Flag = flag
		SeoulRegisterFlag(self)
	end
	function self:Destroy()
		SeoulUnregisterFlag(self)
		for _, entry in ipairs(objects) do
			entry[1]:Destroy()
		end
	end
	seoulHover(hit, function()
		if self.Locked then return end
		local edge = pill:FindFirstChildOfClass("UIStroke")
		if edge then
			TweenService:Create(edge, TweenInfo.new(0.15), {
				Color = C.accentBright, Transparency = 0,
			}):Play()
		end
		if chip then
			TweenService:Create(chip, TweenInfo.new(0.15), {
				BackgroundColor3 = C.hover,
			}):Play()
		end
		if rowIcon and not tonumber(config.Icon)
			and string.sub(tostring(config.Icon), 1, 13)
				~= "rbxassetid://" then
			seoulTweenIconColor(rowIcon, C.textSoft)
		end
		if descLabel then
			TweenService:Create(descLabel,
				TweenInfo.new(0.15),
				{ TextColor3 = C.textSoft }):Play()
		end
	end, function()
		local edge = pill:FindFirstChildOfClass("UIStroke")
		if edge then
			TweenService:Create(edge, TweenInfo.new(0.15), {
				Color = C.outlineBright, Transparency = 0.15,
			}):Play()
		end
		if chip then
			TweenService:Create(chip, TweenInfo.new(0.15), {
				BackgroundColor3 = C.element,
			}):Play()
		end
		if rowIcon and not tonumber(config.Icon)
			and string.sub(tostring(config.Icon), 1, 13)
				~= "rbxassetid://" then
			seoulTweenIconColor(rowIcon,
				self.Locked and C.dim or C.icon)
		end
		if descLabel then
			TweenService:Create(descLabel,
				TweenInfo.new(0.15),
				{ TextColor3 = self.Locked
					and C.dim or C.muted }):Play()
		end
	end)
	applyLockedVisual()
	hit.MouseButton1Click:Connect(function()
		if self.Locked then return end
		local nextValue = not self.Value
		if config.Validate then
			local okCall, allowed, reason =
				pcall(config.Validate, nextValue)
			if not okCall then
				warn("[Seoul UI] Validate error: "
					.. tostring(allowed))
				return
			end
			if allowed == false then
				if reason and SeoulNotify then
					SeoulSafeCallback(SeoulNotify, reason)
				end
				SeoulSafeCallback(config.OnValidateFail,
					reason)
				return
			end
		end
		self.Value = nextValue
		render(true)
		SeoulSafeCallback(config.Callback, self.Value)
		if SeoulFlagChanged then
			SeoulSafeCallback(SeoulFlagChanged, self)
		end
	end)
	SeoulRegisterFlag(self)
	return self
end

-- SeoulSlider: formal Slider Element in the Seoul Hub
-- pattern (label 13 medium muted, small editable value
-- box on the right, track height 4, fill accent, white
-- knob 16, 62px cycle; 78px with Desc). Step may be an
-- integer or a float. Create never fires Callback; a
-- user drag/edit fires it when the stepped value changes;
-- Set(value, fireCallback) only fires when asked. Lock
-- blocks drag and the value box, never Set/config Load.
--   local Slider = Group:Slider({
--       Title = "Heal When", Desc = "Team HP threshold",
--       Icon = "heart-pulse", Min = 5, Max = 95,
--       Value = 40, Step = 1, Suffix = "%",
--       Flag = "HealWhen", Locked = false,
--       Callback = function(value)
--           -- value is the stepped number
--       end,
--   })
--   Slider:Set(50) Slider:SetMin(10) Slider:SetMax(100)
function SeoulSliderHeight(sliderConfig)
	return sliderConfig and sliderConfig.Desc and 78 or 62
end
function SeoulSlider(config)
	config = config or {}
	local height = SeoulSliderHeight(config)
	local root, x, y, width = seoulElementRoot(config, height)
	local baseZ = config.ZIndex or 1
	local minValue = tonumber(config.Min) or 0
	local maxValue = tonumber(config.Max) or 100
	if maxValue < minValue then
		minValue, maxValue = maxValue, minValue
	end
	local stepValue = tonumber(config.Step) or 1
	if stepValue <= 0 then stepValue = 1 end
	local self = {
		Type = "Slider", Title = config.Title,
		Desc = config.Desc, Icon = config.Icon,
		Min = minValue, Max = maxValue, Step = stepValue,
		Suffix = config.Suffix, Flag = config.Flag,
		Locked = config.Locked == true,
		Value = minValue, Width = width, Height = height,
		Root = root, Objects = { { root, 0, 0 } },
		_destroyed = false, _onHeightChanged = nil,
		_container = nil,
	}
	local function normalizeValue(rawValue)
		local clamped = math.clamp(rawValue, self.Min, self.Max)
		local stepped = self.Min
			+ math.floor((clamped - self.Min) / self.Step + 0.5)
				* self.Step
		stepped = math.clamp(stepped, self.Min, self.Max)
		-- Keep float steps readable (0.30000000004 -> 0.3)
		-- without changing integer slider values.
		return math.floor(stepped * 1000000 + 0.5) / 1000000
	end
	self.Value = normalizeValue(tonumber(config.Value) or minValue)
	local function formatNumber(value)
		local text = string.format("%.6f", value)
		text = string.gsub(text, "%.?0+$", "")
		if text == "-0" or text == "" then text = "0" end
		return text
	end
	local function formatValue(value)
		if config.FormatValue then
			local ok, text = pcall(config.FormatValue, value)
			if ok and typeof(text) == "string" then return text end
		end
		return formatNumber(value) .. tostring(self.Suffix or "")
	end
	local iconObj = nil
	local titleLabel = label(root, config.Title or "",
		18, 12, width - 150, 18, 13, FONTM, C.muted)
	titleLabel.ZIndex = baseZ
	titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
	local descLabel = label(root, config.Desc or "",
		18, 29, width - 150, 18, 13, FONT, C.dim)
	descLabel.ZIndex = baseZ
	descLabel.TextTruncate = Enum.TextTruncate.AtEnd
	local valueBox = mk("TextBox", root, {
		Text = formatValue(self.Value),
		-- Wide enough for a word value such as "Unlimited",
		-- so the state reads directly (HCI: no memory load).
		Position = UDim2.fromOffset(width - 102, 11),
		Size = UDim2.fromOffset(84, 20),
		BackgroundColor3 = C.panel2, BorderSizePixel = 0,
		TextSize = 13, Font = FONTB, TextColor3 = C.text,
		PlaceholderColor3 = C.dim,
		TextXAlignment = Enum.TextXAlignment.Center,
		ClearTextOnFocus = false, ZIndex = baseZ,
	})
	corner(valueBox, 7)
	stroke(valueBox)
	local track = frame(root, 26, 38, width - 52, 4,
		C.border, 2)
	track.ZIndex = baseZ
	local fill = frame(track, 0, 0, 0, 4, C.accent2, 2)
	fill.ZIndex = baseZ + 1
	local knob = frame(root, 18, 32, 16, 16, C.text, 16)
	knob.ZIndex = baseZ + 2
	local knobStroke = stroke(knob, C.border, 1)
	local hit = mk("TextButton", root, {
		Text = "",
		Position = UDim2.fromOffset(18, 24),
		Size = UDim2.fromOffset(width - 36, 36),
		BackgroundTransparency = 1,
		AutoButtonColor = false, ZIndex = baseZ + 3,
	})
	local function layoutSlider()
		local nextHeight = self.Desc and 78 or 62
		local changedHeight = nextHeight ~= self.Height
		self.Height = nextHeight
		root.Size = UDim2.fromOffset(width, nextHeight)
		if iconObj then
			iconObj:Destroy()
			iconObj = nil
		end
		if self.Icon ~= nil then
			iconObj = seoulElementIcon(root, self.Icon,
				18, self.Desc and 8 or 10, 18, C.icon)
			iconObj.ZIndex = baseZ
		end
		local textX = self.Icon ~= nil and 44 or 18
		titleLabel.Text = tostring(self.Title or "")
		titleLabel.Position = UDim2.fromOffset(textX,
			self.Desc and 7 or 12)
		titleLabel.Size = UDim2.fromOffset(
			math.max(40, width - textX - 114), 18)
		descLabel.Text = tostring(self.Desc or "")
		descLabel.Visible = self.Desc ~= nil
		descLabel.Position = UDim2.fromOffset(textX, 29)
		descLabel.Size = UDim2.fromOffset(
			math.max(40, width - textX - 114), 18)
		valueBox.Position = UDim2.fromOffset(width - 102,
			self.Desc and 11 or 11)
		local trackY = self.Desc and 54 or 38
		track.Position = UDim2.fromOffset(26, trackY)
		track.Size = UDim2.fromOffset(width - 52, 4)
		hit.Position = UDim2.fromOffset(18, trackY - 14)
		hit.Size = UDim2.fromOffset(width - 36, 36)
		valueBox.TextEditable = not self.Locked
		valueBox.TextColor3 = self.Locked and C.dim or C.text
		titleLabel.TextColor3 = self.Locked and C.dim or C.muted
		if changedHeight and self._onHeightChanged then
			SeoulSafeCallback(self._onHeightChanged, nextHeight)
		end
	end
	local function renderSlider()
		local span = math.max(0.000001, self.Max - self.Min)
		local ratio = (self.Value - self.Min) / span
		local trackW = math.max(1, width - 52)
		fill.Size = UDim2.fromOffset(
			math.floor(trackW * ratio), 4)
		knob.Position = UDim2.fromOffset(
			26 + trackW * ratio - 8,
			(self.Desc and 54 or 38) - 6)
		if not valueBox:IsFocused() then
			valueBox.Text = formatValue(self.Value)
		end
	end
	local function applyValue(rawValue, fireCallback)
		local nextValue = normalizeValue(rawValue)
		local changed = nextValue ~= self.Value
		self.Value = nextValue
		renderSlider()
		if changed and fireCallback then
			SeoulSafeCallback(config.Callback, self.Value)
			seoulFlagChanged(self)
		end
		return changed
	end
	function self:Set(value, fireCallback)
		if typeof(value) ~= "number" then return false end
		applyValue(value, fireCallback == true)
		return true
	end
	function self:SetMin(value)
		if typeof(value) ~= "number" then return false end
		self.Min = value
		if self.Max < self.Min then self.Max = self.Min end
		applyValue(self.Value, false)
		return true
	end
	function self:SetMax(value)
		if typeof(value) ~= "number" then return false end
		self.Max = value
		if self.Max < self.Min then self.Min = self.Max end
		applyValue(self.Value, false)
		return true
	end
	function self:SetTitle(text)
		self.Title = text
		layoutSlider()
	end
	function self:SetDesc(text)
		self.Desc = text
		layoutSlider()
		renderSlider()
	end
	function self:SetIcon(value)
		self.Icon = value
		layoutSlider()
	end
	function self:SetPosition(newX, newY)
		x, y = newX, newY
		root.Position = UDim2.fromOffset(x, y)
	end
	function self:SetWidth(newWidth)
		width = math.max(160, newWidth or width)
		self.Width = width
		layoutSlider()
		renderSlider()
	end
	function self:SetVisible(visible)
		root.Visible = visible == true
	end
	function self:Lock()
		self.Locked = true
		layoutSlider()
	end
	function self:Unlock()
		self.Locked = false
		layoutSlider()
	end
	local connections = {}
	local dragging = false
	local function valueFromPosition(posX)
		-- AbsolutePosition already includes window scale.
		local origin = track.AbsolutePosition.X
		local sizeX = math.max(1, track.AbsoluteSize.X)
		local ratio = math.clamp((posX - origin) / sizeX, 0, 1)
		return self.Min + ratio * (self.Max - self.Min)
	end
	table.insert(connections, hit.InputBegan:Connect(
		function(input)
			if input.UserInputType
				~= Enum.UserInputType.MouseButton1
				and input.UserInputType
					~= Enum.UserInputType.Touch then
				return
			end
			if self.Locked then
				seoulLockedToast(self.Title)
				return
			end
			dragging = true
			applyValue(valueFromPosition(input.Position.X), true)
		end))
	table.insert(connections, UIS.InputChanged:Connect(
		function(input)
			if not dragging or self.Locked then return end
			if input.UserInputType
				== Enum.UserInputType.MouseMovement
				or input.UserInputType
					== Enum.UserInputType.Touch then
				applyValue(
					valueFromPosition(input.Position.X), true)
			end
		end))
	table.insert(connections, UIS.InputEnded:Connect(
		function(input)
			if input.UserInputType
				== Enum.UserInputType.MouseButton1
				or input.UserInputType
					== Enum.UserInputType.Touch then
				dragging = false
			end
		end))
	seoulHover(hit, function()
		if self.Locked then return end
		TweenService:Create(knobStroke,
			TweenInfo.new(0.15), {
				Color = C.accentBright, Transparency = 0,
			}):Play()
		TweenService:Create(fill, TweenInfo.new(0.15), {
			BackgroundColor3 = C.tagTop,
		}):Play()
		TweenService:Create(titleLabel,
			TweenInfo.new(0.15),
			{ TextColor3 = C.textSoft }):Play()
	end, function()
		TweenService:Create(knobStroke,
			TweenInfo.new(0.15), {
				Color = C.border, Transparency = 0.05,
			}):Play()
		TweenService:Create(fill, TweenInfo.new(0.15), {
			BackgroundColor3 = C.accent,
		}):Play()
		TweenService:Create(titleLabel,
			TweenInfo.new(0.15),
			{ TextColor3 = self.Locked
				and C.dim or C.muted }):Play()
	end)
	valueBox.Focused:Connect(function()
		seoulFocusStroke(valueBox, true)
	end)
	valueBox.FocusLost:Connect(function()
		seoulFocusStroke(valueBox, false)
		if self.Locked then
			valueBox.Text = formatValue(self.Value)
			return
		end
		local parsed = tonumber(valueBox.Text)
		if not parsed and self.Suffix then
			local stripped = string.gsub(valueBox.Text,
				"%" .. tostring(self.Suffix) .. "$", "")
			parsed = tonumber(stripped)
		end
		if not parsed then
			local text = string.lower(valueBox.Text)
			if string.find(text, "unlim", 1, true)
				or string.find(text, "∞", 1, true) then
				parsed = self.Max
			end
		end
		if parsed then
			applyValue(parsed, true)
		end
		valueBox.Text = formatValue(self.Value)
	end)
	valueBox.InputBegan:Connect(function(input)
		if self.Locked and (input.UserInputType
			== Enum.UserInputType.MouseButton1
			or input.UserInputType
				== Enum.UserInputType.Touch) then
			seoulLockedToast(self.Title)
		end
	end)
	function self:Destroy()
		if self._destroyed then return false end
		self._destroyed = true
		SeoulUnregisterFlag(self)
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
		root:Destroy()
		return true
	end
	self.Hit, self.ValueBox, self.Track = hit, valueBox, track
	self.TitleLabel, self.DescLabel = titleLabel, descLabel
	layoutSlider()
	renderSlider()
	SeoulRegisterFlag(self)
	return self
end

-- SeoulButton: formal Button Element. One 56px row with
-- a 44px button inset 18px, matching Toggle row rhythm.
-- Variant Primary / Secondary (default) / Tertiary /
-- Destructive uses the same colors as Popup buttons.
-- Create never fires Callback; a user click does. Lock
-- blocks the click with a toast, never programmatic
-- methods. Buttons have no value, so Flag is ignored.
--   local Button = Group:Button({
--       Title = "Rejoin", Desc = "Rejoin this server",
--       Icon = "rotate-ccw", Variant = "Primary",
--       Locked = false,
--       Callback = function()
--           -- run the action here
--       end,
--   })
function SeoulButton(config)
	config = config or {}
	if config.Flag ~= nil then
		warn("[Seoul UI] Button has no value and is "
			.. "never saved; Flag ignored")
	end
	local root, x, y, width = seoulElementRoot(config, 56)
	local baseZ = config.ZIndex or 1
	local self = {
		Type = "Button", Title = config.Title,
		Desc = config.Desc, Icon = config.Icon,
		Variant = config.Variant or "Secondary",
		Locked = config.Locked == true,
		Width = width, Height = 56,
		Root = root, Objects = { { root, 0, 0 } },
		_destroyed = false, _onHeightChanged = nil,
		_container = nil,
	}
	local btn = mk("TextButton", root, {
		Text = "",
		Position = UDim2.fromOffset(18, 6),
		Size = UDim2.fromOffset(width - 36, 44),
		BackgroundColor3 = C.button,
		BorderSizePixel = 0,
		AutoButtonColor = false, ZIndex = baseZ,
	})
	corner(btn, 12)
	local btnStroke = stroke(btn, C.outlineBright, 1, 0.05)
	seoulAttrObjects[btn] = true
	local iconObj, lockObj = nil, nil
	local titleLabel = label(btn, config.Title or "",
		18, 4, width - 72, 20, 15, FONTB, C.text)
	titleLabel.ZIndex = baseZ + 1
	titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
	local descLabel = label(btn, config.Desc or "",
		18, 24, width - 72, 16, 13, FONT, C.muted)
	descLabel.ZIndex = baseZ + 1
	descLabel.TextTruncate = Enum.TextTruncate.AtEnd
	local pressed = false
	local hovered = false
	local function renderButton()
		local base, hover, edge, textColor =
			seoulVariantColors(self.Variant)
		if self.Locked then
			base, hover, edge = C.deep, C.deep, C.border
			textColor = C.dim
		elseif self.Icon == "x"
			or seoulIsCloseTitle(self.Title) then
			-- Close/Cancel convention: soft-red hover
			-- with white glyph/text; resting background
			-- and border stay the variant's own colors.
			hover = SEOUL_CLOSE_HOVER_COLOR
		end
		local target = pressed
			and hover:Lerp(Color3.new(1, 1, 1), 0.08)
			or hovered and hover or base
		TweenService:Create(btn, TweenInfo.new(0.12), {
			BackgroundColor3 = target,
		}):Play()
		btn:SetAttribute("SeoulBaseColor", seoulHex(base))
		btn:SetAttribute("SeoulHoverColor", seoulHex(hover))
		local closeLike = self.Icon == "x"
			or seoulIsCloseTitle(self.Title)
		TweenService:Create(btnStroke,
			TweenInfo.new(0.15), {
				Color = hovered and not self.Locked
					and (closeLike
						and SEOUL_CLOSE_HOVER_STROKE
						or C.accentBright) or edge,
				Transparency = hovered and not self.Locked
					and 0 or 0.05,
			}):Play()
		if iconObj and typeof(self.Icon) == "string"
			and string.sub(self.Icon, 1, 13)
				~= "rbxassetid://" then
			seoulTweenIconColor(iconObj, self.Locked
				and C.dim or (closeLike
					and (hovered or pressed)
					and Color3.new(1, 1, 1)
					or hovered and C.textSoft or C.icon))
		end
		TweenService:Create(titleLabel,
			TweenInfo.new(0.15), {
				TextColor3 = closeLike
					and (hovered or pressed)
					and not self.Locked
					and Color3.new(1, 1, 1) or textColor,
			}):Play()
		TweenService:Create(descLabel,
			TweenInfo.new(0.15), {
				TextColor3 = self.Locked and C.dim
					or hovered and C.textSoft or C.muted,
			}):Play()
	end
	local function layoutButton()
		btn.Size = UDim2.fromOffset(width - 36, 44)
		if iconObj then
			iconObj:Destroy()
			iconObj = nil
		end
		if lockObj then
			lockObj:Destroy()
			lockObj = nil
		end
		if self.Icon ~= nil then
			iconObj = seoulElementIcon(btn, self.Icon,
				16, 13, 18,
				self.Locked and C.dim or C.icon)
			iconObj.ZIndex = baseZ + 1
		end
		if self.Locked then
			lockObj = icon(btn, "lock", width - 36 - 34,
				14, 16, C.dim)
			lockObj.ZIndex = baseZ + 1
		end
		local textX = self.Icon ~= nil and 44 or 18
		local reserve = self.Locked and 64 or 36
		titleLabel.Text = tostring(self.Title or "")
		titleLabel.Position = UDim2.fromOffset(textX,
			self.Desc and 4 or 12)
		titleLabel.Size = UDim2.fromOffset(
			math.max(40, width - textX - reserve), 20)
		descLabel.Text = tostring(self.Desc or "")
		descLabel.Visible = self.Desc ~= nil
		descLabel.Position = UDim2.fromOffset(textX, 24)
		descLabel.Size = UDim2.fromOffset(
			math.max(40, width - textX - reserve), 16)
		renderButton()
	end
	function self:SetTitle(text)
		self.Title = text
		layoutButton()
	end
	function self:SetDesc(text)
		self.Desc = text
		layoutButton()
	end
	function self:SetIcon(value)
		self.Icon = value
		layoutButton()
	end
	function self:SetVariant(variant)
		self.Variant = variant or "Secondary"
		layoutButton()
	end
	function self:SetPosition(newX, newY)
		x, y = newX, newY
		root.Position = UDim2.fromOffset(x, y)
	end
	function self:SetWidth(newWidth)
		width = math.max(160, newWidth or width)
		self.Width = width
		layoutButton()
	end
	function self:SetVisible(visible)
		root.Visible = visible == true
	end
	function self:Lock()
		self.Locked = true
		pressed = false
		layoutButton()
	end
	function self:Unlock()
		self.Locked = false
		layoutButton()
	end
	seoulHover(btn, function()
		hovered = true
		renderButton()
	end, function()
		hovered = false
		pressed = false
		renderButton()
	end)
	btn.InputBegan:Connect(function(input)
		if input.UserInputType
			== Enum.UserInputType.MouseButton1
			or input.UserInputType
				== Enum.UserInputType.Touch then
			pressed = not self.Locked
			renderButton()
		end
	end)
	btn.InputEnded:Connect(function(input)
		if input.UserInputType
			== Enum.UserInputType.MouseButton1
			or input.UserInputType
				== Enum.UserInputType.Touch then
			pressed = false
			renderButton()
		end
	end)
	btn.MouseButton1Click:Connect(function()
		if self._destroyed then return end
		if self.Locked then
			seoulLockedToast(self.Title)
			return
		end
		SeoulSafeCallback(config.Callback)
	end)
	function self:Destroy()
		if self._destroyed then return false end
		self._destroyed = true
		root:Destroy()
		return true
	end
	self.Button = btn
	self.TitleLabel, self.DescLabel = titleLabel, descLabel
	layoutButton()
	return self
end

-- SeoulInput: formal Input Element. Type "Input" is one
-- 34px field in a 62px cycle; Type "Textarea" is a
-- multi-line box that grows with its text up to a cap,
-- then scrolls inside, reflowing its container. Desc
-- adds an 18px description line. Callback fires once
-- when editing finishes (FocusLost / Enter) and the
-- value really changed, never per keystroke. Create
-- never fires Callback; Set(value, fireCallback) only
-- fires when asked. Lock blocks editing and clearing,
-- never Set/config Load.
--   local Input = Group:Input({
--       Title = "Search Eleon", Desc = "Type a name",
--       Icon = "search", Value = "",
--       Placeholder = "Enter text...", Type = "Input",
--       Flag = "SearchEleon", Locked = false,
--       Callback = function(value)
--           -- value is the finished text
--       end,
--   })
function SeoulInputHeight(inputConfig, inputWidth)
	inputConfig = inputConfig or {}
	local descH = inputConfig.Desc and 18 or 0
	if inputConfig.Type ~= "Textarea" then
		return 62 + descH
	end
	local fieldW = math.max(120, (inputWidth or 792) - 36)
	local lines = seoulWrapLines(
		inputConfig.Value or "", fieldW - 48, 6.5)
	local boxH = math.clamp(lines * 18 + 20, 84, 132)
	return 20 + descH + boxH + 8
end
function SeoulInput(config)
	config = config or {}
	local inputType = config.Type or "Input"
	if inputType ~= "Input" and inputType ~= "Textarea" then
		warn("[Seoul UI] Input Type must be \"Input\" or "
			.. "\"Textarea\"; using \"Input\"")
		inputType = "Input"
	end
	local height = SeoulInputHeight(config, config.Width)
	local root, x, y, width = seoulElementRoot(config, height)
	local baseZ = config.ZIndex or 1
	local self = {
		Type = "Input", Title = config.Title,
		Desc = config.Desc, Icon = config.Icon,
		Value = tostring(config.Value or ""),
		Placeholder = config.Placeholder,
		InputType = inputType, Flag = config.Flag,
		Locked = config.Locked == true,
		Width = width, Height = height,
		Root = root, Objects = { { root, 0, 0 } },
		_destroyed = false, _onHeightChanged = nil,
		_container = nil,
	}
	local titleLabel = label(root, config.Title or "",
		18, 0, width - 36, 18, 13, FONTM, C.muted)
	titleLabel.ZIndex = baseZ
	titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
	local descLabel = label(root, config.Desc or "",
		18, 18, width - 36, 18, 13, FONT, C.dim)
	descLabel.ZIndex = baseZ
	descLabel.TextTruncate = Enum.TextTruncate.AtEnd
	local field = frame(root, 18, 20, width - 36, 34,
		C.element, 9)
	field.ZIndex = baseZ
	local fieldStroke = stroke(field, C.border, 1, 0.05)
	seoulAttrObjects[field] = true
	field:SetAttribute("SeoulBaseColor", seoulHex(C.element))
	field:SetAttribute("SeoulHoverColor", seoulHex(C.hover))
	local scroll = nil
	if inputType == "Textarea" then
		scroll = mk("ScrollingFrame", field, {
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.fromOffset(width - 36, 84),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			CanvasSize = UDim2.fromOffset(width - 44, 84),
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ElasticBehavior =
				Enum.ElasticBehavior.WhenScrollable,
			ClipsDescendants = true, ZIndex = baseZ + 1,
		})
	end
	local textBox = mk("TextBox", scroll or field, {
		Text = self.Value,
		PlaceholderText = tostring(config.Placeholder or ""),
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.fromOffset(width - 64, 34),
		BackgroundTransparency = 1, BorderSizePixel = 0,
		TextSize = 13, Font = FONT, TextColor3 = C.text,
		PlaceholderColor3 = C.dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = inputType == "Textarea"
			and Enum.TextYAlignment.Top
			or Enum.TextYAlignment.Center,
		TextWrapped = inputType == "Textarea",
		MultiLine = inputType == "Textarea",
		ClearTextOnFocus = false, ZIndex = baseZ + 2,
	})
	local iconObj = nil
	local clearBtn = mk("TextButton", field, {
		Text = "",
		Position = UDim2.fromOffset(width - 36 - 36, 0),
		Size = UDim2.fromOffset(36, 34),
		BackgroundTransparency = 1,
		AutoButtonColor = false, ZIndex = baseZ + 3,
		Visible = false,
	})
	local clearCircle = seoulCloseCircle(clearBtn, 4, 3, 28,
		baseZ + 3)
	local clearIcon = icon(clearBtn, "x", 10, 9, 16, C.icon)
	clearIcon.ZIndex = baseZ + 4
	local function commitValue()
		local nextValue = textBox.Text
		if config.MaxLength
			and #nextValue > config.MaxLength then
			nextValue = string.sub(nextValue, 1,
				config.MaxLength)
			textBox.Text = nextValue
		end
		if nextValue == self.Value then return false end
		self.Value = nextValue
		SeoulSafeCallback(config.Callback, self.Value)
		seoulFlagChanged(self)
		return true
	end
	local function layoutInput()
		local nextHeight = SeoulInputHeight({
			Desc = self.Desc, Type = inputType,
			Value = textBox.Text,
		}, width)
		local changedHeight = nextHeight ~= self.Height
		self.Height = nextHeight
		root.Size = UDim2.fromOffset(width, nextHeight)
		titleLabel.Text = tostring(self.Title or "")
		titleLabel.Size = UDim2.fromOffset(width - 36, 18)
		titleLabel.TextColor3 = self.Locked and C.dim or C.muted
		descLabel.Text = tostring(self.Desc or "")
		descLabel.Visible = self.Desc ~= nil
		descLabel.Size = UDim2.fromOffset(width - 36, 18)
		local fieldY = 20 + (self.Desc and 18 or 0)
		local boxH = inputType == "Textarea"
			and nextHeight - fieldY - 8 or 34
		field.Position = UDim2.fromOffset(18, fieldY)
		field.Size = UDim2.fromOffset(width - 36, boxH)
		field.BackgroundColor3 = self.Locked
			and C.deep or C.element
		field:SetAttribute("SeoulBaseColor",
			seoulHex(self.Locked and C.deep or C.element))
		if iconObj then
			iconObj:Destroy()
			iconObj = nil
		end
		if self.Icon ~= nil then
			iconObj = seoulElementIcon(field, self.Icon,
				12, inputType == "Textarea" and 10 or 8,
				18, self.Locked and C.dim or C.icon)
			iconObj.ZIndex = baseZ + 2
		end
		local textX = self.Icon ~= nil and 38 or 14
		local showClear = textBox.Text ~= ""
			and not self.Locked
		clearBtn.Visible = showClear
		clearBtn.Position = UDim2.fromOffset(
			width - 36 - 36, 0)
		clearBtn.Size = UDim2.fromOffset(36,
			inputType == "Textarea" and 36 or 34)
		local textW = math.max(40, width - 36 - textX
			- (showClear and 40 or 14)
			- (inputType == "Textarea" and 8 or 0))
		if scroll then
			scroll.Size = UDim2.fromOffset(width - 36, boxH)
			local lines = seoulWrapLines(textBox.Text,
				textW, 6.5)
			local contentH = math.max(boxH,
				lines * 18 + 20)
			scroll.CanvasSize = UDim2.fromOffset(
				width - 44, contentH)
			textBox.Position = UDim2.fromOffset(textX, 10)
			textBox.Size = UDim2.fromOffset(textW,
				contentH - 20)
		else
			textBox.Position = UDim2.fromOffset(textX, 0)
			textBox.Size = UDim2.fromOffset(textW, 34)
		end
		textBox.TextEditable = not self.Locked
		textBox.TextColor3 = self.Locked and C.dim or C.text
		textBox.PlaceholderText =
			tostring(self.Placeholder or "")
		if changedHeight and self._onHeightChanged then
			SeoulSafeCallback(self._onHeightChanged,
				nextHeight)
		end
	end
	function self:Set(value, fireCallback)
		self.Value = tostring(value or "")
		textBox.Text = self.Value
		layoutInput()
		if fireCallback then
			SeoulSafeCallback(config.Callback, self.Value)
			seoulFlagChanged(self)
		end
		return true
	end
	function self:SetPlaceholder(text)
		self.Placeholder = text
		layoutInput()
	end
	function self:SetTitle(text)
		self.Title = text
		layoutInput()
	end
	function self:SetDesc(text)
		self.Desc = text
		layoutInput()
	end
	function self:SetIcon(value)
		self.Icon = value
		layoutInput()
	end
	function self:SetPosition(newX, newY)
		x, y = newX, newY
		root.Position = UDim2.fromOffset(x, y)
	end
	function self:SetWidth(newWidth)
		width = math.max(160, newWidth or width)
		self.Width = width
		layoutInput()
	end
	function self:SetVisible(visible)
		root.Visible = visible == true
	end
	function self:Lock()
		self.Locked = true
		if textBox:IsFocused() then textBox:ReleaseFocus() end
		layoutInput()
	end
	function self:Unlock()
		self.Locked = false
		layoutInput()
	end
	seoulHover(field, function()
		if not self.Locked and not textBox:IsFocused() then
			TweenService:Create(field, TweenInfo.new(0.15), {
				BackgroundColor3 = C.hover,
			}):Play()
			TweenService:Create(fieldStroke,
				TweenInfo.new(0.15), {
					Color = C.outlineBright,
					Transparency = 0,
				}):Play()
		end
	end, function()
		TweenService:Create(field, TweenInfo.new(0.15), {
			BackgroundColor3 = self.Locked
				and C.deep or C.element,
		}):Play()
		if not textBox:IsFocused() then
			TweenService:Create(fieldStroke,
				TweenInfo.new(0.15), {
					Color = C.border, Transparency = 0.05,
				}):Play()
		end
	end)
	seoulCloseHover(clearBtn, clearCircle, clearIcon,
		function() return C.icon end)
	textBox.Focused:Connect(function()
		seoulFocusStroke(field, true)
	end)
	textBox.FocusLost:Connect(function()
		seoulFocusStroke(field, false)
		if self.Locked then
			textBox.Text = self.Value
			layoutInput()
			return
		end
		commitValue()
		layoutInput()
	end)
	textBox:GetPropertyChangedSignal("Text"):Connect(
		function()
			layoutInput()
		end)
	textBox.InputBegan:Connect(function(input)
		if self.Locked and (input.UserInputType
			== Enum.UserInputType.MouseButton1
			or input.UserInputType
				== Enum.UserInputType.Touch) then
			seoulLockedToast(self.Title)
		end
	end)
	clearBtn.MouseButton1Click:Connect(function()
		if self.Locked then
			seoulLockedToast(self.Title)
			return
		end
		textBox.Text = ""
		commitValue()
		layoutInput()
	end)
	function self:Destroy()
		if self._destroyed then return false end
		self._destroyed = true
		SeoulUnregisterFlag(self)
		root:Destroy()
		return true
	end
	self.TextBox, self.Field = textBox, field
	self.TitleLabel, self.DescLabel = titleLabel, descLabel
	layoutInput()
	SeoulRegisterFlag(self)
	return self
end

-- SeoulKeybind: formal Keybind Element. One 56px row
-- like Toggle: icon chip, title/desc left, key button
-- right. Click captures the next keyboard key; Escape
-- or a click outside cancels and keeps the old key.
-- Callback fires only when a new key is captured (or
-- Set is asked to fire). Lock blocks capture, never
-- Set/config Load. Config stores the KeyCode name and
-- loads it back as Enum.KeyCode. Capturing sets the
-- Window capturing flag so the Show/Hide key handler
-- cannot toggle the Window mid-capture.
--   local Keybind = Group:Keybind({
--       Title = "Show / Hide Key",
--       Desc = "Press a key to change it",
--       Icon = "keyboard",
--       Value = Enum.KeyCode.RightShift,
--       Flag = "ShowHideKey", Locked = false,
--       Callback = function(key)
--           -- key is Enum.KeyCode
--       end,
--   })
SeoulKeybindCapturing = nil
local function seoulParseKeyCode(value)
	if typeof(value) == "string" then
		local ok, keyCode = pcall(function()
			return Enum.KeyCode[value]
		end)
		if ok and keyCode then return keyCode end
		return nil
	end
	local ok, name = pcall(function() return value.Name end)
	if ok and typeof(name) == "string" then
		local okEnum, keyCode = pcall(function()
			return Enum.KeyCode[name]
		end)
		if okEnum and keyCode == value then return value end
	end
	return nil
end
function SeoulKeybind(config)
	config = config or {}
	local root, x, y, width = seoulElementRoot(config, 56)
	local baseZ = config.ZIndex or 1
	local self = {
		Type = "Keybind", Title = config.Title,
		Desc = config.Desc, Icon = config.Icon,
		Value = seoulParseKeyCode(config.Value)
			or Enum.KeyCode.RightShift,
		Flag = config.Flag,
		Locked = config.Locked == true,
		Width = width, Height = 56, Capturing = false,
		Root = root, Objects = { { root, 0, 0 } },
		_destroyed = false, _onHeightChanged = nil,
		_container = nil,
	}
	local chip = nil
	local iconObj = nil
	local titleLabel = label(root, config.Title or "",
		18, 7, width - 180, 20, 15, FONTB, C.text)
	titleLabel.ZIndex = baseZ
	titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
	local descLabel = label(root, config.Desc or "",
		18, 29, width - 180, 18, 13, FONT, C.muted)
	descLabel.ZIndex = baseZ
	descLabel.TextTruncate = Enum.TextTruncate.AtEnd
	local keyBtn = button(root, "",
		width - 130, 11, 112, 34, 13)
	keyBtn.ZIndex = baseZ
	local keyLabel = label(keyBtn, self.Value.Name,
		8, 0, 96, 34, 13, FONTB, C.text,
		Enum.TextXAlignment.Center)
	keyLabel.ZIndex = baseZ + 1
	keyLabel.TextTruncate = Enum.TextTruncate.AtEnd
	local keyStroke = keyBtn:FindFirstChildOfClass("UIStroke")
	local lockObj = nil
	local captureConnection = nil
	local function layoutKeybind()
		if chip then
			chip:Destroy()
			chip = nil
		end
		if iconObj then
			iconObj:Destroy()
			iconObj = nil
		end
		if lockObj then
			lockObj:Destroy()
			lockObj = nil
		end
		if self.Icon ~= nil then
			chip = frame(root, 18, 10, 36, 36,
				C.element, 12)
			chip.ZIndex = baseZ
			stroke(chip)
			iconObj = seoulElementIcon(root, self.Icon,
				24, 16, 24,
				self.Locked and C.dim or C.icon)
			iconObj.ZIndex = baseZ + 1
		end
		local textX = self.Icon ~= nil and 66 or 18
		titleLabel.Text = tostring(self.Title or "")
		titleLabel.Position = UDim2.fromOffset(textX,
			self.Desc and 7 or 18)
		local fieldW = math.clamp(
			math.floor(width * 0.32), 96, 120)
		local textW = math.max(40,
			width - textX - fieldW - 30)
		titleLabel.Size = UDim2.fromOffset(textW, 20)
		titleLabel.TextColor3 = self.Locked and C.dim or C.text
		descLabel.Text = tostring(self.Desc or "")
		descLabel.Visible = self.Desc ~= nil
		descLabel.Position = UDim2.fromOffset(textX, 29)
		descLabel.Size = UDim2.fromOffset(textW, 18)
		descLabel.TextColor3 = self.Locked and C.dim or C.muted
		keyBtn.Position = UDim2.fromOffset(
			width - 18 - fieldW, 11)
		keyBtn.Size = UDim2.fromOffset(fieldW, 34)
		keyLabel.Text = self.Capturing and "Press a key..."
			or self.Value.Name
		keyLabel.Position = UDim2.fromOffset(
			self.Locked and 30 or 8, 0)
		keyLabel.Size = UDim2.fromOffset(
			fieldW - (self.Locked and 38 or 16), 34)
		keyLabel.TextColor3 = self.Locked and C.dim or C.text
		keyBtn.BackgroundColor3 = self.Locked
			and C.deep or C.element
		keyBtn:SetAttribute("SeoulBaseColor",
			seoulHex(self.Locked and C.deep or C.element))
		keyBtn:SetAttribute("SeoulHoverColor",
			seoulHex(self.Locked and C.deep or C.hover))
		if keyStroke then
			keyStroke.Color = self.Capturing
				and C.accentBright or C.border
			keyStroke.Transparency = self.Capturing and 0 or 0.05
		end
		if self.Locked then
			lockObj = icon(keyBtn, "lock", 10, 9, 16, C.dim)
			lockObj.ZIndex = baseZ + 1
			self.LockIcon = lockObj
		else
			self.LockIcon = nil
		end
	end
	local function stopCapture()
		if captureConnection then
			captureConnection:Disconnect()
			captureConnection = nil
		end
		if SeoulKeybindCapturing == self then
			SeoulKeybindCapturing = nil
		end
		self.Capturing = false
		local currentWindow = SeoulUI
			and SeoulUI._currentWindow
		if currentWindow then
			currentWindow._capturingKey = false
		end
		layoutKeybind()
	end
	local function startCapture()
		if SeoulKeybindCapturing
			and SeoulKeybindCapturing ~= self
			and SeoulKeybindCapturing.CancelCapture then
			SeoulKeybindCapturing:CancelCapture()
		end
		SeoulKeybindCapturing = self
		self.Capturing = true
		local currentWindow = SeoulUI
			and SeoulUI._currentWindow
		if currentWindow then
			currentWindow._capturingKey = true
		end
		layoutKeybind()
		captureConnection = UIS.InputBegan:Connect(
			function(input, gameProcessed)
				if not self.Capturing then return end
				if input.UserInputType
					== Enum.UserInputType.MouseButton1
					or input.UserInputType
						== Enum.UserInputType.Touch then
					local pos = input.Position
					local origin = keyBtn.AbsolutePosition
					local size = keyBtn.AbsoluteSize
					local inside = pos.X >= origin.X
						and pos.X <= origin.X + size.X
						and pos.Y >= origin.Y
						and pos.Y <= origin.Y + size.Y
					if not inside then stopCapture() end
					return
				end
				if input.UserInputType
					~= Enum.UserInputType.Keyboard then
					return
				end
				if gameProcessed
					or UIS:GetFocusedTextBox() then
					return
				end
				if input.KeyCode == Enum.KeyCode.Escape
					or input.KeyCode
						== Enum.KeyCode.Unknown then
					stopCapture()
					return
				end
				local nextKey = input.KeyCode
				stopCapture()
				self:Set(nextKey, true)
			end)
	end
	function self:CancelCapture()
		if self.Capturing then stopCapture() end
	end
	function self:Set(value, fireCallback)
		local keyCode = seoulParseKeyCode(value)
		if not keyCode then return false end
		local changed = keyCode ~= self.Value
		self.Value = keyCode
		layoutKeybind()
		if fireCallback and changed then
			SeoulSafeCallback(config.Callback, self.Value)
			seoulFlagChanged(self)
		elseif fireCallback and not changed then
			-- Config Load still applies the loaded key
			-- through Callback even when it matches.
			SeoulSafeCallback(config.Callback, self.Value)
		end
		return true
	end
	function self:ConfigValue()
		return self.Value.Name
	end
	function self:ApplyConfig(value)
		return self:Set(value, true)
	end
	function self:SetTitle(text)
		self.Title = text
		layoutKeybind()
	end
	function self:SetDesc(text)
		self.Desc = text
		layoutKeybind()
	end
	function self:SetIcon(value)
		self.Icon = value
		layoutKeybind()
	end
	function self:SetPosition(newX, newY)
		x, y = newX, newY
		root.Position = UDim2.fromOffset(x, y)
	end
	function self:SetWidth(newWidth)
		width = math.max(160, newWidth or width)
		self.Width = width
		layoutKeybind()
	end
	function self:SetVisible(visible)
		root.Visible = visible == true
	end
	function self:Lock()
		self.Locked = true
		if self.Capturing then stopCapture() end
		layoutKeybind()
	end
	function self:Unlock()
		self.Locked = false
		layoutKeybind()
	end
	keyBtn.MouseButton1Click:Connect(function()
		if self._destroyed then return end
		if self.Locked then
			seoulLockedToast(self.Title)
			return
		end
		if self.Capturing then
			stopCapture()
		else
			startCapture()
		end
	end)
	function self:Destroy()
		if self._destroyed then return false end
		self._destroyed = true
		if self.Capturing then stopCapture() end
		SeoulUnregisterFlag(self)
		root:Destroy()
		return true
	end
	self.KeyButton, self.KeyLabel = keyBtn, keyLabel
	self.TitleLabel, self.DescLabel = titleLabel, descLabel
	layoutKeybind()
	SeoulRegisterFlag(self)
	return self
end

-- SeoulParagraph: formal Paragraph Element. Its own inset
-- box (one theme step brighter than the Group panel,
-- 16px padding) wraps an optional large Thumbnail, a
-- small Image beside the
-- Title, wrapped Desc text, and up to 3 Buttons.
-- Height auto-fits Desc/buttons and reflows its
-- container. Display/action only: Flag is ignored.
--   local Paragraph = Group:Paragraph({
--       Title = "Auto Farm Information",
--       Desc = "Choose a map and grass first.",
--       Icon = "info",
--       Image = "rbxassetid://123456789", ImageSize = 30,
--       Thumbnail = "rbxassetid://123456789",
--       ThumbnailSize = 80, Locked = false,
--       Buttons = {
--           {
--               Title = "Open Guide", Icon = "book-open",
--               Callback = function()
--                   -- open the guide here
--               end,
--           },
--       },
--   })
function SeoulParagraphHeight(paragraphConfig, paragraphWidth)
	paragraphConfig = paragraphConfig or {}
	local width = math.max(160, paragraphWidth or 792)
	local imageSize = paragraphConfig.Image
		and math.clamp(tonumber(paragraphConfig.ImageSize)
			or 30, 18, 48)
		or (paragraphConfig.Icon and 30 or 0)
	local textW = width - 32
		- (imageSize > 0 and imageSize + 12 or 0)
	local titleLines = seoulWrapLines(
		paragraphConfig.Title or "Paragraph", textW, 8)
	local descLines = paragraphConfig.Desc
		and seoulWrapLines(paragraphConfig.Desc, textW, 6.5)
		or 0
	local textH = titleLines * 20
		+ (descLines > 0 and 4 + descLines * 18 or 0)
	local headH = math.max(imageSize, textH)
	local thumbH = paragraphConfig.Thumbnail
		and math.clamp(tonumber(
			paragraphConfig.ThumbnailSize) or 80, 40, 160)
		or 0
	local buttonCount = typeof(paragraphConfig.Buttons)
		== "table" and math.min(3,
			#paragraphConfig.Buttons) or 0
	return 16 + (thumbH > 0 and thumbH + 12 or 0)
		+ headH
		+ (buttonCount > 0 and 14 + 38 or 0) + 16
end
function SeoulParagraph(config)
	config = config or {}
	if config.Flag ~= nil then
		warn("[Seoul UI] Paragraph is display content and "
			.. "is never saved; Flag ignored")
	end
	local height = SeoulParagraphHeight(config, config.Width)
	local root, x, y, width = seoulElementRoot(config, height)
	root.BackgroundTransparency = 0
	root.BackgroundColor3 = C.deep
	corner(root, 18)
	-- Darker than the Group (PanelTop -> Panel):
	-- Panel -> Deep keeps Paragraph readable as its
	-- own box through the bright outline.
	gradient(root, C.panel, C.deep, 90)
	stroke(root, C.outlineBright)
	root.ClipsDescendants = true
	local baseZ = config.ZIndex or 1
	local buttons = {}
	if typeof(config.Buttons) == "table" then
		for _, buttonConfig in ipairs(config.Buttons) do
			if typeof(buttonConfig) == "table"
				and #buttons < 3 then
				table.insert(buttons, buttonConfig)
			end
		end
		if #config.Buttons > 3 then
			warn("[Seoul UI] Paragraph shows at most 3 "
				.. "buttons; extra buttons ignored")
		end
	end
	local self = {
		Type = "Paragraph", Title = config.Title,
		Desc = config.Desc, Icon = config.Icon,
		Image = config.Image,
		ImageSize = config.ImageSize,
		Thumbnail = config.Thumbnail,
		ThumbnailSize = config.ThumbnailSize,
		Buttons = buttons,
		Locked = config.Locked == true,
		Width = width, Height = height,
		Root = root, Objects = { { root, 0, 0 } },
		_destroyed = false, _onHeightChanged = nil,
		_container = nil,
	}
	local thumbnailObj, thumbnailFrame, imageObj, lockObj = nil, nil, nil, nil
	local titleLabel = label(root, config.Title or "",
		16, 16, width - 32, 20, 15, FONTB, C.text)
	titleLabel.ZIndex = baseZ + 1
	titleLabel.TextWrapped = true
	titleLabel.TextYAlignment = Enum.TextYAlignment.Top
	local descLabel = label(root, config.Desc or "",
		16, 40, width - 32, 18, 13, FONT, C.muted)
	descLabel.ZIndex = baseZ + 1
	descLabel.TextWrapped = true
	descLabel.TextYAlignment = Enum.TextYAlignment.Top
	local buttonObjs = {}
	local function clearButtons()
		for _, obj in ipairs(buttonObjs) do
			obj:Destroy()
		end
		buttonObjs = {}
	end
	local function layoutParagraph()
		local nextHeight = SeoulParagraphHeight({
			Title = self.Title, Desc = self.Desc,
			Icon = self.Icon,
			Image = self.Image, ImageSize = self.ImageSize,
			Thumbnail = self.Thumbnail,
			ThumbnailSize = self.ThumbnailSize,
			Buttons = self.Buttons,
		}, width)
		local changedHeight = nextHeight ~= self.Height
		self.Height = nextHeight
		root.Size = UDim2.fromOffset(width, nextHeight)
		if thumbnailFrame then
			thumbnailFrame:Destroy()
			thumbnailFrame, thumbnailObj = nil, nil
		end
		if imageObj then
			imageObj:Destroy()
			imageObj = nil
		end
		if lockObj then
			lockObj:Destroy()
			lockObj = nil
		end
		clearButtons()
		local cursorY = 16
		if self.Thumbnail then
			local thumbH = math.clamp(tonumber(
				self.ThumbnailSize) or 80, 40, 160)
			thumbnailFrame = frame(root, 16, cursorY,
				width - 32, thumbH, C.black, 14)
			thumbnailFrame.ZIndex = baseZ + 1
			thumbnailFrame.ClipsDescendants = true
			stroke(thumbnailFrame, C.border, 1, 0.45)
			local fitSize = math.min(thumbH, width - 32)
			thumbnailObj = seoulElementIcon(thumbnailFrame,
				self.Thumbnail,
				math.floor((width - 32 - fitSize) / 2),
				math.floor((thumbH - fitSize) / 2),
				fitSize, C.icon)
			if thumbnailObj:IsA("ImageLabel") then
				thumbnailObj.ScaleType =
					Enum.ScaleType.Fit
			end
			thumbnailObj.ZIndex = baseZ + 2
			self.ThumbnailFrame = thumbnailFrame
			self.ThumbnailImage = thumbnailObj
			cursorY += thumbH + 12
		else
			self.ThumbnailFrame, self.ThumbnailImage = nil, nil
		end
		local imageSize = self.Image
			and math.clamp(tonumber(self.ImageSize)
				or 30, 18, 48) or 0
		if self.Image then
			imageObj = seoulElementIcon(root, self.Image,
				16, cursorY, imageSize, C.icon)
			imageObj.ZIndex = baseZ + 1
		elseif self.Icon then
			imageSize = 30
			imageObj = seoulElementIcon(root, self.Icon,
				16, cursorY + 2, 26, C.icon)
			imageObj.ZIndex = baseZ + 1
		end
		local titleY = cursorY
		local textX = 16
			+ (imageSize > 0 and imageSize + 12 or 0)
		local textW = math.max(60, width - textX - 16
			- (self.Locked and 24 or 0))
		local titleLines = seoulWrapLines(
			self.Title or "Paragraph", textW, 8)
		titleLabel.Text = tostring(self.Title or "")
		titleLabel.Position = UDim2.fromOffset(textX, cursorY)
		titleLabel.Size = UDim2.fromOffset(textW,
			titleLines * 20)
		titleLabel.TextColor3 = self.Locked and C.dim or C.text
		local descLines = self.Desc
			and seoulWrapLines(self.Desc, textW, 6.5) or 0
		descLabel.Text = tostring(self.Desc or "")
		descLabel.Visible = self.Desc ~= nil
		descLabel.Position = UDim2.fromOffset(textX,
			cursorY + titleLines * 20 + 4)
		descLabel.Size = UDim2.fromOffset(textW,
			math.max(18, descLines * 18))
		descLabel.TextColor3 = self.Locked and C.dim or C.muted
		local headH = math.max(imageSize,
			titleLines * 20
				+ (descLines > 0 and 4 + descLines * 18 or 0))
		cursorY += headH
		if self.Locked then
			lockObj = icon(root, "lock", width - 32,
				titleY + 2, 16, C.dim)
			lockObj.ZIndex = baseZ + 2
			self.LockIcon = lockObj
		else
			self.LockIcon = nil
		end
		if #self.Buttons > 0 then
			cursorY += 14
			local gap = 8
			local btnW = math.floor((width - 32
				- gap * (#self.Buttons - 1))
				/ #self.Buttons)
			for index, buttonConfig in
				ipairs(self.Buttons) do
				local base, hover, edge, textColor =
					seoulVariantColors(
						buttonConfig.Variant or "Secondary")
				if self.Locked then
					base, hover, edge = C.black, C.black, C.border
					textColor = C.dim
				elseif buttonConfig.Icon == "x"
					or seoulIsCloseTitle(
						buttonConfig.Title) then
					-- Close/Cancel/Dismiss: red hover
					-- only; resting border/background
					-- stay the variant's own colors.
					hover = SEOUL_CLOSE_HOVER_COLOR
				end
				local btn = button(root, "",
					16 + (index - 1) * (btnW + gap),
					cursorY, btnW, 38, 13)
				btn.ZIndex = baseZ + 1
				btn.BackgroundColor3 = base
				btn:SetAttribute("SeoulBaseColor",
					seoulHex(base))
				btn:SetAttribute("SeoulHoverColor",
					seoulHex(hover))
				local edgeObj = btn:FindFirstChildOfClass(
					"UIStroke")
				if edgeObj then
					edgeObj.Color = edge
					edgeObj.Transparency = 0.05
				end
				btn:SetAttribute("SeoulHoverStrokeColor",
					seoulHex(edge))
				if not self.Locked
					and (buttonConfig.Icon == "x"
						or seoulIsCloseTitle(
							buttonConfig.Title)) then
					seoulCloseTextButtonHover(btn)
				end
				local btnIcon = nil
				if buttonConfig.Icon then
					btnIcon = seoulElementIcon(btn,
						buttonConfig.Icon, 14, 11, 16,
						textColor)
					btnIcon.ZIndex = baseZ + 2
				end
				local btnLabel = label(btn,
					tostring(buttonConfig.Title or "Button"),
					buttonConfig.Icon and 38 or 12, 0,
					btnW - (buttonConfig.Icon and 50 or 24),
					38, 13, FONTM, textColor,
					buttonConfig.Icon
						and Enum.TextXAlignment.Left
						or Enum.TextXAlignment.Center)
				btnLabel.ZIndex = baseZ + 2
				btnLabel.TextTruncate =
					Enum.TextTruncate.AtEnd
				if not self.Locked
					and (buttonConfig.Icon == "x"
						or seoulIsCloseTitle(
							buttonConfig.Title)) then
					seoulHover(btn, function()
						TweenService:Create(btnLabel,
							TweenInfo.new(0.15), {
								TextColor3 =
									Color3.new(1, 1, 1),
							}):Play()
						seoulTweenIconColor(btnIcon,
							Color3.new(1, 1, 1))
					end, function()
						TweenService:Create(btnLabel,
							TweenInfo.new(0.15), {
								TextColor3 = textColor,
							}):Play()
						seoulTweenIconColor(btnIcon,
							textColor)
					end)
				end
				btn.MouseButton1Click:Connect(function()
					if self._destroyed then return end
					if self.Locked then
						seoulLockedToast(self.Title)
						return
					end
					SeoulSafeCallback(buttonConfig.Callback)
				end)
				table.insert(buttonObjs, btn)
			end
		end
		if changedHeight and self._onHeightChanged then
			SeoulSafeCallback(self._onHeightChanged,
				nextHeight)
		end
	end
	function self:SetTitle(text)
		self.Title = text
		layoutParagraph()
	end
	function self:SetDesc(text)
		self.Desc = text
		layoutParagraph()
	end
	function self:SetImage(value, size)
		self.Image = value
		if size ~= nil then self.ImageSize = size end
		layoutParagraph()
	end
	function self:SetThumbnail(value, size)
		self.Thumbnail = value
		if size ~= nil then self.ThumbnailSize = size end
		layoutParagraph()
	end
	function self:SetButtons(nextButtons)
		self.Buttons = {}
		if typeof(nextButtons) == "table" then
			for _, buttonConfig in ipairs(nextButtons) do
				if typeof(buttonConfig) == "table"
					and #self.Buttons < 3 then
					table.insert(self.Buttons, buttonConfig)
				end
			end
		end
		layoutParagraph()
	end
	function self:SetPosition(newX, newY)
		x, y = newX, newY
		root.Position = UDim2.fromOffset(x, y)
	end
	function self:SetWidth(newWidth)
		width = math.max(160, newWidth or width)
		self.Width = width
		layoutParagraph()
	end
	function self:SetVisible(visible)
		root.Visible = visible == true
	end
	function self:Lock()
		self.Locked = true
		layoutParagraph()
	end
	function self:Unlock()
		self.Locked = false
		layoutParagraph()
	end
	function self:Destroy()
		if self._destroyed then return false end
		self._destroyed = true
		root:Destroy()
		return true
	end
	self.TitleLabel, self.DescLabel = titleLabel, descLabel
	layoutParagraph()
	return self
end

-- SeoulColorpicker: formal Colorpicker Element. The row
-- shows a swatch, hex, and transparency; clicking opens
-- a modal picker inside the Window (never clipped by
-- its Group): saturation/value area, hue slider,
-- transparency slider, old/new preview, hex + RGB
-- inputs, Cancel / Apply. Dragging or typing only
-- changes the draft preview; Apply commits and fires
-- Callback(color, transparency), Cancel / Escape /
-- outside tap / X keeps the old color. Lock blocks
-- opening, never Set/config Load. Config stores
-- { Color = "#RRGGBB", Transparency = number } and
-- loads it back as Color3. The chosen color is user
-- data: theme changes never recolor it.
--   local Colorpicker = Group:Colorpicker({
--       Title = "Accent Color",
--       Desc = "Choose the menu accent color",
--       Icon = "palette",
--       Value = Color3.fromRGB(53, 112, 232),
--       Transparency = 0, Flag = "AccentColor",
--       Locked = false,
--       Callback = function(color, transparency)
--           -- color is Color3, transparency 0..1
--       end,
--   })
--   Colorpicker:Set(Color3.fromRGB(69, 216, 242), 0)
SeoulColorpickerOpen = nil
function SeoulColorpicker(config)
	config = config or {}
	local root, x, y, width = seoulElementRoot(config, 62)
	local baseZ = config.ZIndex or 1
	local initialColor = seoulParseColor(config.Value)
		or C.accent
	local self = {
		Type = "Colorpicker", Title = config.Title,
		Desc = config.Desc, Icon = config.Icon,
		Value = initialColor,
		Transparency = math.clamp(
			tonumber(config.Transparency) or 0, 0, 1),
		Flag = config.Flag,
		Locked = config.Locked == true,
		Width = width, Height = 62,
		Root = root, Objects = { { root, 0, 0 } },
		_destroyed = false, _onHeightChanged = nil,
		_container = nil, IsOpen = false,
	}
	local titleLabel = label(root, config.Title or "",
		18, 0, width - 36, 18, 13, FONTM, C.muted)
	titleLabel.ZIndex = baseZ
	titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
	local field = button(root, "", 18, 20, width - 36, 34, 13)
	field.ZIndex = baseZ
	local fieldStroke = field:FindFirstChildOfClass("UIStroke")
	local iconObj = nil
	-- Fine, muted checker behind a full-size rounded
	-- preview: opaque color covers it completely and
	-- transparency reveals it. The tones are deliberately
	-- mid-grey-blue, not near-white: at 52% transparency
	-- a #E2E8F0 checker washed the blue tint almost out.
	-- ClipsDescendants only clips to the rectangle, so
	-- square cells used to poke past the rounded corners.
	-- Instead the checker is clipped by 2px-high strips
	-- whose left/right inset follows the corner circle,
	-- keeping every cell inside the rounded shape while
	-- the base tone fills the corner arcs. One stroke on
	-- the base only; the preview has no inset or stroke,
	-- so there is no double frame.
	local function checkerSwatch(parent, cx, cy, cw, ch,
		radius, z)
		local base = frame(parent, cx, cy, cw, ch,
			Color3.fromHex("#B7C3D6"), radius)
		base.ZIndex = z
		base.ClipsDescendants = true
		seoulUnbindColor(base, "BackgroundColor3")
		stroke(base, C.outlineBright, 1, 0.05)
		local cell = 6
		local stripH = 2
		local cols = math.ceil(cw / cell)
		local rows = math.ceil(ch / stripH)
		local cornerR = math.min(radius, cw / 2, ch / 2)
		local function edgeInset(edgeY)
			-- Horizontal distance from the side edge to
			-- the corner arc at height edgeY.
			if edgeY >= cornerR then return 0 end
			local dy = cornerR - edgeY
			return cornerR
				- math.sqrt(math.max(0,
					cornerR * cornerR - dy * dy))
		end
		for row = 0, rows - 1 do
			local rowY = row * stripH
			local rowH = math.min(stripH, ch - rowY)
			local patternRow = math.floor(rowY / cell)
			local inset = math.ceil(math.max(
				edgeInset(rowY),
				edgeInset(ch - rowY - rowH)))
			local strip = frame(base, inset, rowY,
				cw - inset * 2, rowH,
				Color3.new(1, 1, 1), 0)
			strip.BackgroundTransparency = 1
			strip.ZIndex = z
			strip.ClipsDescendants = true
			seoulUnbindColor(strip, "BackgroundColor3")
			for col = 0, cols - 1 do
				if (patternRow + col) % 2 == 1 then
					local c = frame(strip,
						col * cell - inset, 0, cell, rowH,
						Color3.fromHex("#7F8FA9"), 0)
					c.ZIndex = z
					seoulUnbindColor(c, "BackgroundColor3")
				end
			end
		end
		local preview = frame(base, 0, 0, cw, ch,
			Color3.new(1, 1, 1), radius)
		preview.ZIndex = z + 1
		seoulUnbindColor(preview, "BackgroundColor3")
		return base, preview
	end
	local swatchBase, swatch = checkerSwatch(field, 8, 6,
		36, 22, 7, baseZ + 1)
	local hexLabel = label(field, seoulHex(self.Value),
		54, 0, 90, 34, 13, FONTB, C.text)
	hexLabel.ZIndex = baseZ + 1
	local alphaLabel = label(field, "", 150, 0,
		width - 220, 34, 13, FONT, C.muted)
	alphaLabel.ZIndex = baseZ + 1
	alphaLabel.TextTruncate = Enum.TextTruncate.AtEnd
	local chevron = icon(field, "chevron-down",
		width - 36 - 34, 9, 16, C.icon)
	chevron.ZIndex = baseZ + 1
	local lockObj = nil
	local modalDim = nil
	local modalConnections = {}
	local function layoutColorpicker()
		titleLabel.Text = tostring(self.Title or "")
			.. (self.Desc and "  ·  " .. tostring(self.Desc)
				or "")
		titleLabel.Size = UDim2.fromOffset(width - 36, 18)
		titleLabel.TextColor3 = self.Locked and C.dim or C.muted
		field.Size = UDim2.fromOffset(width - 36, 34)
		field.BackgroundColor3 = self.Locked
			and C.deep or C.element
		field:SetAttribute("SeoulBaseColor",
			seoulHex(self.Locked and C.deep or C.element))
		field:SetAttribute("SeoulHoverColor",
			seoulHex(self.Locked and C.deep or C.hover))
		if iconObj then
			iconObj:Destroy()
			iconObj = nil
		end
		if lockObj then
			lockObj:Destroy()
			lockObj = nil
		end
		local swatchX = 8
		if self.Icon ~= nil then
			iconObj = seoulElementIcon(field, self.Icon,
				12, 8, 18, self.Locked and C.dim or C.icon)
			iconObj.ZIndex = baseZ + 1
			swatchX = 40
		end
		swatchBase.Position = UDim2.fromOffset(swatchX, 6)
		swatch.BackgroundColor3 = self.Value
		swatch.BackgroundTransparency = self.Transparency
		hexLabel.Position = UDim2.fromOffset(swatchX + 46, 0)
		hexLabel.Text = seoulHex(self.Value)
		hexLabel.TextColor3 = self.Locked and C.dim or C.text
		alphaLabel.Position = UDim2.fromOffset(
			swatchX + 142, 0)
		alphaLabel.Size = UDim2.fromOffset(
			math.max(40, width - swatchX - 226), 34)
		alphaLabel.Text = "Alpha "
			.. tostring(math.floor(
				self.Transparency * 100 + 0.5)) .. "%"
		alphaLabel.TextColor3 = self.Locked and C.dim or C.muted
		chevron.Position = UDim2.fromOffset(
			width - 36 - 34, 9)
		chevron.Visible = not self.Locked
		if self.Locked then
			lockObj = icon(field, "lock",
				width - 36 - 34, 9, 16, C.dim)
			lockObj.ZIndex = baseZ + 1
		end
		if fieldStroke then
			fieldStroke.Color = self.IsOpen
				and C.accentBright or C.border
			fieldStroke.Transparency = self.IsOpen and 0 or 0.05
		end
	end
	function self:Set(color, transparency, fireCallback)
		local parsed = seoulParseColor(color)
		if not parsed then return false end
		self.Value = parsed
		if transparency ~= nil then
			self.Transparency = math.clamp(
				tonumber(transparency) or 0, 0, 1)
		end
		layoutColorpicker()
		if fireCallback then
			SeoulSafeCallback(config.Callback,
				self.Value, self.Transparency)
			seoulFlagChanged(self)
		end
		return true
	end
	function self:ConfigValue()
		return {
			Color = seoulHex(self.Value),
			Transparency = self.Transparency,
		}
	end
	function self:ApplyConfig(value)
		if typeof(value) ~= "table" then return false end
		return self:Set(value.Color,
			value.Transparency, true)
	end
	function self:SetTitle(text)
		self.Title = text
		layoutColorpicker()
	end
	function self:SetDesc(text)
		self.Desc = text
		layoutColorpicker()
	end
	function self:SetIcon(value)
		self.Icon = value
		layoutColorpicker()
	end
	function self:SetPosition(newX, newY)
		x, y = newX, newY
		root.Position = UDim2.fromOffset(x, y)
	end
	function self:SetWidth(newWidth)
		width = math.max(160, newWidth or width)
		self.Width = width
		layoutColorpicker()
	end
	function self:SetVisible(visible)
		root.Visible = visible == true
	end
	function self:Lock()
		self.Locked = true
		if self.IsOpen then self:Close() end
		layoutColorpicker()
	end
	function self:Unlock()
		self.Locked = false
		layoutColorpicker()
	end
	function self:Close()
		if modalDim then
			modalDim:Destroy()
			modalDim = nil
		end
		for _, connection in ipairs(modalConnections) do
			connection:Disconnect()
		end
		modalConnections = {}
		if SeoulColorpickerOpen == self then
			SeoulColorpickerOpen = nil
		end
		self.IsOpen = false
		seoulSetHoverBlocked(false, "Colorpicker")
		layoutColorpicker()
		return true
	end
	function self:Open()
		if self._destroyed then return false end
		if self.Locked then
			seoulLockedToast(self.Title)
			return false
		end
		if self.IsOpen then return true end
		local currentWindow = SeoulUI
			and SeoulUI._currentWindow
		local main = currentWindow and currentWindow.Frame
		if not main then
			warn("[Seoul UI] Colorpicker needs a Window")
			return false
		end
		if SeoulColorpickerOpen
			and SeoulColorpickerOpen ~= self then
			SeoulColorpickerOpen:Close()
		end
		SeoulDropdownCloseAll()
		SeoulColorpickerOpen = self
		self.IsOpen = true
		seoulSetHoverBlocked(true, "Colorpicker")
		local windowW = main.Size.X.Offset
		local windowH = main.Size.Y.Offset
		local draftH, draftS, draftV =
			self.Value:ToHSV()
		local draftAlpha = self.Transparency
		local function draftColor()
			return Color3.fromHSV(draftH, draftS, draftV)
		end
		modalDim = frame(main, 0, 0, windowW, windowH,
			Color3.fromHex("#04070F"), 18)
		modalDim.BackgroundTransparency = 0.45
		modalDim.ZIndex = 65
		seoulUnbindColor(modalDim, "BackgroundColor3")
		local blocker = mk("TextButton", modalDim, {
			Text = "", Position = UDim2.fromOffset(0, 0),
			Size = UDim2.fromOffset(windowW, windowH),
			BackgroundTransparency = 1,
			AutoButtonColor = false, ZIndex = 65,
		})
		blocker:SetAttribute("SeoulHoverExempt", true)
		blocker.MouseButton1Click:Connect(function()
			self:Close()
		end)
		local cardW = math.min(440, windowW - 32)
		-- Auto-fit: header 58 + SV + hue 32 + status/buttons/
		-- bottom padding 96. No dead band under the sliders.
		local svH = math.clamp(windowH - 32 - 186, 120, 214)
		local cardH = 186 + svH
		local card = frame(modalDim,
			(windowW - cardW) / 2, (windowH - cardH) / 2,
			cardW, cardH, C.panel, 16)
		card.ZIndex = 66
		card.ClipsDescendants = true
		gradient(card, C.panelTop, C.panel, 90)
		stroke(card, C.accent2)
		local cardBlocker = mk("TextButton", card, {
			Text = "", Position = UDim2.fromOffset(0, 0),
			Size = UDim2.fromOffset(cardW, cardH),
			BackgroundTransparency = 1,
			AutoButtonColor = false, ZIndex = 66,
		})
		cardBlocker:SetAttribute("SeoulHoverExempt", true)
		local headIcon = seoulElementIcon(card,
			self.Icon or "palette", 24, 18, 22, C.icon)
		headIcon.ZIndex = 68
		local headTitle = label(card,
			tostring(self.Title or "Colorpicker"),
			56, 14, cardW - 116, 30, 17, FONTB, C.text)
		headTitle.ZIndex = 68
		headTitle.TextTruncate = Enum.TextTruncate.AtEnd
		local closeBtn = mk("TextButton", card, {
			Text = "",
			Position = UDim2.fromOffset(cardW - 60, 10),
			Size = UDim2.fromOffset(40, 40),
			BackgroundTransparency = 1,
			AutoButtonColor = false, ZIndex = 68,
		})
		closeBtn:SetAttribute("SeoulHoverExempt", true)
		local closeCircle = seoulCloseCircle(closeBtn, 3, 3,
			34, 68)
		local closeIcon = icon(closeBtn, "x", 10, 10, 20, C.icon)
		closeIcon.ZIndex = 69
		seoulCloseHover(closeBtn, closeCircle, closeIcon,
			function() return C.icon end)
		closeBtn.MouseButton1Click:Connect(function()
			self:Close()
		end)
		local innerW = cardW - 48
		local svW = math.min(228, innerW - 156)
		local svX, svY = 24, 58
		local svBase = frame(card, svX, svY, svW, svH,
			Color3.fromHSV(draftH, 1, 1), 12)
		svBase.ZIndex = 67
		svBase.ClipsDescendants = true
		seoulUnbindColor(svBase, "BackgroundColor3")
		stroke(svBase, C.outlineBright, 1, 0.1)
		local whiteOverlay = frame(svBase, 0, 0, svW, svH,
			Color3.new(1, 1, 1), 12)
		whiteOverlay.ZIndex = 68
		seoulUnbindColor(whiteOverlay, "BackgroundColor3")
		mk("UIGradient", whiteOverlay, {
			Color = ColorSequence.new(Color3.new(1, 1, 1)),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Rotation = 0,
		})
		local blackOverlay = frame(svBase, 0, 0, svW, svH,
			Color3.new(0, 0, 0), 12)
		blackOverlay.ZIndex = 68
		seoulUnbindColor(blackOverlay, "BackgroundColor3")
		mk("UIGradient", blackOverlay, {
			Color = ColorSequence.new(Color3.new(0, 0, 0)),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(1, 0),
			}),
			Rotation = 90,
		})
		local svKnob = frame(svBase, 0, 0, 12, 12,
			draftColor(), 6)
		svKnob.ZIndex = 70
		seoulUnbindColor(svKnob, "BackgroundColor3")
		stroke(svKnob, Color3.new(1, 1, 1), 2, 0)
		local svHit = mk("TextButton", card, {
			Text = "",
			Position = UDim2.fromOffset(svX, svY),
			Size = UDim2.fromOffset(svW, svH),
			BackgroundTransparency = 1,
			AutoButtonColor = false, ZIndex = 71,
		})
		svHit:SetAttribute("SeoulHoverExempt", true)
		local hueY = svY + svH + 14
		local hueBar = frame(card, svX, hueY, svW, 18,
			Color3.new(1, 1, 1), 9)
		hueBar.ZIndex = 67
		hueBar.ClipsDescendants = true
		seoulUnbindColor(hueBar, "BackgroundColor3")
		mk("UIGradient", hueBar, {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0,
					Color3.fromRGB(255, 0, 0)),
				ColorSequenceKeypoint.new(0.17,
					Color3.fromRGB(255, 255, 0)),
				ColorSequenceKeypoint.new(0.33,
					Color3.fromRGB(0, 255, 0)),
				ColorSequenceKeypoint.new(0.5,
					Color3.fromRGB(0, 255, 255)),
				ColorSequenceKeypoint.new(0.67,
					Color3.fromRGB(0, 0, 255)),
				ColorSequenceKeypoint.new(0.83,
					Color3.fromRGB(255, 0, 255)),
				ColorSequenceKeypoint.new(1,
					Color3.fromRGB(255, 0, 0)),
			}),
			Rotation = 0,
		})
		stroke(hueBar, C.outlineBright, 1, 0.25)
		-- Knob 12px + 2px stroke, inset 3px: the whole
		-- knob stays inside the 18px track at 0 and 1,
		-- centered vertically (3 + 12 + 3 = 18).
		local hueKnob = frame(card, svX + 3, hueY + 3, 12, 12,
			draftColor(), 6)
		hueKnob.ZIndex = 69
		seoulUnbindColor(hueKnob, "BackgroundColor3")
		stroke(hueKnob, Color3.new(1, 1, 1), 2, 0)
		local hueHit = mk("TextButton", card, {
			Text = "",
			Position = UDim2.fromOffset(svX, hueY - 8),
			Size = UDim2.fromOffset(svW, 34),
			BackgroundTransparency = 1,
			AutoButtonColor = false, ZIndex = 71,
		})
		hueHit:SetAttribute("SeoulHoverExempt", true)
		local sideX = svX + svW + 14
		local sideW = cardW - sideX - 24
		-- Old/New: bright checker base + full-size
		-- rounded preview with real BackgroundTransparency.
		-- Old is the committed value, New is the draft.
		local sideScale = math.clamp((svH + 32) / 246,
			0.72, 1)
		local function sideY(baseY)
			return 58 + (baseY - 58) * sideScale
		end
		local swatchW = (sideW - 8) / 2
		local swatchH = math.max(32, 40 * sideScale)
		label(card, "Old", sideX, 58, swatchW, 16,
			13, FONTM, C.muted).ZIndex = 68
		label(card, "New", sideX + swatchW + 8, 58,
			swatchW, 16, 13, FONTM, C.muted).ZIndex = 68
		local _, oldPreview = checkerSwatch(card, sideX, 76,
			swatchW, swatchH, 9, 67)
		oldPreview.BackgroundColor3 = self.Value
		oldPreview.BackgroundTransparency = self.Transparency
		local _, newPreview = checkerSwatch(card,
			sideX + swatchW + 8, 76, swatchW, swatchH, 9, 67)
		newPreview.BackgroundColor3 = draftColor()
		newPreview.BackgroundTransparency = draftAlpha
		local function pickerInput(px, py, pw, text)
			local box = mk("TextBox", card, {
				Text = text,
				Position = UDim2.fromOffset(px, py),
				Size = UDim2.fromOffset(pw, 34),
				BackgroundColor3 = C.element,
				BorderSizePixel = 0,
				TextSize = 13, Font = FONTB,
				TextColor3 = C.text,
				PlaceholderColor3 = C.dim,
				TextXAlignment = Enum.TextXAlignment.Center,
				ClearTextOnFocus = false, ZIndex = 68,
			})
			corner(box, 9)
			stroke(box, C.border, 1, 0.05)
			box:SetAttribute("SeoulHoverExempt", true)
			box.Focused:Connect(function()
				seoulFocusStroke(box, true)
			end)
			box.FocusLost:Connect(function()
				seoulFocusStroke(box, false)
			end)
			return box
		end
		label(card, "Hex", sideX, sideY(126), sideW, 16,
			13, FONTM, C.muted).ZIndex = 68
		local hexBox = pickerInput(sideX, sideY(144), sideW,
			seoulHex(draftColor()))
		label(card, "RGB", sideX, sideY(188), sideW, 16,
			13, FONTM, C.muted).ZIndex = 68
		local rgbTotal = sideW - 16
		local rgbW = math.floor(rgbTotal / 3)
		local rgbRem = rgbTotal - rgbW * 3
		local redW = rgbW + (rgbRem > 0 and 1 or 0)
		local greenW = rgbW + (rgbRem > 1 and 1 or 0)
		local blueW = rgbW
		local redBox = pickerInput(sideX, sideY(206), redW, "0")
		local greenBox = pickerInput(
			sideX + redW + 8, sideY(206), greenW, "0")
		local blueBox = pickerInput(
			sideX + redW + greenW + 16, sideY(206), blueW, "0")
		local alphaTitle = label(card,
			"Transparency 0%", sideX, sideY(252), sideW, 16,
			13, FONTM, C.muted)
		alphaTitle.ZIndex = 68
		local alphaY = sideY(272)
		-- Checker pill + full-pill color overlay whose
		-- gradient alpha goes 0 -> 1, so the right end
		-- shows pure checker. No inner stroke/inset.
		local alphaBase, alphaFill = checkerSwatch(card,
			sideX, alphaY, sideW, 18, 9, 67)
		alphaFill.BackgroundColor3 = Color3.new(1, 1, 1)
		local alphaGradient = mk("UIGradient", alphaFill, {
			Color = ColorSequence.new(draftColor(),
				draftColor()),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Rotation = 0,
		})
		local alphaGradientColor = draftColor()
		local alphaKnob = frame(card, sideX + 3, alphaY + 3,
			12, 12, draftColor(), 6)
		alphaKnob.ZIndex = 70
		seoulUnbindColor(alphaKnob, "BackgroundColor3")
		stroke(alphaKnob, Color3.new(1, 1, 1), 2, 0)
		local alphaHit = mk("TextButton", card, {
			Text = "",
			Position = UDim2.fromOffset(sideX, alphaY - 8),
			Size = UDim2.fromOffset(sideW, 34),
			BackgroundTransparency = 1,
			AutoButtonColor = false, ZIndex = 71,
		})
		alphaHit:SetAttribute("SeoulHoverExempt", true)
		local statusLabel = label(card, "", 24,
			cardH - 92, innerW, 18, 13, FONT,
			Color3.fromHex("#FFD60A"))
		statusLabel.ZIndex = 68
		seoulUnbindColor(statusLabel, "TextColor3")
		local function renderDraft()
			local color = draftColor()
			svBase.BackgroundColor3 =
				Color3.fromHSV(draftH, 1, 1)
			svKnob.Position = UDim2.fromOffset(
				math.clamp(draftS * svW - 6, 3, svW - 15),
				math.clamp((1 - draftV) * svH - 6,
					3, svH - 15))
			svKnob.BackgroundColor3 = color
			hueKnob.Position = UDim2.fromOffset(
				svX + 3 + draftH * (svW - 18), hueY + 3)
			hueKnob.BackgroundColor3 =
				Color3.fromHSV(draftH, 1, 1)
			newPreview.BackgroundColor3 = color
			newPreview.BackgroundTransparency = draftAlpha
			if alphaGradientColor ~= color then
				alphaGradientColor = color
				alphaGradient.Color =
					ColorSequence.new(color, color)
			end
			alphaKnob.Position = UDim2.fromOffset(
				sideX + 3 + draftAlpha * (sideW - 18),
				alphaY + 3)
			alphaKnob.BackgroundColor3 = color
			alphaTitle.Text = "Transparency "
				.. tostring(math.floor(
					draftAlpha * 100 + 0.5)) .. "%"
			if not hexBox:IsFocused() then
				hexBox.Text = seoulHex(color)
			end
			if not redBox:IsFocused() then
				redBox.Text = tostring(math.floor(
					color.R * 255 + 0.5))
			end
			if not greenBox:IsFocused() then
				greenBox.Text = tostring(math.floor(
					color.G * 255 + 0.5))
			end
			if not blueBox:IsFocused() then
				blueBox.Text = tostring(math.floor(
					color.B * 255 + 0.5))
			end
		end
		local dragMode = nil
		local function updateDrag(input)
			local pos = input.Position
			if dragMode == "sv" then
				local origin = svBase.AbsolutePosition
				local size = svBase.AbsoluteSize
				draftS = math.clamp(
					(pos.X - origin.X) / math.max(1, size.X),
					0, 1)
				draftV = 1 - math.clamp(
					(pos.Y - origin.Y) / math.max(1, size.Y),
					0, 1)
			elseif dragMode == "hue" then
				local origin = hueBar.AbsolutePosition
				local size = hueBar.AbsoluteSize
				draftH = math.clamp(
					(pos.X - origin.X - 9)
					/ math.max(1, size.X - 18),
					0, 0.999999)
			elseif dragMode == "alpha" then
				local origin = alphaBase.AbsolutePosition
				local size = alphaBase.AbsoluteSize
				draftAlpha = math.clamp(
					(pos.X - origin.X - 9)
					/ math.max(1, size.X - 18),
					0, 1)
			else
				return
			end
			statusLabel.Text = ""
			renderDraft()
		end
		local function bindDrag(hitObj, mode)
			hitObj.InputBegan:Connect(function(input)
				if input.UserInputType
					== Enum.UserInputType.MouseButton1
					or input.UserInputType
						== Enum.UserInputType.Touch then
					dragMode = mode
					updateDrag(input)
				end
			end)
		end
		bindDrag(svHit, "sv")
		bindDrag(hueHit, "hue")
		bindDrag(alphaHit, "alpha")
		table.insert(modalConnections,
			UIS.InputChanged:Connect(function(input)
				if dragMode and (input.UserInputType
					== Enum.UserInputType.MouseMovement
					or input.UserInputType
						== Enum.UserInputType.Touch) then
					updateDrag(input)
				end
			end))
		table.insert(modalConnections,
			UIS.InputEnded:Connect(function(input)
				if input.UserInputType
					== Enum.UserInputType.MouseButton1
					or input.UserInputType
						== Enum.UserInputType.Touch then
					dragMode = nil
				end
			end))
		table.insert(modalConnections,
			UIS.InputBegan:Connect(
				function(input, gameProcessed)
					if input.KeyCode == Enum.KeyCode.Escape
						and not gameProcessed
						and not UIS:GetFocusedTextBox() then
						self:Close()
					end
				end))
		hexBox.FocusLost:Connect(function()
			local text = string.gsub(hexBox.Text,
				"^%s*(.-)%s*$", "%1")
			if string.sub(text, 1, 1) ~= "#" then
				text = "#" .. text
			end
			local parsed = nil
			if string.match(text, "^#%x%x%x%x%x%x$") then
				parsed = seoulParseColor(text)
			end
			if parsed then
				draftH, draftS, draftV = parsed:ToHSV()
				statusLabel.Text = ""
			else
				statusLabel.Text =
					"Enter a hex color like #3570E8."
			end
			renderDraft()
		end)
		local function rgbChanged()
			local red = tonumber(redBox.Text)
			local green = tonumber(greenBox.Text)
			local blue = tonumber(blueBox.Text)
			local function valid(channel)
				return channel ~= nil
					and channel >= 0 and channel <= 255
					and channel == math.floor(channel)
			end
			if valid(red) and valid(green) and valid(blue) then
				local parsed = Color3.fromRGB(
					red, green, blue)
				draftH, draftS, draftV = parsed:ToHSV()
				statusLabel.Text = ""
			else
				statusLabel.Text =
					"RGB values must be whole numbers 0-255."
			end
			renderDraft()
		end
		redBox.FocusLost:Connect(rgbChanged)
		greenBox.FocusLost:Connect(rgbChanged)
		blueBox.FocusLost:Connect(rgbChanged)
		local cancelBtn = button(card, "Cancel",
			24, cardH - 62, (innerW - 8) / 2, 38, 13)
		cancelBtn.ZIndex = 68
		cancelBtn:SetAttribute("SeoulHoverExempt", true)
		local cancelBase, cancelHover, cancelEdge =
			seoulVariantColors("Tertiary")
		cancelBtn.BackgroundColor3 = cancelBase
		cancelBtn:SetAttribute("SeoulBaseColor",
			seoulHex(cancelBase))
		cancelBtn:SetAttribute("SeoulHoverColor",
			seoulHex(cancelHover))
		local cancelStroke =
			cancelBtn:FindFirstChildOfClass("UIStroke")
		if cancelStroke then cancelStroke.Color = cancelEdge end
		-- Cancel: soft-red hover, resting Tertiary look.
		seoulCloseTextButtonHover(cancelBtn)
		cancelBtn.MouseButton1Click:Connect(function()
			self:Close()
		end)
		local applyBtn = button(card, "Apply",
			24 + (innerW + 8) / 2, cardH - 62,
			(innerW - 8) / 2, 38, 13)
		applyBtn.ZIndex = 68
		applyBtn:SetAttribute("SeoulHoverExempt", true)
		local applyBase, applyHover, applyEdge =
			seoulVariantColors("Primary")
		applyBtn.BackgroundColor3 = applyBase
		applyBtn:SetAttribute("SeoulBaseColor",
			seoulHex(applyBase))
		applyBtn:SetAttribute("SeoulHoverColor",
			seoulHex(applyHover))
		local applyStroke =
			applyBtn:FindFirstChildOfClass("UIStroke")
		if applyStroke then applyStroke.Color = applyEdge end
		applyBtn.MouseButton1Click:Connect(function()
			local color = draftColor()
			local alpha = draftAlpha
			self:Close()
			self:Set(color, alpha, true)
		end)
		renderDraft()
		layoutColorpicker()
		return true
	end
	field.MouseButton1Click:Connect(function()
		if self._destroyed then return end
		if self.Locked then
			seoulLockedToast(self.Title)
		elseif self.IsOpen then
			self:Close()
		else
			self:Open()
		end
	end)
	function self:Destroy()
		if self._destroyed then return false end
		self._destroyed = true
		if self.IsOpen then self:Close() end
		SeoulUnregisterFlag(self)
		root:Destroy()
		return true
	end
	self.Field = field
	self.TitleLabel = titleLabel
	layoutColorpicker()
	SeoulRegisterFlag(self)
	return self
end

-- SeoulInformation: plain Information block, the
-- Seoul Hub box pattern: a bold Title line and a
-- wrapped muted Desc under it, no box of its own
-- (unlike Paragraph). Display only: Flag is ignored
-- and nothing is saved. Text sizes default to the
-- Seoul UI standard (14/13); a hub matching a
-- reference layout can pass exact sizes, e.g.
-- TitleTextSize = 12, DescTextSize = 11,
-- TitleHeight = 18, DescLineHeight = 15.
--   local Info = Group:Information({
--       Title = "Farm Information",
--       Desc = "Pick a map and grass first.",
--   })
local function seoulInformationMetrics(infoConfig)
	infoConfig = infoConfig or {}
	local function num(value, fallback)
		return tonumber(value) or fallback
	end
	return {
		TitleTextSize = num(infoConfig.TitleTextSize, 14),
		DescTextSize = num(infoConfig.DescTextSize, 13),
		TitleHeight = num(infoConfig.TitleHeight, 20),
		DescLineHeight = num(infoConfig.DescLineHeight, 18),
	}
end
function SeoulInformationHeight(infoConfig, infoWidth)
	infoConfig = infoConfig or {}
	local metrics = seoulInformationMetrics(infoConfig)
	local width = math.max(160, infoWidth or 792)
	local height = 0
	if infoConfig.Title and infoConfig.Title ~= "" then
		height += metrics.TitleHeight
	end
	if infoConfig.Desc and infoConfig.Desc ~= "" then
		local lines = seoulWrapLines(infoConfig.Desc,
			width, metrics.DescTextSize * 0.55)
		height += lines * metrics.DescLineHeight
	end
	return math.max(height, metrics.TitleHeight)
end
function SeoulInformation(config)
	config = config or {}
	if config.Flag ~= nil then
		warn("[Seoul UI] Information is display content "
			.. "and is never saved; Flag ignored")
	end
	local metrics = seoulInformationMetrics(config)
	local height = SeoulInformationHeight(config,
		config.Width)
	local root, x, y, width =
		seoulElementRoot(config, height)
	local baseZ = config.ZIndex or 1
	local self = {
		Type = "Information", Title = config.Title,
		Desc = config.Desc, Icon = config.Icon,
		Locked = config.Locked == true,
		Width = width, Height = height,
		Root = root, Objects = { { root, 0, 0 } },
		_destroyed = false, _onHeightChanged = nil,
		_container = nil, Metrics = metrics,
		SearchText = tostring(config.Title or "")
			.. " " .. tostring(config.Desc or ""),
	}
	local titleLabel = label(root, config.Title or "",
		0, 0, width, metrics.TitleHeight,
		metrics.TitleTextSize, FONTB, C.text)
	titleLabel.ZIndex = baseZ
	titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
	local descLabel = label(root, config.Desc or "",
		0, metrics.TitleHeight, width,
		metrics.DescLineHeight, metrics.DescTextSize,
		FONT, C.muted)
	descLabel.ZIndex = baseZ
	descLabel.TextWrapped = true
	descLabel.TextYAlignment = Enum.TextYAlignment.Top
	local function layoutInformation()
		local nextHeight = SeoulInformationHeight({
			Title = self.Title, Desc = self.Desc,
			TitleTextSize = metrics.TitleTextSize,
			DescTextSize = metrics.DescTextSize,
			TitleHeight = metrics.TitleHeight,
			DescLineHeight = metrics.DescLineHeight,
		}, width)
		local changedHeight = nextHeight ~= self.Height
		self.Height = nextHeight
		root.Size = UDim2.fromOffset(width, nextHeight)
		local hasTitle = self.Title ~= nil
			and self.Title ~= ""
		titleLabel.Text = tostring(self.Title or "")
		titleLabel.Visible = hasTitle
		titleLabel.Size = UDim2.fromOffset(width,
			metrics.TitleHeight)
		local descY = hasTitle and metrics.TitleHeight or 0
		descLabel.Text = tostring(self.Desc or "")
		descLabel.Visible = self.Desc ~= nil
			and self.Desc ~= ""
		descLabel.Position = UDim2.fromOffset(0, descY)
		descLabel.Size = UDim2.fromOffset(width,
			math.max(metrics.DescLineHeight,
				nextHeight - descY))
		self.SearchText = tostring(self.Title or "")
			.. " " .. tostring(self.Desc or "")
		if changedHeight and self._onHeightChanged then
			SeoulSafeCallback(self._onHeightChanged,
				nextHeight)
		end
	end
	function self:SetTitle(text)
		self.Title = text
		layoutInformation()
	end
	function self:SetDesc(text)
		self.Desc = text
		layoutInformation()
	end
	function self:SetPosition(newX, newY)
		x, y = newX, newY
		root.Position = UDim2.fromOffset(x, y)
	end
	function self:SetWidth(newWidth)
		local nextWidth = math.max(160, newWidth or width)
		if nextWidth == width then return end
		width = nextWidth
		self.Width = width
		layoutInformation()
	end
	function self:SetVisible(visible)
		root.Visible = visible == true
	end
	function self:Lock()
		self.Locked = true
	end
	function self:Unlock()
		self.Locked = false
	end
	function self:Destroy()
		if self._destroyed then return false end
		self._destroyed = true
		root:Destroy()
		return true
	end
	self.TitleLabel, self.DescLabel = titleLabel, descLabel
	layoutInformation()
	return self
end

-- SeoulSegmented: single-select pill row (the Seoul Hub
-- Farm Target Wild / Enraged / Keeper control), with the
-- original metrics: its own sub-panel on the shared
-- boxed-Element inset (18 from the Group edge, applied
-- by the Group layout like Paragraph/Tracker/Code;
-- corner 12, sheet fill, outline at 0.25),
-- label 12 medium at 14,6 inside it, pills 32 high
-- at y30 with corner 10 and gap 8, the active pill
-- accent blue and the rest the panel fill, both
-- outlined, hover lifting either state to the
-- sheet-top tone like Seoul Hub. Text hierarchy uses
-- theme tokens only: label Muted (readable, not dim),
-- active pill white + bold, inactive Muted + medium
-- brightening to TextSoft on hover, locked Dim (the
-- locked selection stays Muted + bold so it is still
-- identifiable), Desc Dim below the label.
-- The element is 84 high (panel 76 + the usual 8 gap),
-- or 98 with a Desc line inside the panel. Values
-- accept plain strings and
-- { Title, Icon, Value } tables (Icon is a Lucide name,
-- "rbxassetid://...", or a numeric asset id; asset icons
-- are never tinted). Value may also be a 1-based index.
-- Create/Refresh never fire Callback; clicking the
-- already-selected pill never re-fires it; Lock blocks
-- clicks, never Set, so config Load always applies.
--   local FarmTarget = Group:Segmented({
--       Title = "Farm Target",
--       Values = { "Wild", "Enraged", "Keeper" },
--       Value = "Wild", Flag = "FarmTarget",
--       Callback = function(value)
--           -- value is the selected option value
--       end,
--   })
--   FarmTarget:Set("Enraged")
--   FarmTarget:Refresh({ "Wild", "Keeper" })
function SeoulSegmentedHeight(segmentedConfig)
	return segmentedConfig and segmentedConfig.Desc
		and 98 or 84
end
function SeoulSegmented(config)
	config = config or {}
	local height = SeoulSegmentedHeight(config)
	local root, x, y, width = seoulElementRoot(config, height)
	local baseZ = config.ZIndex or 1
	local function normalizeValues(values)
		local normalized = {}
		for _, option in ipairs(values or {}) do
			if typeof(option) ~= "table" then
				table.insert(normalized, {
					Value = option,
					Label = tostring(option),
				})
			else
				local value = option.Value
				if value == nil then value = option.Title end
				if value == nil then value = option.Label end
				table.insert(normalized, {
					Value = value,
					Label = option.Label or option.Title
						or tostring(value),
					Icon = option.Icon or option.Image,
					Locked = option.Locked == true,
				})
			end
		end
		if #normalized > 6 then
			warn("[Seoul UI] Segmented shows at most "
				.. "6 options; extra options are ignored")
			while #normalized > 6 do
				table.remove(normalized)
			end
		end
		return normalized
	end
	local self = {
		Type = "Segmented", Title = config.Title,
		Desc = config.Desc, Icon = config.Icon,
		Values = normalizeValues(config.Values),
		Value = nil, Flag = config.Flag,
		Locked = config.Locked == true,
		Width = width, Height = height,
		Root = root, Objects = { { root, 0, 0 } },
		_destroyed = false, _onHeightChanged = nil,
		_container = nil,
	}
	local function findOption(value)
		for _, option in ipairs(self.Values) do
			if option.Value == value then return option end
		end
		return nil
	end
	-- Initial Value: exact option value first, then a
	-- 1-based index, then the first option. Create never
	-- fires Callback.
	if findOption(config.Value) then
		self.Value = config.Value
	elseif typeof(config.Value) == "number"
		and self.Values[config.Value] then
		self.Value = self.Values[config.Value].Value
	elseif self.Values[1] then
		self.Value = self.Values[1].Value
	end
	local panel = frame(root, 0, 0, width,
		height - 8, C.sheet, 12)
	panel.ZIndex = baseZ
	stroke(panel, C.border, 1, 0.25)
	local titleLabel = label(panel, config.Title or "",
		14, 6, width - 52, 18, 12, FONTM, C.muted)
	titleLabel.ZIndex = baseZ + 1
	titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
	local descLabel = label(panel, config.Desc or "",
		14, 24, width - 52, 16, 13, FONT, C.dim)
	descLabel.ZIndex = baseZ + 1
	descLabel.TextTruncate = Enum.TextTruncate.AtEnd
	local titleIcon = nil
	local lockObj = nil
	local pills = {}
	local function buildPills()
		for _, pill in ipairs(pills) do
			pill.Button:Destroy()
		end
		pills = {}
		for _, option in ipairs(self.Values) do
			local btn = button(panel, "", 14, 30, 80, 32, 13)
			btn.ZIndex = baseZ + 1
			local textLabel = label(btn, option.Label,
				0, 0, 80, 32, 13, FONTM, C.text,
				Enum.TextXAlignment.Center)
			textLabel.ZIndex = baseZ + 2
			textLabel.TextTruncate =
				Enum.TextTruncate.AtEnd
			local pill = {
				Option = option, Button = btn,
				Label = textLabel, IconObj = nil,
				-- Token names, resolved at hover time
				-- so SetTheme never leaves stale colors.
				TextToken = "muted",
				HoverTextToken = "textSoft",
				IconTinted = false,
			}
			-- Text/icon hover follows the same gate as
			-- the pill background (button helper): the
			-- Popup gate clears and restores both.
			seoulHover(btn, function()
				TweenService:Create(textLabel,
					TweenInfo.new(0.15), {
						TextColor3 = C[pill.HoverTextToken],
					}):Play()
				if pill.IconObj and pill.IconTinted then
					TweenService:Create(pill.IconObj,
						TweenInfo.new(0.15), {
							ImageColor3 =
								C[pill.HoverTextToken],
						}):Play()
				end
			end, function()
				TweenService:Create(textLabel,
					TweenInfo.new(0.15), {
						TextColor3 = C[pill.TextToken],
					}):Play()
				if pill.IconObj and pill.IconTinted then
					TweenService:Create(pill.IconObj,
						TweenInfo.new(0.15), {
							ImageColor3 = C[pill.TextToken],
						}):Play()
				end
			end)
			btn.MouseButton1Click:Connect(function()
				if self._destroyed then return end
				if self.Locked or option.Locked then
					seoulLockedToast(self.Title)
					return
				end
				if option.Value == self.Value then
					return
				end
				self:Set(option.Value, true)
			end)
			table.insert(pills, pill)
		end
	end
	local function layoutSegmented()
		local nextHeight = self.Desc and 98 or 84
		local changedHeight = nextHeight ~= self.Height
		self.Height = nextHeight
		root.Size = UDim2.fromOffset(width, nextHeight)
		local panelW = width
		panel.Size = UDim2.fromOffset(panelW,
			nextHeight - 8)
		if titleIcon then
			titleIcon:Destroy()
			titleIcon = nil
		end
		if lockObj then
			lockObj:Destroy()
			lockObj = nil
		end
		local textX = 14
		if self.Icon ~= nil then
			titleIcon = seoulElementIcon(panel, self.Icon,
				14, 7, 16,
				self.Locked and C.dim or C.muted)
			titleIcon.ZIndex = baseZ + 2
			textX = 36
		end
		titleLabel.Text = tostring(self.Title or "")
		titleLabel.Position = UDim2.fromOffset(textX, 6)
		titleLabel.Size = UDim2.fromOffset(
			math.max(40, panelW - textX
				- (self.Locked and 36 or 14)), 18)
		titleLabel.TextColor3 = self.Locked
			and C.dim or C.muted
		descLabel.Text = tostring(self.Desc or "")
		descLabel.Visible = self.Desc ~= nil
		descLabel.Position = UDim2.fromOffset(textX, 24)
		descLabel.Size = UDim2.fromOffset(
			math.max(40, panelW - textX - 14), 16)
		descLabel.TextColor3 = C.dim
		if self.Locked then
			lockObj = icon(panel, "lock",
				panelW - 30, 7, 16, C.dim)
			lockObj.ZIndex = baseZ + 2
			self.LockIcon = lockObj
		else
			self.LockIcon = nil
		end
		local pillY = self.Desc and 44 or 30
		local count = math.max(1, #pills)
		local gap = 8
		local innerW = panelW - 28
		-- Fractional widths keep every pill exactly the
		-- same width and the row flush at panelW-14;
		-- rounding here made the last pill wider and its
		-- centered text sit off the shared rhythm.
		local pillW = (innerW - gap * (count - 1)) / count
		for index, pill in ipairs(pills) do
			local option = pill.Option
			local selected = option.Value == self.Value
			local pillX = 14 + (index - 1) * (pillW + gap)
			local thisW = pillW
			local btn = pill.Button
			btn.Position = UDim2.fromOffset(pillX, pillY)
			btn.Size = UDim2.fromOffset(thisW, 32)
			local base, hover, edge, textColor
			local textToken, hoverTextToken
			if self.Locked or option.Locked then
				base, hover = C.deep, C.deep
				edge = selected and C.outlineBright
					or C.border
				textColor = selected and C.muted or C.dim
				textToken = selected and "muted" or "dim"
				hoverTextToken = textToken
			elseif selected then
				base, hover = C.accent, C.tagTop
				edge, textColor = C.border, C.text
				textToken, hoverTextToken = "text", "text"
			else
				base, hover = C.sheet, C.sheetTop
				edge, textColor = C.border, C.muted
				textToken = "muted"
				hoverTextToken = "textSoft"
			end
			pill.TextToken = textToken
			pill.HoverTextToken = hoverTextToken
			btn.BackgroundColor3 = base
			btn:SetAttribute("SeoulBaseColor",
				seoulHex(base))
			btn:SetAttribute("SeoulHoverColor",
				seoulHex(hover))
			local edgeObj =
				btn:FindFirstChildOfClass("UIStroke")
			if edgeObj then
				edgeObj.Color = edge
				edgeObj.Transparency = 0.25
			end
			if pill.IconObj then
				pill.IconObj:Destroy()
				pill.IconObj = nil
			end
			pill.Label.Text = option.Label
			pill.Label.TextColor3 = textColor
			pill.Label.Font = selected and FONTB or FONTM
			pill.Label.TextXAlignment =
				Enum.TextXAlignment.Center
			pill.Label.TextYAlignment =
				Enum.TextYAlignment.Center
			if option.Icon ~= nil then
				-- Center the icon+gap+text group as one
				-- unit, measured with the real font so
				-- bold/medium never shifts the group.
				-- The label box is exactly the measured
				-- text width; a wider asymmetric box
				-- would re-center the text off-axis.
				local textW = TextService:GetTextSize(
					option.Label, 13, pill.Label.Font,
					Vector2.new(10000, 32)).X
				local labelW = math.min(textW,
					math.max(20, thisW - 38))
				local groupW = labelW + 22
				local startX = (thisW - groupW) / 2
				pill.IconObj = seoulElementIcon(btn,
					option.Icon, startX, 8, 16, textColor)
				-- Only Lucide icons are tinted; asset
				-- icons keep their own colors on hover.
				pill.IconTinted =
					typeof(option.Icon) == "string"
					and string.sub(option.Icon, 1, 13)
						~= "rbxassetid://"
				pill.IconObj.ZIndex = baseZ + 2
				pill.Label.Position =
					UDim2.fromOffset(startX + 22, 0)
				pill.Label.Size =
					UDim2.fromOffset(labelW, 32)
			else
				-- No icon: the label spans the full pill
				-- so Center alignment is the pill center,
				-- identical for every option and weight.
				pill.Label.Position =
					UDim2.fromOffset(0, 0)
				pill.Label.Size =
					UDim2.fromOffset(thisW, 32)
			end
		end
		if changedHeight and self._onHeightChanged then
			self._onHeightChanged(nextHeight)
		end
	end
	function self:Set(value, fireCallback)
		local option = findOption(value)
		if not option and typeof(value) == "number"
			and self.Values[value] then
			option = self.Values[value]
		end
		if not option then return false end
		local changed = option.Value ~= self.Value
		self.Value = option.Value
		layoutSegmented()
		if fireCallback then
			-- Config Load applies through Callback even
			-- when the value already matches; user clicks
			-- on the selected pill never reach Set.
			SeoulSafeCallback(config.Callback, self.Value)
			if changed then seoulFlagChanged(self) end
		end
		return true
	end
	function self:Refresh(values)
		self.Values = normalizeValues(values)
		if not findOption(self.Value) then
			self.Value = self.Values[1]
				and self.Values[1].Value or nil
		end
		buildPills()
		layoutSegmented()
		return true
	end
	function self:ConfigValue()
		return self.Value
	end
	function self:ApplyConfig(value)
		return self:Set(value, true)
	end
	function self:SetTitle(text)
		self.Title = text
		layoutSegmented()
	end
	function self:SetDesc(text)
		self.Desc = text
		layoutSegmented()
	end
	function self:SetIcon(value)
		self.Icon = value
		layoutSegmented()
	end
	function self:SetPosition(newX, newY)
		x, y = newX, newY
		root.Position = UDim2.fromOffset(x, y)
	end
	function self:SetWidth(newWidth)
		width = math.max(160, newWidth or width)
		self.Width = width
		layoutSegmented()
	end
	function self:SetVisible(visible)
		root.Visible = visible == true
	end
	function self:Lock()
		self.Locked = true
		layoutSegmented()
	end
	function self:Unlock()
		self.Locked = false
		layoutSegmented()
	end
	function self:Destroy()
		if self._destroyed then return false end
		self._destroyed = true
		SeoulUnregisterFlag(self)
		root:Destroy()
		return true
	end
	self.TitleLabel, self.DescLabel = titleLabel, descLabel
	buildPills()
	layoutSegmented()
	SeoulRegisterFlag(self)
	return self
end

-- SeoulCardGrid: slot cards in a grid (the Seoul Hub
-- Party layout, generalized): Columns x rows of equal
-- cards, each with an optional Image/Icon on the left,
-- Title, Desc, and a small Meta line under them (for
-- example "HP 39"); slots without an item show
-- EmptyText. Clicking a card fires Callback(slot, item)
-- with item nil for an empty slot. Narrow containers
-- drop columns (cards never go under ~148px) and the
-- height reflows. Asset images are never tinted;
-- Lucide icons follow the theme. Lock blocks clicks
-- (element-wide or per item), never SetItems/SetSlot.
-- Display/action only: Flag is ignored, nothing saved.
--   local Party = Group:CardGrid({
--       Title = "Party", Columns = 3, Slots = 6,
--       EmptyText = "Empty slot",
--       Items = {
--           {
--               Title = "Scovello Lv.21",
--               Desc = "Scorch - Headstrong",
--               Meta = "HP 39",
--               Image = "rbxassetid://123456789",
--               Value = "scovello",
--           },
--       },
--       Callback = function(slot, item)
--           -- slot clicked; item is nil when empty
--       end,
--   })
--   Party:SetSlot(4, { Title = "Cutiquill Lv.5" })
--   Party:ClearSlot(1)
-- Card metrics are configurable per grid; the
-- defaults are the Seoul UI standard card (84 high,
-- gap 12, image 52). A hub matching a reference
-- layout can pass its exact numbers instead, e.g.
-- CardHeight = 80, Gap = 8, ImageSize = 64,
-- Padding = 8, TextGap = 8, TitleY = 8, DescY = 28,
-- MetaY = 46, TitleTextSize = 13, DescTextSize = 11,
-- MetaTextSize = 11, EmptyTextSize = 12.
local function seoulCardMetrics(gridConfig)
	gridConfig = gridConfig or {}
	local function num(value, fallback, low, high)
		return math.clamp(tonumber(value) or fallback,
			low, high)
	end
	return {
		CardHeight = num(gridConfig.CardHeight, 84, 48, 160),
		Gap = num(gridConfig.Gap, 12, 0, 32),
		ImageSize = num(gridConfig.ImageSize, 52, 24, 96),
		Padding = num(gridConfig.Padding, 14, 0, 32),
		TextGap = num(gridConfig.TextGap, 12, 0, 32),
		MinCardWidth = num(gridConfig.MinCardWidth,
			148, 96, 320),
		TitleTextSize = num(gridConfig.TitleTextSize,
			14, 10, 24),
		DescTextSize = num(gridConfig.DescTextSize,
			12, 10, 24),
		MetaTextSize = num(gridConfig.MetaTextSize,
			12, 10, 24),
		EmptyTextSize = num(gridConfig.EmptyTextSize,
			13, 10, 24),
		TitleY = gridConfig.TitleY,
		DescY = gridConfig.DescY,
		MetaY = gridConfig.MetaY,
		EmptyX = gridConfig.EmptyX,
		EmptyY = gridConfig.EmptyY,
		Background = gridConfig.Background,
		HoverBackground = gridConfig.HoverBackground,
		MetaColor = gridConfig.MetaColor,
	}
end
local function seoulCardGridCols(columns, width, metrics)
	local gap = metrics and metrics.Gap or 12
	local minW = metrics and metrics.MinCardWidth or 148
	local fit = math.floor((width + gap) / (minW + gap))
	return math.clamp(math.min(columns, fit), 1, 6)
end
function SeoulCardGridHeight(gridConfig, gridWidth)
	gridConfig = gridConfig or {}
	local metrics = seoulCardMetrics(gridConfig)
	local columns = math.clamp(math.floor(
		tonumber(gridConfig.Columns) or 3), 1, 6)
	local slots = math.clamp(math.floor(
		tonumber(gridConfig.Slots) or 6), 1, 24)
	local cols = seoulCardGridCols(columns,
		math.max(160, gridWidth or 792), metrics)
	local rows = math.ceil(slots / cols)
	return rows * metrics.CardHeight
		+ (rows - 1) * metrics.Gap
end
-- Theme token name ("Tab", "SheetTop", ...) or a
-- Color3; nil keeps the element default.
local function seoulThemeColor(value, fallback)
	if typeof(value) == "string"
		and SEOUL_TOKEN_FIELD[value] then
		return C[SEOUL_TOKEN_FIELD[value]]
	end
	return seoulParseColor(value) or fallback
end
function SeoulCardGrid(config)
	config = config or {}
	if config.Flag ~= nil then
		warn("[Seoul UI] CardGrid is display content "
			.. "and is never saved; Flag ignored")
	end
	local function normalizeItem(item)
		if typeof(item) ~= "table" then return nil end
		return {
			Title = item.Title, Desc = item.Desc,
			Meta = item.Meta,
			Image = item.Image, Icon = item.Icon,
			Value = item.Value,
			Locked = item.Locked == true,
		}
	end
	local function normalizeItems(items)
		local normalized, count = {}, 0
		if typeof(items) == "table" then
			for index, item in pairs(items) do
				if typeof(index) == "number"
					and index >= 1 then
					local entry = normalizeItem(item)
					if entry then
						normalized[index] = entry
						count = math.max(count, index)
					end
				end
			end
		end
		return normalized, count
	end
	local initialItems, initialCount =
		normalizeItems(config.Items)
	local slots = math.clamp(math.floor(
		tonumber(config.Slots)
			or math.max(1, initialCount)), 1, 24)
	if initialCount > slots then
		slots = math.min(24, initialCount)
	end
	local metrics = seoulCardMetrics(config)
	local height = SeoulCardGridHeight({
		Columns = config.Columns, Slots = slots,
		CardHeight = metrics.CardHeight, Gap = metrics.Gap,
		MinCardWidth = metrics.MinCardWidth,
	}, config.Width)
	local root, x, y, width =
		seoulElementRoot(config, height)
	local baseZ = config.ZIndex or 1
	local self = {
		Type = "CardGrid", Title = config.Title,
		Desc = config.Desc, Icon = config.Icon,
		Columns = math.clamp(math.floor(
			tonumber(config.Columns) or 3), 1, 6),
		Slots = slots, Items = initialItems,
		EmptyText = config.EmptyText or "Empty slot",
		Locked = config.Locked == true,
		Width = width, Height = height,
		Root = root, Objects = { { root, 0, 0 } },
		_destroyed = false, _onHeightChanged = nil,
		_container = nil, Cards = {},
		CardHeight = metrics.CardHeight, Gap = metrics.Gap,
		ImageSize = metrics.ImageSize,
		Padding = metrics.Padding,
		Metrics = metrics,
	}
	local function refreshSearchText()
		local parts = { "cardgrid cards slots" }
		for _, item in pairs(self.Items) do
			if item.Title then
				table.insert(parts, tostring(item.Title))
			end
			if item.Desc then
				table.insert(parts, tostring(item.Desc))
			end
		end
		self.SearchText = table.concat(parts, " ")
	end
	local cardObjs = {}
	local function layoutCardGrid()
		local m = metrics
		local cols = seoulCardGridCols(
			self.Columns, width, m)
		local rows = math.ceil(self.Slots / cols)
		local nextHeight = rows * m.CardHeight
			+ (rows - 1) * m.Gap
		local changedHeight = nextHeight ~= self.Height
		self.Height = nextHeight
		root.Size = UDim2.fromOffset(width, nextHeight)
		for _, obj in ipairs(cardObjs) do
			obj:Destroy()
		end
		cardObjs = {}
		self.Cards = {}
		-- Fractional widths: every card exactly equal
		-- and the row flush with the root edges.
		local cardW = (width
			- m.Gap * (cols - 1)) / cols
		for slot = 1, self.Slots do
			local item = self.Items[slot]
			local col = (slot - 1) % cols
			local row = math.floor((slot - 1) / cols)
			local cardX = col * (cardW + m.Gap)
			local cardY = row * (m.CardHeight + m.Gap)
			local locked = self.Locked
				or (item and item.Locked)
			local card = button(root, "", cardX, cardY,
				cardW, m.CardHeight, 13)
			card.ZIndex = baseZ
			corner(card, 12)
			card.ClipsDescendants = true
			local base = locked and C.black
				or seoulThemeColor(m.Background, C.deep)
			local hover = locked and C.black
				or seoulThemeColor(m.HoverBackground,
					C.element)
			card.BackgroundColor3 = base
			card:SetAttribute("SeoulBaseColor",
				seoulHex(base))
			card:SetAttribute("SeoulHoverColor",
				seoulHex(hover))
			local edgeObj =
				card:FindFirstChildOfClass("UIStroke")
			if edgeObj then
				edgeObj.Color = C.border
				edgeObj.Transparency = 0.25
			end
			card:SetAttribute("SeoulBaseStrokeColor",
				seoulHex(C.border))
			card:SetAttribute(
				"SeoulBaseStrokeTransparency", 0.25)
			card:SetAttribute("SeoulHoverStrokeColor",
				seoulHex(locked and C.border
					or C.outlineBright))
			table.insert(cardObjs, card)
			self.Cards[slot] = card
			if item then
				local imageValue = item.Image or item.Icon
				local textX = m.Padding + 2
				if imageValue ~= nil then
					local imageObj = seoulElementIcon(
						card, imageValue, m.Padding,
						math.max(0, (m.CardHeight
							- m.ImageSize) / 2),
						m.ImageSize,
						locked and C.dim or C.icon)
					if imageObj:IsA("ImageLabel") then
						imageObj.ScaleType =
							Enum.ScaleType.Fit
					end
					imageObj.ZIndex = baseZ + 1
					textX = m.Padding + m.ImageSize
						+ m.TextGap
				end
				local textW = math.max(40,
					cardW - textX - m.Padding
						- (locked and 20 or 0))
				local titleLabel = label(card,
					tostring(item.Title or ""), textX,
					tonumber(m.TitleY) or 13,
					textW, 19, m.TitleTextSize, FONTB,
					locked and C.dim or C.text)
				titleLabel.ZIndex = baseZ + 1
				titleLabel.TextTruncate =
					Enum.TextTruncate.AtEnd
				if item.Desc then
					local descLabel = label(card,
						tostring(item.Desc), textX,
						tonumber(m.DescY) or 34,
						textW, item.Meta and 18 or 34,
						m.DescTextSize, FONT,
						locked and C.dim or C.muted)
					descLabel.ZIndex = baseZ + 1
					descLabel.TextWrapped = true
					descLabel.TextYAlignment =
						Enum.TextYAlignment.Top
					if item.Meta then
						descLabel.TextTruncate =
							Enum.TextTruncate.AtEnd
					end
				end
				if item.Meta then
					local metaLabel = label(card,
						tostring(item.Meta), textX,
						tonumber(m.MetaY) or 54,
						textW, 17, m.MetaTextSize, FONT,
						locked and C.dim
							or seoulThemeColor(m.MetaColor,
								C.muted))
					metaLabel.ZIndex = baseZ + 1
					metaLabel.TextTruncate =
						Enum.TextTruncate.AtEnd
				end
			else
				local emptyY = tonumber(m.EmptyY)
				local emptyLabel = label(card,
					tostring(self.EmptyText),
					tonumber(m.EmptyX) or 16,
					emptyY or 0,
					math.max(40, cardW - 32
						- (locked and 20 or 0)),
					emptyY and 18 or m.CardHeight,
					m.EmptyTextSize, FONT, C.dim)
				emptyLabel.ZIndex = baseZ + 1
				emptyLabel.TextTruncate =
					Enum.TextTruncate.AtEnd
			end
			if locked then
				local lockObj = icon(card, "lock",
					cardW - 30, 12, 16, C.dim)
				lockObj.ZIndex = baseZ + 2
			end
			local slotIndex, slotItem = slot, item
			card.MouseButton1Click:Connect(function()
				if self._destroyed then return end
				if self.Locked
					or (slotItem and slotItem.Locked) then
					seoulLockedToast(self.Title
						or "CardGrid")
					return
				end
				SeoulSafeCallback(config.Callback,
					slotIndex, slotItem)
			end)
		end
		refreshSearchText()
		if changedHeight and self._onHeightChanged then
			SeoulSafeCallback(self._onHeightChanged,
				nextHeight)
		end
	end
	function self:SetItems(items)
		local normalized, count = normalizeItems(items)
		self.Items = normalized
		if count > self.Slots then
			self.Slots = math.min(24, count)
		end
		layoutCardGrid()
		return true
	end
	function self:SetSlot(slot, item)
		slot = math.floor(tonumber(slot) or 0)
		if slot < 1 or slot > 24 then return false end
		self.Items[slot] = normalizeItem(item)
		if slot > self.Slots then self.Slots = slot end
		layoutCardGrid()
		return true
	end
	function self:ClearSlot(slot)
		slot = math.floor(tonumber(slot) or 0)
		if slot < 1 or slot > self.Slots then
			return false
		end
		self.Items[slot] = nil
		layoutCardGrid()
		return true
	end
	function self:SetColumns(columns)
		self.Columns = math.clamp(math.floor(
			tonumber(columns) or self.Columns), 1, 6)
		layoutCardGrid()
	end
	function self:SetSlots(nextSlots)
		self.Slots = math.clamp(math.floor(
			tonumber(nextSlots) or self.Slots), 1, 24)
		layoutCardGrid()
	end
	function self:SetEmptyText(text)
		self.EmptyText = text or "Empty slot"
		layoutCardGrid()
	end
	function self:SetTitle(text)
		self.Title = text
	end
	function self:SetDesc(text)
		self.Desc = text
	end
	function self:SetPosition(newX, newY)
		x, y = newX, newY
		root.Position = UDim2.fromOffset(x, y)
	end
	function self:SetWidth(newWidth)
		local nextWidth = math.max(160, newWidth or width)
		if nextWidth == width then return end
		width = nextWidth
		self.Width = width
		layoutCardGrid()
	end
	function self:SetVisible(visible)
		root.Visible = visible == true
	end
	function self:Lock()
		self.Locked = true
		layoutCardGrid()
	end
	function self:Unlock()
		self.Locked = false
		layoutCardGrid()
	end
	function self:Destroy()
		if self._destroyed then return false end
		self._destroyed = true
		root:Destroy()
		return true
	end
	layoutCardGrid()
	return self
end


-- SeoulPager: previous / label / next row (the Seoul
-- Hub Party Team 1 arrows, generalized). The cluster
-- is centered: arrow buttons 54x36, a bold center
-- label, optional Icon before the label and a lock
-- icon after the right arrow when Locked. Numeric
-- mode steps Value between Min and Max (Step 1 by
-- default); Values mode steps through a list instead
-- (plain strings or { Title, Value } tables) and
-- Callback receives the selected entry's Value.
-- Format formats the center label ("Team %d"); with
-- Values it may use %s for the entry label or %d for
-- its index. Without Format the label is
-- "Title Value" in numeric mode and the entry label
-- in Values mode. At a bound the arrow dims and does
-- nothing, unless Wrap is on. Create never fires
-- Callback; arrow clicks and Next/Previous do;
-- Set(value, fireCallback) only fires when asked, so
-- config Load applies through Callback. Lock blocks
-- clicks, never Set/Next/Previous.
--   local Team = Group:Pager({
--       Title = "Team", Value = 1, Min = 1, Max = 6,
--       Format = "Team %d", Flag = "Team",
--       Callback = function(value)
--           -- value is the selected team number
--       end,
--   })
--   Team:Next()
--   Team:Set(3)
-- Compact = the small centered pager (arrows 36x24,
-- gap 8, label 90 wide at 13 bold, height 24);
-- ArrowWidth/ArrowHeight/Gap/LabelWidth/
-- LabelTextSize override either preset.
local function seoulPagerMetrics(pagerConfig)
	pagerConfig = pagerConfig or {}
	local compact = pagerConfig.Compact == true
	local function num(value, fallback)
		return tonumber(value) or fallback
	end
	return {
		Compact = compact,
		ArrowWidth = num(pagerConfig.ArrowWidth,
			compact and 36 or 54),
		ArrowHeight = num(pagerConfig.ArrowHeight,
			compact and 24 or 36),
		Gap = num(pagerConfig.Gap, compact and 8 or 12),
		LabelWidth = pagerConfig.LabelWidth
			and num(pagerConfig.LabelWidth, 90) or nil,
		LabelTextSize = num(pagerConfig.LabelTextSize,
			compact and 13 or 14),
	}
end
function SeoulPagerHeight(pagerConfig)
	local metrics = seoulPagerMetrics(pagerConfig)
	local base = metrics.ArrowHeight
	return pagerConfig and pagerConfig.Desc
		and base + 20 or base
end
function SeoulPager(config)
	config = config or {}
	local height = SeoulPagerHeight(config)
	local root, x, y, width = seoulElementRoot(config, height)
	local baseZ = config.ZIndex or 1
	local function normalizeValues(values)
		if typeof(values) ~= "table" or #values == 0 then
			return nil
		end
		local normalized = {}
		for _, option in ipairs(values) do
			if typeof(option) ~= "table" then
				table.insert(normalized, {
					Value = option,
					Label = tostring(option),
				})
			else
				local optionValue = option.Value
				if optionValue == nil then
					optionValue = option.Title
				end
				if optionValue == nil then
					optionValue = option.Label
				end
				table.insert(normalized, {
					Value = optionValue,
					Label = option.Label or option.Title
						or tostring(optionValue),
				})
			end
		end
		return normalized
	end
	local self = {
		Type = "Pager",
		Title = config.Title or config.Label,
		Label = config.Label or config.Title,
		Desc = config.Desc, Icon = config.Icon,
		Values = normalizeValues(config.Values),
		Min = 1, Max = 10,
		Step = math.max(0.0001,
			math.abs(tonumber(config.Step) or 1)),
		Format = config.Format,
		Wrap = config.Wrap == true,
		Value = nil, Index = nil,
		Flag = config.Flag,
		Locked = config.Locked == true,
		Width = width, Height = height,
		Root = root, Objects = { { root, 0, 0 } },
		_destroyed = false, _onHeightChanged = nil,
		_container = nil,
	}
	if self.Values then
		self.Min, self.Max = 1, #self.Values
		self.Step = math.max(1, math.floor(self.Step))
		local foundIndex = nil
		for index, option in ipairs(self.Values) do
			if option.Value == config.Value then
				foundIndex = index
				break
			end
		end
		if not foundIndex
			and typeof(config.Value) == "number" then
			foundIndex = math.clamp(
				math.floor(config.Value), 1, #self.Values)
		end
		self.Index = foundIndex or 1
		self.Value = self.Values[self.Index].Value
	else
		self.Min = tonumber(config.Min) or 1
		self.Max = tonumber(config.Max)
			or math.max(10, tonumber(config.Value) or 1)
		if self.Min > self.Max then
			warn("[Seoul UI] Pager Min is above Max; "
				.. "swapping them")
			self.Min, self.Max = self.Max, self.Min
		end
		self.Value = math.clamp(
			tonumber(config.Value) or self.Min,
			self.Min, self.Max)
	end
	local function current()
		return self.Values and self.Index or self.Value
	end
	local function formatNumber(numberValue)
		if numberValue == math.floor(numberValue) then
			return string.format("%d", numberValue)
		end
		return string.format("%g", numberValue)
	end
	local function displayText()
		if self.Values then
			local entry = self.Values[self.Index]
			local entryLabel = entry and entry.Label or ""
			if self.Format then
				local arg = entryLabel
				if string.find(self.Format, "%%[dif]") then
					arg = self.Index
				end
				local ok, text = pcall(string.format,
					self.Format, arg)
				if ok then return text end
			end
			return entryLabel
		end
		if self.Format then
			local ok, text = pcall(string.format,
				self.Format, self.Value)
			if ok then return text end
		end
		if self.Title then
			return tostring(self.Title) .. " "
				.. formatNumber(self.Value)
		end
		return formatNumber(self.Value)
	end
	local function canStep(direction)
		if self.Min >= self.Max then return false end
		if self.Wrap then return true end
		if direction < 0 then
			return current() > self.Min
		end
		return current() < self.Max
	end
	local pagerMetrics = seoulPagerMetrics(config)
	self.Compact = pagerMetrics.Compact
	self.Metrics = pagerMetrics
	local arrowIconSize = pagerMetrics.ArrowHeight >= 36
		and 18 or 16
	local prevBtn = button(root, "", 0, 0,
		pagerMetrics.ArrowWidth,
		pagerMetrics.ArrowHeight, 13)
	prevBtn.ZIndex = baseZ
	local nextBtn = button(root, "", 0, 0,
		pagerMetrics.ArrowWidth,
		pagerMetrics.ArrowHeight, 13)
	nextBtn.ZIndex = baseZ
	local prevIcon = icon(prevBtn, "chevron-left",
		(pagerMetrics.ArrowWidth - arrowIconSize) / 2,
		(pagerMetrics.ArrowHeight - arrowIconSize) / 2,
		arrowIconSize, C.textSoft)
	prevIcon.ZIndex = baseZ + 1
	local nextIcon = icon(nextBtn, "chevron-right",
		(pagerMetrics.ArrowWidth - arrowIconSize) / 2,
		(pagerMetrics.ArrowHeight - arrowIconSize) / 2,
		arrowIconSize, C.textSoft)
	nextIcon.ZIndex = baseZ + 1
	local centerLabel = label(root, "", 0, 0, 110,
		pagerMetrics.ArrowHeight,
		pagerMetrics.LabelTextSize, FONTB, C.text,
		Enum.TextXAlignment.Center)
	centerLabel.ZIndex = baseZ + 1
	centerLabel.TextTruncate = Enum.TextTruncate.AtEnd
	local descLabel = label(root, "", 0,
		pagerMetrics.ArrowHeight + 4, width, 16,
		13, FONT, C.dim, Enum.TextXAlignment.Center)
	descLabel.ZIndex = baseZ + 1
	descLabel.TextTruncate = Enum.TextTruncate.AtEnd
	local iconObj = nil
	local lockObj = icon(root, "lock", 0, 10, 16, C.dim)
	lockObj.ZIndex = baseZ + 1
	lockObj.Visible = false
	local prevHovered, nextHovered = false, false
	local function styleArrow(btn, arrowIcon, enabled, hovered)
		local base = enabled and C.button or C.deep
		local hover = enabled and C.hover or C.deep
		btn.BackgroundColor3 = hovered and hover or base
		btn:SetAttribute("SeoulBaseColor", seoulHex(base))
		btn:SetAttribute("SeoulHoverColor", seoulHex(hover))
		local edgeObj = btn:FindFirstChildOfClass("UIStroke")
		if edgeObj then
			edgeObj.Color = C.border
			edgeObj.Transparency = 0.25
		end
		btn:SetAttribute("SeoulBaseStrokeColor",
			seoulHex(C.border))
		btn:SetAttribute("SeoulBaseStrokeTransparency", 0.25)
		btn:SetAttribute("SeoulHoverStrokeColor",
			seoulHex(enabled and C.outlineBright or C.border))
		local iconColor = C.dim
		if enabled then
			iconColor = hovered and C.text or C.textSoft
		end
		if arrowIcon:IsA("ImageLabel") then
			arrowIcon.ImageColor3 = iconColor
		else
			local glyph =
				arrowIcon:FindFirstChildOfClass("TextLabel")
			if glyph then glyph.TextColor3 = iconColor end
		end
	end
	-- Arrow glyphs brighten on hover through the same
	-- gate as the button fill (Popup clears both).
	seoulHover(prevBtn, function()
		prevHovered = true
		styleArrow(prevBtn, prevIcon,
			not self.Locked and canStep(-1), true)
	end, function()
		prevHovered = false
		styleArrow(prevBtn, prevIcon,
			not self.Locked and canStep(-1), false)
	end)
	seoulHover(nextBtn, function()
		nextHovered = true
		styleArrow(nextBtn, nextIcon,
			not self.Locked and canStep(1), true)
	end, function()
		nextHovered = false
		styleArrow(nextBtn, nextIcon,
			not self.Locked and canStep(1), false)
	end)
	local function layoutPager()
		local nextHeight = pagerMetrics.ArrowHeight
			+ (self.Desc and 20 or 0)
		local changedHeight = nextHeight ~= self.Height
		self.Height = nextHeight
		root.Size = UDim2.fromOffset(width, nextHeight)
		if iconObj then
			iconObj:Destroy()
			iconObj = nil
		end
		local text = displayText()
		centerLabel.Text = text
		centerLabel.TextColor3 = self.Locked
			and C.dim or C.text
		local arrowW, gap = pagerMetrics.ArrowWidth,
			pagerMetrics.Gap
		local iconW = self.Icon ~= nil and 24 or 0
		local lockW = self.Locked and 24 or 0
		local maxLabelW = math.max(40, width
			- arrowW * 2 - gap * 2 - iconW - lockW)
		local textW = TextService:GetTextSize(text,
			pagerMetrics.LabelTextSize,
			FONTB, Vector2.new(10000, 36)).X
		local labelW = pagerMetrics.LabelWidth
			and math.min(maxLabelW,
				pagerMetrics.LabelWidth)
			or math.min(maxLabelW,
				math.max(84, textW + 8))
		local clusterW = arrowW * 2 + gap * 2
			+ iconW + labelW + lockW
		local startX = (width - clusterW) / 2
		prevBtn.Position = UDim2.fromOffset(startX, 0)
		local centerX = startX + arrowW + gap
		if self.Icon ~= nil then
			iconObj = seoulElementIcon(root, self.Icon,
				centerX, 10, 16,
				self.Locked and C.dim or C.muted)
			iconObj.ZIndex = baseZ + 1
			centerX += iconW
		end
		centerLabel.Position =
			UDim2.fromOffset(centerX, 0)
		centerLabel.Size = UDim2.fromOffset(labelW,
			pagerMetrics.ArrowHeight)
		local nextX = centerX + labelW + gap
		nextBtn.Position = UDim2.fromOffset(nextX, 0)
		lockObj.Visible = self.Locked
		lockObj.Position =
			UDim2.fromOffset(nextX + arrowW + 8, 10)
		descLabel.Text = tostring(self.Desc or "")
		descLabel.Visible = self.Desc ~= nil
		descLabel.Size = UDim2.fromOffset(width, 16)
		styleArrow(prevBtn, prevIcon,
			not self.Locked and canStep(-1), prevHovered)
		styleArrow(nextBtn, nextIcon,
			not self.Locked and canStep(1), nextHovered)
		local parts = { "pager previous next" }
		if self.Title then
			table.insert(parts, tostring(self.Title))
		end
		if self.Desc then
			table.insert(parts, tostring(self.Desc))
		end
		table.insert(parts, text)
		if self.Values then
			for _, option in ipairs(self.Values) do
				table.insert(parts, option.Label)
			end
		end
		self.SearchText = table.concat(parts, " ")
		if changedHeight and self._onHeightChanged then
			self._onHeightChanged(nextHeight)
		end
	end
	local function applyCurrent(nextCurrent, fireCallback)
		local changed = nextCurrent ~= current()
		if self.Values then
			self.Index = nextCurrent
			self.Value = self.Values[self.Index].Value
		else
			self.Value = nextCurrent
		end
		layoutPager()
		if fireCallback then
			-- Config Load applies through Callback even
			-- when the value already matches; bound
			-- arrow clicks never reach here.
			SeoulSafeCallback(config.Callback, self.Value)
			if changed then seoulFlagChanged(self) end
		end
		return changed
	end
	local function stepBy(direction, fireCallback)
		local target = current() + direction * self.Step
		if target < self.Min then
			if not self.Wrap or self.Min >= self.Max then
				return false
			end
			target = self.Max
		elseif target > self.Max then
			if not self.Wrap or self.Min >= self.Max then
				return false
			end
			target = self.Min
		end
		return applyCurrent(target, fireCallback)
	end
	prevBtn.MouseButton1Click:Connect(function()
		if self._destroyed then return end
		if self.Locked then
			seoulLockedToast(self.Title or "Pager")
			return
		end
		stepBy(-1, true)
	end)
	nextBtn.MouseButton1Click:Connect(function()
		if self._destroyed then return end
		if self.Locked then
			seoulLockedToast(self.Title or "Pager")
			return
		end
		stepBy(1, true)
	end)
	function self:Set(value, fireCallback)
		if self.Values then
			local foundIndex = nil
			for index, option in ipairs(self.Values) do
				if option.Value == value then
					foundIndex = index
					break
				end
			end
			if not foundIndex
				and typeof(value) == "number" then
				foundIndex = math.clamp(
					math.floor(value), 1, #self.Values)
			end
			if not foundIndex then return false end
			applyCurrent(foundIndex, fireCallback)
			return true
		end
		local numberValue = tonumber(value)
		if not numberValue then return false end
		applyCurrent(math.clamp(numberValue,
			self.Min, self.Max), fireCallback)
		return true
	end
	function self:Next(fireCallback)
		if fireCallback == nil then fireCallback = true end
		return stepBy(1, fireCallback)
	end
	function self:Previous(fireCallback)
		if fireCallback == nil then fireCallback = true end
		return stepBy(-1, fireCallback)
	end
	function self:SetMin(value)
		if self.Values then
			warn("[Seoul UI] Pager Min follows Values; "
				.. "SetMin ignored")
			return false
		end
		local numberValue = tonumber(value)
		if not numberValue then return false end
		self.Min = numberValue
		if self.Min > self.Max then self.Max = self.Min end
		if self.Value < self.Min then
			applyCurrent(self.Min, false)
			seoulFlagChanged(self)
		else
			layoutPager()
		end
		return true
	end
	function self:SetMax(value)
		if self.Values then
			warn("[Seoul UI] Pager Max follows Values; "
				.. "SetMax ignored")
			return false
		end
		local numberValue = tonumber(value)
		if not numberValue then return false end
		self.Max = numberValue
		if self.Max < self.Min then self.Min = self.Max end
		if self.Value > self.Max then
			applyCurrent(self.Max, false)
			seoulFlagChanged(self)
		else
			layoutPager()
		end
		return true
	end
	function self:SetFormat(formatText)
		self.Format = formatText
		layoutPager()
	end
	function self:SetValues(values)
		local normalized = normalizeValues(values)
		if not normalized then
			warn("[Seoul UI] Pager SetValues needs a "
				.. "non-empty list; ignored")
			return false
		end
		local keepIndex = self.Index or 1
		self.Values = normalized
		self.Min, self.Max = 1, #normalized
		self.Step = math.max(1, math.floor(self.Step))
		local foundIndex = nil
		for index, option in ipairs(normalized) do
			if option.Value == self.Value then
				foundIndex = index
				break
			end
		end
		self.Index = foundIndex
			or math.clamp(keepIndex, 1, #normalized)
		local changed =
			normalized[self.Index].Value ~= self.Value
		self.Value = normalized[self.Index].Value
		layoutPager()
		if changed then seoulFlagChanged(self) end
		return true
	end
	function self:SetWrap(wrap)
		self.Wrap = wrap == true
		layoutPager()
	end
	function self:SetStep(stepValue)
		local numberValue = tonumber(stepValue)
		if not numberValue or numberValue == 0 then
			return false
		end
		self.Step = math.abs(numberValue)
		if self.Values then
			self.Step = math.max(1, math.floor(self.Step))
		end
		return true
	end
	function self:ConfigValue()
		return self.Value
	end
	function self:ApplyConfig(value)
		return self:Set(value, true)
	end
	function self:SetTitle(text)
		self.Title, self.Label = text, text
		layoutPager()
	end
	function self:SetLabel(text)
		self.Title, self.Label = text, text
		layoutPager()
	end
	function self:SetDesc(text)
		self.Desc = text
		layoutPager()
	end
	function self:SetIcon(value)
		self.Icon = value
		layoutPager()
	end
	function self:SetPosition(newX, newY)
		x, y = newX, newY
		root.Position = UDim2.fromOffset(x, y)
	end
	function self:SetWidth(newWidth)
		width = math.max(160, newWidth or width)
		self.Width = width
		layoutPager()
	end
	function self:SetVisible(visible)
		root.Visible = visible == true
	end
	function self:Lock()
		self.Locked = true
		layoutPager()
	end
	function self:Unlock()
		self.Locked = false
		layoutPager()
	end
	function self:Destroy()
		if self._destroyed then return false end
		self._destroyed = true
		SeoulUnregisterFlag(self)
		root:Destroy()
		return true
	end
	self.PrevButton, self.NextButton = prevBtn, nextBtn
	self.CenterLabel = centerLabel
	layoutPager()
	SeoulRegisterFlag(self)
	return self
end

-- SeoulDropdown: one builder for every dropdown, WindUI-style
-- API (Values/Value/Multi/AllowNone/Flag/Locked/Search/
-- Callback/Refresh/Select/Set/SetPlaceholder/SetTitle/
-- SetPosition/SetSearchEnabled/Lock/Unlock/Open/Close/
-- Toggle/Destroy). Values accept
-- plain strings, { Title, Icon } tables, and the Seoul Hub
-- { Value, Label, Image, SearchText, Data } shape. Icon may
-- be a Lucide name ("map"), an asset string
-- ("rbxassetid://123456789"), or a numeric asset id; asset
-- icons are never tinted, Lucide icons follow the theme and
-- brighten on the selected row. Image (numeric or asset
-- string) stays supported. Value
-- may be a 1-based index when no option value matches it.
-- Create/Refresh never fire Callback; every user Callback
-- runs through SeoulSafeCallback (pcall + warn).
-- Seoul Hub visual exactly: label muted #9DB0D0, field 34
-- corner 9, merged search by default (Search = false hides
-- the search box and its 52px slot; SetSearchEnabled can
-- show/hide it at runtime, even while the list is open),
-- row 36 cycle 40 max 5 visible then scroll, selected accent
-- + circle-check shown at once, multi stays open, one open at
-- a time, tap outside closes, no click-through, list fits its
-- rows (empty shrinks), query resets on close, page canvas
-- extends only while open and restores exactly on close.
-- Extra config: ValuesFn/ValueFn (sync on open), OnOpen,
-- FieldTextFn, Scroll (page ScrollingFrame for canvas),
-- HeaderTitle + FieldHidden (popup, e.g. Party slot picker),
-- CloseDelay, FieldZIndex/LabelZIndex.
SeoulDropdownRegistry = { _canvasSaved = {}, _closeOnTap = {} }
function SeoulDropdownCloseAll()
	for _, dropdown in ipairs(SeoulDropdownRegistry) do
		dropdown:Close()
	end
end
local seoulDropdownTapConnection = UIS.InputBegan
	:Connect(function(input)
	if input.UserInputType ~= Enum.UserInputType.MouseButton1
		and input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end
	local pos = input.Position
	local function inside(obj)
		if not obj or not obj.Visible then return false end
		local p, s = obj.AbsolutePosition, obj.AbsoluteSize
		return pos.X >= p.X and pos.X <= p.X + s.X
			and pos.Y >= p.Y and pos.Y <= p.Y + s.Y
	end
	for _, dropdown in ipairs(SeoulDropdownRegistry) do
		if dropdown.IsOpen then
			local forceClose = false
			for _, area in ipairs(
				SeoulDropdownRegistry._closeOnTap) do
				if inside(area) then forceClose = true end
			end
			if forceClose or (not inside(dropdown.Container)
				and not inside(dropdown.Field)) then
				local target = dropdown
				task.defer(function() target:Close() end)
			end
		end
	end
end)
-- Re-execute: the previous execute's outside-tap handler
-- would otherwise stack and double-close every dropdown.
if typeof(getgenv) == "function" then
	local okEnv, env = pcall(getgenv)
	if okEnv and typeof(env) == "table" then
		if env.__SeoulUIDropdownConnection then
			pcall(function()
				env.__SeoulUIDropdownConnection:Disconnect()
			end)
		end
		env.__SeoulUIDropdownConnection =
			seoulDropdownTapConnection
	end
end
function SeoulDropdown(config)
	local parent, width = config.Parent, config.Width
	local x, y = config.Position.X.Offset, config.Position.Y.Offset
	local labelH = (config.NoLabel or config.FieldHidden) and 0 or 20
	local headerH = config.HeaderTitle and 40 or 0
	local self: any = {
		Type = "Dropdown", Title = config.Title,
		Values = {}, Value = config.Value,
		Multi = config.Multi == true,
		AllowNone = config.AllowNone == true,
		Flag = config.Flag,
		Locked = config.Locked == true,
		SearchEnabled = config.Search ~= false,
		Placeholder = config.Placeholder,
		Visible = true,
		IsOpen = false,
	}
	-- Normalize every Values shape to the internal option
	-- table; the caller's table is never mutated, and its
	-- identity is kept so cached ValuesFn tables still hit
	-- the no-rebuild fast path in Refresh.
	local function normalizeValues(values)
		local normalized = {}
		for _, option in ipairs(values or {}) do
			if typeof(option) ~= "table" then
				table.insert(normalized, {
					Value = option,
					Label = tostring(option),
				})
			else
				local value = option.Value
				if value == nil then value = option.Title end
				if value == nil then value = option.Label end
				-- Icon/Image accept a Lucide name, a numeric
				-- asset id, or an "rbxassetid://..." string;
				-- assets normalize to a final image string
				-- and are never tinted.
				local function assetImage(iconValue)
					if typeof(iconValue) == "number"
						and iconValue > 0 then
						return "rbxassetid://"
							.. tostring(math.floor(iconValue))
					end
					if typeof(iconValue) == "string" then
						local id = iconValue:match(
							"^rbxassetid://(%d+)$")
							or iconValue:match("^(%d+)$")
						if id then
							return "rbxassetid://" .. id
						end
						if iconValue:find("://", 1, true) then
							return iconValue
						end
					end
					return nil
				end
				local image = assetImage(option.Image)
				local iconName = nil
				if image == nil and option.Icon ~= nil then
					image = assetImage(option.Icon)
					if image == nil
						and typeof(option.Icon) == "string" then
						iconName = option.Icon
					end
				end
				table.insert(normalized, {
					Value = value,
					Label = option.Label or option.Title
						or tostring(value),
					Image = image, Icon = iconName,
					SearchText = option.SearchText,
					Data = option.Data, Desc = option.Desc,
				})
			end
		end
		return normalized
	end
	self._rawValues = config.Values
	self.Values = normalizeValues(config.Values)
	-- Value as 1-based index (WindUI shape), only when no
	-- option already carries that number as its value
	-- (Train Select Stats values are the numbers 1-6).
	if not self.Multi and typeof(self.Value) == "number"
		and self.Values[self.Value] then
		local valueTaken = false
		for _, option in ipairs(self.Values) do
			if option.Value == self.Value then
				valueTaken = true
			end
		end
		if not valueTaken then
			self.Value = self.Values[self.Value].Value
		end
	end
	if self.Multi and typeof(self.Value) ~= "table" then
		self.Value = {}
	end
	local function setCorner(obj, r)
		local oldCorner = obj:FindFirstChildOfClass("UICorner")
		if oldCorner then oldCorner:Destroy() end
		corner(obj, r)
	end
	if not config.NoLabel and not config.FieldHidden then
		self.Label = label(parent, config.Title, x, y, width, 18,
			13, FONTM, C.muted)
		if config.LabelZIndex then
			self.Label.ZIndex = config.LabelZIndex
		end
	end
	local field, valueLabel, chevron
	if not config.FieldHidden then
		field = button(parent, "", x, y + labelH, width, 34, 12)
		setCorner(field, 9)
		if config.FieldZIndex then
			field.ZIndex = config.FieldZIndex
		end
		valueLabel = label(field, config.Placeholder or config.Title,
			14, 0, width - 56, 34, 13, FONTB, C.text)
		valueLabel.TextTruncate = Enum.TextTruncate.AtEnd
		if config.FieldZIndex then
			valueLabel.ZIndex = config.FieldZIndex + 1
		end
		chevron = icon(field, "chevron-down", width - 34, 9, 16,
			C.icon)
		if config.FieldZIndex then
			chevron.ZIndex = config.FieldZIndex + 1
		end
	end
	self.Field, self.ValueLabel = field, valueLabel
	local containerY = config.FieldHidden and y
		or y + labelH + 38
	local container = frame(parent, x, containerY, width,
		headerH + 64, C.panel, 9)
	stroke(container, C.accent2)
	container.ZIndex = 30
	container.ClipsDescendants = true
	container.Visible = false
	self.Container = container
	-- Click blocker: taps on the list never reach controls
	-- behind it. Rows/search sit above it.
	local blocker = mk("TextButton", container, {
		Text = "", Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		AutoButtonColor = false, ZIndex = 31,
	})
	blocker.Name = "DropdownClickBlocker"
	local headerLabel, closeButton
	if config.HeaderTitle then
		headerLabel = label(container, config.HeaderTitle,
			14, 11, width - 76, 18, 13, FONTB, C.text)
		headerLabel.ZIndex = 36
		headerLabel.TextTruncate = Enum.TextTruncate.AtEnd
		closeButton = button(container, "X",
			width - 54, 6, 36, 28, 12)
		seoulCloseTextButtonHover(closeButton)
		closeButton.ZIndex = 36
		closeButton.MouseButton1Click:Connect(function()
			self:Close()
		end)
	end
	local searchIcon = icon(container, "search", 14,
		headerH + 19, 18, C.icon)
	searchIcon.ZIndex = 36
	searchIcon.Visible = self.SearchEnabled
	local input = mk("TextBox", container, {
		Text = "", PlaceholderText = "Search...",
		Position = UDim2.fromOffset(46, headerH + 12),
		Size = UDim2.fromOffset(width - 64, 32),
		BackgroundColor3 = C.panel2, BorderSizePixel = 0,
		TextSize = 13, Font = FONTM, TextColor3 = C.text,
		PlaceholderColor3 = C.muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false, ZIndex = 36,
		Visible = self.SearchEnabled,
	})
	corner(input, 7)
	stroke(input, C.outlineBright, 1, 0.05)
	mk("UIPadding", input, {
		PaddingLeft = UDim.new(0, 12),
		PaddingRight = UDim.new(0, 12),
	})
	-- Inset 6px each side: the scrollbar thumb sits
	-- inside the container, clear of its stroke and
	-- rounded corners; rows keep a 10px left margin
	-- and a 14px right margin, so the thumb never
	-- covers a row.
	local list = mk("ScrollingFrame", container, {
		Position = UDim2.fromOffset(6,
			headerH + (self.SearchEnabled and 52 or 0)),
		Size = UDim2.fromOffset(width - 12, 12),
		BackgroundTransparency = 1, BorderSizePixel = 0,
		CanvasSize = UDim2.fromOffset(width - 12, 12),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ClipsDescendants = true, ZIndex = 32,
	})
	corner(list, 9)
	self.List = list
	local rows = {}
	local function isSelected(option)
		if self.Multi then
			for _, v in ipairs(self.Value or {}) do
				if v == option.Value then return true end
			end
			return false
		end
		return self.Value ~= nil and self.Value == option.Value
	end
	local function fieldText()
		if config.FieldTextFn then
			local okText, text = pcall(config.FieldTextFn, self)
			if okText and typeof(text) == "string" then
				return text
			end
		end
		local names = {}
		for _, option in ipairs(self.Values) do
			if isSelected(option) then
				table.insert(names, option.Label)
			end
		end
		if #names == 0 then
			return self.Placeholder or config.Title or ""
		end
		if #names == 1 then return names[1] end
		return #names .. " selected"
	end
	function self:RefreshField()
		if valueLabel then valueLabel.Text = fieldText() end
	end
	local function extendCanvas()
		local scroll = config.Scroll
		if not scroll or not self.IsOpen then return end
		local saved = SeoulDropdownRegistry._canvasSaved
		if not saved[scroll] then
			saved[scroll] = scroll.CanvasSize
		end
		local bottom = container.AbsolutePosition.Y
			+ container.AbsoluteSize.Y
		-- Absolute pixels include the window UIScale;
		-- CanvasSize is in unscaled canvas units, so
		-- convert or the canvas over/under-extends
		-- whenever the window is resized.
		local scaleY = container.Size.Y.Offset > 0
			and container.AbsoluteSize.Y
				/ container.Size.Y.Offset or 1
		if scaleY <= 0 then scaleY = 1 end
		local needed = scroll.CanvasPosition.Y
			+ (bottom - scroll.AbsolutePosition.Y)
				/ scaleY + 16
		if needed > scroll.CanvasSize.Y.Offset then
			scroll.CanvasSize = UDim2.fromOffset(
				scroll.CanvasSize.X.Offset, needed)
		end
	end
	local function restoreCanvas()
		local scroll = config.Scroll
		if not scroll then return end
		for _, other in ipairs(SeoulDropdownRegistry) do
			if other ~= self and other.IsOpen
				and other.Scroll == scroll then
				return
			end
		end
		local saved = SeoulDropdownRegistry._canvasSaved
		if saved[scroll] then
			scroll.CanvasSize = saved[scroll]
			saved[scroll] = nil
		end
	end
	-- After a runtime search show/hide the container height
	-- changes while open; recompute the page canvas from
	-- the saved baseline so shrinking leaves no dead canvas
	-- and growing still extends exactly.
	local function refreshCanvas()
		local scroll = config.Scroll
		if not scroll or not self.IsOpen then return end
		local saved = SeoulDropdownRegistry._canvasSaved
		if saved[scroll] then
			scroll.CanvasSize = saved[scroll]
		end
		extendCanvas()
		task.defer(extendCanvas)
	end
	self.Scroll = config.Scroll
	local function layout()
		local query = self.SearchEnabled
			and input.Text:lower() or ""
		local shown, ry = 0, 10
		for _, entry in ipairs(rows) do
			local match = query == ""
				or (entry.option.SearchText
					or entry.option.Label):lower()
					:find(query, 1, true) ~= nil
			entry.row.Visible = match
			if match then
				entry.row.Position = UDim2.fromOffset(4, ry)
				ry += 40
				shown += 1
			end
		end
		-- Empty (or search with no match) shrinks to a thin
		-- strip under the search box; no "No results" row.
		local fit = math.min(216, math.max(20, shown * 40 + 16))
		list.Size = UDim2.fromOffset(width - 12, fit)
		list.CanvasSize = UDim2.fromOffset(width - 12,
			math.max(fit, shown * 40 + 16))
		-- 8px bottom padding: the list (and its thumb)
		-- ends above the container's rounded bottom.
		container.Size = UDim2.fromOffset(width,
			headerH + (self.SearchEnabled and 52 or 0)
				+ fit + 8)
		extendCanvas()
	end
	local function syncChecks()
		for _, entry in ipairs(rows) do
			local selected = isSelected(entry.option)
			rowCheck(entry.row, selected)
			-- Lucide row icons follow theme/selected state;
			-- asset images are never tinted.
			if entry.iconObj then
				local tint = selected and C.text or C.icon
				if entry.iconObj:IsA("ImageLabel") then
					entry.iconObj.ImageColor3 = tint
				else
					local letter = entry.iconObj
						:FindFirstChildOfClass("TextLabel")
					if letter then
						letter.TextColor3 = tint
					end
				end
			end
		end
	end
	function self:Refresh(values)
		-- Same options table as last time (cached ValuesFn):
		-- rows already exist, just resync. Rebuilding every
		-- row on each open is what made Evolve feel slow.
		if values ~= nil
			and (values == self._rawValues
				or values == self.Values)
			and #rows > 0 and #rows == #values then
			syncChecks()
			self:RefreshField()
			layout()
			return
		end
		if values ~= nil then
			self._rawValues = values
			self.Values = normalizeValues(values)
		end
		local scrollPos = list.CanvasPosition
		for _, entry in ipairs(rows) do entry.row:Destroy() end
		rows = {}
		-- Mixed lists reserve the icon slot on every row so
		-- labels stay aligned whether a row has an icon.
		local anyIcon = false
		for _, option in ipairs(self.Values) do
			if option.Icon or option.Image then
				anyIcon = true
			end
		end
		for index, option in ipairs(self.Values) do
			local row = button(list, "", 4,
				10 + (index - 1) * 40, width - 24, 36, 13)
			setCorner(row, 8)
			row.ZIndex = 33
			local textX = anyIcon and 46 or 12
			local rowIcon = nil
			if option.Icon then
				rowIcon = icon(row, option.Icon, 10, 4,
					28, isSelected(option) and C.text
						or C.icon)
				rowIcon.ZIndex = 34
			elseif option.Image then
				local img = mk("ImageLabel", row, {
					Position = UDim2.fromOffset(10, 4),
					Size = UDim2.fromOffset(28, 28),
					BackgroundTransparency = 1, ZIndex = 34,
					Image = option.Image,
				})
				img.ScaleType = Enum.ScaleType.Fit
			end
			local rowLabel = label(row, option.Label, textX, 0,
				width - 24 - textX - 38, 36, 13, FONTM, C.text)
			rowLabel.ZIndex = 34
			rowLabel.TextTruncate = Enum.TextTruncate.AtEnd
			rowCheck(row, isSelected(option))
			table.insert(rows, { row = row, option = option,
				label = rowLabel, textX = textX,
				iconObj = rowIcon })
			row.MouseButton1Click:Connect(function()
				if self.Locked then return end
				if self.Multi then
					local nextValue, found = {}, false
					for _, v in ipairs(self.Value or {}) do
						if v == option.Value then
							found = true
						else
							table.insert(nextValue, v)
						end
					end
					if not found then
						table.insert(nextValue, option.Value)
					end
					self.Value = nextValue
				elseif self.AllowNone
					and self.Value == option.Value then
					self.Value = nil
				else
					self.Value = option.Value
				end
				-- Marker + field update in place, at once;
				-- no rebuild, scroll position is kept.
				syncChecks()
				self:RefreshField()
				if not self.Multi and config.CloseBeforeCallback then
					self:Close()
				end
				SeoulSafeCallback(config.Callback,
					self.Value, option)
				if SeoulFlagChanged then
					SeoulSafeCallback(SeoulFlagChanged, self)
				end
				-- FieldTextFn may read state the Callback just
				-- updated (e.g. Evolve/Train settings); refresh
				-- again so the field never lags one click behind.
				self:RefreshField()
				if not self.Multi
					and not config.CloseBeforeCallback then
					if config.CloseDelay then
						local delay = config.CloseDelay
						task.delay(delay, function()
							self:Close()
						end)
					else
						self:Close()
					end
				end
			end)
		end
		self:RefreshField()
		layout()
		list.CanvasPosition = scrollPos
	end
	function self:Select(value, fireCallback)
		self.Value = value
		syncChecks()
		self:RefreshField()
		if fireCallback then
			SeoulSafeCallback(config.Callback, self.Value, nil)
			self:RefreshField()
			if SeoulFlagChanged then
				SeoulSafeCallback(SeoulFlagChanged, self)
			end
		end
	end
	-- Uniform setter name across Seoul UI elements;
	-- Select stays as the dropdown-native name.
	function self:Set(value, fireCallback)
		self:Select(value, fireCallback)
	end
	function self:SetPlaceholder(text)
		self.Placeholder = text
		self:RefreshField()
	end
	function self:SetTitle(text)
		self.Title = text
		if headerLabel then headerLabel.Text = text end
		if self.Label then self.Label.Text = text end
	end
	function self:SetSearchEnabled(enabled)
		self.SearchEnabled = enabled ~= false
		searchIcon.Visible = self.SearchEnabled
		input.Visible = self.SearchEnabled
		if not self.SearchEnabled then
			input:ReleaseFocus()
		end
		-- Hiding clears any typed query; showing again
		-- starts empty with the filter reset.
		input.Text = ""
		list.Position = UDim2.fromOffset(6,
			headerH + (self.SearchEnabled and 52 or 0))
		layout()
		refreshCanvas()
	end
	function self:SetPosition(newX, newY)
		x, y = newX, newY
		if self.Label then
			self.Label.Position = UDim2.fromOffset(x, y)
		end
		if field then
			field.Position = UDim2.fromOffset(x, y + labelH)
		end
		container.Position = UDim2.fromOffset(x,
			config.FieldHidden and y or y + labelH + 38)
	end
	function self:SetWidth(newWidth)
		width = newWidth
		if self.Label then
			self.Label.Size = UDim2.fromOffset(width, 18)
		end
		if field then
			field.Size = UDim2.fromOffset(width, 34)
		end
		if valueLabel then
			valueLabel.Size =
				UDim2.fromOffset(width - 56, 34)
		end
		if chevron then
			chevron.Position =
				UDim2.fromOffset(width - 34, 9)
		end
		if headerLabel then
			headerLabel.Size =
				UDim2.fromOffset(width - 76, 18)
		end
		if closeButton then
			closeButton.Position =
				UDim2.fromOffset(width - 54, 6)
		end
		input.Size = UDim2.fromOffset(width - 64, 32)
		for _, entry in ipairs(rows) do
			entry.row.Size =
				UDim2.fromOffset(width - 24, 36)
			if entry.label then
				entry.label.Size = UDim2.fromOffset(
					width - 24 - entry.textX - 38, 36)
			end
		end
		syncChecks()
		layout()
	end
	function self:Close()
		if field then
			local edge = field:FindFirstChildOfClass("UIStroke")
			if edge then
				edge.Color = C.border
				edge.Transparency = 0.05
			end
		end
		if not self.IsOpen and not container.Visible then
			input.Text = ""
			return
		end
		self.IsOpen = false
		container.Visible = false
		input.Text = ""
		restoreCanvas()
		SeoulSafeCallback(config.OnClose, self)
	end
	function self:Open()
		if self.Locked or self.Visible == false then
			return
		end
		for _, other in ipairs(SeoulDropdownRegistry) do
			if other ~= self then other:Close() end
		end
		SeoulSafeCallback(config.OnOpen, self)
		if config.ValueFn then
			local okValue, synced = pcall(config.ValueFn)
			if okValue then
				self.Value = synced
			else
				warn("[Seoul UI] ValueFn error: "
					.. tostring(synced))
			end
		end
		if config.ValuesFn then
			local okValues, synced = pcall(config.ValuesFn)
			if okValues then
				self:Refresh(synced)
			else
				warn("[Seoul UI] ValuesFn error: "
					.. tostring(synced))
				syncChecks()
				self:RefreshField()
				layout()
			end
		else
			syncChecks()
			self:RefreshField()
			layout()
		end
		self.IsOpen = true
		if field then
			local edge = field:FindFirstChildOfClass("UIStroke")
			if edge then
				edge.Color = C.accentBright
				edge.Transparency = 0
			end
		end
		container.Visible = true
		list.CanvasPosition = Vector2.zero
		extendCanvas()
		task.defer(extendCanvas)
	end
	function self:Toggle()
		if self.IsOpen then self:Close() else self:Open() end
	end
	-- Hiding closes an open list first, so a hidden
	-- Dropdown never leaves its container or the page
	-- canvas extended behind the Group.
	function self:SetVisible(visible)
		self.Visible = visible == true
		if not self.Visible then self:Close() end
		if self.Label then
			self.Label.Visible = self.Visible
		end
		if field then field.Visible = self.Visible end
		if not self.Visible then
			container.Visible = false
		end
	end
	function self:Lock()
		self.Locked = true
		self:Close()
	end
	function self:Unlock() self.Locked = false end
	function self:Destroy()
		SeoulUnregisterFlag(self)
		self:Close()
		for i, other in ipairs(SeoulDropdownRegistry) do
			if other == self then
				table.remove(SeoulDropdownRegistry, i)
				break
			end
		end
		if self.Label then self.Label:Destroy() end
		if field then field:Destroy() end
		container:Destroy()
	end
	if field then
		field.MouseButton1Click:Connect(function()
			self:Toggle()
		end)
	end
	input:GetPropertyChangedSignal("Text"):Connect(layout)
	table.insert(SeoulDropdownRegistry, self)
	self:Refresh(self.Values)
	SeoulRegisterFlag(self)
	return self
end

-- SeoulTracker: runtime tracker Element (the Seoul Hub
-- Status panel as an API). Header icon + Title on the
-- left, plain RightIcon + RightText on the right, then
-- up to 3 columns of Label/Value rows with vertical
-- dividers, using the exact SeoulHub Status metrics:
-- header 36, column heading 11 bold at y40, rows every
-- 20px from y60, label 12 muted, value 13 bold, and a
-- 6-row panel 186px tall. A column with an empty Title
-- has no heading; when every column is headingless the
-- SeoulHub headingless Tracker metrics apply instead (rows
-- every 21px from y44, 6 rows = 176px). LabelWidth sets
-- the label column width (92 headed, 104 headingless).
-- It is display-only: no hover, no click, no Callback,
-- and no Flag (runtime data is never saved to config).
-- Data comes from the script maker, either manually with
-- Tracker:Set(column, row, value) -- column/row may be
-- titles or 1-based indexes -- or through a Data
-- function called every Refresh seconds (pcall; an
-- error keeps the last shown data). Columns narrower
-- than 190px each stack vertically instead of squeezing
-- text, so a Tracker inside a two-column Group stays
-- readable; height follows the tallest column and the
-- container reflows through _onHeightChanged.
SeoulTrackerRegistry = {}
local function seoulTrackerFormatValue(value)
	if value == nil then return "-" end
	if typeof(value) == "boolean" then
		return value and "On" or "Off"
	end
	if typeof(value) == "number" then
		if value == math.floor(value)
			and math.abs(value) < 1e15 then
			return string.format("%d", value)
		end
		local text = string.format("%.2f", value)
		text = string.gsub(text, "0+$", "")
		text = string.gsub(text, "%.$", "")
		return text
	end
	return tostring(value)
end
-- Copies and caps the columns at 3; the caller's table
-- is never mutated. Rows accept { Label =, Value = }
-- or the short { "Label", value } shape.
local function seoulTrackerNormalizeColumns(input)
	local columns, extra = {}, false
	if typeof(input) ~= "table" then
		return columns, extra
	end
	for index, column in ipairs(input) do
		if index > 3 then
			extra = true
			break
		end
		if typeof(column) == "table" then
			local rows = {}
			if typeof(column.Rows) == "table" then
				for _, row in ipairs(column.Rows) do
					if typeof(row) == "table" then
						table.insert(rows, {
							Label = tostring(
								row.Label or row[1] or ""),
							Value = row.Value,
							TextSize = tonumber(row.TextSize),
							RichText = row.RichText == true,
						})
						if rows[#rows].Value == nil then
							rows[#rows].Value = row[2]
						end
					end
				end
			end
			table.insert(columns, {
				Title = tostring(column.Title or ""),
				Rows = rows,
			})
		end
	end
	return columns, extra
end
local function seoulTrackerStacked(width, count)
	return count > 1 and width < 36 + count * 190
end
-- Headingless only when every column Title is empty:
-- that is the SeoulHub headingless Tracker shape.
local function seoulTrackerHeadingless(columns)
	if #columns == 0 then return false end
	for _, column in ipairs(columns) do
		if column.Title ~= "" then return false end
	end
	return true
end
local function seoulTrackerHeightFor(columns, width)
	local count = #columns
	if count == 0 then return 48 end
	local headingless = seoulTrackerHeadingless(columns)
	local rowStep = headingless and 21 or 20
	if seoulTrackerStacked(width, count) then
		-- Header 36 + 4 top pad + 8 bottom pad; each
		-- stacked column is heading 20 (when headed)
		-- plus its rows, with 10px between columns.
		local height = (headingless and 52 or 48)
			+ (count - 1) * 10
		for _, column in ipairs(columns) do
			height += (headingless and 0 or 20)
				+ #column.Rows * rowStep
		end
		return height
	end
	local maxRows = 0
	for _, column in ipairs(columns) do
		maxRows = math.max(maxRows, #column.Rows)
	end
	-- Headed: 66 + rows*20 (6 rows = 186, SeoulHub
	-- Status). Headingless: 50 + rows*21 (6 = 176,
	-- SeoulHub headingless Tracker).
	return headingless and (50 + maxRows * 21)
		or (66 + maxRows * 20)
end
-- Factory height before the container width is known;
-- the builder reports the exact height back and the
-- factory syncs the layout entry with it.
function SeoulTrackerHeight(trackerConfig)
	local columns = seoulTrackerNormalizeColumns(
		trackerConfig and trackerConfig.Columns)
	return seoulTrackerHeightFor(columns, 792)
end
local function seoulTrackerIcon(parent, value, x, y, size,
	color)
	if value == nil then return nil end
	if typeof(value) == "number" then
		return mk("ImageLabel", parent, {
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(size, size),
			BackgroundTransparency = 1,
			Image = "rbxassetid://" .. tostring(value),
			ScaleType = Enum.ScaleType.Fit,
		})
	end
	if typeof(value) == "string"
		and string.sub(value, 1, 13) == "rbxassetid://" then
		return mk("ImageLabel", parent, {
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(size, size),
			BackgroundTransparency = 1,
			Image = value,
			ScaleType = Enum.ScaleType.Fit,
		})
	end
	return icon(parent, tostring(value), x, y, size, color)
end
function SeoulTracker(trackerConfig)
	trackerConfig = trackerConfig or {}
	if trackerConfig.Flag ~= nil then
		warn("[Seoul UI] Tracker is runtime data and is "
			.. "never saved; Flag ignored")
	end
	if trackerConfig.Callback ~= nil then
		warn("[Seoul UI] Tracker has no Callback; "
			.. "update it with Set or Data")
	end
	local parent = trackerConfig.Parent
	local x = trackerConfig.Position
		and trackerConfig.Position.X.Offset or 0
	local y = trackerConfig.Position
		and trackerConfig.Position.Y.Offset or 0
	local width = math.max(160, trackerConfig.Width or 792)
	local columns, extraColumns =
		seoulTrackerNormalizeColumns(trackerConfig.Columns)
	if typeof(trackerConfig.Columns) ~= "table"
		and trackerConfig.Columns ~= nil then
		warn("[Seoul UI] Tracker Columns must be a table")
	end
	local self = {
		Type = "Tracker",
		Title = tostring(trackerConfig.Title or "Status"),
		Icon = trackerConfig.Icon,
		RightText = trackerConfig.RightText,
		RightIcon = trackerConfig.RightIcon,
		Columns = columns,
		LabelWidth = tonumber(trackerConfig.LabelWidth),
		Width = width,
		Height = seoulTrackerHeightFor(columns, width),
		_destroyed = false,
		_warnedExtraColumns = false,
		_dataErrorWarned = false,
		_onHeightChanged = nil,
		_container = nil,
	}
	if extraColumns then
		self._warnedExtraColumns = true
		warn("[Seoul UI] Tracker shows at most 3 columns; "
			.. "extra columns ignored")
	end
	local root = frame(parent, x, y, width, self.Height,
		C.panel, 16)
	root.ClipsDescendants = true
	gradient(root, C.panelTop, C.panel, 90)
	stroke(root)
	self.Root = root
	self.Objects = { { root, 0, 0 } }
	local headerIconObj, rightIconObj = nil, nil
	local titleObj = label(root, self.Title, 44, 0, 200, 36,
		15, FONTB, C.text)
	titleObj.TextTruncate = Enum.TextTruncate.AtEnd
	-- RightIcon + RightText are plain header text, exactly
	-- like SeoulHub: 15px icon at width-152, 12px muted
	-- text at width-132 with a fixed 114px field.
	local rightObj = label(root, "", width - 132, 0, 114,
		36, 12, FONT, C.dim)
	rightObj.TextTruncate = Enum.TextTruncate.AtEnd
	rightObj.Visible = false
	local headerDivider = frame(root, 18, 36, width - 36, 1,
		C.border, 0)
	headerDivider.BackgroundTransparency = 0.35
	local content = nil
	local valueLabels = {}
	local function layoutHeader()
		if headerIconObj then
			headerIconObj:Destroy()
			headerIconObj = nil
		end
		if rightIconObj then
			rightIconObj:Destroy()
			rightIconObj = nil
		end
		if self.Icon ~= nil then
			headerIconObj = seoulTrackerIcon(root, self.Icon,
				18, 9, 18, C.icon)
		end
		local rightText = self.RightText == nil and ""
			or seoulTrackerFormatValue(self.RightText)
		local hasRightText = rightText ~= ""
		local hasRightIcon = self.RightIcon ~= nil
		local reserve = 0
		if hasRightText or hasRightIcon then
			if hasRightIcon then
				rightIconObj = seoulTrackerIcon(root,
					self.RightIcon, width - 152, 10, 15,
					C.icon)
			end
			rightObj.Text = rightText
			rightObj.Position = UDim2.fromOffset(
				width - 132, 0)
			rightObj.Size = UDim2.fromOffset(114, 36)
			rightObj.Visible = hasRightText
			reserve = 152
		else
			rightObj.Text = ""
			rightObj.Visible = false
		end
		local titleX = self.Icon ~= nil and 44 or 18
		titleObj.Text = self.Title
		titleObj.Position = UDim2.fromOffset(titleX, 0)
		titleObj.Size = UDim2.fromOffset(
			math.max(40, width - titleX - reserve), 36)
		headerDivider.Size = UDim2.fromOffset(width - 36, 1)
	end
	local function renderColumns()
		if content then content:Destroy() end
		content = frame(root, 0, 37, width,
			math.max(0, self.Height - 37), C.panel, 0)
		content.BackgroundTransparency = 1
		valueLabels = {}
		local count = #self.Columns
		if count == 0 then return end
		local headingless =
			seoulTrackerHeadingless(self.Columns)
		local rowStep = headingless and 21 or 20
		local stacked = seoulTrackerStacked(width, count)
		local colW = stacked and width
			or math.floor(width / count)
		-- Stacked columns start 3px under the header
		-- divider (content y37, so panel y40).
		local blockY = 3
		for columnIndex, column in ipairs(self.Columns) do
			local colX = stacked and 0
				or (columnIndex - 1) * colW
			local colY = stacked and blockY or 3
			local innerX = colX + 18
			local innerW = colW - 36
			if not headingless then
				-- SeoulHub heading: 11 bold accent at
				-- panel y40 (content y3), 16 tall.
				local heading = label(content, column.Title,
					innerX, colY, innerW, 16, 11, FONTB,
					C.accent)
				heading.TextTruncate =
					Enum.TextTruncate.AtEnd
			end
			-- SeoulHub label widths: 92 headed, 104
			-- headingless; LabelWidth overrides. The
			-- value field ends 12px before the column
			-- edge headed, 18px headingless, exactly
			-- like the original panels. Narrow columns
			-- shrink the label instead of squeezing the
			-- value to nothing.
			local labelW = self.LabelWidth
				or (headingless and 104 or 92)
			labelW = math.clamp(labelW, 40,
				math.max(40, innerW - 32))
			local valueInset = headingless and 18 or 12
			local valueW = math.max(24,
				colW - 18 - labelW - valueInset)
			valueLabels[columnIndex] = {}
			-- First row: panel y60 headed (content 23),
			-- panel y44 headingless (content 7).
			local firstRowY = colY
				+ (headingless and 4 or 20)
			for rowIndex, row in ipairs(column.Rows) do
				local rowY = firstRowY
					+ (rowIndex - 1) * rowStep
				local nameObj = label(content, row.Label,
					innerX, rowY, labelW, 20, 12, FONTM,
					C.dim)
				nameObj.TextTruncate =
					Enum.TextTruncate.AtEnd
				local valueObj = label(content,
					seoulTrackerFormatValue(row.Value),
					innerX + labelW, rowY, valueW, 20,
					row.TextSize or 13, FONTB, C.text,
					Enum.TextXAlignment.Right)
				valueObj.RichText = row.RichText == true
				valueObj.TextTruncate =
					Enum.TextTruncate.AtEnd
				valueLabels[columnIndex][rowIndex] = valueObj
			end
			if not stacked and columnIndex < count then
				-- SeoulHub vertical divider: y46, height
				-- 130 headed / 118 headingless at 6 rows
				-- (content y9, Height-56 / Height-58).
				local vDivider = frame(content,
					columnIndex * colW, 9, 1,
					math.max(0, self.Height
						- (headingless and 58 or 56)),
					C.border, 0)
				vDivider.BackgroundTransparency = 0.35
			end
			if stacked then
				blockY += (headingless and 0 or 20)
					+ #column.Rows * rowStep + 10
			end
		end
	end
	local function updateHeight()
		local newHeight = seoulTrackerHeightFor(
			self.Columns, width)
		local changed = newHeight ~= self.Height
		self.Height = newHeight
		root.Size = UDim2.fromOffset(width, newHeight)
		if changed and self._onHeightChanged then
			SeoulSafeCallback(self._onHeightChanged,
				newHeight)
		end
		return changed
	end
	layoutHeader()
	renderColumns()
	-- Column/row may be a title/label or a 1-based
	-- index. Indexes stay valid when a column or row is
	-- relabeled (SeoulHub Keeper mode relabels the left
	-- Status column), titles read better in static code.
	local function findColumn(columnRef)
		if typeof(columnRef) == "number" then
			return self.Columns[columnRef], columnRef
		end
		for columnIndex, column in ipairs(self.Columns) do
			if column.Title == tostring(columnRef) then
				return column, columnIndex
			end
		end
		return nil, nil
	end
	local function findRow(column, rowRef)
		if typeof(rowRef) == "number" then
			return column.Rows[rowRef], rowRef
		end
		for rowIndex, row in ipairs(column.Rows) do
			if row.Label == tostring(rowRef) then
				return row, rowIndex
			end
		end
		return nil, nil
	end
	function self:Set(columnRef, rowRef, value)
		if self._destroyed then return false end
		local column, columnIndex = findColumn(columnRef)
		if not column then
			warn("[Seoul UI] Tracker column not found: "
				.. tostring(columnRef))
			return false
		end
		local row, rowIndex = findRow(column, rowRef)
		if not row then
			warn("[Seoul UI] Tracker row not found: "
				.. tostring(columnRef) .. " / "
				.. tostring(rowRef))
			return false
		end
		row.Value = value
		local valueObj = valueLabels[columnIndex]
			and valueLabels[columnIndex][rowIndex]
		if valueObj then
			local text = seoulTrackerFormatValue(value)
			if valueObj.Text ~= text then
				valueObj.Text = text
			end
		end
		return true
	end
	-- Relabel a column heading in place (values kept).
	-- An empty title on every column switches the panel
	-- to the headingless Home Tracker metrics.
	function self:SetColumnTitle(columnRef, title)
		if self._destroyed then return false end
		local column = findColumn(columnRef)
		if not column then
			warn("[Seoul UI] Tracker column not found: "
				.. tostring(columnRef))
			return false
		end
		column.Title = tostring(title or "")
		updateHeight()
		renderColumns()
		return true
	end
	-- Relabel one row in place (value kept).
	function self:SetRowLabel(columnRef, rowRef, labelText)
		if self._destroyed then return false end
		local column = findColumn(columnRef)
		local row = column and findRow(column, rowRef)
		if not row then
			warn("[Seoul UI] Tracker row not found: "
				.. tostring(columnRef) .. " / "
				.. tostring(rowRef))
			return false
		end
		row.Label = tostring(labelText or "")
		renderColumns()
		return true
	end
	function self:SetRightText(value)
		if self._destroyed then return false end
		self.RightText = value
		layoutHeader()
		return true
	end
	function self:SetTitle(value)
		if self._destroyed then return false end
		self.Title = tostring(value or "")
		layoutHeader()
		return true
	end
	function self:SetIcon(value)
		if self._destroyed then return false end
		self.Icon = value
		layoutHeader()
		return true
	end
	function self:SetRightIcon(value)
		if self._destroyed then return false end
		self.RightIcon = value
		layoutHeader()
		return true
	end
	local function applyColumns(input)
		local nextColumns, extra =
			seoulTrackerNormalizeColumns(input)
		if extra and not self._warnedExtraColumns then
			self._warnedExtraColumns = true
			warn("[Seoul UI] Tracker shows at most "
				.. "3 columns; extra columns ignored")
		end
		local sameShape = #nextColumns == #self.Columns
		if sameShape then
			for columnIndex, column in ipairs(nextColumns) do
				local current = self.Columns[columnIndex]
				if column.Title ~= current.Title
					or #column.Rows ~= #current.Rows then
					sameShape = false
					break
				end
				for rowIndex, row in ipairs(column.Rows) do
					if row.Label
						~= current.Rows[rowIndex].Label
						or row.TextSize
						~= current.Rows[rowIndex].TextSize
						or row.RichText
						~= current.Rows[rowIndex].RichText then
						sameShape = false
						break
					end
				end
				if not sameShape then break end
			end
		end
		if sameShape then
			-- Steady state: touch only changed text.
			for columnIndex, column in ipairs(nextColumns) do
				for rowIndex, row in ipairs(column.Rows) do
					self.Columns[columnIndex]
						.Rows[rowIndex].Value = row.Value
					local valueObj = valueLabels[columnIndex]
						and valueLabels[columnIndex][rowIndex]
					if valueObj then
						local text =
							seoulTrackerFormatValue(row.Value)
						if valueObj.Text ~= text then
							valueObj.Text = text
						end
					end
				end
			end
			return
		end
		self.Columns = nextColumns
		updateHeight()
		renderColumns()
	end
	self._applyColumns = applyColumns
	function self:SetPosition(newX, newY)
		x, y = newX, newY
		root.Position = UDim2.fromOffset(x, y)
	end
	function self:SetWidth(newWidth)
		newWidth = math.max(160, newWidth or width)
		if newWidth == width then return end
		width = newWidth
		self.Width = width
		updateHeight()
		layoutHeader()
		renderColumns()
	end
	function self:SetVisible(visible)
		root.Visible = visible == true
	end
	function self:Destroy()
		if self._destroyed then return false end
		self._destroyed = true
		for index, other in ipairs(SeoulTrackerRegistry) do
			if other == self then
				table.remove(SeoulTrackerRegistry, index)
				break
			end
		end
		root:Destroy()
		return true
	end
	table.insert(SeoulTrackerRegistry, self)
	if typeof(trackerConfig.Data) == "function" then
		local refresh = tonumber(trackerConfig.Refresh) or 1
		refresh = math.clamp(refresh, 0.1, 60)
		task.spawn(function()
			while not self._destroyed and root.Parent do
				task.wait(refresh)
				if self._destroyed or not root.Parent then
					break
				end
				local okData, result =
					pcall(trackerConfig.Data)
				if not okData then
					if not self._dataErrorWarned then
						self._dataErrorWarned = true
						warn("[Seoul UI] Tracker Data error: "
							.. tostring(result)
							.. " (keeping last data)")
					end
				elseif typeof(result) == "table" then
					self._dataErrorWarned = false
					if result.Title ~= nil then
						self:SetTitle(result.Title)
					end
					if result.RightText ~= nil then
						self:SetRightText(result.RightText)
					end
					if result.RightIcon ~= nil then
						self:SetRightIcon(result.RightIcon)
					end
					if result.Columns ~= nil then
						applyColumns(result.Columns)
					end
				elseif result ~= nil
					and not self._dataErrorWarned then
					self._dataErrorWarned = true
					warn("[Seoul UI] Tracker Data must return "
						.. "a table (keeping last data)")
				end
			end
		end)
	end
	return self
end

-- SeoulDivider: page section divider Element, the
-- SeoulHub "Live Session" line: a 1px line, centered
-- 12px muted title, then the line again. Height 22.
-- Display-only: no hover, no Callback, no Flag. This
-- is a page-level grouping divider, not the row
-- divider between consecutive Toggle rows.
--   Section:Divider({ Title = "Live Session" })
function SeoulDividerHeight()
	return 22
end
function SeoulDivider(dividerConfig)
	dividerConfig = dividerConfig or {}
	if dividerConfig.Flag ~= nil then
		warn("[Seoul UI] Divider is display-only and is "
			.. "never saved; Flag ignored")
	end
	if dividerConfig.Callback ~= nil then
		warn("[Seoul UI] Divider has no Callback")
	end
	local parent = dividerConfig.Parent
	local x = dividerConfig.Position
		and dividerConfig.Position.X.Offset or 0
	local y = dividerConfig.Position
		and dividerConfig.Position.Y.Offset or 0
	local width = math.max(80, dividerConfig.Width or 792)
	local self = {
		Type = "Divider",
		Title = tostring(dividerConfig.Title or ""),
		Width = width,
		Height = 22,
		_destroyed = false,
	}
	local root = frame(parent, x, y, width, 22, C.panel, 0)
	root.BackgroundTransparency = 1
	self.Root = root
	self.Objects = { { root, 0, 0 } }
	local leftLine = frame(root, 0, 11, 0, 1, C.border, 0)
	leftLine.BackgroundTransparency = 0.35
	local rightLine = frame(root, 0, 11, 0, 1, C.border, 0)
	rightLine.BackgroundTransparency = 0.35
	local titleObj = label(root, self.Title, 0, 0, 0, 22,
		12, FONTM, C.dim, Enum.TextXAlignment.Center)
	titleObj.TextTruncate = Enum.TextTruncate.AtEnd
	local function layout()
		if self.Title == "" then
			leftLine.Position = UDim2.fromOffset(0, 11)
			leftLine.Size = UDim2.fromOffset(width, 1)
			rightLine.Visible = false
			titleObj.Visible = false
			return
		end
		-- SeoulHub reserves a fixed 120px title field;
		-- longer titles grow it, capped at 240px.
		local textW = math.clamp(#self.Title * 7 + 24,
			120, 240)
		textW = math.min(textW, width)
		local lineW = math.max(0, (width - textW) / 2 - 12)
		leftLine.Position = UDim2.fromOffset(0, 11)
		leftLine.Size = UDim2.fromOffset(lineW, 1)
		rightLine.Visible = true
		rightLine.Position = UDim2.fromOffset(
			width - lineW, 11)
		rightLine.Size = UDim2.fromOffset(lineW, 1)
		titleObj.Visible = true
		titleObj.Text = self.Title
		titleObj.Position = UDim2.fromOffset(
			(width - textW) / 2, 0)
		titleObj.Size = UDim2.fromOffset(textW, 22)
	end
	layout()
	function self:SetTitle(title)
		self.Title = tostring(title or "")
		layout()
		return true
	end
	function self:SetPosition(newX, newY)
		x, y = newX, newY
		root.Position = UDim2.fromOffset(x, y)
	end
	function self:SetWidth(newWidth)
		newWidth = math.max(80, newWidth or width)
		if newWidth == width then return end
		width = newWidth
		self.Width = width
		root.Size = UDim2.fromOffset(width, 22)
		layout()
	end
	function self:SetVisible(visible)
		root.Visible = visible == true
	end
	function self:Destroy()
		if self._destroyed then return false end
		self._destroyed = true
		root:Destroy()
		return true
	end
	return self
end

-- SeoulCode: copyable code block Element (WindUI Code
-- shape, Seoul visual). It only displays text and can
-- copy it; it never executes the code. Header icon +
-- Title on the left, copy button on the right, then a
-- monospace body that auto-fits up to 8 lines and
-- scrolls vertically past that; long lines scroll
-- horizontally instead of wrapping, so what is shown
-- (and copied) is always the exact original text.
-- No Flag: code text is never saved to config.
--   local Code = Group:Code({
--       Title = "Loadstring",
--       Icon = "code",
--       Code = [[print("Hello World!")]],
--       Copy = true, -- false hides the copy button;
--                    -- Code:Copy() still works
--       Callback = function()
--           -- runs after a successful copy
--       end,
--   })
--   Code:SetCode([[print("New code!")]])
--   Code:OnCopy(function()
--       -- also runs after a successful copy;
--       -- several OnCopy handlers may be registered
--   end)
--   Code:Destroy()
SeoulCodeRegistry = {}
local SEOUL_CODE_LINE_H = 18
local SEOUL_CODE_MAX_LINES = 8
local function seoulCodeMetrics(codeText, width)
	local _, breaks = string.gsub(codeText, "\n", "\n")
	local lines = breaks + 1
	local longest = 0
	for codeLine in string.gmatch(codeText .. "\n",
		"(.-)\n") do
		local expanded = string.gsub(codeLine, "\t", "    ")
		longest = math.max(longest, #expanded)
	end
	local viewportW = math.max(40, width - 28)
	-- 13px monospace is about 7.8px per character;
	-- 8px keeps the estimate safely above the real
	-- advance so the last character is never clipped.
	local contentW = math.max(viewportW, longest * 8 + 8)
	local needsHScroll = contentW > viewportW
	local visibleLines = math.min(lines,
		SEOUL_CODE_MAX_LINES)
	local height = 48 + visibleLines * SEOUL_CODE_LINE_H
		+ (needsHScroll and 8 or 0) + 10
	return lines, contentW, needsHScroll, height
end
-- Factory height before the container width is known;
-- the builder reports the exact height back and the
-- factory syncs the layout entry with it.
function SeoulCodeHeight(codeConfig)
	local codeText = codeConfig and codeConfig.Code
	local _, _, _, height = seoulCodeMetrics(
		codeText == nil and "" or tostring(codeText), 792)
	return height
end
function SeoulCode(codeConfig)
	codeConfig = codeConfig or {}
	if codeConfig.Flag ~= nil then
		warn("[Seoul UI] Code is display text and is "
			.. "never saved; Flag ignored")
	end
	local parent = codeConfig.Parent
	local x = codeConfig.Position
		and codeConfig.Position.X.Offset or 0
	local y = codeConfig.Position
		and codeConfig.Position.Y.Offset or 0
	local width = math.max(160, codeConfig.Width or 792)
	local codeText = codeConfig.Code == nil and ""
		or tostring(codeConfig.Code)
	local _, _, _, initialHeight =
		seoulCodeMetrics(codeText, width)
	local self = {
		Type = "Code",
		Title = tostring(codeConfig.Title or "Code"),
		Icon = codeConfig.Icon,
		Code = codeText,
		CopyEnabled = codeConfig.Copy ~= false,
		Callback = codeConfig.Callback,
		Width = width,
		Height = initialHeight,
		_destroyed = false,
		_onHeightChanged = nil,
		_container = nil,
		_onCopyHandlers = {},
	}
	local root = frame(parent, x, y, width, self.Height,
		C.panel, 16)
	root.ClipsDescendants = true
	gradient(root, C.panelTop, C.panel, 90)
	stroke(root)
	self.Root = root
	self.Objects = { { root, 0, 0 } }
	local titleObj = label(root, self.Title, 44, 0, 200, 36,
		15, FONTB, C.text)
	titleObj.TextTruncate = Enum.TextTruncate.AtEnd
	local headerDivider = frame(root, 18, 36, width - 36, 1,
		C.border, 0)
	headerDivider.BackgroundTransparency = 0.15
	-- Copy button: 44x34 touch target at the header's
	-- right edge (18px from the panel edge to the icon
	-- center line), hover wash through the central
	-- Popup hover gate like every other control. The
	-- click sound is the Window's single global one.
	local copyBtn = mk("TextButton", root, {
		Text = "",
		Position = UDim2.fromOffset(width - 62, 1),
		Size = UDim2.fromOffset(44, 34),
		BackgroundColor3 = C.button,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutoButtonColor = false,
	})
	corner(copyBtn, 10)
	local copyIcon = icon(copyBtn, "copy", 13, 8, 18, C.icon)
	seoulHover(copyBtn, function()
		TweenService:Create(copyBtn, TweenInfo.new(0.15), {
			BackgroundTransparency = 0,
		}):Play()
		seoulTweenIconColor(copyIcon, C.text)
	end, function()
		TweenService:Create(copyBtn, TweenInfo.new(0.15), {
			BackgroundTransparency = 1,
		}):Play()
		seoulTweenIconColor(copyIcon, C.icon)
	end)
	-- Body: inset 14px on both sides and 10px at the
	-- bottom, clear of the panel stroke and its
	-- rounded corners (no scrollbar is drawn). At the
	-- Android scale floor (0.80) the 13px code text is
	-- still about 10.4px and the copy target about
	-- 35x27px, the same floor as the other Elements.
	local body = mk("ScrollingFrame", root, {
		Position = UDim2.fromOffset(14, 48),
		Size = UDim2.fromOffset(width - 28,
			SEOUL_CODE_LINE_H),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromOffset(width - 28,
			SEOUL_CODE_LINE_H),
		ScrollingDirection = Enum.ScrollingDirection.XY,
		ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
		ClipsDescendants = true,
	})
	local codeObj = mk("TextLabel", body, {
		Text = codeText,
		Position = UDim2.fromOffset(4, 0),
		Size = UDim2.fromOffset(width - 36,
			SEOUL_CODE_LINE_H),
		BackgroundTransparency = 1,
		TextSize = 13,
		Font = FONTCODE,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = false,
		LineHeight = SEOUL_CODE_LINE_H / 13,
	})
	local headerIconObj = nil
	local function layoutCode()
		local lines, contentW, needsHScroll, height =
			seoulCodeMetrics(self.Code, width)
		local changed = height ~= self.Height
		self.Height = height
		root.Size = UDim2.fromOffset(width, height)
		if headerIconObj then
			headerIconObj:Destroy()
			headerIconObj = nil
		end
		if self.Icon ~= nil then
			headerIconObj = seoulTrackerIcon(root,
				self.Icon, 18, 9, 18, C.icon)
		end
		local titleX = self.Icon ~= nil and 44 or 18
		local reserve = self.CopyEnabled and 62 or 18
		titleObj.Text = self.Title
		titleObj.Position = UDim2.fromOffset(titleX, 0)
		titleObj.Size = UDim2.fromOffset(
			math.max(40, width - titleX - reserve), 36)
		headerDivider.Size = UDim2.fromOffset(width - 36, 1)
		copyBtn.Position = UDim2.fromOffset(width - 62, 1)
		copyBtn.Visible = self.CopyEnabled
		local visibleLines = math.min(lines,
			SEOUL_CODE_MAX_LINES)
		local viewportH = visibleLines * SEOUL_CODE_LINE_H
			+ (needsHScroll and 8 or 0)
		body.Size = UDim2.fromOffset(width - 28, viewportH)
		body.CanvasSize = UDim2.fromOffset(contentW,
			lines * SEOUL_CODE_LINE_H
				+ (needsHScroll and 8 or 0))
		codeObj.Size = UDim2.fromOffset(
			math.max(40, contentW - 8),
			lines * SEOUL_CODE_LINE_H)
		if changed and self._onHeightChanged then
			SeoulSafeCallback(self._onHeightChanged, height)
		end
		return changed
	end
	layoutCode()
	-- Copy through the honest clipboard path: success
	-- is only reported when a clipboard function really
	-- ran. Callback and every OnCopy handler fire only
	-- after that success, each through SafeCallback.
	-- Copy = false only hides the button; calling
	-- Code:Copy() from code always attempts the copy.
	function self:Copy()
		if self._destroyed then return false end
		local copied = seoulCopyText ~= nil
			and seoulCopyText(self.Code)
		if SeoulNotify then
			if copied then
				SeoulSafeCallback(SeoulNotify,
					"Code copied.", "success")
			else
				SeoulSafeCallback(SeoulNotify,
					"Could not copy code.", "warning")
			end
		end
		if copied then
			SeoulSafeCallback(self.Callback, self)
			for _, handler in ipairs(self._onCopyHandlers) do
				SeoulSafeCallback(handler, self)
			end
		end
		return copied
	end
	copyBtn.MouseButton1Click:Connect(function()
		self:Copy()
	end)
	-- Register an extra after-copy handler. Several may
	-- be registered; the returned function unregisters
	-- this one.
	function self:OnCopy(handler)
		if typeof(handler) ~= "function" then
			warn("[Seoul UI] Code OnCopy needs a function")
			return function() end
		end
		table.insert(self._onCopyHandlers, handler)
		return function()
			for index, other in ipairs(self._onCopyHandlers) do
				if other == handler then
					table.remove(self._onCopyHandlers, index)
					break
				end
			end
		end
	end
	function self:SetCode(newCode)
		if self._destroyed then return false end
		self.Code = newCode == nil and ""
			or tostring(newCode)
		codeObj.Text = self.Code
		body.CanvasPosition = Vector2.new(0, 0)
		layoutCode()
		return true
	end
	function self:SetTitle(newTitle)
		if self._destroyed then return false end
		self.Title = tostring(newTitle or "")
		layoutCode()
		return true
	end
	function self:SetIcon(newIcon)
		if self._destroyed then return false end
		self.Icon = newIcon
		layoutCode()
		return true
	end
	function self:SetCopyEnabled(enabled)
		if self._destroyed then return false end
		self.CopyEnabled = enabled == true
		layoutCode()
		return true
	end
	function self:SetPosition(newX, newY)
		x, y = newX, newY
		root.Position = UDim2.fromOffset(x, y)
	end
	function self:SetWidth(newWidth)
		newWidth = math.max(160, newWidth or width)
		if newWidth == width then return end
		width = newWidth
		self.Width = width
		layoutCode()
	end
	function self:SetVisible(visible)
		root.Visible = visible == true
	end
	function self:Destroy()
		if self._destroyed then return false end
		self._destroyed = true
		for index, other in ipairs(SeoulCodeRegistry) do
			if other == self then
				table.remove(SeoulCodeRegistry, index)
				break
			end
		end
		root:Destroy()
		return true
	end
	table.insert(SeoulCodeRegistry, self)
	return self
end


-- Seoul planet (logo)

-- ============================================================
-- ============================================================
-- UI STRUCTURE: Window / Tab / Tab Section / Group / Popup.
-- Elements (Toggle/Dropdown/...) are a separate category
-- above; they are placed inside a Group (or directly on a
-- Tab/Section) through the element factory below.
-- Visual is the Seoul Hub midnight-blue menu exactly (see
-- SeoulBattleTabTemplate.md); the API shape is WindUI-style:
-- CreateWindow -> Tab -> Section -> Group -> Element.
-- ============================================================

SeoulUI = {
	Version = "0.1.0",
	Theme = C,
	AddTheme = function(_, def) return SeoulAddTheme(def) end,
	SetTheme = function(_, name) return SeoulSetTheme(name) end,
	GetTheme = function() return SeoulGetTheme() end,
	GetThemes = function() return SeoulGetThemes() end,
	RemoveTheme = function(_, name)
		return SeoulRemoveTheme(name)
	end,
	OnThemeChanged = function(_, fn)
		return SeoulOnThemeChanged(fn)
	end,
	Gradient = function(_, stops, opts)
		return SeoulGradient(stops, opts)
	end,
	-- UI category (not an Element): modal Popup on the
	-- current Window. See Window:Popup in CreateWindow.
	Popup = function(_, config)
		local current = SeoulUI._currentWindow
		if not current or current._destroyed
			or not current.Popup then
			warn("[Seoul UI] Popup needs a Window first")
			return false
		end
		return current:Popup(config)
	end,
	-- Dialog is the reusable-object form of Popup:
	-- Window:Dialog(config) returns an object with
	-- Show()/Close()/Destroy(); it shares the Popup
	-- modal engine and queue, never a second modal.
	Dialog = function(_, config)
		local current = SeoulUI._currentWindow
		if not current or current._destroyed
			or not current.Dialog then
			warn("[Seoul UI] Dialog needs a Window first")
			return nil
		end
		return current:Dialog(config)
	end,
	-- Modern toast + Notifications log entry on the
	-- current Window. See Window:Notify in CreateWindow.
	Notify = function(_, config)
		local current = SeoulUI._currentWindow
		if not current or current._destroyed
			or not current.Notify then
			warn("[Seoul UI] Notify needs a Window first")
			return false
		end
		return current:Notify(config)
	end,
}

local function seoulGameAbbreviation(name)
	local clean = string.gsub(tostring(name or ""), "%b[]", " ")
	clean = string.gsub(clean, "[^%w%s]", " ")
	local words = {}
	for w in string.gmatch(clean, "%w+") do
		table.insert(words, w)
	end
	if #words >= 2 then
		local badge = ""
		for i = 1, math.min(#words, 4) do
			badge = badge .. string.upper(string.sub(words[i], 1, 1))
		end
		return badge
	elseif #words == 1 then
		return string.upper(string.sub(words[1], 1, 3))
	end
	return "GAME"
end
SeoulUI.GameAbbreviation = seoulGameAbbreviation

-- Copy must actually land on the clipboard: try every
-- executor clipboard path in order and report success
-- only when one of them runs without error. Callers
-- notify "copied" only on true, failure honestly else.
function seoulCopyText(text)
	text = tostring(text or "")
	if text == "" then return false end
	local env = nil
	if typeof(getgenv) == "function" then
		local okEnv, result = pcall(getgenv)
		if okEnv and typeof(result) == "table" then
			env = result
		end
	end
	local candidates = {}
	local function addCandidate(fn)
		if typeof(fn) == "function" then
			table.insert(candidates, fn)
		end
	end
	if env then
		addCandidate(rawget(env, "setclipboard"))
		addCandidate(rawget(env, "toclipboard"))
		addCandidate(rawget(env, "set_clipboard"))
		local synTable = rawget(env, "syn")
		if typeof(synTable) == "table" then
			addCandidate(synTable.set_clipboard)
			addCandidate(synTable.setclipboard)
		end
	end
	if typeof(setclipboard) == "function" then
		addCandidate(setclipboard)
	end
	for _, fn in ipairs(candidates) do
		if pcall(fn, text) then return true end
	end
	return false
end

local function seoulDetectExecutor()
	if typeof(identifyexecutor) == "function" then
		local ok, res = pcall(identifyexecutor)
		if ok and typeof(res) == "string" and res ~= "" then
			return res
		end
	end
	if typeof(getexecutorname) == "function" then
		local ok, res = pcall(getexecutorname)
		if ok and typeof(res) == "string" and res ~= "" then
			return res
		end
	end
	return nil
end

local function seoulPlanet(parent, x, y, d)
	local p = frame(parent, x, y, d, d, C.textSoft, d)
	gradient(p, C.avatarTop, C.avatarMid, 45,
		C.accent)
	return p
end

-- Logo accepts a Lucide name ("moon"), an "rbxassetid://..."
-- string, or a numeric asset id. Anything else falls back to
-- the Seoul planet mark so the sidebar never shows a hole.
local function seoulLogo(parent, logo, x, y, size)
	if typeof(logo) == "number" then
		return mk("ImageLabel", parent, {
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(size, size),
			BackgroundTransparency = 1,
			Image = "rbxassetid://" .. tostring(logo),
			ScaleType = Enum.ScaleType.Fit,
		})
	elseif typeof(logo) == "string"
		and string.sub(logo, 1, 13) == "rbxassetid://" then
		return mk("ImageLabel", parent, {
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(size, size),
			BackgroundTransparency = 1,
			Image = logo,
			ScaleType = Enum.ScaleType.Fit,
		})
	elseif typeof(logo) == "string" and logo ~= "" then
		return icon(parent, logo, x, y, size, C.icon)
	end
	return seoulPlanet(parent, x, y, size)
end

-- Shown player name: DisplayName by default (fallback to
-- Username when empty), or Username when the window config
-- sets NameType = "Username".
local function seoulPlayerName(config)
	if config and config.NameType == "Username" then
		return player.Name
	end
	if player.DisplayName and player.DisplayName ~= "" then
		return player.DisplayName
	end
	return player.Name
end

-- Avatar with a hidden state: when hidden, the exact same
-- Logo as the top of the sidebar (Lucide name, rbxassetid,
-- or numeric asset id from CreateWindow) is shown centered
-- in the ring instead of the player headshot.
local function seoulAvatar(parent, x, y, d, logo)
	local ring = frame(parent, x, y, d, d, C.tab, d)
	ring.ClipsDescendants = true
	stroke(ring, C.accent, 2)
	local headshot = mk("ImageLabel", ring, {
		Position = UDim2.fromOffset(2, 2),
		Size = UDim2.fromOffset(d - 4, d - 4),
		BackgroundTransparency = 1,
		Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId
			.. "&w=150&h=150",
		ScaleType = Enum.ScaleType.Crop,
	})
	corner(headshot, d)
	local logoSize = math.floor(d * 0.62)
	local logoMark = seoulLogo(ring, logo,
		(d - logoSize) / 2, (d - logoSize) / 2, logoSize)
	logoMark.Visible = false
	return {
		root = ring,
		setLogo = function(on)
			headshot.Visible = not on
			logoMark.Visible = on
			ring.BackgroundColor3 = on and C.black
				or C.tab
		end,
	}
end

-- ConfigManager: versioned JSON per config name under
-- SeoulUI/<Folder>/config/<name>.json. Every file access is
-- pcall-guarded, so an executor without writefile/readfile
-- simply gets false back instead of an error. Load fires
-- Callback (Set/Select with fireCallback = true), so loaded
-- features start immediately. Elements without a Flag are
-- never saved.
local function seoulConfigManager(window)
	local manager = { Window = window, Configs = {} }
	local function sanitizeName(name)
		local clean = string.gsub(tostring(name or ""),
			"[^%w%-_ ]", "")
		clean = string.gsub(clean, "^%s+", "")
		clean = string.gsub(clean, "%s+$", "")
		return clean
	end
	manager.SanitizeName = function(_, name)
		return sanitizeName(name)
	end
	local function configDir()
		return "SeoulUI/" .. tostring(window.Folder or "SeoulUI")
			.. "/config"
	end
	local function configPath(name)
		return configDir() .. "/" .. sanitizeName(name) .. ".json"
	end
	manager.Path = function(_, name) return configPath(name) end
	-- Last-session snapshot for Auto Save. It lives beside
	-- the config folder, never inside it, so it can never
	-- appear in Saved Configs or overwrite a named preset.
	local function sessionPath()
		return "SeoulUI/" .. tostring(window.Folder or "SeoulUI")
			.. "/session.json"
	end
	manager.SessionPath = function() return sessionPath() end
	local function ensureFolders()
		if typeof(makefolder) ~= "function" then return end
		pcall(makefolder, "SeoulUI")
		pcall(makefolder, "SeoulUI/" .. tostring(window.Folder or "SeoulUI"))
		pcall(makefolder, "SeoulUI/" .. tostring(window.Folder or "SeoulUI")
			.. "/config")
	end
	-- nil = executor has no isfile; callers decide.
	local function fileExists(path)
		if typeof(isfile) ~= "function" then return nil end
		local ok, exists = pcall(isfile, path)
		if not ok then return nil end
		return exists == true
	end
	local function saveSnapshot(path)
		local elements = {}
		for flag, element in pairs(SeoulFlagRegistry) do
			local value = element.ConfigValue
				and element:ConfigValue() or element.Value
			if typeof(value) == "table" then
				local copy = {}
				for k, v in pairs(value) do copy[k] = v end
				value = copy
			end
			elements[flag] = {
				__type = element.Type or "Toggle",
				value = value,
			}
		end
		local okJson, json = pcall(function()
			return HttpService:JSONEncode({
				__version = 1, __elements = elements,
			})
		end)
		if not okJson or typeof(json) ~= "string"
			or typeof(writefile) ~= "function"
			or typeof(readfile) ~= "function" then
			return false
		end
		ensureFolders()
		if not pcall(writefile, path, json) then
			return false
		end
		-- Verified save: read back byte-identical, or the
		-- snapshot is a ghost and Save reports failure.
		local okRead, back = pcall(readfile, path)
		return okRead and back == json
	end
	local function loadSnapshot(path)
		if typeof(readfile) ~= "function" then
			return false
		end
		if fileExists(path) == false then return false end
		local okRead, json = pcall(readfile, path)
		if not okRead or typeof(json) ~= "string" then
			return false
		end
		local okJson, data = pcall(function()
			return HttpService:JSONDecode(json)
		end)
		if not okJson or typeof(data) ~= "table"
			or typeof(data.__elements) ~= "table" then
			return false
		end
		-- Dependent dropdowns load in a safe order: the map
		-- selection first, then the grass that depends on it.
		local flags = {}
		for flag in pairs(data.__elements) do
			table.insert(flags, flag)
		end
		table.sort(flags, function(a, b)
			local rankA = a == "AutoFarmSelectMap" and 0
				or a == "AutoFarmSelectGrass" and 2 or 1
			local rankB = b == "AutoFarmSelectMap" and 0
				or b == "AutoFarmSelectGrass" and 2 or 1
			if rankA ~= rankB then return rankA < rankB end
			return a < b
		end)
		window._loadingConfig = true
		local okApply = pcall(function()
			for _, flag in ipairs(flags) do
				local entry = data.__elements[flag]
				local element = SeoulFlagRegistry[flag]
				if element and typeof(entry) == "table" then
					if element.ApplyConfig then
						element:ApplyConfig(entry.value)
					elseif element.Type == "Dropdown" then
						element:Select(entry.value, true)
					elseif element.Set then
						element:Set(entry.value, true)
					end
				end
			end
		end)
		window._loadingConfig = false
		return okApply == true
	end
	function manager:SaveSession()
		return saveSnapshot(sessionPath())
	end
	function manager:LoadSession()
		return loadSnapshot(sessionPath())
	end
	function manager:SessionExists()
		return fileExists(sessionPath()) == true
	end
	function manager:CreateConfig(name)
		name = sanitizeName(name)
		local config = { Name = name, Manager = manager }
		function config:Save()
			return saveSnapshot(configPath(name))
		end
		function config:Load()
			return loadSnapshot(configPath(name))
		end
		function config:Delete()
			if typeof(delfile) ~= "function" then return false end
			local ok = pcall(delfile, configPath(name))
			return ok == true
		end
		function config:Exists()
			return manager:ConfigExists(name)
		end
		function config:CopyTo(newName)
			return manager:CopyConfig(name, newName)
		end
		manager.Configs[name] = config
		return config
	end
	function manager:ConfigExists(name)
		return fileExists(configPath(name)) == true
	end
	function manager:ListConfigs()
		local names, seen = {}, {}
		if typeof(listfiles) == "function" then
			ensureFolders()
			local ok, files = pcall(listfiles, configDir())
			if ok and typeof(files) == "table" then
				for _, path in ipairs(files) do
					local base = string.match(
						tostring(path), "([^/\\]+)%.json$")
					if base and not seen[base] then
						seen[base] = true
						table.insert(names, base)
					end
				end
			end
		end
		-- Only configs that exist as files are listed;
		-- a name remembered in memory whose write
		-- failed must never appear (no ghost configs).
		for name in pairs(manager.Configs) do
			if not seen[name]
				and manager:ConfigExists(name) then
				seen[name] = true
				table.insert(names, name)
			end
		end
		table.sort(names)
		return names
	end
	function manager:CopyConfig(source, target)
		source = sanitizeName(source)
		target = sanitizeName(target)
		if source == "" or target == "" or source == target then
			return false
		end
		if typeof(readfile) ~= "function"
			or typeof(writefile) ~= "function" then
			return false
		end
		local okRead, json = pcall(readfile, configPath(source))
		if not okRead or typeof(json) ~= "string" then
			return false
		end
		ensureFolders()
		local ok = pcall(writefile, configPath(target), json)
		if not ok then return false end
		local okBack, back = pcall(readfile,
			configPath(target))
		return okBack and back == json
	end
	function manager:DeleteConfig(name)
		name = sanitizeName(name)
		if typeof(delfile) ~= "function" then return false end
		local ok = pcall(delfile, configPath(name))
		if ok then manager.Configs[name] = nil end
		return ok == true
	end
	-- Settings meta (autoload/autosave/active config) sits
	-- beside the config folder, not inside a config file.
	local function metaPath()
		return "SeoulUI/" .. tostring(window.Folder or "SeoulUI")
			.. "/settings.json"
	end
	function manager:WriteMeta(meta)
		if typeof(writefile) ~= "function" then return false end
		local okJson, json = pcall(function()
			return HttpService:JSONEncode(meta)
		end)
		if not okJson or typeof(json) ~= "string" then
			return false
		end
		ensureFolders()
		local ok = pcall(writefile, metaPath(), json)
		if not ok then return false end
		if typeof(readfile) ~= "function" then
			return false
		end
		local okRead, back = pcall(readfile, metaPath())
		return okRead and back == json
	end
	function manager:ReadMeta()
		if typeof(readfile) ~= "function" then return nil end
		if fileExists(metaPath()) == false then
			return nil
		end
		local okRead, json = pcall(readfile, metaPath())
		if not okRead or typeof(json) ~= "string" then
			return nil
		end
		local okJson, data = pcall(function()
			return HttpService:JSONDecode(json)
		end)
		if okJson and typeof(data) == "table" then
			return data
		end
		return nil
	end
	return manager
end

-- Element factory: injects Elements (Toggle/Dropdown/
-- Slider/Button/Input/Keybind/Information/
-- Paragraph/Colorpicker/
-- Segmented/CardGrid/Pager/Tracker/Divider/Code)
-- into a
-- UI-structure container (Tab, Tab Section, or
-- Group). The container owns layout; the factory only
-- builds the element and registers it for LockAll/Destroy/
-- Flag cleanup along the container chain.
local function seoulInjectFactory(container)
	local function register(element)
		if container._elements then
			table.insert(container._elements, element)
		end
		for _, list in ipairs(container._registerChain or {}) do
			if list ~= container._elements then
				table.insert(list, element)
			end
		end
		-- Destroying an element reflows its container and
		-- unregisters it everywhere, so canvas height is
		-- always recomputed, never only grown.
		if element.Destroy and not element._seoulWrapped then
			element._seoulWrapped = true
			local originalDestroy = element.Destroy
			element.Destroy = function(selfElement, ...)
				if element._seoulDestroyed then
					return false
				end
				element._seoulDestroyed = true
				local result =
					originalDestroy(selfElement, ...)
				if container._onElementDestroyed then
					container._onElementDestroyed(element)
				end
				return result
			end
		end
		if container._onElementAdded then
			container._onElementAdded(element)
		end
		return element
	end
	local function build(config, height, kind, builder)
		config = config or {}
		local pos = container:_nextElement(config, height, kind)
		if not pos then return nil end
		config.Parent = pos.Parent
		config.Position = UDim2.fromOffset(pos.X, pos.Y)
		config.Width = pos.Width
		config.Scroll = config.Scroll or container.Scroll
		if pos.Divider then config.Divider = true end
		local element = builder(config)
		element._container = container
		-- Tracker/Code height depends on its content and
		-- the real container width; sync the layout entry
		-- with the builder's exact height, and keep it
		-- synced when Data/SetCode changes the height.
		if element.Height and pos.Entry then
			-- Group entries store Height as a number;
			-- direct page items expose Height() instead,
			-- so only HeightValue is synced there.
			if typeof(pos.Entry.Height) ~= "function" then
				pos.Entry.Height = element.Height
			end
			pos.Entry.HeightValue = element.Height
			element._onHeightChanged = function(newHeight)
				if typeof(pos.Entry.Height) ~= "function" then
					pos.Entry.Height = newHeight
				end
				pos.Entry.HeightValue = newHeight
				if container._relayoutAfterElement then
					container:_relayoutAfterElement()
				end
			end
		end
		if container._bindElement then
			container:_bindElement(pos.Entry, element)
		end
		-- SetVisible is layout-aware for every Element:
		-- a hidden Element takes no height in its Group
		-- or page, the canvas re-fits, and hiding closes
		-- an open Dropdown/Colorpicker. Values are kept,
		-- so showing it again restores the same state.
		element.Visible = element.Visible ~= false
		local originalSetVisible = element.SetVisible
		element.SetVisible = function(selfElement, visible)
			local show = visible == true
			if selfElement.Visible == show then
				return show
			end
			selfElement.Visible = show
			if not show and selfElement.Close then
				pcall(function() selfElement:Close() end)
			end
			if originalSetVisible then
				originalSetVisible(selfElement, show)
			end
			if container._relayoutAfterElement then
				container:_relayoutAfterElement()
			end
			return show
		end
		return register(element)
	end
	function container:Toggle(config)
		return build(config, 56, "Toggle", SeoulToggle)
	end
	function container:Dropdown(config)
		local height = (config and config.NoLabel and 38) or 62
		return build(config, height, "Dropdown", SeoulDropdown)
	end
	function container:Tracker(config)
		return build(config, SeoulTrackerHeight(config),
			"Tracker", SeoulTracker)
	end
	function container:Divider(config)
		return build(config, SeoulDividerHeight(),
			"Divider", SeoulDivider)
	end
	function container:Code(config)
		return build(config, SeoulCodeHeight(config),
			"Code", SeoulCode)
	end
	function container:Slider(config)
		return build(config, SeoulSliderHeight(config),
			"Slider", SeoulSlider)
	end
	function container:Button(config)
		return build(config, 56, "Button", SeoulButton)
	end
	function container:Input(config)
		return build(config, SeoulInputHeight(config),
			"Input", SeoulInput)
	end
	function container:Keybind(config)
		return build(config, 56, "Keybind", SeoulKeybind)
	end
	function container:Information(config)
		return build(config,
			SeoulInformationHeight(config),
			"Information", SeoulInformation)
	end
	function container:Paragraph(config)
		return build(config,
			SeoulParagraphHeight(config),
			"Paragraph", SeoulParagraph)
	end
	function container:Colorpicker(config)
		return build(config, 62, "Colorpicker",
			SeoulColorpicker)
	end
	function container:Segmented(config)
		return build(config, SeoulSegmentedHeight(config),
			"Segmented", SeoulSegmented)
	end
	function container:CardGrid(config)
		return build(config, SeoulCardGridHeight(config),
			"CardGrid", SeoulCardGrid)
	end
	function container:Pager(config)
		return build(config, SeoulPagerHeight(config),
			"Pager", SeoulPager)
	end
end

-- ClickSound config for CreateWindow. Accepted shapes:
--   false / nil       default Seoul Hub click (the game's
--                     UI_ConfirmSelection sound) at 0.35.
--                     false is the default config value and
--                     does NOT mute the click.
--   true              custom click enabled; with no Id it
--                     still plays the default Seoul Hub
--                     click above.
--   123456789         custom asset id, volume 0.35
--   "rbxassetid://.." custom sound id string, volume 0.35
--   { Id = ..., Volume = 0.5, Enabled = true }
--                     full custom; Id may be a number or a
--                     string, Volume defaults to 0.35.
--   { Enabled = false }
--                     the only way to mute the click.
local SEOUL_DEFAULT_CLICK_ID = "rbxassetid://105501572860459"
local function seoulParseClickSound(value)
	local parsed = {
		Enabled = true,
		Id = SEOUL_DEFAULT_CLICK_ID,
		Volume = 0.35,
	}
	-- false (the default config value), nil, and true (custom
	-- enabled but no custom Id) all play the default Seoul
	-- Hub click. Only { Enabled = false } mutes it.
	if value == nil or value == false or value == true then
		return parsed
	end
	local id, volume = value, nil
	if typeof(value) == "table" then
		if value.Enabled == false then
			parsed.Enabled = false
			return parsed
		end
		id = value.Id
		volume = value.Volume
	end
	if typeof(id) == "number" then
		parsed.Id = "rbxassetid://" .. tostring(id)
	elseif typeof(id) == "string" and id ~= "" then
		if tonumber(id) then
			parsed.Id = "rbxassetid://" .. id
		else
			parsed.Id = id
		end
	elseif id ~= nil then
		parsed.Enabled = false
		return parsed
	end
	if typeof(volume) == "number" then
		parsed.Volume = math.clamp(volume, 0, 10)
	end
	return parsed
end
SeoulUI.ParseClickSound = seoulParseClickSound

function SeoulUI:CreateWindow(config)
	config = config or {}
	-- Optional Theme: a registered theme name, or a partial
	-- custom theme table (see AddTheme). Applied before the
	-- Window builds so it opens already themed.
	if config.Theme then SeoulSetTheme(config.Theme) end
	local W = (config.Size and config.Size.X.Offset
		and config.Size.X.Offset > 0
		and config.Size.X.Offset) or 920
	local H = (config.Size and config.Size.Y.Offset
		and config.Size.Y.Offset > 0
		and config.Size.Y.Offset) or 518
	W = math.max(W, 720)
	H = math.max(H, 420)
	-- Narrow sidebar (was 114, read as fat): 92 keeps
	-- icon + 13px label readable and the profile fits,
	-- content gains the 22px.
	local SIDE_W = 92
	local CONTENT_TOP = 66
	-- Scroll viewports are inset 10px inside their page/
	-- panel (see Tab and Settings scrolls), so canvas
	-- content starts at x8 and the visual margin from
	-- the page/panel edge stays 18px, with the 3px
	-- scrollbar sitting in that margin, clear of the
	-- content and of the rounded corners. Roblox
	-- ClipsDescendants clips to the rectangle, not to
	-- the UICorner radius, so a flush scroll frame
	-- leaks its thumb into the corner cutout.
	local CX = 8
	local CW = W - SIDE_W - 36

	local gui = mk("ScreenGui", guiParent, {
		Name = "SeoulUI",
		ResetOnSpawn = false,
		DisplayOrder = 999999,
		ZIndexBehavior = Enum.ZIndexBehavior.Global,
	})
	local main = mk("Frame", gui, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(W, H),
		BackgroundColor3 = C.bg,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	})
	corner(main, 18)
	stroke(main, C.outlineBright, 1, 0)
	-- Input sink: one invisible Active button covering
	-- the whole Window at ZIndex 0, under every control
	-- (content starts at ZIndex 1). Roblox sinks mouse,
	-- touch, and wheel input on the topmost Active
	-- GuiObject, so clicks/taps/right-click camera drag/
	-- scroll over empty Window areas (sidebar, header,
	-- empty Groups, page gaps) stop here instead of
	-- reaching the game, while real controls above it
	-- still receive their input first. Outside the
	-- Window nothing is covered, and minimizing hides
	-- main (and this sink with it), so the game is
	-- never blocked while hidden. The CreateWindow
	-- BlockGameInput option toggles Active; keyboard input
	-- is never sunk by a GuiObject, so movement keys
	-- keep working either way.
	local inputSink = mk("TextButton", main, {
		Name = "SeoulInputSink",
		Text = "",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Active = config.BlockGameInput ~= false,
		Selectable = false,
		ZIndex = 0,
	})
	inputSink:SetAttribute("SeoulHoverExempt", true)
	gradient(main, C.windowTop, C.windowMid,
		90, C.bg)
	local uiScale = mk("UIScale", main, { Scale = 1 })

	local window: any = {
		Title = tostring(config.Title or "Seoul Hub"),
		Folder = config.Folder or "SeoulHub",
		ConfirmClose = config.ConfirmClose ~= false,
		BlockGameInput = config.BlockGameInput ~= false,
		ToggleKey = config.ToggleKey,
		Gui = gui,
		Frame = main,
		Tabs = {},
		_destroyed = false,
		TabGroups = {},
		CurrentTab = nil,
		HomeTab = nil,
		-- Filled in with the Tab structure below;
		-- declared here so the logo/Search handlers
		-- above can reference it.
		SelectHome = nil,
	}
	window._inputSink = inputSink
	window._setBlockGameInput = function(on)
		window.BlockGameInput = on == true
		inputSink.Active = window.BlockGameInput
	end
	window._connections = {}
	window._trackConnection = function(connection)
		table.insert(window._connections, connection)
		return connection
	end
	-- Re-execute / second CreateWindow: destroy the
	-- previous window properly (Settings restore,
	-- launcher, click sound, tracked connections)
	-- instead of only deleting its GUI and leaving its
	-- global handlers alive to double-fire.
	local sharedEnv = nil
	if typeof(getgenv) == "function" then
		local okEnv, env = pcall(getgenv)
		if okEnv and typeof(env) == "table" then
			sharedEnv = env
		end
	end
	if sharedEnv and sharedEnv.__SeoulUIWindow
		and sharedEnv.__SeoulUIWindow ~= window
		and sharedEnv.__SeoulUIWindow.Destroy then
		pcall(function()
			sharedEnv.__SeoulUIWindow:Destroy()
		end)
	end
	if sharedEnv then
		sharedEnv.__SeoulUIWindow = window
	end
	window._sharedEnv = sharedEnv
	SeoulUI._currentWindow = window
	window.ConfigManager = seoulConfigManager(window)
	window._createdAt = os.clock()
	-- Game identity fetch starts now, in parallel, while
	-- the rest of CreateWindow builds. The universe API
	-- has priority (true game name + root place) but can
	-- hang or be blocked in an executor, so the
	-- Marketplace product info races it as the fast
	-- fallback instead of waiting behind it. Whichever
	-- lands first is shown; the universe answer, when it
	-- arrives, replaces a Marketplace sub-place name.
	-- Retries are bounded; loops stop on Destroy and on
	-- re-execute (the old GUI losing its parent).
	window._gameInfo = { Priority = 0 }
	window._noteGameInfo = function(name, creator,
		rootPlaceId, priority)
		if window._destroyed or not gui.Parent then return end
		local info = window._gameInfo
		local changed = false
		if rootPlaceId and info.RootPlaceId ~= rootPlaceId then
			info.RootPlaceId = rootPlaceId
			changed = true
		end
		if name and name ~= ""
			and priority >= info.Priority then
			if info.Name ~= name then changed = true end
			info.Name = name
			if creator and creator ~= ""
				and info.Creator ~= creator then
				info.Creator = creator
				changed = true
			end
			info.Priority = priority
		end
		if changed and info.Apply then info.Apply() end
	end
	task.spawn(function()
		for _, delay in ipairs({ 0, 1, 2, 4, 8, 15 }) do
			if delay > 0 then task.wait(delay) end
			if window._destroyed or not gui.Parent
				or window._gameInfo.Name then
				return
			end
			local okInfo, info = pcall(function()
				return MarketplaceService
					:GetProductInfoAsync(game.PlaceId)
			end)
			if okInfo and typeof(info) == "table" then
				window._noteGameInfo(info.Name,
					info.Creator and info.Creator.Name,
					nil, 1)
				if window._gameInfo.Name then return end
			end
		end
	end)
	task.spawn(function()
		for _, delay in ipairs({ 0, 2, 5, 10, 20 }) do
			if delay > 0 then task.wait(delay) end
			local info = window._gameInfo
			if window._destroyed or not gui.Parent
				or (info.RootPlaceId
					and info.Priority >= 2) then
				return
			end
			local okBody, body = pcall(function()
				return game:HttpGet(
					"https://games.roblox.com/v1/games"
						.. "?universeIds=" .. game.GameId)
			end)
			if okBody and typeof(body) == "string" then
				local okJson, data = pcall(function()
					return HttpService:JSONDecode(body)
				end)
				local entry = okJson
					and typeof(data) == "table"
					and data.data and data.data[1]
				if entry then
					window._noteGameInfo(entry.name,
						entry.creator
							and entry.creator.name,
						entry.rootPlaceId, 2)
					if entry.name and entry.rootPlaceId then
						return
					end
				end
			end
		end
	end)

	-- Left click / tap sound inside the window, following
	-- the Seoul Hub pattern: ONE InputBegan connection per
	-- window checks the click position against the window
	-- (or the launcher while minimized), so one click
	-- plays exactly once no matter how many controls sit
	-- under it, clicks outside stay silent, and drag/resize
	-- movement never retriggers it. The resize handle sits
	-- outside the corner and is excluded explicitly.
	local clickCfg = seoulParseClickSound(config.ClickSound)
	window.ClickSound = clickCfg
	-- Always created so the Settings Click Sound toggle can
	-- switch it later; playback is gated on Enabled.
	local clickSound = mk("Sound", gui, {
		Name = "SeoulClick",
		SoundId = clickCfg.Id,
		Volume = clickCfg.Volume,
		PlaybackSpeed = 1,
	})
	window._clickSound = clickSound
	-- The previous window was already destroyed above;
	-- this also clears a click connection left by an
	-- older execute that had no window registry.
	if sharedEnv and sharedEnv.__SeoulUIClickConnection then
		pcall(function()
			sharedEnv.__SeoulUIClickConnection:Disconnect()
		end)
		sharedEnv.__SeoulUIClickConnection = nil
	end
	local clickConnection = nil
	do
		local function inside(obj, pos)
			if not obj or not obj.Visible then return false end
			local origin, size = obj.AbsolutePosition, obj.AbsoluteSize
			return pos.X >= origin.X and pos.X <= origin.X + size.X
				and pos.Y >= origin.Y and pos.Y <= origin.Y + size.Y
		end
		clickConnection = UIS.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1
				and input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
			local pos = input.Position
			if inside(window._resizeHandle, pos) then return end
			if not inside(main, pos)
				and not inside(window._launcher, pos) then
				return
			end
			if not window.ClickSound.Enabled then return end
			clickSound:Stop()
			clickSound:Play()
		end)
		if sharedEnv then
			sharedEnv.__SeoulUIClickConnection = clickConnection
		end
	end
	window._clickConnection = clickConnection

	-- Modern bottom-right Notification toast, outside the
	-- menu: semantic icon chip, bold Title + muted wrapped
	-- Content, duration progress bar, red-hover close X,
	-- slide/fade in and out, a tidy non-overlapping stack,
	-- anti-spam merge (no count badge on the toast)
	-- and a matching entry in the bell Notifications
	-- log (unread). Hover
	-- pauses the progress/dismiss timer. SeoulToggle
	-- Validate failures also arrive here through
	-- SeoulNotify with a plain string.
	local activeToasts = {}
	local function layoutToasts()
		-- Newest toast sits at the bottom; older ones
		-- stack above it. Every add/remove/merge reflows
		-- the whole stack with a tween, so a toast
		-- expiring never leaves the next one overlapping.
		local offset = 18
		for _, entry in ipairs(activeToasts) do
			if entry.Frame.Parent and not entry.Closed then
				TweenService:Create(entry.Frame,
					TweenInfo.new(0.28,
						Enum.EasingStyle.Quad,
						Enum.EasingDirection.Out),
					{ Position = UDim2.new(1, -18,
						1, -offset) }):Play()
			end
			offset += entry.Height + 8
		end
	end
	-- Log entries: { Title, Content, Icon, Kind, Text,
	-- Time, Read, Count, Key }. Kind drives the semantic
	-- color in toast + bell panel; consecutive duplicates
	-- merge into one row/toast instead of stacking
	-- (anti-spam); only the log row shows the xN count.
	window._notifications = {}
	local function notifyKind(text)
		local lower = string.lower(text)
		if string.find(lower, "copied", 1, true)
			or string.find(lower, "reset", 1, true)
			or string.find(lower, "saved", 1, true)
			or string.find(lower, "loaded", 1, true)
			or string.find(lower, "created", 1, true) then
			return "success"
		end
		if string.find(lower, "could not", 1, true)
			or string.find(lower, "no ", 1, true)
			or string.find(lower, "complete first", 1, true)
			or string.find(lower, "failed", 1, true)
			or string.find(lower, "error", 1, true) then
			return "warning"
		end
		return "info"
	end
	local function notifyStyle(kind)
		if kind == "success" then
			return "circle-check",
				Color3.fromHex("#4ADE80")
		elseif kind == "warning" then
			return "triangle-alert",
				Color3.fromHex("#FFD60A")
		elseif kind == "error" then
			return "circle-x",
				Color3.fromHex("#FF5C73")
		end
		return "info", C.accentBright
	end
	local function normalizeNotify(input, kindOverride)
		local title, content, iconValue, duration, kind
		if typeof(input) == "table" then
			title = input.Title
			content = input.Content
			iconValue = input.Icon
			duration = tonumber(input.Duration)
			kind = input.Kind
			if title == nil and content ~= nil then
				title, content = content, nil
			end
		else
			title = input
			kind = kindOverride
		end
		title = tostring(title or "Notification")
		if content ~= nil then
			content = tostring(content)
			if content == "" then content = nil end
		end
		kind = string.lower(tostring(kind or ""))
		if kind ~= "success" and kind ~= "warning"
			and kind ~= "error" and kind ~= "info" then
			kind = notifyKind(title .. " "
				.. tostring(content or ""))
		end
		duration = math.clamp(duration or 4, 1, 15)
		local key = kind .. "|" .. tostring(iconValue)
			.. "|" .. title .. "|" .. tostring(content)
		return {
			Title = title, Content = content,
			Icon = iconValue, Kind = kind,
			Duration = duration, Key = key,
		}
	end
	local closeToast
	local function scheduleToast(entry, seconds)
		entry.Generation += 1
		local generation = entry.Generation
		entry.Remaining = math.max(0.1, seconds)
		entry.Deadline = os.clock() + entry.Remaining
		if entry.ProgressTween then
			entry.ProgressTween:Cancel()
		end
		local fraction = math.clamp(
			entry.Remaining / entry.Duration, 0, 1)
		entry.ProgressFill.Size = UDim2.new(
			fraction, 0, 1, 0)
		entry.ProgressTween = TweenService:Create(
			entry.ProgressFill,
			TweenInfo.new(entry.Remaining,
				Enum.EasingStyle.Linear),
			{ Size = UDim2.new(0, 0, 1, 0) })
		entry.ProgressTween:Play()
		task.delay(entry.Remaining, function()
			if entry.Closed or entry.Hovered
				or entry.Generation ~= generation then
				return
			end
			closeToast(entry)
		end)
	end
	closeToast = function(entry, instant)
		if entry.Closed then return false end
		entry.Closed = true
		entry.Generation += 1
		if entry.ProgressTween then
			entry.ProgressTween:Cancel()
		end
		for i, other in ipairs(activeToasts) do
			if other == entry then
				table.remove(activeToasts, i)
				break
			end
		end
		layoutToasts()
		local toast = entry.Frame
		if instant or not toast.Parent then
			toast:Destroy()
			return true
		end
		local pos = toast.Position
		TweenService:Create(toast,
			TweenInfo.new(0.22, Enum.EasingStyle.Quad,
				Enum.EasingDirection.In),
			{ Position = UDim2.new(1, 28, pos.Y.Scale,
				pos.Y.Offset),
				GroupTransparency = 1 }):Play()
		task.delay(0.24, function()
			if toast.Parent then toast:Destroy() end
		end)
		return true
	end
	local function notify(input, kindOverride)
		if window._destroyed then return false end
		local cfg = normalizeNotify(input, kindOverride)
		-- Anti-spam merge: an identical toast already on
		-- screen absorbs the repeat (timer and progress
		-- restart, no badge) instead of stacking copies.
		for _, entry in ipairs(activeToasts) do
			if entry.Key == cfg.Key and not entry.Closed then
				entry.Count += 1
				entry.Duration = cfg.Duration
				if entry.LogEntry then
					entry.LogEntry.Count = entry.Count
					entry.LogEntry.Time = os.time()
					entry.LogEntry.Read = false
				end
				if window._onNotify then
					SeoulSafeCallback(window._onNotify,
						cfg.Title)
				end
				if not entry.Hovered then
					scheduleToast(entry, cfg.Duration)
				else
					entry.Remaining = cfg.Duration
					entry.ProgressFill.Size =
						UDim2.new(1, 0, 1, 0)
				end
				return entry.Handle
			end
		end
		local logEntry
		local newest = window._notifications[1]
		if newest and newest.Key == cfg.Key then
			newest.Count += 1
			newest.Time = os.time()
			newest.Read = false
			logEntry = newest
		else
			logEntry = {
				Title = cfg.Title, Content = cfg.Content,
				Icon = cfg.Icon, Kind = cfg.Kind,
				Text = cfg.Content
					and (cfg.Title .. "\n" .. cfg.Content)
					or cfg.Title,
				Time = os.time(), Read = false, Count = 1,
				Key = cfg.Key,
			}
			table.insert(window._notifications, 1, logEntry)
			while #window._notifications > 20 do
				table.remove(window._notifications)
			end
		end
		if window._onNotify then
			SeoulSafeCallback(window._onNotify, cfg.Title)
		end
		-- Android-safe width: never wider than the
		-- viewport minus margins, never micro text.
		-- One 14px padding scale on every side: chip
		-- 14..52, text 64..(toastW-52), close circle
		-- (toastW-42)..(toastW-14), progress bar inset
		-- 14 left/right with 14 below it. Chip, Title
		-- and close X share the same top line, so a
		-- wrapping Title never pushes the chip down.
		local viewportW = gui.AbsoluteSize.X
		if viewportW <= 0 then viewportW = 380 end
		local toastW = math.min(328,
			math.max(220, viewportW - 32))
		local textW = toastW - 116
		-- Measure the real wrapped height so the toast
		-- auto-fits exactly: no clipped line, no dead
		-- space from a character-count estimate.
		local function wrappedLines(text, size, font,
			lineH, maxLines)
			local measured = TextService:GetTextSize(
				text, size, font,
				Vector2.new(textW, 10000)).Y
			return math.clamp(math.ceil(
				math.max(1, measured - 1) / lineH),
				1, maxLines)
		end
		local titleLines = wrappedLines(cfg.Title,
			14, FONTB, 19, 2)
		local contentLines = cfg.Content
			and wrappedLines(cfg.Content,
				13, FONT, 17, 4) or 0
		local titleH = titleLines * 19
		local contentH = contentLines * 17
		-- Title to Content gap is always 6px.
		local textH = titleH
			+ (cfg.Content and 6 + contentH or 0)
		-- Height: 14 top + text + 14 gap + 3 progress
		-- + 14 bottom. The minimum is chip-driven
		-- (14 + 38 chip + 14 + 3 + 14 = 83) so a
		-- title-only toast keeps the same rhythm
		-- instead of the progress bar crowding the chip.
		local toastH = math.max(83, 14 + textH + 31)
		local textY = 14
		local chipY = 14
		local toast = mk("CanvasGroup", gui, {
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, 28, 1, -18),
			Size = UDim2.fromOffset(toastW, toastH),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			GroupTransparency = 1,
			ClipsDescendants = true,
			Active = true,
			ZIndex = 50,
		})
		corner(toast, 14)
		gradient(toast, C.sheetTop, C.panel, 90)
		local defaultIcon, semantic = notifyStyle(cfg.Kind)
		stroke(toast, semantic, 1, 0.35)
		local chip = frame(toast, 14, chipY, 38, 38,
			C.element, 11)
		chip.ZIndex = 51
		stroke(chip, semantic, 1, 0.25)
		local iconValue = cfg.Icon or defaultIcon
		local toastIcon
		if typeof(iconValue) == "number"
			or (typeof(iconValue) == "string"
				and string.sub(iconValue, 1, 13)
					== "rbxassetid://") then
			toastIcon = seoulLogo(chip, iconValue, 8, 8, 22)
		else
			toastIcon = icon(chip, iconValue, 8, 8, 22,
				semantic)
		end
		toastIcon.ZIndex = 52
		local titleLabel = label(toast, cfg.Title,
			64, textY, textW, titleH, 14, FONTB, C.text)
		titleLabel.TextWrapped = true
		titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
		titleLabel.TextYAlignment = Enum.TextYAlignment.Top
		titleLabel.ZIndex = 51
		if cfg.Content then
			local contentLabel = label(toast, cfg.Content,
				64, textY + titleH + 6, textW, contentH,
				13, FONT, C.muted)
			contentLabel.TextWrapped = true
			contentLabel.TextTruncate =
				Enum.TextTruncate.AtEnd
			contentLabel.TextYAlignment =
				Enum.TextYAlignment.Top
			contentLabel.ZIndex = 51
		end
		local progressTrack = frame(toast, 14,
			toastH - 17, toastW - 28, 3, C.deep, 2)
		progressTrack.BackgroundTransparency = 0.25
		progressTrack.ZIndex = 51
		progressTrack.ClipsDescendants = true
		local progressFill = frame(progressTrack, 0, 0,
			toastW - 28, 3, semantic, 2)
		progressFill.Size = UDim2.new(1, 0, 1, 0)
		progressFill.ZIndex = 52
		seoulUnbindColor(progressFill, "BackgroundColor3")
		local entry = {
			Frame = toast, Height = toastH, Key = cfg.Key,
			Count = logEntry.Count, Duration = cfg.Duration,
			Remaining = cfg.Duration, Generation = 0,
			Deadline = nil, ProgressTween = nil,
			Hovered = false, Closed = false,
			ProgressFill = progressFill,
			LogEntry = logEntry,
		}
		entry.Handle = {
			Close = function() return closeToast(entry) end,
		}
		local closeBtn = mk("TextButton", toast, {
			Text = "",
			-- Circle right edge lands on the 14px
			-- padding; its center lines up with the
			-- Title first line (14 + 19 / 2).
			Position = UDim2.fromOffset(toastW - 45, 6),
			Size = UDim2.fromOffset(34, 34),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			ZIndex = 53,
		})
		closeBtn:SetAttribute("SeoulHoverExempt", true)
		local closeCircle = seoulCloseCircle(
			closeBtn, 3, 3, 28, 53)
		local closeIcon = icon(closeBtn, "x", 9, 9, 16,
			C.dim)
		closeIcon.ZIndex = 54
		seoulCloseHover(closeBtn, closeCircle, closeIcon,
			function() return C.dim end)
		closeBtn.MouseButton1Click:Connect(function()
			closeToast(entry)
		end)
		-- Hover pauses dismissal; leaving resumes from
		-- the remaining time, never a full restart.
		toast.MouseEnter:Connect(function()
			if entry.Closed or entry.Hovered then return end
			entry.Hovered = true
			entry.Remaining = math.max(0.1,
				(entry.Deadline or os.clock())
					- os.clock())
			entry.Generation += 1
			if entry.ProgressTween then
				entry.ProgressTween:Cancel()
			end
		end)
		toast.MouseLeave:Connect(function()
			if entry.Closed or not entry.Hovered then
				return
			end
			entry.Hovered = false
			scheduleToast(entry, entry.Remaining)
		end)
		table.insert(activeToasts, 1, entry)
		-- Cap the visible stack; the oldest toast
		-- leaves early instead of covering the screen.
		while #activeToasts > 4 do
			closeToast(activeToasts[#activeToasts], true)
		end
		layoutToasts()
		TweenService:Create(toast,
			TweenInfo.new(0.3, Enum.EasingStyle.Quad,
				Enum.EasingDirection.Out),
			{ GroupTransparency = 0 }):Play()
		scheduleToast(entry, cfg.Duration)
		return entry.Handle
	end
	-- Public API: Window:Notify({ Title, Content, Icon,
	-- Duration, Kind }) and SeoulUI:Notify(same). Kind is
	-- Info/Success/Warning/Error; Icon accepts a Lucide
	-- name, "rbxassetid://..." or a numeric id; Duration
	-- clamps to 1..15 seconds. A plain string still works
	-- for internal callers.
	function window:Notify(notifyConfig)
		if self ~= window then
			return notify(self, notifyConfig)
		end
		return notify(notifyConfig)
	end
	window._cleanupNotifications = function()
		for i = #activeToasts, 1, -1 do
			closeToast(activeToasts[i], true)
		end
	end
	SeoulNotify = notify

	-- Sidebar
	local side = frame(main, 0, 0, SIDE_W, H, C.side, 18)
	frame(side, SIDE_W - 18, 0, 18, 18, C.side, 0)
	frame(side, SIDE_W - 18, H - 18, 18, 18, C.side, 0)
	frame(side, SIDE_W - 1, 18, 1, H - 36, C.border, 0)
	-- Home lives on the sidebar logo, not in the Tab
	-- list: CreateWindow still builds the Home page,
	-- and clicking this logo opens it. The invisible
	-- 64x64 button around the 44x44 logo keeps the
	-- touch target large on Android (about 51px even
	-- at the 0.80 readability floor). The logo itself
	-- never changes shape or color: no active fill,
	-- no marker, no hover wash -- only the "Home"
	-- tooltip hints that it can be clicked. With
	-- Home = false there is no Home page and the logo
	-- is plain decoration: no click, no tooltip.
	-- The tooltip helpers and
	-- Window:SelectHome are defined further down;
	-- these handlers only run after CreateWindow has
	-- finished, so they resolve them at click time.
	-- The one global click-sound connection covers
	-- this button like every other control inside
	-- the window, so a logo click sounds exactly once.
	local showTooltip, hideTooltip
	-- Scoped block: CreateWindow is near Luau's
	-- 200-local limit, so the logo objects live in
	-- closures (refresh + handlers) instead of
	-- holding registers for the whole function.
	do
	local homeEnabled = config.Home ~= false
	local logoButton = mk("TextButton", side, {
		Text = "",
		Position = UDim2.fromOffset((SIDE_W - 64) / 2, 6),
		Size = UDim2.fromOffset(64, 64),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Active = homeEnabled,
		Selectable = homeEnabled,
	})
	local logoBox = frame(logoButton, 10, 10, 44, 44,
		C.black, 13)
	stroke(logoBox, C.outlineBright, 1, 0.05)
	local logoMark = seoulLogo(logoBox, config.Logo, 9, 9, 26)
	logoMark.ZIndex = 3
	for _, child in ipairs(logoMark:GetDescendants()) do
		child.ZIndex = 3
	end
	-- Kept as a no-op: nav refresh calls it whenever the
	-- active page changes, but the logo must look exactly
	-- the same whether Home is open or not.
	local function refreshLogoHomeState() end
	window._refreshLogoHomeState = refreshLogoHomeState
	if homeEnabled then
		seoulHover(logoButton, function()
			if showTooltip then
				showTooltip("Home", logoButton, false)
			end
		end, function()
			if hideTooltip then hideTooltip() end
		end)
		logoButton.MouseButton1Click:Connect(function()
			if hideTooltip then hideTooltip() end
			if window.SelectHome then
				window:SelectHome()
			end
		end)
	end
	end

	-- Sidebar profile (bottom): Avatar / Username / Text,
	-- each show/hide through SidebarProfile.
	local profileCfg = config.SidebarProfile or {}
	frame(side, 14, H - 98, SIDE_W - 28, 1, C.border, 0)
	local sideAvatar = seoulAvatar(side, (SIDE_W - 40) / 2, H - 90, 40,
		config.Logo)
	sideAvatar.root.Visible = profileCfg.Avatar ~= false
	local sideName = label(side, seoulPlayerName(config), 4, H - 44,
		SIDE_W - 8, 16, 13, FONTB, C.text, Enum.TextXAlignment.Center)
	sideName.TextTruncate = Enum.TextTruncate.AtEnd
	sideName.Visible = profileCfg.Username ~= false
	local sideText = label(side, profileCfg.Text or "", 4, H - 28,
		SIDE_W - 8, 14, 13, FONT, C.dim, Enum.TextXAlignment.Center)
	sideText.TextTruncate = Enum.TextTruncate.AtEnd
	sideText.Visible = profileCfg.Text ~= nil and profileCfg.Text ~= false
	window._sideAvatar = sideAvatar
	window._sideName = sideName
	window._sideText = sideText

	-- Menu Tab area scrolls on its own when there are
	-- many tabs; the logo above and the profile below
	-- are fixed and never scroll with it. Viewport
	-- inset keeps the thumb inside the sidebar.
	local navScroll = mk("ScrollingFrame", side, {
		Position = UDim2.fromOffset(2, 72),
		Size = UDim2.fromOffset(SIDE_W - 6, H - 98 - 72 - 8),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromOffset(SIDE_W - 6, 0),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
		ClipsDescendants = true,
	})
	-- Sidebar rows in creation order (TabGroup labels and
	-- Tab buttons). One relayout owns every Y position, so
	-- collapsing a TabGroup or destroying a Tab reflows the
	-- rest with no gaps and the canvas always auto-fits.
	local navItems = {}
	local function relayoutNav()
		local y = 2
		for _, item in ipairs(navItems) do
			local shown = not (item.TabGroup
				and item.TabGroup.Collapsed)
			item.Root.Visible = shown
			if shown then
				item.Root.Position =
					UDim2.fromOffset(item.X, y)
				y += item.Step
			end
		end
		navScroll.CanvasSize = UDim2.fromOffset(
			SIDE_W - 6, y + 2)
	end

	-- Header: Title + custom Tag badge, auto game name below.
	local head = frame(main, SIDE_W, 0, W - SIDE_W, 66, C.head, 18)
	frame(head, 0, 0, 18, 18, C.head, 0)
	frame(head, 0, 48, 18, 18, C.head, 0)
	frame(head, W - SIDE_W - 18, 48, 18, 18, C.head, 0)
	frame(head, 0, 65, W - SIDE_W, 1, C.border, 0)
	local titleLabel = label(head, window.Title, 18, 8, 300, 26, 20,
		FONTB, C.text)
	window._titleLabel = titleLabel
	local tagFrame, tagLabel
	local function renderTag(tag)
		if tagFrame then tagFrame:Destroy() end
		tagFrame, tagLabel = nil, nil
		if typeof(tag) ~= "table" or not tag.Text then return end
		local textW = 18 + #tostring(tag.Text) * 7
			+ (tag.Icon and 20 or 0)
		local titleW = 18 + #window.Title * 12
		tagFrame = frame(head, titleW, 12, textW, 20, C.accent2, 10)
		gradient(tagFrame, C.tagTop,
			C.accent, 90)
		local textX = 0
		if tag.Icon then
			icon(tagFrame, tag.Icon, 7, 3, 14,
				Color3.new(1, 1, 1))
			textX = 20
		end
		tagLabel = label(tagFrame, tostring(tag.Text), textX, 0,
			textW - textX, 20, 12, FONTB, Color3.new(1, 1, 1),
			Enum.TextXAlignment.Center)
		window._tagFrame = tagFrame
		window._tagLabel = tagLabel
	end
	renderTag(config.Tag)
	-- Forward-declared: the launcher (built below)
	-- fills this in so SetTitle can sync its title.
	local launcherTitleLabel: any = nil
	function window:SetTitle(text)
		window.Title = text
		titleLabel.Text = text
		if launcherTitleLabel then
			launcherTitleLabel.Text = text
		end
		renderTag(config.Tag)
		if window._applyHideState then
			window._applyHideState()
		end
	end
	function window:SetTag(tag)
		config.Tag = tag
		renderTag(tag)
	end
	local headSubtitle = label(head,
		(window._gameInfo and window._gameInfo.Name)
			or "Unknown game", 18, 36, 360, 18,
		13, FONT, C.dim)
	window._headSubtitle = headSubtitle

	-- Search: type a tab or Settings name, Enter jumps to
	-- the first match (Settings entries register themselves
	-- in window._searchTargets once the panel exists).
	local search = frame(head, W - SIDE_W - 348, 16, 165, 34,
		C.element, 12)
	stroke(search)
	icon(search, "search", 12, 9, 16, C.muted)
	local searchBox = mk("TextBox", search, {
		PlaceholderText = "Tab / setting",
		Text = "",
		Position = UDim2.fromOffset(34, 0),
		Size = UDim2.fromOffset(119, 34),
		BackgroundTransparency = 1,
		TextSize = 14,
		Font = FONT,
		TextColor3 = C.text,
		PlaceholderColor3 = C.dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
	})
	local searchStroke = search:FindFirstChildOfClass("UIStroke")
	searchBox.Focused:Connect(function()
		if searchStroke then
			searchStroke.Color = C.accentBright
			searchStroke.Transparency = 0
		end
	end)
	searchBox.FocusLost:Connect(function(enterPressed)
		if searchStroke then
			searchStroke.Color = C.border
			searchStroke.Transparency = 0.05
		end
		if not enterPressed then return end
		local query = string.lower((string.gsub(
			searchBox.Text, "^%s*(.-)%s*$", "%1")))
		if query == "" then return end
		-- Search ranks UI-structure titles first (Group,
		-- then Elements, Tab Section, then Tab), Settings
		-- next, and descriptions last, so "farm" opens the Farm
		-- Section instead of matching Battle's Desc.
		-- Search is a user action: a locked Tab/Section
		-- refuses with a toast; Select() from code is
		-- programmatic and always allowed.
		local function matches(text)
			return text and string.find(
				string.lower(text), query, 1, true) ~= nil
		end
		local function openTab(tab)
			if tab.Locked then
				notify("Tab \"" .. tab.Title
					.. "\" is locked.")
				return false
			end
			tab:Select()
			return true
		end
		local function openSection(tab, section)
			if not openTab(tab) then return false end
			if section.Locked then
				notify("Section \"" .. section.Title
					.. "\" is locked.")
				return false
			end
			section:Select()
			return true
		end
		local function scrollToGroup(tab, section, group)
			local y = group.Box.Position.Y.Offset
			if section then
				y += tab._sectionPageY or 70
			end
			tab.Scroll.CanvasPosition = Vector2.new(0,
				math.max(0, y - 14))
		end
		-- Home has no sidebar Tab; it lives on the
		-- logo. Searching "home" opens that page.
		if window.HomeTab and matches("Home") then
			window:SelectHome()
			searchBox.Text = ""
			return
		end
		for _, tab in ipairs(window.Tabs) do
			for _, group in ipairs(tab.Groups or {}) do
				if matches(group.Title) then
					if openTab(tab) then
						scrollToGroup(tab, nil, group)
					end
					searchBox.Text = ""
					return
				end
			end
			for _, section in ipairs(tab.Sections or {}) do
				for _, group in ipairs(section.Groups or {}) do
					if matches(group.Title) then
						if openSection(tab, section) then
							scrollToGroup(tab, section, group)
						end
						searchBox.Text = ""
						return
					end
				end
			end
		end
		-- Elements are searchable by Title, Desc, and
		-- type word ("slider", "colorpicker", ...), and
		-- scroll into view inside their Tab/Section/Group.
		local searchTabs = {}
		for _, tab in ipairs(window.Tabs) do
			table.insert(searchTabs, tab)
		end
		if window.HomeTab then
			table.insert(searchTabs, window.HomeTab)
		end
		for _, tab in ipairs(searchTabs) do
			for _, element in ipairs(tab._elements or {}) do
				if element.Type and element.Visible ~= false
					and (matches(element.Title)
						or matches(element.Desc)
						or matches(element.SearchText)
						or matches(element.Type)) then
					local container = element._container
					local anchor = element.Root
						or element.TitleLabel
						or element.Label or element.Field
					local opened, scrollY = false,
						anchor and anchor.Position.Y.Offset
							or 0
					if container and container.Box then
						scrollY += container.Box
							.Position.Y.Offset
						if container.Section then
							scrollY += tab._sectionPageY or 70
							opened = openSection(tab,
								container.Section)
						else
							opened = openTab(tab)
						end
					elseif container and container.Page
						and container.Tab == tab then
						-- Section container (a Tab also has
						-- Page, but no Tab back-reference;
						-- a Tab Tracker needs no page offset).
						scrollY += tab._sectionPageY or 70
						opened = openSection(tab, container)
					else
						opened = openTab(tab)
					end
					if opened then
						tab.Scroll.CanvasPosition =
							Vector2.new(0,
								math.max(0, scrollY - 14))
					end
					searchBox.Text = ""
					return
				end
			end
		end
		for _, tab in ipairs(window.Tabs) do
			for _, section in ipairs(tab.Sections or {}) do
				if matches(section.Title) then
					openSection(tab, section)
					searchBox.Text = ""
					return
				end
			end
		end
		for _, tab in ipairs(window.Tabs) do
			if matches(tab.Title) then
				openTab(tab)
				searchBox.Text = ""
				return
			end
		end
		for _, target in ipairs(window._searchTargets or {}) do
			if matches(target.Title)
				or matches(target.Keywords) then
				SeoulSafeCallback(target.Action)
				searchBox.Text = ""
				return
			end
		end
		for _, tab in ipairs(window.Tabs) do
			if matches(tab.Desc) then
				openTab(tab)
				searchBox.Text = ""
				return
			end
			for _, section in ipairs(tab.Sections or {}) do
				if matches(section.Desc) then
					openSection(tab, section)
					searchBox.Text = ""
					return
				end
			end
		end
		notify("No tab, section, group, element or setting matches \""
			.. searchBox.Text .. "\".")
	end)

	-- Forward-declared so Show/Minimize can sync the
	-- Notifications tap-outside catcher (built below).
	local bellCatcher, bellPanel

	-- Minimized launcher: a small instrument panel, not
	-- just a button. Top row is Logo + Title with a real
	-- Online status; below an inset divider, FPS / Ping
	-- read live values (same gauge / wifi Lucide icons
	-- as Session Stats). A tap anywhere
	-- reopens the window; dragging moves it (tap and drag
	-- are told apart by distance, so a drag never reopens
	-- on release). It starts top-left, clear of the
	-- Android joystick (bottom-left), and drags
	-- freely to any screen edge without leaving it.
	-- Colors come from theme tokens (welcomeMid -> side
	-- -> bg vertical gradient, border stroke), so
	-- SetTheme recolors it like everything else; the
	-- green Online dot is semantic and stays green.
	local showWindow: (() -> ())? = nil
	local minimizeWindow: (() -> ())? = nil
	do
		local LAUNCH_W, LAUNCH_H = 188, 76
		local LAUNCH_MARGIN = 18
		local launcher = mk("TextButton", gui, {
			Text = "",
			AnchorPoint = Vector2.new(0, 0),
			Position = UDim2.fromOffset(
				LAUNCH_MARGIN, LAUNCH_MARGIN),
			Size = UDim2.fromOffset(LAUNCH_W, LAUNCH_H),
			BackgroundColor3 = C.side,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Visible = false,
			-- The launcher is its own control: it always
			-- sinks clicks/drags on itself so reopening
			-- or dragging it never clicks through to
			-- the game, even with BlockGameInput = false.
			Active = true,
			Selectable = false,
			ZIndex = 55,
		})
		corner(launcher, 12)
		launcher:SetAttribute("SeoulHoverExempt", true)
		gradient(launcher, C.welcomeMid, C.side, 90, C.bg)
		local launcherStroke = stroke(launcher, C.border, 1, 0)
		launcherStroke.ZIndex = 56
		-- Hover lift: a faint text-color wash over the
		-- gradient (tweening BackgroundColor3 would tint
		-- the gradient, whose base must stay white) plus
		-- a brighter stroke. Sits above the content but
		-- never sinks input.
		local launcherHover = frame(launcher, 0, 0,
			LAUNCH_W, LAUNCH_H, C.text, 12)
		launcherHover.BackgroundTransparency = 1
		launcherHover.Active = false
		launcherHover.ZIndex = 57
		local function setLauncherHover(on)
			TweenService:Create(launcherHover,
				TweenInfo.new(0.15), {
					BackgroundTransparency = on and 0.92 or 1,
				}):Play()
			TweenService:Create(launcherStroke,
				TweenInfo.new(0.15), {
					Color = on and C.outlineBright or C.border,
				}):Play()
		end
		seoulHover(launcher, function()
			setLauncherHover(true)
		end, function()
			setLauncherHover(false)
		end)
		launcher.InputBegan:Connect(function(input)
			if input.UserInputType
				== Enum.UserInputType.MouseButton1
				or input.UserInputType
					== Enum.UserInputType.Touch then
				TweenService:Create(launcherHover,
					TweenInfo.new(0.12), {
						BackgroundTransparency = 0.86,
					}):Play()
			end
		end)
		launcher.InputEnded:Connect(function(input)
			if input.UserInputType
				== Enum.UserInputType.MouseButton1
				or input.UserInputType
					== Enum.UserInputType.Touch then
				setLauncherHover(false)
			end
		end)

		-- Geometry (188x76): width matches the Roblox
		-- menu-to-mic pill. 11px side padding on both
		-- rows, divider dead center at y=38. Top row
		-- center y=19, bottom row center y=57. Bottom
		-- row is FPS left / Ping right on the same 11px
		-- padding, fixed slots (FPS 11..62, Ping
		-- 116..177) with 16px icons, 13px values, and
		-- a 5px icon-to-text gap, so icons stay still
		-- while digit counts change, including 3-digit
		-- FPS/Ping. Top row: Logo
		-- (same config as the sidebar), Title (synced
		-- by SetTitle, truncated), Online right-aligned
		-- to the same 11px padding. The Online dot has
		-- no ring: the status reads from the dot alone.
		seoulLogo(launcher, config.Logo, 11, 10, 18)
			.ZIndex = 56
		local launcherTitle = label(launcher, window.Title,
			33, 4, 90, 30, 14, FONTB, C.text)
		launcherTitle.TextTruncate = Enum.TextTruncate.AtEnd
		launcherTitle.ZIndex = 56
		launcherTitleLabel = launcherTitle
		local onlineDot = frame(launcher, 131, 16, 6, 6,
			Color3.fromHex("#34D399"), 3)
		onlineDot.ZIndex = 56
		local onlineLabel = label(launcher, "Online",
			141, 4, 36, 30, 12, FONTM, C.muted)
		onlineLabel.ZIndex = 56

		-- Center divider, inset 11px on both ends,
		-- matching the row padding above and below.
		local launcherDivider = frame(launcher, 11, 38,
			LAUNCH_W - 22, 1, C.border, 0)
		launcherDivider.BackgroundTransparency = 0.15
		launcherDivider.ZIndex = 56

		-- Bottom row, one baseline (labels y=47 h=20,
		-- icons y=49 h=16, shared center y=57): FPS
		-- left, Ping right. Icons are the exact Session
		-- Stats Lucide names (gauge / wifi), one size.
		icon(launcher, "gauge", 11, 49, 16, C.accent)
			.ZIndex = 56
		local launcherFpsLabel = label(launcher, "--",
			32, 47, 30, 20, 13, FONTB, C.text)
		launcherFpsLabel.ZIndex = 56
		icon(launcher, "wifi", 116, 49, 16, C.accent)
			.ZIndex = 56
		local launcherPingLabel = label(launcher, "--ms",
			137, 47, 40, 20, 13, FONTB, C.text,
			Enum.TextXAlignment.Right)
		launcherPingLabel.ZIndex = 56
		window._launcher = launcher

		-- Live values. FPS is measured from RenderStepped
		-- frame times, Ping is the real Roblox Data Ping.
		-- Nothing is faked or randomized; before the
		-- first measured frame FPS honestly reads "--".
		local launcherFps: number? = nil
		local launcherFpsConnection: RBXScriptConnection? = nil
		local function updateLauncherStats()
			if launcherFps then
				launcherFpsLabel.Text = tostring(
					math.floor(launcherFps + 0.5))
			end
			local ping: number? = nil
			pcall(function()
				ping = game:GetService("Stats").Network
					.ServerStatsItem["Data Ping"]:GetValue()
			end)
			launcherPingLabel.Text = (ping and ping > 0)
				and (tostring(math.floor(ping + 0.5)) .. "ms")
				or "--ms"
		end
		local function startLauncherStats()
			if launcherFpsConnection then return end
			local runService = game:GetService("RunService")
			launcherFpsConnection =
				runService.RenderStepped:Connect(function(dt)
					if dt > 0 then
						local instant = 1 / dt
						launcherFps = launcherFps
							and (launcherFps * 0.95
								+ instant * 0.05)
							or instant
					end
				end)
		end
		local function stopLauncherStats()
			if launcherFpsConnection then
				launcherFpsConnection:Disconnect()
				launcherFpsConnection = nil
			end
		end
		-- Text refresh only while the launcher is visible;
		-- the loop ends with the GUI (Destroy/re-execute).
		task.spawn(function()
			while gui.Parent and not window._destroyed do
				if launcher.Visible then
					updateLauncherStats()
				end
				task.wait(0.25)
			end
		end)

		-- Tap vs drag: press records the start; moving
		-- past 8px becomes a drag that follows the
		-- pointer, clamped flush to the screen edges
		-- (no forced margin); releasing a tap (never
		-- dragged, still over the launcher) reopens
		-- the window.
		-- Releasing after a drag only drops it.
		local launcherConnections = {}
		local pressInput = nil
		local pressStart, pressPos = nil, nil
		local launcherDragged = false
		-- The launcher lives in the main ScreenGui,
		-- whose coordinate space is the viewport minus
		-- the Roblox topbar inset: gui.AbsoluteSize is
		-- exactly that space, so clamping Position to
		-- 0..(size - launcher) lets it sit flush on
		-- any edge of the usable screen and never
		-- past it. The camera fallback subtracts the
		-- GUI's absolute origin (the inset) for the
		-- same reason; ViewportSize alone includes it.
		local function launcherViewport()
			local size = gui.AbsoluteSize
			if size.X > 0 and size.Y > 0 then return size end
			local camera = workspace.CurrentCamera
			if camera then
				return camera.ViewportSize
					- gui.AbsolutePosition
			end
			return Vector2.new(LAUNCH_W, LAUNCH_H)
		end
		local function clampLauncher()
			local view = launcherViewport()
			local x = math.clamp(launcher.Position.X.Offset,
				0, math.max(0, view.X - LAUNCH_W))
			local y = math.clamp(launcher.Position.Y.Offset,
				0, math.max(0, view.Y - LAUNCH_H))
			launcher.Position = UDim2.fromOffset(x, y)
		end
		table.insert(launcherConnections,
			launcher.InputBegan:Connect(function(input)
				if pressInput then return end
				if input.UserInputType
						~= Enum.UserInputType.MouseButton1
					and input.UserInputType
						~= Enum.UserInputType.Touch then
					return
				end
				pressInput = input
				pressStart = input.Position
				pressPos = launcher.Position
				launcherDragged = false
			end))
		table.insert(launcherConnections,
			UIS.InputChanged:Connect(function(input)
				if not pressInput then return end
				local isMove = input.UserInputType
						== Enum.UserInputType.MouseMovement
					or input.UserInputType
						== Enum.UserInputType.Touch
				if not isMove then return end
				local delta = input.Position - pressStart
				if not launcherDragged
					and delta.Magnitude < 8 then
					return
				end
				launcherDragged = true
				launcher.Position = UDim2.fromOffset(
					pressPos.X.Offset + delta.X,
					pressPos.Y.Offset + delta.Y)
				clampLauncher()
			end))
		table.insert(launcherConnections,
			UIS.InputEnded:Connect(function(input)
				if not pressInput then return end
				if input.UserInputType
						~= Enum.UserInputType.MouseButton1
					and input.UserInputType
						~= Enum.UserInputType.Touch then
					return
				end
				local wasDrag = launcherDragged
				pressInput = nil
				pressStart, pressPos = nil, nil
				launcherDragged = false
				if wasDrag or not launcher.Visible then
					return
				end
				local origin = launcher.AbsolutePosition
				local size = launcher.AbsoluteSize
				local pos = input.Position
				if pos.X >= origin.X
					and pos.X <= origin.X + size.X
					and pos.Y >= origin.Y
					and pos.Y <= origin.Y + size.Y then
					if showWindow then showWindow() end
				end
			end))
		-- Keep it on screen when the viewport changes
		-- (rotation/resize) while minimized.
		table.insert(launcherConnections,
			gui:GetPropertyChangedSignal("AbsoluteSize")
				:Connect(function()
					if launcher.Visible then
						clampLauncher()
					end
				end))
		window._cleanupLauncher = function()
			stopLauncherStats()
			for _, connection in ipairs(launcherConnections) do
				connection:Disconnect()
			end
			launcherConnections = {}
		end

		showWindow = function()
			main.Visible = true
			launcher.Visible = false
			stopLauncherStats()
			-- Restore the Notifications tap-outside catcher
			-- only while its panel is still open.
			if bellCatcher and bellPanel then
				bellCatcher.Visible = bellPanel.Visible
			end
		end
		minimizeWindow = function()
			main.Visible = false
			clampLauncher()
			launcher.Visible = true
			startLauncherStats()
			updateLauncherStats()
			-- The full-screen catcher must never block the
			-- game or launcher while minimized.
			if bellCatcher then
				bellCatcher.Visible = false
			end
		end
	end
	function window:Show()
		if showWindow then showWindow() end
	end
	function window:Minimize()
		if minimizeWindow then minimizeWindow() end
	end
	function window:ToggleVisible()
		if main.Visible then
			window:Minimize()
		else
			window:Show()
		end
	end
	function window:Destroy()
		if window._destroyed then return end
		window._destroyed = true
		SeoulDropdownCloseAll()
		for _, connection in ipairs(window._connections) do
			pcall(function() connection:Disconnect() end)
		end
		window._connections = {}
		if window._sharedEnv
			and window._sharedEnv.__SeoulUIWindow == window then
			window._sharedEnv.__SeoulUIWindow = nil
		end
		if SeoulUI._currentWindow == window then
			SeoulUI._currentWindow = nil
		end
		if window._cleanupPopup then
			SeoulSafeCallback(window._cleanupPopup)
		end
		if window._cleanupNotifications then
			SeoulSafeCallback(window._cleanupNotifications)
		end
		if window._cleanupLauncher then
			SeoulSafeCallback(window._cleanupLauncher)
		end
		if window._cleanupSettings then
			SeoulSafeCallback(window._cleanupSettings)
		end
		if window._clickConnection then
			window._clickConnection:Disconnect()
			if window._sharedEnv
				and window._sharedEnv.__SeoulUIClickConnection
					== window._clickConnection then
				window._sharedEnv.__SeoulUIClickConnection = nil
			end
			window._clickConnection = nil
		end
		if window._clickSound then
			window._clickSound:Stop()
			window._clickSound:Destroy()
			window._clickSound = nil
		end
		gui:Destroy()
	end

	local function headIcon(iconName, x, fn, danger)
		local b = mk("TextButton", head, {
			Text = "",
			-- Hit area is a full toggle-row height (56) even
			-- though the icon stays 20px (HCI target size).
			Position = UDim2.fromOffset(x, 5),
			Size = UDim2.fromOffset(38, 56),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
		})
		-- Hover is a full circle (34x34, radius 17) centered
		-- on the icon, same size for all four header icons.
		-- Bell/gear/minimize: bright midnight blue; X: soft
		-- destructive red so destroy reads before the click.
		local hoverCircle
		if danger then
			hoverCircle = seoulCloseCircle(b, 2, 11, 34, 1)
		else
			hoverCircle = frame(b, 2, 11, 34, 34,
				C.hover, 17)
			hoverCircle.BackgroundTransparency = 1
			hoverCircle.ZIndex = 1
		end
		local iconObj = icon(b, iconName, 9, 18, 20,
			C.icon)
		iconObj.ZIndex = 2
		if danger then
			seoulCloseHover(b, hoverCircle, iconObj,
				function() return C.icon end)
		else
			seoulHover(b, function()
				TweenService:Create(hoverCircle,
					TweenInfo.new(0.15),
					{ BackgroundTransparency = 0 }):Play()
				seoulTweenIconColor(iconObj, C.text)
			end, function()
				TweenService:Create(hoverCircle,
					TweenInfo.new(0.15),
					{ BackgroundTransparency = 1 }):Play()
				seoulTweenIconColor(iconObj, C.icon)
			end)
		end
		b.MouseButton1Click:Connect(fn)
		return b
		end
	local hx = W - SIDE_W - 170
	-- Bell: notification log. Same sheet language as
	-- Settings (one step lighter than the main menu,
	-- accent stroke, rows one step darker), height
	-- follows the row count up to the Settings panel
	-- height, then scrolls inside. Unlike Settings,
	-- it closes from the bell, its own X, or a tap
	-- anywhere outside the panel.
	local BELL_W = 360
	local BELL_MAX_H = H - CONTENT_TOP - 28
	-- Transparent full-screen catcher under the panel:
	-- the first tap outside (main page, sidebar,
	-- header, or game area) lands here, closes the
	-- log, and is sunk instead of activating whatever
	-- sits behind it. Visible only while the log is
	-- open and the window is shown.
	bellCatcher = mk("TextButton", gui, {
		Text = "",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Selectable = false,
		Visible = false,
		ZIndex = 59,
	})
	bellPanel = frame(main, W - BELL_W - 18, 74,
		BELL_W, 126, C.panel, 16)
	bellPanel.ZIndex = 60
	bellPanel.ClipsDescendants = true
	-- Sink taps on empty panel areas too, so only a
	-- tap truly outside reaches the catcher.
	bellPanel.Active = true
	bellPanel.Visible = false
	gradient(bellPanel, C.sheetTop,
		C.sheet, 90)
	local bellEdge = stroke(bellPanel,
		C.accentBright, 1.5, 0)
	bellEdge.Thickness = 1.5
	icon(bellPanel, "bell", 18, 15, 18,
		C.icon).ZIndex = 63
	local bellTitle = label(bellPanel, "Notifications", 44, 0,
		150, 48, 15, FONTB, C.text)
	bellTitle.ZIndex = 63
	local bellBadge = frame(bellPanel, 158, 14, 30, 20,
		C.accent, 10)
	bellBadge.ZIndex = 63
	bellBadge.Visible = false
	local bellBadgeText = label(bellBadge, "0", 0, 0, 30, 20,
		13, FONTB, C.text, Enum.TextXAlignment.Center)
	bellBadgeText.ZIndex = 64
	-- Clear is icon-only: trash-2 in the same 48x48
	-- target + 34px circular hover as the panel X,
	-- soft red on hover. Dimmed while the log is
	-- empty (and hover stays off then).
	local bellClear = mk("TextButton", bellPanel, {
		Text = "",
		Position = UDim2.fromOffset(BELL_W - 114, 0),
		Size = UDim2.fromOffset(48, 48),
		BackgroundTransparency = 1,
		AutoButtonColor = false, ZIndex = 63,
	})
	local bellClearCircle = seoulCloseCircle(bellClear, 7, 7,
		34, 63)
	local bellClearIcon = icon(bellClear, "trash-2", 14, 14, 20,
		C.icon)
	bellClearIcon.ZIndex = 64
	seoulCloseHover(bellClear, bellClearCircle, bellClearIcon,
		function() return C.icon end,
		function() return #window._notifications > 0 end)
	local bellClose = mk("TextButton", bellPanel, {
		Text = "",
		Position = UDim2.fromOffset(BELL_W - 66, 0),
		Size = UDim2.fromOffset(48, 48),
		BackgroundTransparency = 1,
		AutoButtonColor = false, ZIndex = 63,
	})
	local bellCloseCircle = seoulCloseCircle(bellClose, 7, 7,
		34, 63)
	local bellCloseIcon = icon(bellClose, "x", 14, 14, 20,
		C.icon)
	bellCloseIcon.ZIndex = 64
	seoulCloseHover(bellClose, bellCloseCircle, bellCloseIcon,
		function() return C.icon end)
	local bellDivider = frame(bellPanel, 18, 48,
		BELL_W - 36, 1, C.border, 0)
	bellDivider.BackgroundTransparency = 0.15
	bellDivider.ZIndex = 63
	-- Viewport inset 10px like Settings: thumb stays
	-- inside the sheet, rows keep the 18px margin.
	local bellScroll = mk("ScrollingFrame", bellPanel, {
		Position = UDim2.fromOffset(10, 56),
		Size = UDim2.fromOffset(BELL_W - 20, 56),
		BackgroundTransparency = 1, BorderSizePixel = 0,
		CanvasSize = UDim2.fromOffset(BELL_W - 20, 56),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
		ClipsDescendants = true, ZIndex = 61,
	})
	local bellButton
	local bellDot
	local function unreadCount()
		local n = 0
		for _, entry in ipairs(window._notifications) do
			if not entry.Read then n += 1 end
		end
		return n
		end
	local function syncBellDot()
		if bellDot then
			bellDot.Visible = unreadCount() > 0
				and not bellPanel.Visible
		end
		end
	local function relativeTime(t)
		local diff = math.max(0, os.time() - t)
		if diff < 60 then return "just now" end
		if diff < 3600 then
			return math.floor(diff / 60) .. "m ago"
		end
		if diff < 86400 then
			return math.floor(diff / 3600) .. "h ago"
		end
		return os.date("%d %b %H:%M", t)
		end
	local KIND_STYLE = {
		info = { "info", "#6E93D8" },
		success = { "circle-check", "#4ADE80" },
		warning = { "triangle-alert", "#FFD60A" },
		error = { "circle-x", "#FF5C73" },
	}
	local refreshBell
	refreshBell = function()
		for _, child in ipairs(bellScroll:GetChildren()) do
			child:Destroy()
		end
		local items = window._notifications or {}
		local unread = unreadCount()
		bellBadge.Visible = unread > 0
		bellBadgeText.Text = tostring(unread)
		if bellClearIcon:IsA("ImageLabel") then
			bellClearIcon.ImageTransparency =
				#items == 0 and 0.55 or 0
		else
			bellClearIcon.BackgroundTransparency =
				#items == 0 and 0.55 or 0
		end
		local contentH
		if #items == 0 then
			icon(bellScroll, "bell-off", 158, 8, 24,
				C.dim).ZIndex = 62
			local empty = label(bellScroll,
				"No notifications", 8, 36,
				BELL_W - 36, 18, 13, FONTM, C.muted,
				Enum.TextXAlignment.Center)
			empty.ZIndex = 62
			contentH = 62
		else
			local y = 4
			for i, entry in ipairs(items) do
				local entryTitle = entry.Title or entry.Text
				local entryContent = entry.Content
				local titleLines = math.clamp(math.ceil(
					#entryTitle / 29), 1, 2)
				local contentLines = entryContent
					and math.clamp(math.ceil(
						#entryContent / 33), 1, 3) or 0
				local rowH = math.max(56, 34
					+ titleLines * 17
					+ contentLines * 16)
				local row = mk("TextButton", bellScroll, {
					Text = "",
					Position = UDim2.fromOffset(8, y),
					Size = UDim2.fromOffset(
						BELL_W - 36, rowH),
					BackgroundColor3 = Color3.new(1, 1, 1),
					BorderSizePixel = 0,
					AutoButtonColor = false, ZIndex = 62,
				})
				corner(row, 12)
				gradient(row, C.panelTop,
					C.panel, 90)
				stroke(row, entry.Read
					and C.border
					or C.accentBright, 1,
					entry.Read and 0.3 or 0.1)
				seoulHover(row, function()
					TweenService:Create(row,
						TweenInfo.new(0.15), {
							BackgroundColor3 =
								C.textSoft,
						}):Play()
				end, function()
					TweenService:Create(row,
						TweenInfo.new(0.15), {
							BackgroundColor3 =
								Color3.new(1, 1, 1),
						}):Play()
				end)
				local style = KIND_STYLE[entry.Kind]
					or KIND_STYLE.info
				local chip = frame(row, 12, 12, 32, 32,
					C.element, 10)
				chip.ZIndex = 63
				stroke(chip, Color3.fromHex(style[2]),
					1, 0.3)
				local entryIcon = entry.Icon or style[1]
				local chipIcon
				if typeof(entryIcon) == "number"
					or (typeof(entryIcon) == "string"
						and string.sub(entryIcon, 1, 13)
							== "rbxassetid://") then
					chipIcon = seoulLogo(chip,
						entryIcon, 6, 6, 20)
				else
					chipIcon = icon(chip, entryIcon,
						6, 6, 20, Color3.fromHex(style[2]))
				end
				chipIcon.ZIndex = 64
				-- Text ends 8px before the delete button;
				-- the unread dot gets its own slot in
				-- the meta row below, never over text.
				local textW = BELL_W - 36 - 56 - 48
				local msg = label(row, entryTitle, 56, 8,
					textW, titleLines * 17, 13, FONTB,
					entry.Read and C.muted or C.text)
				msg.TextWrapped = true
				msg.TextTruncate = Enum.TextTruncate.AtEnd
				msg.TextYAlignment =
					Enum.TextYAlignment.Top
				msg.ZIndex = 63
				if entryContent then
					local body = label(row, entryContent,
						56, 8 + titleLines * 17, textW,
						contentLines * 16, 13, FONT,
						C.muted)
					body.TextWrapped = true
					body.TextTruncate =
						Enum.TextTruncate.AtEnd
					body.TextYAlignment =
						Enum.TextYAlignment.Top
					body.ZIndex = 63
				end
				local meta = label(row,
					relativeTime(entry.Time)
						.. "  ·  "
						.. os.date("%H:%M", entry.Time)
						.. (entry.Count > 1
							and ("  ·  ×" .. entry.Count)
							or ""),
					56, rowH - 20,
					entry.Read and textW or textW - 16,
					16, 13, FONT, C.dim)
				meta.ZIndex = 63
				if not entry.Read then
					local dot = frame(row,
						BELL_W - 36 - 48, rowH - 18,
						8, 8, Color3.fromHex("#FF5C73"), 8)
					dot.ZIndex = 64
				end
				local del = mk("TextButton", row, {
					Text = "",
					Position = UDim2.fromOffset(
						BELL_W - 36 - 40, 4),
					Size = UDim2.fromOffset(36, 36),
					BackgroundTransparency = 1,
					AutoButtonColor = false, ZIndex = 65,
				})
				local delCircle = seoulCloseCircle(del, 4, 4,
					28, 65)
				local delIcon = icon(del, "x", 10, 10, 16,
					C.dim)
				delIcon.ZIndex = 66
				seoulCloseHover(del, delCircle, delIcon,
					function() return C.dim end)
				del.MouseButton1Click:Connect(function()
					table.remove(window._notifications, i)
					refreshBell()
					syncBellDot()
				end)
				row.MouseButton1Click:Connect(function()
					if not entry.Read then
						entry.Read = true
						refreshBell()
						syncBellDot()
					end
				end)
				y += rowH + 8
			end
			contentH = y - 8 + 4
		end
		-- Height follows the rows: short when few,
		-- grows down to the Settings panel height,
		-- then the list scrolls inside the sheet.
		local viewH = math.min(contentH,
			BELL_MAX_H - 56 - 14)
		bellPanel.Size = UDim2.fromOffset(BELL_W,
			56 + viewH + 14)
		bellScroll.Size = UDim2.fromOffset(
			BELL_W - 20, viewH)
		bellScroll.CanvasSize = UDim2.fromOffset(
			BELL_W - 20, contentH)
		end
	-- One place keeps panel, catcher, and unread dot
	-- in sync, whichever close path was used.
	local function markAllRead()
		for _, entry in ipairs(window._notifications) do
			entry.Read = true
		end
		end
	local function setBellOpen(open)
		bellPanel.Visible = open
		bellCatcher.Visible = open and main.Visible
		if open then
			-- Opening the log reads everything:
			-- badge and bell dot clear immediately.
			markAllRead()
			refreshBell()
		end
		syncBellDot()
		end
	bellCatcher.MouseButton1Click:Connect(function()
		setBellOpen(false)
	end)
	bellClear.MouseButton1Click:Connect(function()
		window._notifications = {}
		refreshBell()
		syncBellDot()
	end)
	bellClose.MouseButton1Click:Connect(function()
		setBellOpen(false)
	end)
	bellButton = headIcon("bell", hx, function()
		setBellOpen(not bellPanel.Visible)
	end)
	bellDot = frame(bellButton, 24, 12, 8, 8,
		Color3.fromHex("#FF5C73"), 8)
	bellDot.ZIndex = 5
	bellDot.Visible = false
	window._onNotify = function()
		if bellPanel.Visible then
			-- Already looking at the log: new
			-- entries arrive read, no badge.
			markAllRead()
			refreshBell()
		end
		syncBellDot()
		end
	window._bellPanel = bellPanel
	window._gearButton = headIcon("settings", hx + 38,
		function()
			if window._toggleSettings then
				window._toggleSettings()
			end
		end)
	headIcon("minus", hx + 76, function() window:Minimize() end)
	headIcon("x", hx + 114, function()
		if window._requestClose then
			window:_requestClose()
		else
			window:Destroy()
		end
	end, true)

	-- Drag by the header. clampDragPosition is filled
	-- in by the resize/viewport section below (it owns
	-- the effective scale); dragging can never lose
	-- the window off-screen.
	local clampDragPosition: (() -> ())? = nil
	local dragging, dragStart, startPos = false, nil, nil
	head.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = main.Position
		end
	end)
	window._trackConnection(UIS.InputChanged:Connect(
		function(input)
		if dragging and (input.UserInputType
			== Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - dragStart
			main.Position = UDim2.new(startPos.X.Scale,
				startPos.X.Offset + d.X, startPos.Y.Scale,
				startPos.Y.Offset + d.Y)
			if clampDragPosition then
				clampDragPosition()
			end
		end
	end))
	window._trackConnection(UIS.InputEnded:Connect(
		function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))

	-- ToggleKey opens/closes the window. It is read from
	-- the window so Settings can rebind it live.
	window._trackConnection(UIS.InputBegan:Connect(
		function(input, gameProcessed)
		if gameProcessed or window._capturingKey then return end
		if UIS:GetFocusedTextBox() then return end
		if window.ToggleKey
			and input.KeyCode == window.ToggleKey then
			window:ToggleVisible()
		end
	end))

	-- Resize + responsive fit (Android): single curved line
	-- outside the bottom-right corner, uniform scale, aspect
	-- locked. The window fits the viewport with a 12px
	-- margin on every side (desktop viewports keep scale 1,
	-- unchanged), but the effective scale never drops below
	-- MIN_EFF_SCALE: the smallest Settings text is 13px, so
	-- 0.80 keeps descriptions at ~10.4px effective instead
	-- of shrinking into micro text. On a viewport too small
	-- for that floor (short Android landscape, portrait)
	-- the window keeps the floor scale, anchors top-left
	-- with the margin, and the content areas scroll; the
	-- header still drags to pan the clipped side into view.
	-- Readability and touch targets win over fitting.
	local currentScale = 1
	local userScale = 1
	local viewportScale = 1
	local effectiveScale = 1
	local MIN_EFF_SCALE = 0.8
	local VIEW_MARGIN = 12
	-- Below the Notifications catcher (59): while the
	-- log is open, a corner tap closes it instead of
	-- starting a resize through the catcher.
	local resizeHandle = mk("TextButton", gui, {
		Text = "",
		Size = UDim2.fromOffset(36, 36),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		ClipsDescendants = true,
		ZIndex = 58,
	})
	local resizeArc = frame(resizeHandle, -23, -23, 46, 46, C.bg, 23)
	resizeArc.BackgroundTransparency = 1
	resizeArc.ZIndex = 58
	local resizeStroke = stroke(resizeArc, C.accent, 2)
	local function syncResizeHandle()
		local cornerCenter = main.AbsolutePosition + main.AbsoluteSize
			- Vector2.new(18 * effectiveScale, 18 * effectiveScale)
		resizeHandle.Position = UDim2.fromOffset(cornerCenter.X,
			cornerCenter.Y)
		resizeHandle.Size = UDim2.fromOffset(36 * effectiveScale,
			36 * effectiveScale)
		local r = 23 * effectiveScale
		resizeArc.Position = UDim2.fromOffset(-r, -r)
		resizeArc.Size = UDim2.fromOffset(r * 2, r * 2)
		local uc = resizeArc:FindFirstChildOfClass("UICorner")
		if uc then uc.CornerRadius = UDim.new(0, r) end
		resizeHandle.Visible = main.Visible
		end
	window._resizeHandle = resizeHandle
	window._syncResizeHandle = syncResizeHandle
	main:GetPropertyChangedSignal("AbsolutePosition")
		:Connect(syncResizeHandle)
	main:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncResizeHandle)
	main:GetPropertyChangedSignal("Visible"):Connect(syncResizeHandle)
	seoulHover(resizeHandle, function()
		resizeStroke.Color = C.textSoft
	end, function()
		resizeStroke.Color = C.accent
	end)
	-- Usable GUI area (inset already excluded by Roblox).
	local function viewportSize()
		local size = gui.AbsoluteSize
		if size.X > 0 and size.Y > 0 then return size end
		local camera = workspace.CurrentCamera
		if camera then return camera.ViewportSize end
		return Vector2.new(W, H)
		end
	-- Keep the window inside the viewport with the margin
	-- when it fits; when it cannot fit at the readability
	-- floor, anchor the top-left corner at the margin so
	-- the header, sidebar, and scroll areas stay reachable
	-- (drag the header to pan). Only runs on scale/viewport
	-- changes, never while the user drags.
	local function clampToViewport()
		local view = viewportSize()
		local sizeX, sizeY = W * effectiveScale, H * effectiveScale
		local centerX = view.X / 2 + main.Position.X.Offset
		local centerY = view.Y / 2 + main.Position.Y.Offset
		if sizeX + VIEW_MARGIN * 2 <= view.X then
			centerX = math.clamp(centerX,
				VIEW_MARGIN + sizeX / 2,
				view.X - VIEW_MARGIN - sizeX / 2)
		else
			centerX = VIEW_MARGIN + sizeX / 2
		end
		if sizeY + VIEW_MARGIN * 2 <= view.Y then
			centerY = math.clamp(centerY,
				VIEW_MARGIN + sizeY / 2,
				view.Y - VIEW_MARGIN - sizeY / 2)
		else
			centerY = VIEW_MARGIN + sizeY / 2
		end
		main.Position = UDim2.new(0.5, centerX - view.X / 2,
			0.5, centerY - view.Y / 2)
		end
	-- Screen bounds for drag/resize: when the window
	-- fits, it stays fully inside with the margin;
	-- when it cannot fit at the readability floor,
	-- horizontal pan is allowed between both edges
	-- and the header always stays on screen so the
	-- window can always be dragged back.
	clampDragPosition = function()
		local view = viewportSize()
		local sizeX, sizeY = W * effectiveScale,
			H * effectiveScale
		local centerX = view.X / 2 + main.Position.X.Offset
		local centerY = view.Y / 2 + main.Position.Y.Offset
		local left = centerX - sizeX / 2
		local top = centerY - sizeY / 2
		if sizeX + VIEW_MARGIN * 2 <= view.X then
			left = math.clamp(left, VIEW_MARGIN,
				view.X - VIEW_MARGIN - sizeX)
		else
			left = math.clamp(left,
				view.X - sizeX - VIEW_MARGIN, VIEW_MARGIN)
		end
		local headerH = CONTENT_TOP * effectiveScale
		top = math.clamp(top, 0,
			math.max(0, view.Y - headerH))
		if sizeY + VIEW_MARGIN * 2 <= view.Y then
			top = math.clamp(top, VIEW_MARGIN,
				view.Y - VIEW_MARGIN - sizeY)
		end
		main.Position = UDim2.new(0.5,
			left + sizeX / 2 - view.X / 2, 0.5,
			top + sizeY / 2 - view.Y / 2)
		end
	-- One place computes the effective scale:
	-- viewport fit x resize x Settings UI Scale, floored
	-- for readability on small viewports. keepTopLeft is
	-- for resize dragging (the top-left corner stays put).
	local function applyScale(keepTopLeft)
		local oldEff = effectiveScale
		local eff = viewportScale * currentScale * userScale
		if viewportScale < 1 then
			eff = math.max(eff, MIN_EFF_SCALE)
		end
		effectiveScale = eff
		window._viewportScale = viewportScale
		window._effectiveScale = eff
		-- UIScale alone scales the window AND every
		-- descendant (position, size, text, canvas).
		-- main.Size must stay at the base W x H:
		-- multiplying it by eff as well scaled the
		-- window frame twice (eff^2) while the
		-- contents only grew once (eff), which left
		-- the menu floating in the top-left of an
		-- oversized window with dead space around it.
		uiScale.Scale = eff
		main.Size = UDim2.fromOffset(W, H)
		if keepTopLeft then
			main.Position = UDim2.new(main.Position.X.Scale,
				main.Position.X.Offset
					+ (W * eff - W * oldEff) / 2,
				main.Position.Y.Scale,
				main.Position.Y.Offset
					+ (H * eff - H * oldEff) / 2)
		end
		syncResizeHandle()
		end
	local function applyViewportFit()
		local view = viewportSize()
		viewportScale = math.min(1,
			(view.X - VIEW_MARGIN * 2) / W,
			(view.Y - VIEW_MARGIN * 2) / H)
		viewportScale = math.max(viewportScale, 0.1)
		applyScale(false)
		clampToViewport()
		syncResizeHandle()
		end
	window._applyViewportFit = applyViewportFit
	window._trackConnection(gui
		:GetPropertyChangedSignal("AbsoluteSize")
		:Connect(applyViewportFit))
	local resizeDragging, resizeStart, startScale = false, nil, 1
	resizeHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			resizeDragging = true
			resizeStart = input.Position
			startScale = currentScale
		end
	end)
	window._trackConnection(UIS.InputChanged:Connect(
		function(input)
		if resizeDragging and (input.UserInputType
			== Enum.UserInputType.MouseMovement
			or input.UserInputType
				== Enum.UserInputType.Touch) then
			local d = input.Position - resizeStart
			local base = math.max(0.1,
				viewportScale * userScale)
			local dx, dy = d.X / (W * base), d.Y / (H * base)
			local delta = math.abs(dx) >= math.abs(dy) and dx or dy
			-- Resize ceiling: the whole menu (every
			-- element scales together via the single
			-- UIScale on main, base Size untouched)
			-- must stay inside the screen margin.
			local view = viewportSize()
			local maxScale = math.min(1.35,
				(view.X - VIEW_MARGIN * 2) / (W * base),
				(view.Y - VIEW_MARGIN * 2) / (H * base))
			currentScale = math.clamp(startScale + delta,
				1, math.max(1, maxScale))
			applyScale(true)
			if clampDragPosition then
				clampDragPosition()
			end
		end
	end))
	window._trackConnection(UIS.InputEnded:Connect(
		function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			resizeDragging = false
		end
	end))
	-- Settings UI Scale multiplies the resize/viewport
	-- scale; the whole window (and its font) grows/shrinks
	-- together, still floored on small viewports.
	function window:_setUserScale(scale)
		userScale = math.clamp(scale, 0.8, 1.2)
		applyScale(false)
		clampToViewport()
		syncResizeHandle()
		end
	task.defer(applyViewportFit)

	-- UI structure: Tab / Tab Section / Group --------------
	-- Categories stay separate: Window, Tab, Tab Section,
	-- and Group are UI structure; Toggle, Dropdown, Slider,
	-- Button, Input, Information, and Segmented are
	-- Elements placed inside that structure.
	--
	--   local Battle = Window:Tab({
	--       Title = "Battle", Icon = "swords",
	--       Desc = "Farm, heal and catch",
	--       Locked = false,
	--       Callback = function(tab)
	--           -- ...
	--       end,
	--   })
	--   local Farm = Battle:Section({
	--       Title = "Farm", Icon = "sprout",
	--       Layout = "TwoColumn", -- or "OneColumn"
	--   })
	--   local AutoFarm = Farm:Group({
	--       Title = "Auto Farm", Icon = "crosshair",
	--       Column = 1, -- 1 = left, 2 = right
	--   })
	--   AutoFarm:Dropdown({ ... }) -- an Element
	--
	-- A Tab without Sections can hold Groups directly:
	--   local Main = Battle:Group({ Title = "Main" })
	-- Sidebar labels are TabGroups, a different thing:
	--   local Menu = Window:TabGroup({ Title = "Menu" })
	--   local Battle = Menu:Tab({ Title = "Battle" })
	--
	-- Semantics shared by Tab and Tab Section: creating one
	-- never fires Callback, not even the first that becomes
	-- active automatically. Callback fires when the active
	-- one actually changes, by user click or Select().
	-- Lock blocks user clicks and header Search (Search
	-- answers with a "locked" toast); Select() from code
	-- is programmatic and always allowed, the same rule as
	-- element Lock never blocking Set. Icons accept a
	-- Lucide name, an "rbxassetid://..." string, or a
	-- numeric asset id, exactly like Logo.

	-- One shared tooltip for the Home logo and
	-- Tab/Section Desc. Theme
	-- tokens only, clamped inside the window, hidden on
	-- leave/select/destroy. Touch has no hover, so Desc
	-- is a desktop hint, never required information.
	local tooltip = frame(main, 0, 0, 10, 30, C.panel, 10)
	tooltip.ZIndex = 90
	tooltip.Visible = false
	stroke(tooltip, C.border, 1, 0.05)
	local tooltipLabel = label(tooltip, "", 10, 0, 10, 30,
		13, FONT, C.text)
	tooltipLabel.ZIndex = 91
	tooltipLabel.TextWrapped = true
	hideTooltip = function()
		tooltip.Visible = false
		end
	showTooltip = function(text, root, below)
		if not text or text == "" or not root then
			hideTooltip()
			return
		end
		local scale = math.max(uiScale.Scale, 0.01)
		local rx = (root.AbsolutePosition.X
			- main.AbsolutePosition.X) / scale
		local ry = (root.AbsolutePosition.Y
			- main.AbsolutePosition.Y) / scale
		local rw = root.AbsoluteSize.X / scale
		local rh = root.AbsoluteSize.Y / scale
		local w = math.clamp(24 + #text * 7, 80, 240)
		local chars = math.max(10, math.floor((w - 20) / 7))
		local lines = math.max(1, math.ceil(#text / chars))
		local h = lines * 16 + 14
		local x, y
		if below then
			x, y = rx, ry + rh + 6
		else
			x, y = rx + rw + 8, ry + rh / 2 - h / 2
		end
		x = math.clamp(x, 8, math.max(8, W - w - 8))
		y = math.clamp(y, 8, math.max(8, H - h - 8))
		tooltip.Position = UDim2.fromOffset(x, y)
		tooltip.Size = UDim2.fromOffset(w, h)
		tooltipLabel.Size = UDim2.fromOffset(w - 20, h)
		tooltipLabel.Text = text
		tooltip.Visible = true
		end

	-- Asset icons (rbxassetid / numeric) keep their own
	-- colors; only Lucide icons and the letter fallback
	-- are tinted by active/locked state.
	local function iconIsAsset(value)
		return typeof(value) == "number"
			or (typeof(value) == "string"
				and string.sub(value, 1, 13)
					== "rbxassetid://")
		end
	local function tintIcon(obj, value, color)
		if not obj or iconIsAsset(value) then return end
		if obj:IsA("ImageLabel") then
			obj.ImageColor3 = color
		else
			local letter = obj:FindFirstChildOfClass("TextLabel")
			if letter then letter.TextColor3 = color end
		end
		end
	local function makeStructureIcon(parent, value, x, y,
		size, color)
		if iconIsAsset(value) then
			return seoulLogo(parent, value, x, y, size)
		end
		return icon(parent, value or "layout-grid",
			x, y, size, color)
		end
	local function removeFrom(list, value)
		for i, other in ipairs(list) do
			if other == value then
				table.remove(list, i)
				return true
			end
		end
		return false
		end
	local function normalizeLayout(value)
		return value == "TwoColumn"
			and "TwoColumn" or "OneColumn"
		end

	-- Page layout for a Tab or Tab Section: Groups (and
	-- direct Elements) flow in one column top-to-bottom,
	-- or two columns left/right when Layout is TwoColumn.
	-- A Group may pin Column 1 or 2; without Column it
	-- flows into the shorter column. Narrow content
	-- (< 620px) always stacks to one column so text never
	-- goes micro. Bottom is recomputed from scratch on
	-- every change, so removing a Group shrinks the page.
	local function makePageLayout(parent, topY, getLayout,
		onRelayout)
		local layout = {
			Parent = parent, TopY = topY,
			Items = {}, Bottom = topY,
		}
		function layout:Relayout()
			local two = getLayout() == "TwoColumn"
				and CW >= 620
			local colW = two
				and math.floor((CW - 14) / 2) or CW
			local cursors = { topY, topY }
			local visibleItems = 0
			local lastVisible = nil
			for _, item in ipairs(layout.Items) do
				if item.Element
					and item.Element.Visible == false then
					-- Hidden direct Element: no height,
					-- no gap, canvas stays fitted.
				elseif item.FullWidth then
					-- A Tracker/Code spans the whole
					-- page above/below the columns;
					-- both column cursors resume under it.
					local fullY = math.max(cursors[1],
						cursors[2])
					item._x, item._y, item._w = CX, fullY, CW
					item:SetBox(CX, fullY, CW)
					local nextY = fullY + item:Height()
						+ (item.Gap or 14)
					cursors[1], cursors[2] = nextY, nextY
					visibleItems += 1
					lastVisible = item
				else
					local col = 1
					if two then
						if item.Column == 1
							or item.Column == 2 then
							col = item.Column
						elseif cursors[2] < cursors[1] then
							col = 2
						end
					end
					local x = CX + (col - 1) * (colW + 14)
					local y = cursors[col]
					item._x, item._y, item._w = x, y, colW
					item:SetBox(x, y, colW)
					cursors[col] = y + item:Height()
						+ (item.Gap or 14)
					visibleItems += 1
					lastVisible = item
				end
			end
			if visibleItems == 0 then
				layout.Bottom = topY
			else
				layout.Bottom = math.max(cursors[1],
					cursors[2]) - 14
				-- A trailing direct Element only owes an
				-- 8px gap, not the Group gap.
				local last = lastVisible
				if last.Gap and last.Gap < 14 then
					layout.Bottom += 14 - last.Gap
				end
			end
			if onRelayout then onRelayout(layout.Bottom) end
		end
		function layout:Add(item)
			table.insert(layout.Items, item)
			layout:Relayout()
			return item
		end
		function layout:Remove(item)
			removeFrom(layout.Items, item)
			layout:Relayout()
		end
		return layout
		end

	-- Direct Element item on a Tab/Section page (Elements
	-- normally live in a Group; direct placement keeps the
	-- same layout rules).
	local function makeDirectItem(height, kind)
		local item = {
			HeightValue = height, Kind = kind,
			Gap = (kind == "Tracker" or kind == "Code"
				or kind == "Paragraph"
				or kind == "CardGrid" or kind == "Pager"
				or kind == "Information")
				and 14 or 8,
			FullWidth = kind == "Tracker" or kind == "Code"
				or kind == "Paragraph"
				or kind == "CardGrid" or kind == "Pager"
				or kind == "Information"
				or kind == "Divider",
			Element = nil, _x = CX, _y = 0, _w = CW,
		}
		function item:Height() return item.HeightValue end
		function item:SetBox(x, y, w)
			if item.Element then
				if item.Element.SetWidth then
					item.Element:SetWidth(w)
				end
				if item.Element.SetPosition then
					item.Element:SetPosition(x, y)
				end
			end
		end
		return item
		end
	local function directNextElement(owner, layout, height, kind)
		local item = makeDirectItem(height, kind)
		layout:Add(item)
		return {
			Parent = layout.Parent, X = item._x,
			Y = item._y, Width = item._w,
			Divider = false, Entry = item,
		}
		end
	local function directBind(owner, item, element)
		item.Element = element
		owner._directItems[element] = item
		item:SetBox(item._x, item._y, item._w)
		end
	local function directDestroyed(owner, layout, element)
		local item = owner._directItems[element]
		if item then
			owner._directItems[element] = nil
			owner._directElements =
				math.max(0, owner._directElements - 1)
			layout:Remove(item)
		end
		removeFrom(owner._elements, element)
		for _, list in ipairs(owner._registerChain or {}) do
			removeFrom(list, element)
		end
		if owner._refreshEmpty then owner._refreshEmpty() end
		end

	local function setNavActive(activeTab)
		for _, tab in ipairs(window.Tabs) do
			tab:_refreshNav(tab == activeTab)
		end
		-- Home is not a sidebar Tab: while its page
		-- is open every sidebar Tab stays inactive
		-- (the logo itself never changes appearance).
		if window._refreshLogoHomeState then
			window._refreshLogoHomeState()
		end
		end
	local function selectTabObject(tab, fireCallback)
		if not tab or tab._destroyed then return nil end
		SeoulDropdownCloseAll()
		hideTooltip()
		if tab.TabGroup and tab.TabGroup.Collapsed then
			tab.TabGroup:SetCollapsed(false)
		end
		local changed = window.CurrentTab ~= tab
		window.CurrentTab = tab
		for _, other in ipairs(window.Tabs) do
			other.Scroll.Visible = other == tab
		end
		if window.HomeTab then
			window.HomeTab.Scroll.Visible =
				window.HomeTab == tab
		end
		setNavActive(tab)
		if tab._navBtn and tab._navBtn.Visible then
			local btnY = tab._navBtn.Position.Y.Offset
			local viewH = navScroll.AbsoluteSize.Y
			local posY = navScroll.CanvasPosition.Y
			if btnY < posY then
				navScroll.CanvasPosition = Vector2.new(0, btnY)
			elseif btnY + 58 > posY + viewH then
				navScroll.CanvasPosition = Vector2.new(0,
					btnY + 58 - viewH)
			end
		end
		if changed and fireCallback ~= false then
			SeoulSafeCallback(tab.Callback, tab)
		end
		return tab
		end
	-- By title, first match wins; kept for Search-era
	-- compatibility. Prefer Tab:Select() in new code.
	-- Programmatic, so a locked tab still opens.
	function window:SelectTab(title)
		for _, tab in ipairs(window.Tabs) do
			if tab.Title == title then
				return selectTabObject(tab)
			end
		end
		return nil
		end
	-- Open the Home page (the sidebar logo does the
	-- same on click). Home is not a Tab, so this
	-- never fires a Tab Callback; selecting a Tab
	-- afterwards fires that Tab's Callback because
	-- the page really changed. With Home = false
	-- there is no Home page and this returns nil.
	function window:SelectHome()
		if not window.HomeTab
			or window.HomeTab._destroyed then
			return nil
		end
		return selectTabObject(window.HomeTab, false)
		end

	-- Window:TabGroup is a collapsible sidebar label. It
	-- is NOT a Group (content box) and NOT a Tab Section;
	-- the three names are deliberately different.
	--   local Menu = Window:TabGroup({ Title = "Menu" })
	--   local Battle = Menu:Tab({ Title = "Battle" })
	function window:TabGroup(groupConfig)
		groupConfig = groupConfig or {}
		local tabGroup = {
			Title = groupConfig.Title or "",
			Collapsed = groupConfig.Collapsed == true,
			Tabs = {},
			_destroyed = false,
		}
		local btn = mk("TextButton", navScroll, {
			Text = "",
			Position = UDim2.fromOffset(6, 2),
			Size = UDim2.fromOffset(SIDE_W - 18, 24),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutoButtonColor = false,
		})
		local groupLabel = label(btn,
			string.upper(tabGroup.Title), 4, 0,
			SIDE_W - 44, 24, 10, FONTB, C.dim)
		groupLabel.TextTruncate = Enum.TextTruncate.AtEnd
		local chevDown = icon(btn, "chevron-down",
			SIDE_W - 36, 6, 12, C.dim)
		local chevRight = icon(btn, "chevron-right",
			SIDE_W - 36, 6, 12, C.dim)
		local function refreshGroup()
			chevDown.Visible = not tabGroup.Collapsed
			chevRight.Visible = tabGroup.Collapsed
		end
		tabGroup._refresh = refreshGroup
		function tabGroup:SetTitle(title)
			tabGroup.Title = tostring(title or "")
			groupLabel.Text = string.upper(tabGroup.Title)
		end
		function tabGroup:SetCollapsed(collapsed)
			tabGroup.Collapsed = collapsed == true
			refreshGroup()
			relayoutNav()
		end
		function tabGroup:Collapse()
			tabGroup:SetCollapsed(true)
		end
		function tabGroup:Expand()
			tabGroup:SetCollapsed(false)
		end
		function tabGroup:Tab(tabConfig)
			tabConfig = tabConfig or {}
			tabConfig.TabGroup = tabGroup
			return window:Tab(tabConfig)
		end
		function tabGroup:Destroy()
			if tabGroup._destroyed then return false end
			tabGroup._destroyed = true
			hideTooltip()
			for _, tab in ipairs(tabGroup.Tabs) do
				tab.TabGroup = nil
				if tab._navItem then
					tab._navItem.TabGroup = nil
				end
			end
			tabGroup.Tabs = {}
			for i, item in ipairs(navItems) do
				if item.Root == btn then
					table.remove(navItems, i)
					break
				end
			end
			removeFrom(window.TabGroups, tabGroup)
			btn:Destroy()
			relayoutNav()
			return true
		end
		btn.MouseButton1Click:Connect(function()
			tabGroup:SetCollapsed(not tabGroup.Collapsed)
		end)
		seoulHover(btn, function()
			groupLabel.TextColor3 = C.muted
		end, function()
			groupLabel.TextColor3 = C.dim
		end)
		table.insert(navItems, {
			Root = btn, X = 6, Step = 26, TabGroup = nil,
		})
		refreshGroup()
		relayoutNav()
		table.insert(window.TabGroups, tabGroup)
		return tabGroup
		end

	-- Group: the content box inside a Tab Section (or
	-- directly on a Tab). A Group is only a header --
	-- custom icon 18 + title 15 bold + divider. What goes
	-- inside (Information, Dropdown, Toggle, ...) are
	-- Elements, a separate category; the Group structure
	-- does not depend on any of them.
	--
	-- Boxed Elements (Paragraph / Tracker / Code /
	-- Segmented / CardGrid / Pager) share one spacing
	-- scale inside a Group:
	-- 18px side inset and a 12px visible gap below the
	-- header divider, between Elements, and above the
	-- Group bottom edge. Row/field Elements (Toggle,
	-- Dropdown, Slider, Button, Input, Keybind,
	-- Colorpicker, Divider) keep their own internal
	-- rhythm; only the gap next to a boxed Element is
	-- topped up so the visible distance to the box is
	-- the same 12px. Segmented already carries an 8px
	-- trailing gap under its panel, so it only needs
	-- 4px more; a Slider already ends 14px clear, so
	-- nothing is added after it.
	local GROUP_FIRST_Y = 42 -- header 36 + divider 1 + 5
	local GROUP_BOX_GAP = 12
	local GROUP_BOTTOM_PAD = 14
	local function groupIsBoxed(kind)
		return kind == "Paragraph" or kind == "Tracker"
			or kind == "Code" or kind == "Segmented"
			or kind == "CardGrid" or kind == "Pager"
	end
	local function groupInsetKind(kind)
		return kind == "Dropdown" or kind == "Divider"
			or kind == "Information"
			or groupIsBoxed(kind)
	end
	-- Visible content offset from the Element's own top
	-- edge (label/row Elements only; boxed start at 0).
	local function groupContentTop(kind)
		if kind == "Toggle" or kind == "Keybind"
			or kind == "Slider" then
			return 7
		elseif kind == "Button" then
			return 6
		elseif kind == "Divider" then
			return 11
		end
		return 0 -- Dropdown / Input / Colorpicker label
	end
	-- Visible trailing space inside the Element height.
	local function groupContentBottom(entry)
		if entry.ContentBottom then
			return entry.ContentBottom
		end
		local kind = entry.Kind
		if kind == "Segmented" then
			return 8 -- panel ends 8 above the height
		elseif kind == "Slider" then
			return 14
		elseif kind == "Toggle" or kind == "Keybind"
			or kind == "Divider" then
			return 10
		elseif kind == "Button" then
			return 6
		elseif groupIsBoxed(kind) then
			return 0 -- box fills the whole height
		end
		return 8 -- Dropdown / Input / Colorpicker field
	end
	-- Extra space to insert before an Element so a boxed
	-- neighbour sits exactly GROUP_BOX_GAP away. With no
	-- previous Element this is the header-divider gap:
	-- boxed starts at 37 + 12, row/field at GROUP_FIRST_Y.
	local function groupGapBefore(prevEntry, kind)
		if not prevEntry then
			return groupIsBoxed(kind)
				and (37 + GROUP_BOX_GAP - GROUP_FIRST_Y)
				or 0
		end
		if not groupIsBoxed(prevEntry.Kind)
			and not groupIsBoxed(kind) then
			return 0
		end
		local already = groupContentBottom(prevEntry)
			+ (groupIsBoxed(kind) and 0
				or groupContentTop(kind))
		return math.max(0, GROUP_BOX_GAP - already)
	end
	local function groupBottomPad(lastEntry)
		if lastEntry and groupIsBoxed(lastEntry.Kind) then
			return GROUP_BOX_GAP
				- groupContentBottom(lastEntry)
		end
		return GROUP_BOTTOM_PAD
	end
	local function buildGroup(tab, section, layout,
		groupConfig, refreshEmpty)
		groupConfig = groupConfig or {}
		local box = frame(layout.Parent, CX, 0, CW, 56,
			C.panel, 16)
		box.ClipsDescendants = false
		gradient(box, C.panelTop, C.panel, 90)
		stroke(box)
		local group = {
			Title = groupConfig.Title or "Group",
			Icon = groupConfig.Icon,
			HeaderAction = groupConfig.HeaderAction,
			Column = groupConfig.Column,
			Tab = tab,
			Section = section,
			Box = box,
			Parent = box,
			Scroll = tab.Scroll,
			Width = CW,
			_elements = tab._elements,
			_ownElements = {},
			_entries = {},
			_height = 56,
			_destroyed = false,
			_destroying = false,
		}
		group._registerChain = { group._ownElements }
		if section then
			table.insert(group._registerChain,
				section._ownElements)
		end
		local headerIcon = nil
		if group.Icon then
			headerIcon = makeStructureIcon(box, group.Icon,
				18, 9, 18, C.icon)
		end
		local groupTitleLabel = label(box, group.Title,
			group.Icon and 44 or 18, 0, CW - 62, 36,
			15, FONTB, C.text)
		groupTitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
		local divider = frame(box, 18, 36, CW - 36, 1,
			C.border, 0)
		divider.BackgroundTransparency = 0.15
		group._headerIcon = headerIcon
		group._groupTitleLabel = groupTitleLabel
		-- Optional header action: one button at the
		-- top-right of the Group header (e.g. an
		-- "Open Storage" action beside the title).
		-- HeaderAction = { Title, Icon, IconSize,
		-- Width = 180, Height = 36, Y = 0, Callback }.
		-- The title and header divider shorten so
		-- nothing runs under the button.
		local headerActionBtn = nil
		local headerActionIcon = nil
		local headerActionLabel = nil
		local function layoutHeaderAction()
			local action = group.HeaderAction
			if typeof(action) ~= "table" then
				if headerActionBtn then
					headerActionBtn.Visible = false
				end
				groupTitleLabel.Size = UDim2.fromOffset(
					group.Width
						- (group.Icon and 62 or 36), 36)
				divider.Size = UDim2.fromOffset(
					group.Width - 36, 1)
				return
			end
			local actionW = math.clamp(
				tonumber(action.Width) or 180, 64, 320)
			local actionH = math.clamp(
				tonumber(action.Height) or 36, 24, 48)
			local actionY = tonumber(action.Y) or 0
			local actionX = group.Width - 18 - actionW
			if not headerActionBtn then
				headerActionBtn = button(box, "",
					actionX, actionY, actionW, actionH,
					tonumber(action.TextSize) or 12)
				headerActionBtn.ZIndex = 3
				corner(headerActionBtn, 12)
				headerActionBtn.MouseButton1Click:Connect(
					function()
						if group._destroyed then return end
						SeoulSafeCallback(action.Callback,
							group)
					end)
				group._headerActionButton =
					headerActionBtn
			end
			headerActionBtn.Visible = true
			headerActionBtn.Position =
				UDim2.fromOffset(actionX, actionY)
			headerActionBtn.Size =
				UDim2.fromOffset(actionW, actionH)
			if headerActionIcon then
				headerActionIcon:Destroy()
				headerActionIcon = nil
			end
			if headerActionLabel then
				headerActionLabel:Destroy()
				headerActionLabel = nil
			end
			local iconSize = math.clamp(
				tonumber(action.IconSize) or 18, 12, 32)
			local textX = 12
			if action.Icon ~= nil then
				headerActionIcon = seoulElementIcon(
					headerActionBtn, action.Icon, 10,
					(actionH - iconSize) / 2, iconSize,
					C.icon)
				if headerActionIcon:IsA("ImageLabel") then
					headerActionIcon.ScaleType =
						Enum.ScaleType.Fit
				end
				headerActionIcon.ZIndex = 4
				textX = 10 + iconSize + 8
			end
			headerActionLabel = label(headerActionBtn,
				tostring(action.Title or ""), textX, 0,
				math.max(24, actionW - textX - 8),
				actionH,
				tonumber(action.TextSize) or 12,
				FONTB, C.text)
			headerActionLabel.ZIndex = 4
			headerActionLabel.TextTruncate =
				Enum.TextTruncate.AtEnd
			groupTitleLabel.Size = UDim2.fromOffset(
				math.max(40, actionX
					- (group.Icon and 44 or 18) - 12), 36)
			divider.Size = UDim2.fromOffset(
				math.max(40, actionX - 18 - 12), 1)
		end
		group._layoutHeaderAction = layoutHeaderAction
		layoutHeaderAction()

		local function relayoutElements()
			local y, lastKind, lastEntry =
				GROUP_FIRST_Y, nil, nil
			for _, entry in ipairs(group._entries) do
				-- Hidden Elements (SetVisible(false))
				-- take no height and do not count for
				-- the toggle divider sequence, so the
				-- Group shrinks with no dead space.
				local entryVisible = not entry.Element
					or entry.Element.Visible ~= false
				local showDivider = entryVisible
					and entry.Kind == "Toggle"
					and lastKind == "Toggle"
				entry.Divider = showDivider
				if entryVisible then
					y += groupGapBefore(lastEntry,
						entry.Kind)
					lastKind = entry.Kind
				end
				if entry.Element then
					local inset = groupInsetKind(entry.Kind)
						and 18 or 0
					local w = groupInsetKind(entry.Kind)
						and group.Width - 36 or group.Width
					if entry.Element.SetWidth then
						entry.Element:SetWidth(w)
					end
					if entry.Element.SetPosition then
						entry.Element:SetPosition(inset, y)
					end
					-- Divider is an Element row part; its
					-- visibility follows the current
					-- sequence after reflow/destroy.
					if entry.Element.Objects then
						for _, part in ipairs(
							entry.Element.Objects) do
							if part[1].Size.Y.Offset == 1
								and part[1].Size.X.Offset > 40
							then
								part[1].Visible = showDivider
							end
						end
					end
				end
				if entryVisible then
					y += entry.Height
					lastEntry = entry
				end
			end
			group._height = math.max(56,
				y + groupBottomPad(lastEntry))
			box.Size = UDim2.fromOffset(group.Width,
				group._height)
		end
		group._relayoutElements = relayoutElements
		group._relayoutAfterElement = function()
			relayoutElements()
			layout:Relayout()
		end

		local item = {
			Column = group.Column, Gap = 14,
		}
		function item:Height() return group._height end
		function item:SetBox(x, y, w)
			group.Width = w
			box.Position = UDim2.fromOffset(x, y)
			divider.Size = UDim2.fromOffset(w - 36, 1)
			groupTitleLabel.Position = UDim2.fromOffset(
				group.Icon and 44 or 18, 0)
			groupTitleLabel.Size = UDim2.fromOffset(
				w - (group.Icon and 62 or 36), 36)
			layoutHeaderAction()
			relayoutElements()
		end
		group._layoutItem = item

		function group:_nextElement(elementConfig, height,
			kind)
			local entry = {
				Height = height, Kind = kind,
				Element = nil, Divider = false,
				-- NoLabel Dropdown: 38 high, field ends
				-- 4 above the height instead of 8.
				ContentBottom = kind == "Dropdown"
					and elementConfig
					and elementConfig.NoLabel and 4 or nil,
			}
			local y, lastKind, lastEntry =
				GROUP_FIRST_Y, nil, nil
			for _, other in ipairs(group._entries) do
				if not other.Element
					or other.Element.Visible ~= false then
					y += groupGapBefore(lastEntry,
						other.Kind)
					lastKind = other.Kind
					y += other.Height
					lastEntry = other
				end
			end
			y += groupGapBefore(lastEntry, kind)
			entry.Divider = kind == "Toggle"
				and lastKind == "Toggle"
			table.insert(group._entries, entry)
			local inset = groupInsetKind(kind) and 18 or 0
			return {
				Parent = box, X = inset, Y = y,
				Width = groupInsetKind(kind)
					and group.Width - 36 or group.Width,
				Divider = entry.Divider, Entry = entry,
			}
		end
		function group:_bindElement(entry, element)
			entry.Element = element
			relayoutElements()
			layout:Relayout()
		end
		group._onElementAdded = function()
			if refreshEmpty then refreshEmpty() end
		end
		group._onElementDestroyed = function(element)
			if group._destroying then return end
			for i, entry in ipairs(group._entries) do
				if entry.Element == element then
					table.remove(group._entries, i)
					break
				end
			end
			removeFrom(group._ownElements, element)
			if section then
				removeFrom(section._ownElements, element)
			end
			removeFrom(tab._elements, element)
			relayoutElements()
			layout:Relayout()
			if refreshEmpty then refreshEmpty() end
		end
		seoulInjectFactory(group)

		function group:SetHeaderAction(action)
			group.HeaderAction = action
			layoutHeaderAction()
		end
		function group:SetTitle(title)
			group.Title = tostring(title or "")
			groupTitleLabel.Text = group.Title
		end
		function group:SetIcon(value)
			group.Icon = value
			if group._headerIcon then
				group._headerIcon:Destroy()
				group._headerIcon = nil
			end
			if value then
				group._headerIcon = makeStructureIcon(
					box, value, 18, 9, 18, C.icon)
			end
			item:SetBox(box.Position.X.Offset,
				box.Position.Y.Offset, group.Width)
		end
		function group:LockAll()
			for _, element in ipairs(group._ownElements) do
				if element.Lock then
					pcall(function() element:Lock() end)
				end
			end
		end
		function group:UnlockAll()
			for _, element in ipairs(group._ownElements) do
				if element.Unlock then
					pcall(function()
						element:Unlock()
					end)
				end
			end
		end
		function group:Destroy()
			if group._destroyed then return false end
			group._destroyed = true
			group._destroying = true
			hideTooltip()
			SeoulDropdownCloseAll()
			local elements = {}
			for _, element in ipairs(group._ownElements) do
				table.insert(elements, element)
			end
			group._ownElements = {}
			group._entries = {}
			for _, element in ipairs(elements) do
				removeFrom(tab._elements, element)
				if section then
					removeFrom(section._ownElements,
						element)
				end
				if element.Destroy then
					pcall(function()
						element:Destroy()
					end)
				end
			end
			if section then
				removeFrom(section.Groups, group)
			else
				removeFrom(tab.Groups, group)
			end
			layout:Remove(item)
			box:Destroy()
			if refreshEmpty then refreshEmpty() end
			return true
		end

		if section then
			table.insert(section.Groups, group)
		else
			table.insert(tab.Groups, group)
		end
		layout:Add(item)
		if refreshEmpty then refreshEmpty() end
		return group
		end

	function window:Tab(tabConfig)
		tabConfig = tabConfig or {}
		local tab = {
			Title = tabConfig.Title or "Tab",
			Icon = tabConfig.Icon,
			Desc = tabConfig.Desc,
			Locked = tabConfig.Locked == true,
			Callback = tabConfig.Callback,
			TabGroup = tabConfig.TabGroup,
			Window = window,
			Layout = normalizeLayout(tabConfig.Layout),
			Sections = {},
			CurrentSection = nil,
			Groups = {},
			_elements = {},
			_registerChain = {},
			_directElements = 0,
			_directItems = {},
			_layout = nil,
			_destroyed = false,
			-- Internal: the CreateWindow Home page.
			-- It reuses the Tab page machinery but is
			-- not a sidebar Tab (no nav button, not in
			-- window.Tabs); the logo opens it.
			_isHome = tabConfig._HomePage == true,
		}
		-- Viewport inset 10px left/right and 10px at
		-- the bottom: the scrollbar thumb stays inside
		-- the window, clear of the right stroke and the
		-- rounded bottom corner, and sits in the 18px
		-- content margin without covering content.
		local scroll = mk("ScrollingFrame", main, {
			Position = UDim2.fromOffset(SIDE_W + 10, CONTENT_TOP),
			Size = UDim2.fromOffset(W - SIDE_W - 20,
				H - CONTENT_TOP - 10),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			CanvasSize = UDim2.fromOffset(W - SIDE_W - 20,
				H - CONTENT_TOP - 10),
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
			ClipsDescendants = true,
			Visible = false,
		})
		tab.Scroll = scroll
		tab.Page = scroll
		local emptyLabel = nil
		if tabConfig.EmptyState ~= false then
			emptyLabel = label(scroll, "This tab is empty.",
				CX, 120, CW, 20, 13, FONT, C.dim,
				Enum.TextXAlignment.Center)
		end
		local function refreshEmpty()
			if emptyLabel then
				emptyLabel.Visible = #tab.Sections == 0
					and #tab.Groups == 0
					and tab._directElements == 0
			end
		end
		tab._refreshEmpty = refreshEmpty
		-- Direct Tab content (Elements/Groups placed on
		-- the Tab itself, e.g. Battle:Tracker) sits
		-- ABOVE the Tab Section buttons and stays
		-- visible across Section switches; content
		-- placed on a Section (Farm:Tracker) sits
		-- below the buttons on that Section page only.
		-- The section bar/page therefore start below
		-- the direct content: with no direct content
		-- they keep the exact original y14 / y70, and
		-- they move down/up as direct content is
		-- added, resized (Tracker Data row changes),
		-- or destroyed, never overlapping it.
		local sectionBar = nil
		local sectionThumb = nil
		local sectionBarY, sectionPageY = 14, 70
		tab._sectionBarY = sectionBarY
		tab._sectionPageY = sectionPageY
		local function layoutTabChrome()
			local hasDirect = tab._layout
				and #tab._layout.Items > 0
			local nextBarY = hasDirect
				and tab._layout.Bottom + 14 or 14
			local nextPageY = nextBarY + 56
			if nextBarY ~= sectionBarY
				or nextPageY ~= sectionPageY then
				sectionBarY = nextBarY
				sectionPageY = nextPageY
				tab._sectionBarY = sectionBarY
				tab._sectionPageY = sectionPageY
				if sectionBar then
					sectionBar.Position =
						UDim2.fromOffset(CX, sectionBarY)
				end
				if sectionThumb then
					sectionThumb.Position = UDim2.fromOffset(
						sectionThumb.Position.X.Offset,
						sectionBarY + 44)
				end
				for _, section in ipairs(tab.Sections) do
					section.Page.Position =
						UDim2.fromOffset(0, sectionPageY)
				end
			end
			if sectionBar then
				sectionBar.Visible = #tab.Sections > 0
			end
			if sectionThumb then
				sectionThumb.Visible = #tab.Sections > 0
					and #tab.Sections * 132 - 12 > CW
			end
			tab:_refitCanvas()
		end
		tab._layoutTabChrome = layoutTabChrome
		function tab:_refitCanvas()
			local bottom = 14
			if tab._layout and #tab._layout.Items > 0 then
				bottom = tab._layout.Bottom
			elseif tab._isHome then
				-- Mandatory Home blocks end at y426.
				bottom = 426
			end
			if tab.CurrentSection then
				bottom = math.max(bottom, sectionPageY
					+ tab.CurrentSection._layout.Bottom
					+ 16)
			end
			local needed = math.max(H - CONTENT_TOP - 10,
				bottom + 16)
			scroll.CanvasSize = UDim2.fromOffset(
				W - SIDE_W - 20, needed)
		end
		-- Direct Tab content starts at y14. The Home
		-- page is fixed built-in content only and never
		-- receives Elements, so its layout stays empty.
		tab._layout = makePageLayout(scroll, 14,
			function() return tab.Layout end,
			function() layoutTabChrome() end)
		function tab:SetLayout(layoutName)
			tab.Layout = normalizeLayout(layoutName)
			tab._layout:Relayout()
		end
		-- Direct Groups/Elements on the Tab render
		-- above the Section buttons (always visible);
		-- Groups/Elements on a Section render below
		-- the buttons on that Section page only.
		function tab:Group(groupConfig)
			if tab._isHome then
				warn("[Seoul UI] Home is fixed built-in "
					.. "content; Elements cannot be added")
				return nil
			end
			return buildGroup(tab, nil, tab._layout,
				groupConfig, refreshEmpty)
		end
		function tab:_nextElement(elementConfig, height, kind)
			if tab._isHome then
				warn("[Seoul UI] Home is fixed built-in "
					.. "content; Elements cannot be added")
				return nil
			end
			return directNextElement(tab, tab._layout,
				height, kind)
		end
		function tab:_bindElement(item, element)
			directBind(tab, item, element)
			tab._layout:Relayout()
		end
		function tab:_relayoutAfterElement()
			tab._layout:Relayout()
		end
		tab._onElementAdded = function()
			tab._directElements += 1
			refreshEmpty()
		end
		tab._onElementDestroyed = function(element)
			directDestroyed(tab, tab._layout, element)
		end
		seoulInjectFactory(tab)

		-- Tab Section (Farm/Heal/Catch style): 120x40
		-- buttons in a horizontal scroll bar below any
		-- direct Tab content (y14 when there is none),
		-- each with its own page holding Groups.
		-- Same API shape as Tab.
		-- Horizontal drag/wheel for the Section bar.
		-- The bar is a ScrollingFrame nested inside
		-- the Tab's vertical scroll, and its buttons
		-- capture the press, so native scrolling
		-- never starts: drag is handled manually on
		-- the bar and every button. A press that
		-- moves horizontally scrolls and suppresses
		-- the click; a plain tap still selects.
		-- Smooth Section scrolling. Why it felt rough
		-- (worst at Paragraph, near the far end of the
		-- bar): the old handler wrote CanvasPosition on
		-- every InputChanged while the ScrollingFrame's
		-- own native scrolling/elasticity fought it,
		-- the 6px drag threshold made the first frame
		-- jump, and buttons sliding under the pointer
		-- fired hover tweens + tooltips mid-drag.
		-- Now: native scrolling is off (manual only,
		-- custom thumb below), drag updates a target
		-- that is applied once per RenderStepped frame
		-- (1:1 with the pointer, no per-event relayout),
		-- the threshold is subtracted so there is no
		-- jump, hover is suppressed while dragging, and
		-- wheel / momentum / ensure-visible glide to
		-- their target with exponential damping.
		local sectionDrag = nil
		local sectionHover = false
		local sectionScrollTarget = 0
		local sectionScrollVelocity = 0
		local sectionScrollDirty = false
		local sectionScrollGlide = false
		local function sectionMaxScroll()
			return math.max(0,
				#tab.Sections * 132 - 12 - CW)
		end
		local function clampSectionScroll(x)
			return math.clamp(x, 0, sectionMaxScroll())
		end
		local function updateSectionThumb(x)
			if not sectionThumb then return end
			local maxScroll = sectionMaxScroll()
			sectionThumb.Visible = maxScroll > 0
				and #tab.Sections > 0
			if maxScroll <= 0 then return end
			local contentW = #tab.Sections * 132 - 12
			local thumbW = math.max(36, CW * CW / contentW)
			local thumbX = CX
				+ (CW - thumbW) * (x / maxScroll)
			sectionThumb.Position = UDim2.fromOffset(
				thumbX, sectionBarY + 44)
			sectionThumb.Size = UDim2.fromOffset(thumbW, 3)
		end
		local function applySectionScroll(x)
			if not sectionBar then return end
			local clamped = clampSectionScroll(x)
			if math.abs(sectionBar.CanvasPosition.X
				- clamped) > 0.01 then
				sectionBar.CanvasPosition =
					Vector2.new(clamped, 0)
			end
			updateSectionThumb(clamped)
		end
		local function setSectionScroll(x)
			sectionScrollTarget = clampSectionScroll(x)
			sectionScrollGlide = false
			sectionScrollDirty = false
			applySectionScroll(sectionScrollTarget)
		end
		local function glideSectionScroll(x)
			sectionScrollTarget = clampSectionScroll(x)
			sectionScrollGlide = true
		end
		local function ensureSectionVisible(section)
			if not sectionBar or not section._btn then
				return
			end
			local btnX = section._btn.Position.X.Offset
			local posX = sectionScrollTarget
			if btnX < posX then
				glideSectionScroll(btnX)
			elseif btnX + 120 > posX + CW then
				glideSectionScroll(btnX + 120 - CW)
			end
		end
		local function beginSectionDrag(input)
			if input.UserInputType
				~= Enum.UserInputType.MouseButton1
				and input.UserInputType
					~= Enum.UserInputType.Touch then
				return
			end
			if sectionMaxScroll() <= 0 then return end
			tab._sectionDragMoved = false
			tab._sectionDragging = false
			sectionScrollGlide = false
			sectionScrollVelocity = 0
			sectionScrollTarget = sectionBar
				and sectionBar.CanvasPosition.X or 0
			local scale = sectionBar
				and sectionBar.AbsoluteSize.X / CW or 1
			if scale <= 0 then scale = 1 end
			sectionDrag = {
				startX = input.Position.X,
				startY = input.Position.Y,
				startCanvas = sectionScrollTarget,
				scale = scale,
				moved = false,
				locked = false,
				lastTarget = sectionScrollTarget,
				lastTime = os.clock(),
			}
		end
		local function relayoutSectionBar()
			if not sectionBar then return end
			sectionBar.Visible = #tab.Sections > 0
			for i, section in ipairs(tab.Sections) do
				section._btn.Position = UDim2.fromOffset(
					(i - 1) * 132, 0)
			end
			sectionBar.CanvasSize = UDim2.fromOffset(
				math.max(CW, #tab.Sections * 132 - 12), 40)
			setSectionScroll(sectionScrollTarget)
		end
		local function refreshSection(section)
			local on = tab.CurrentSection == section
			section.Page.Visible = on
			section._marker.Visible = on
			section._btn.BackgroundColor3 = on
				and C.hover or C.element
			section._label.TextColor3 = section.Locked
				and C.dim or (on and C.text or C.muted)
			tintIcon(section._icon, section.Icon,
				section.Locked and C.dim
					or (on and C.text or C.icon))
			section._lockIcon.Visible = section.Locked
		end
		local function selectSectionObject(section,
			fireCallback)
			if not section or section._destroyed then
				return nil
			end
			SeoulDropdownCloseAll()
			hideTooltip()
			local changed = tab.CurrentSection ~= section
			tab.CurrentSection = section
			for _, other in ipairs(tab.Sections) do
				refreshSection(other)
			end
			ensureSectionVisible(section)
			tab:_refitCanvas()
			if changed and fireCallback ~= false then
				SeoulSafeCallback(section.Callback, section)
			end
			return section
		end
		function tab:Section(sectionConfig)
			sectionConfig = sectionConfig or {}
			if not sectionBar then
				sectionBar = mk("ScrollingFrame", scroll, {
					Position = UDim2.fromOffset(CX,
						sectionBarY),
					Size = UDim2.fromOffset(CW, 48),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					CanvasSize = UDim2.fromOffset(CW, 40),
					ScrollingDirection =
						Enum.ScrollingDirection.X,
					-- Manual scrolling only: native
					-- scrolling/elasticity fighting the
					-- drag handler was the jitter. The
					-- custom thumb below auto-hides.
					ElasticBehavior =
						Enum.ElasticBehavior.Never,
					ScrollingEnabled = false,
					ScrollBarThickness = 0,
					ClipsDescendants = true,
					Active = true,
				})
				tab._sectionBar = sectionBar
				sectionThumb = frame(scroll, CX,
					sectionBarY + 44, 36, 3, C.accent, 2)
				sectionThumb.BackgroundTransparency = 0.2
				sectionThumb.Visible = false
				-- Custom thumb auto-hides with the
				-- bar: shown while the bar actually
				-- scrolls, faded ~2s after it stops.
				-- Hover alone never shows it.
				seoulAttachScrollbarThumb(sectionBar,
					sectionThumb)
				window._trackConnection(
					game:GetService("RunService")
						.RenderStepped:Connect(
						function(dt)
							if not sectionBar
								or tab._destroyed then
								return
							end
							if sectionDrag
								and sectionDrag.locked then
								-- Coalesce high-frequency
								-- InputChanged into one
								-- CanvasPosition write per
								-- frame, exactly at target.
								if sectionScrollDirty then
									sectionScrollDirty = false
									applySectionScroll(
										sectionScrollTarget)
								end
								return
							end
							if sectionScrollGlide then
								local current = sectionBar
									.CanvasPosition.X
								local diff =
									sectionScrollTarget - current
								if math.abs(diff) <= 0.5 then
									applySectionScroll(
										sectionScrollTarget)
									sectionScrollGlide = false
								else
									local alpha = 1 - math.exp(
										-math.max(dt, 0) * 14)
									applySectionScroll(
										current + diff * alpha)
								end
							end
						end))
				sectionBar.InputBegan:Connect(
					beginSectionDrag)
				local function setSectionHover(on)
					sectionHover = on
					-- While the pointer is over an
					-- overflowing bar, the wheel belongs
					-- to the bar, not the page scroll.
					-- A locked drag keeps it disabled
					-- even if the pointer leaves the bar
					-- mid-drag, so the page never fights
					-- the horizontal gesture.
					scroll.ScrollingEnabled = not (
						(on or (sectionDrag
							and sectionDrag.locked))
						and sectionMaxScroll() > 0)
				end
				tab._setSectionHover = setSectionHover
				sectionBar.MouseEnter:Connect(function()
					setSectionHover(true)
				end)
				sectionBar.MouseLeave:Connect(function()
					setSectionHover(false)
				end)
				window._trackConnection(
					UIS.InputChanged:Connect(
					function(input)
						if input.UserInputType
							== Enum.UserInputType
								.MouseWheel then
							if sectionHover
								and sectionMaxScroll() > 0 then
								-- Accumulate from the
								-- target so fast notches
								-- glide as one motion.
								glideSectionScroll(
									sectionScrollTarget
									- input.Position.Z * 48)
							end
							return
						end
						if not sectionDrag then return end
						if input.UserInputType
							~= Enum.UserInputType
								.MouseMovement
							and input.UserInputType
							~= Enum.UserInputType.Touch then
							return
						end
						local dx = input.Position.X
							- sectionDrag.startX
						local dy = input.Position.Y
							- sectionDrag.startY
						if not sectionDrag.locked then
							if math.abs(dy) > 8
								and math.abs(dy)
									> math.abs(dx) then
								-- Vertical intent: hand the
								-- gesture back to the page.
								sectionDrag = nil
								tab._sectionDragging = false
								return
							end
							if math.abs(dx) <= 4 then
								return
							end
							sectionDrag.locked = true
							sectionDrag.moved = true
							tab._sectionDragging = true
							hideTooltip()
							scroll.ScrollingEnabled = false
							sectionDrag.lastTarget =
								sectionScrollTarget
							sectionDrag.lastTime = os.clock()
						end
						-- Subtract the 4px threshold so the
						-- bar starts from rest instead of
						-- jumping on the first locked frame,
						-- then follow the pointer 1:1.
						local adjusted = dx
							- (dx > 0 and 4 or -4)
						local nextTarget = clampSectionScroll(
							sectionDrag.startCanvas
							- adjusted / sectionDrag.scale)
						local now = os.clock()
						local elapsed = now
							- sectionDrag.lastTime
						if elapsed > 0.001 then
							local instant = math.clamp(
								(nextTarget
									- sectionDrag.lastTarget)
									/ elapsed, -1600, 1600)
							sectionScrollVelocity =
								sectionScrollVelocity * 0.65
								+ instant * 0.35
							sectionDrag.lastTarget = nextTarget
							sectionDrag.lastTime = now
						end
						sectionScrollTarget = nextTarget
						sectionScrollDirty = true
					end))
				window._trackConnection(
					UIS.InputEnded:Connect(
					function(input)
						if input.UserInputType
							== Enum.UserInputType
								.MouseButton1
							or input.UserInputType
								== Enum.UserInputType.Touch then
							if sectionDrag
								and sectionDrag.moved then
								tab._sectionDragMoved = true
								-- Expire next frame so a
								-- drag ending off-button
								-- cannot eat the next
								-- real click.
								task.defer(function()
									tab._sectionDragMoved =
										false
								end)
								applySectionScroll(
									sectionScrollTarget)
								sectionScrollDirty = false
								-- Light momentum only
								-- from a fresh flick;
								-- holding still first
								-- cancels it.
								if os.clock()
									- sectionDrag.lastTime
									<= 0.08
									and math.abs(
										sectionScrollVelocity)
										> 40 then
									glideSectionScroll(
										sectionScrollTarget
										+ sectionScrollVelocity
											* 0.16)
								end
							end
							sectionDrag = nil
							tab._sectionDragging = false
							scroll.ScrollingEnabled = not (
								sectionHover
								and sectionMaxScroll() > 0)
						end
					end))
			end
			local btn = mk("TextButton", sectionBar, {
				Text = "",
				Position = UDim2.fromOffset(
					#tab.Sections * 132, 0),
				Size = UDim2.fromOffset(120, 40),
				BackgroundColor3 = C.element,
				BorderSizePixel = 0,
				AutoButtonColor = false,
			})
			corner(btn, 12)
			stroke(btn)
			local marker = frame(btn, 0, 8, 3, 24,
				C.accent, 2)
			local sectionIcon = nil
			if sectionConfig.Icon then
				sectionIcon = makeStructureIcon(btn,
					sectionConfig.Icon, 12, 8, 24, C.icon)
			end
			local sectionLabel = label(btn,
				sectionConfig.Title or "Section", 44, 0,
				54, 40, 14, FONTM, C.muted)
			sectionLabel.TextTruncate =
				Enum.TextTruncate.AtEnd
			local lockIcon = icon(btn, "lock", 102, 4, 12,
				C.dim)
			lockIcon.Visible = false
			local page = frame(scroll, 0, sectionPageY,
				W - SIDE_W - 20, 10, C.bg, 0)
			page.BackgroundTransparency = 1
			local section = {
				Title = sectionConfig.Title or "Section",
				Icon = sectionConfig.Icon,
				Desc = sectionConfig.Desc,
				Locked = sectionConfig.Locked == true,
				Callback = sectionConfig.Callback,
				Layout = normalizeLayout(
					sectionConfig.Layout),
				Tab = tab,
				Scroll = scroll,
				Page = page,
				Groups = {},
				_elements = tab._elements,
				_ownElements = {},
				_directElements = 0,
				_directItems = {},
				_layout = nil,
				_destroyed = false,
			}
			section._registerChain = { section._ownElements }
			local sectionEmpty = label(page,
				"This section is empty.", CX, 60, CW, 20,
				13, FONT, C.dim,
				Enum.TextXAlignment.Center)
			local function refreshSectionEmpty()
				sectionEmpty.Visible = #section.Groups == 0
					and section._directElements == 0
			end
			section._refreshEmpty = refreshSectionEmpty
			section._layout = makePageLayout(page, 0,
				function() return section.Layout end,
				function(bottom)
					page.Size = UDim2.fromOffset(
						W - SIDE_W - 20, bottom + 16)
					tab:_refitCanvas()
				end)
			function section:SetLayout(layoutName)
				section.Layout = normalizeLayout(layoutName)
				section._layout:Relayout()
			end
			function section:Group(groupConfig)
				return buildGroup(tab, section,
					section._layout, groupConfig,
					refreshSectionEmpty)
			end
			function section:_nextElement(elementConfig,
				height, kind)
				return directNextElement(section,
					section._layout, height, kind)
			end
			function section:_bindElement(item, element)
				directBind(section, item, element)
				section._layout:Relayout()
			end
			function section:_relayoutAfterElement()
				section._layout:Relayout()
			end
			section._onElementAdded = function()
				section._directElements += 1
				refreshSectionEmpty()
			end
			section._onElementDestroyed = function(element)
				directDestroyed(section, section._layout,
					element)
			end
			seoulInjectFactory(section)
			function section:Select()
				return selectSectionObject(section)
			end
			function section:SetTitle(title)
				section.Title = tostring(title or "")
				sectionLabel.Text = section.Title
			end
			function section:SetIcon(value)
				section.Icon = value
				if section._icon then
					section._icon:Destroy()
					section._icon = nil
				end
				if value then
					section._icon = makeStructureIcon(
						btn, value, 12, 8, 24, C.icon)
				end
				refreshSection(section)
			end
			function section:SetDesc(desc)
				section.Desc = desc
			end
			function section:SetLocked(locked)
				section.Locked = locked == true
				refreshSection(section)
			end
			function section:Lock()
				section:SetLocked(true)
			end
			function section:Unlock()
				section:SetLocked(false)
			end
			function section:LockAll()
				for _, element in ipairs(
					section._ownElements) do
					if element.Lock then
						pcall(function()
							element:Lock()
						end)
					end
				end
			end
			function section:UnlockAll()
				for _, element in ipairs(
					section._ownElements) do
					if element.Unlock then
						pcall(function()
							element:Unlock()
						end)
					end
				end
			end
			function section:Destroy()
				if section._destroyed then return false end
				section._destroyed = true
				hideTooltip()
				SeoulDropdownCloseAll()
				local groups = {}
				for _, group in ipairs(section.Groups) do
					table.insert(groups, group)
				end
				for _, group in ipairs(groups) do
					group:Destroy()
				end
				local direct = {}
				for element in pairs(section._directItems) do
					table.insert(direct, element)
				end
				for _, element in ipairs(direct) do
					if element.Destroy then
						pcall(function()
							element:Destroy()
						end)
					end
				end
				local index = nil
				for i, other in ipairs(tab.Sections) do
					if other == section then
						index = i
						table.remove(tab.Sections, i)
						break
					end
				end
				local wasCurrent =
					tab.CurrentSection == section
				btn:Destroy()
				page:Destroy()
				relayoutSectionBar()
				layoutTabChrome()
				if wasCurrent then
					tab.CurrentSection = nil
					local neighbor = tab.Sections[
						math.min(index or 1,
							#tab.Sections)]
					if neighbor then
						selectSectionObject(neighbor)
					end
				end
				tab:_refitCanvas()
				refreshEmpty()
				return true
			end
			section._btn = btn
			section._marker = marker
			section._icon = sectionIcon
			section._label = sectionLabel
			section._lockIcon = lockIcon
			btn.InputBegan:Connect(beginSectionDrag)
			btn.MouseEnter:Connect(function()
				if tab._setSectionHover then
					tab._setSectionHover(true)
				end
			end)
			btn.MouseButton1Click:Connect(function()
				if tab._sectionDragMoved then
					tab._sectionDragMoved = false
					return
				end
				if section.Locked then
					notify("Section \"" .. section.Title
						.. "\" is locked.")
					return
				end
				selectSectionObject(section)
			end)
			seoulHover(btn, function()
				-- Buttons sliding under the pointer
				-- mid-drag must not fire hover tweens
				-- or tooltips; that was part of the
				-- rough feel near the bar's far end.
				if tab._sectionDragging then return end
				showTooltip(section.Desc, btn, true)
				if tab.CurrentSection ~= section
					and not section.Locked then
					TweenService:Create(btn,
						TweenInfo.new(0.15),
						{ BackgroundColor3 =
							C.hover }):Play()
					TweenService:Create(sectionLabel,
						TweenInfo.new(0.15),
						{ TextColor3 = C.textSoft }):Play()
					if not iconIsAsset(section.Icon) then
						seoulTweenIconColor(section._icon,
							C.textSoft)
					end
				end
			end, function()
				hideTooltip()
				if tab._sectionDragging then return end
				if tab.CurrentSection ~= section then
					TweenService:Create(btn,
						TweenInfo.new(0.15),
						{ BackgroundColor3 =
							C.element }):Play()
					refreshSection(section)
				end
			end)
			table.insert(tab.Sections, section)
			relayoutSectionBar()
			layoutTabChrome()
			refreshSectionEmpty()
			refreshEmpty()
			if #tab.Sections == 1 then
				-- First Section opens automatically;
				-- create never fires Callback.
				selectSectionObject(section, false)
			else
				refreshSection(section)
			end
			return section
		end

		-- Sidebar button: 74x58 in the 92px sidebar
		-- (8px from the left edge, 10px from the right
		-- so the scroll thumb stays clear), large 16px
		-- radius, icon 24 above a centered 13px label.
		-- The active tab is a filled panel with the
		-- blue marker just outside its left edge; an
		-- inactive tab is fully transparent with no
		-- visible box, only muted icon and label.
		local active = window.CurrentTab == nil
		-- The Home page has no sidebar button at all:
		-- it is opened from the logo, so it takes no
		-- nav space and the first real Tab starts at
		-- the top of the tab area. While Home is the
		-- current page, CurrentTab is the Home page,
		-- so the first Tab created is inactive; with
		-- Home = false the first Tab is active/shown.
		local b, navStroke, indicator, navIcon
		local navLabel, lockIcon, navItem
		if not tab._isHome then
			b = mk("TextButton", navScroll, {
				Text = "",
				Position = UDim2.fromOffset(6, 2),
				Size = UDim2.fromOffset(SIDE_W - 18, 58),
				BackgroundColor3 = C.hover,
				BackgroundTransparency = active and 0 or 1,
				BorderSizePixel = 0,
				AutoButtonColor = false,
			})
			corner(b, 16)
			gradient(b, C.hover,
				C.element, 90)
			navStroke = stroke(b, C.border, 1)
			navStroke.Transparency = active and 0.45 or 1
			indicator = frame(b, -5, 16, 3, 26,
				C.accent, 2)
			indicator.Visible = active
			navIcon = makeStructureIcon(b,
				tab.Icon or "layout-grid",
				(SIDE_W - 18 - 24) / 2, 7, 24,
				active and C.text or C.icon)
			navLabel = label(b, tab.Title, 2, 34, SIDE_W - 22, 18,
				13, FONTM, active and C.text or C.muted,
				Enum.TextXAlignment.Center)
			navLabel.TextTruncate = Enum.TextTruncate.AtEnd
			lockIcon = icon(b, "lock", SIDE_W - 34, 5, 12,
				C.dim)
			lockIcon.Visible = tab.Locked
			tab._navBtn, tab._navIcon = b, navIcon
			tab._navLabel, tab._navIndicator = navLabel, indicator
			tab._navStroke = navStroke
			tab._lockIcon = lockIcon
			tab._navHovered = false
			seoulHover(b, function()
				tab._navHovered = true
				showTooltip(tab.Desc, b, false)
				if not tab.Locked
					and window.CurrentTab ~= tab then
					TweenService:Create(b, TweenInfo.new(0.15),
						{ BackgroundTransparency = 0.45 }):Play()
					TweenService:Create(navStroke,
						TweenInfo.new(0.15),
						{ Transparency = 0.35 }):Play()
					TweenService:Create(navLabel,
						TweenInfo.new(0.15),
						{ TextColor3 = C.textSoft }):Play()
					if not iconIsAsset(tab.Icon) then
						seoulTweenIconColor(tab._navIcon,
							C.textSoft)
					end
				end
			end, function()
				tab._navHovered = false
				hideTooltip()
				if window.CurrentTab ~= tab then
					TweenService:Create(b, TweenInfo.new(0.15),
						{ BackgroundTransparency = 1 }):Play()
					TweenService:Create(navStroke,
						TweenInfo.new(0.15),
						{ Transparency = 1 }):Play()
					tab:_refreshNav(false)
				end
			end)
			b.MouseButton1Click:Connect(function()
				if tab.Locked then
					notify("Tab \"" .. tab.Title
						.. "\" is locked.")
					return
				end
				selectTabObject(tab)
			end)
			navItem = {
				Root = b, X = 6, Step = 61,
				TabGroup = tab.TabGroup,
			}
			tab._navItem = navItem
			table.insert(navItems, navItem)
			if tab.TabGroup then
				table.insert(tab.TabGroup.Tabs, tab)
			end
			table.insert(window.Tabs, tab)
		end
		function tab:_refreshNav(on)
			if not b then return end
			b.BackgroundTransparency = on and 0
				or ((tab._navHovered and not tab.Locked)
					and 0.45 or 1)
			indicator.Visible = on
			navStroke.Transparency = on and 0.45 or 1
			navLabel.TextColor3 = tab.Locked and C.dim
				or (on and C.text or C.muted)
			tintIcon(tab._navIcon, tab.Icon,
				tab.Locked and C.dim
					or (on and C.text or C.icon))
			lockIcon.Visible = tab.Locked
		end
		relayoutNav()
		refreshEmpty()
		if active then
			window.CurrentTab = tab
			scroll.Visible = true
			tab:_refreshNav(true)
		else
			tab:_refreshNav(false)
		end

		function tab:Select()
			return selectTabObject(tab)
		end
		function tab:SetTitle(title)
			tab.Title = tostring(title or "")
			if navLabel then
				navLabel.Text = tab.Title
			end
		end
		function tab:SetIcon(value)
			tab.Icon = value
			if not b then return end
			if tab._navIcon then
				tab._navIcon:Destroy()
			end
			tab._navIcon = makeStructureIcon(b,
				value or "layout-grid",
				(SIDE_W - 18 - 24) / 2, 7, 24, C.icon)
			tab:_refreshNav(window.CurrentTab == tab)
		end
		function tab:SetDesc(desc)
			tab.Desc = desc
		end
		function tab:SetLocked(locked)
			tab.Locked = locked == true
			tab:_refreshNav(window.CurrentTab == tab)
		end
		function tab:Lock() tab:SetLocked(true) end
		function tab:Unlock() tab:SetLocked(false) end
		-- LockAll/UnlockAll touch only factory Elements of
		-- this tab; Home and Settings Elements are built
		-- directly and never register here.
		function tab:LockAll()
			for _, element in ipairs(tab._elements) do
				if element.Lock then
					pcall(function() element:Lock() end)
				end
			end
		end
		function tab:UnlockAll()
			for _, element in ipairs(tab._elements) do
				if element.Unlock then
					pcall(function()
						element:Unlock()
					end)
				end
			end
		end
		function tab:Destroy()
			if tab._isHome or window.HomeTab == tab then
				warn("[Seoul UI] Home page cannot "
					.. "be destroyed")
				return false
			end
			if tab._destroyed then return false end
			tab._destroyed = true
			hideTooltip()
			SeoulDropdownCloseAll()
			local elements = {}
			for _, element in ipairs(tab._elements) do
				table.insert(elements, element)
			end
			tab._elements = {}
			for _, element in ipairs(elements) do
				SeoulUnregisterFlag(element)
				if element.Destroy then
					pcall(function()
						element:Destroy()
					end)
				end
			end
			local index = nil
			for i, other in ipairs(window.Tabs) do
				if other == tab then
					index = i
					table.remove(window.Tabs, i)
					break
				end
			end
			removeFrom(navItems, navItem)
			if tab.TabGroup then
				removeFrom(tab.TabGroup.Tabs, tab)
			end
			local wasCurrent = window.CurrentTab == tab
			b:Destroy()
			scroll:Destroy()
			relayoutNav()
			if wasCurrent then
				window.CurrentTab = nil
				local neighbor = window.Tabs[
					math.min(index or 1, #window.Tabs)]
					or window.HomeTab
				if neighbor and not neighbor._destroyed then
					selectTabObject(neighbor)
				else
					setNavActive(nil)
				end
			end
			return true
		end
		return tab
	end

	-- Default Home page -------------------------------------
	-- Built automatically by CreateWindow and opened
	-- from the sidebar logo (or Window:SelectHome());
	-- it is not a sidebar Tab and takes no nav space.
	-- Mandatory blocks, in order: HomeProfile, Session
	-- Stats, Game Information, Executor, Join the community.
	-- Home is fixed built-in content only: script makers
	-- cannot add Elements to it. With Home = false none
	-- of this is built and the logo is inert; the first
	-- Tab created is shown instead.
	local homeRefs = {}
	if config.Home ~= false then
		local home = window:Tab({ Title = "Home",
			Icon = "layout-grid", EmptyState = false,
			_HomePage = true })
		window.HomeTab = home
		if window._refreshLogoHomeState then
			window._refreshLogoHomeState()
		end
		local scroll = home.Scroll
		local hideState = { hideName = false, hideAvatar = false }
		local statValues = {}
		homeRefs.statValues = statValues

		-- Home geometry fits the default viewport exactly
		-- (442px tall at 920x518) so Join the community
		-- is visible without scrolling: top margin 12,
		-- panels 94 + 54 + 138 + 48 + 48, gaps 8, content
		-- bottom 426, canvas 442 = viewport height.
		local welcome = frame(scroll, CX, 12, CW, 94,
			C.deep, 18)
		gradient(welcome, C.welcomeTop,
			C.welcomeMid, 25, C.welcomeBottom)
		stroke(welcome, C.outlineBright, 1, 0.05)
		local bigAvatar = seoulAvatar(welcome, 18, 21, 52,
			config.Logo)
		label(welcome, "Welcome back,", 86, 20, 200, 18, 13, FONT,
			C.subtitle)
		local playerName = label(welcome, seoulPlayerName(config),
			86, 40,
			240, 28, 22, FONTB, C.text)
		local badge = frame(welcome, CW - 104, 12, 86, 34,
			C.element, 17)
		stroke(badge, C.outlineBright, 1, 0.05)
		icon(badge, "sparkles", 13, 9, 16, C.accent)
		local badgeLabel = label(badge, config.GameTag
			or (window._gameInfo.Name
				and seoulGameAbbreviation(
					window._gameInfo.Name))
			or "-", 35, 0,
			44, 34, 15, FONTB, C.text)
		homeRefs.badgeLabel = badgeLabel
		homeRefs.playerName = playerName

		local function applyHideState()
			local shown = hideState.hideName and window.Title
				or seoulPlayerName(config)
			playerName.Text = shown
			sideName.Text = shown
			bigAvatar.setLogo(hideState.hideAvatar)
			sideAvatar.setLogo(hideState.hideAvatar)
		end
		window._applyHideState = applyHideState
		-- Hide Name / Profile: separate icon-only compact
		-- toggles (eye-off / user, no text), each on its
		-- own 88x32 background, no shared capsule. Right
		-- edge aligns with the badge (18px padding), 8px
		-- between them; hit areas expand to 96x40.
		local hideNameBg = frame(welcome, CW - 202, 54, 88, 32,
			C.element, 12)
		stroke(hideNameBg)
		local hideProfileBg = frame(welcome, CW - 106, 54, 88, 32,
			C.element, 12)
		stroke(hideProfileBg)
		SeoulToggle({
			Parent = hideNameBg, Compact = true,
			IconOnly = true,
			Position = UDim2.fromOffset(0, 0),
			Title = "Name", Icon = "eye-off",
			Value = false, Flag = "HideName",
			Callback = function(on)
				hideState.hideName = on
				applyHideState()
			end,
		})
		SeoulToggle({
			Parent = hideProfileBg, Compact = true,
			IconOnly = true,
			Position = UDim2.fromOffset(0, 0),
			Title = "Profile", Icon = "user",
			Value = false, Flag = "HideAvatar",
			Callback = function(on)
				hideState.hideAvatar = on
				applyHideState()
			end,
		})

		-- Session Stats
		local statsPanel = frame(scroll, CX, 114, CW, 54, C.panel, 16)
		gradient(statsPanel, C.panelTop,
			C.panel, 90)
		stroke(statsPanel)
		local stats = {
			{ "Players", #Players:GetPlayers()
				.. "/" .. Players.MaxPlayers, "users" },
			{ "Friends", "-", "user-check" },
			{ "Active", "0", "zap" },
			{ "Session", "0s", "clock" },
			{ "FPS", "-", "gauge" },
			{ "Ping", "-", "wifi" },
		}
		local colW = CW / 6
		for i, s in ipairs(stats) do
			local x = (i - 1) * colW
			if i > 1 then
				local div = frame(statsPanel, x, 10, 1, 34,
					C.border, 0)
				div.BackgroundTransparency = 0.15
			end
			icon(statsPanel, s[3], x + 18, 9, 15, C.accent)
			label(statsPanel, s[1], x + 38, 8, colW - 52, 18, 13,
				FONTM, C.muted)
			statValues[s[1]] = label(statsPanel, s[2], x + 18, 27,
				colW - 36, 22, 18, FONTB, Color3.new(1, 1, 1))
		end

		-- Game Information. Action grid geometry (HCI):
		-- 2 equal columns, 34px rows, 6px gaps both ways,
		-- 12px top/bottom padding, 18px side padding;
		-- panel height fits the grid exactly:
		-- 12 + 3*34 + 2*6 + 12 = 138.
		local gamePanel = frame(scroll, CX, 176, CW, 138, C.panel, 16)
		gradient(gamePanel, C.panelTop,
			C.panel, 90)
		stroke(gamePanel)
		local thumb = frame(gamePanel, 18, 14, 64, 64,
			Color3.fromRGB(143, 45, 124), 12)
		gradient(thumb, Color3.fromRGB(59, 29, 110),
			Color3.fromRGB(255, 138, 61), 90)
		local gameIcon = mk("ImageLabel", thumb, {
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.fromOffset(64, 64),
			BackgroundTransparency = 1,
			Image = "rbxthumb://type=GameIcon&id=" .. game.GameId
				.. "&w=150&h=150",
			ScaleType = Enum.ScaleType.Crop,
		})
		corner(gameIcon, 12)
		-- Info column ends 18px before the grid (grid x =
		-- CW - 18 - 296), so text never touches a button.
		local infoW = CW - 18 - 296 - 18 - 96
		local gameTitle = label(gamePanel,
			window._gameInfo.Name or "Unknown game", 96, 16,
			infoW, 26, 20, FONTB, C.text)
		local gameCreator = label(gamePanel,
			window._gameInfo.Creator
				and ("by " .. window._gameInfo.Creator)
				or "by unknown", 96, 44, infoW,
			18, 13, FONT, C.muted)
		label(gamePanel, "Job:  " .. (game.JobId ~= ""
			and string.sub(game.JobId, 1, 8) .. "..."
				.. string.sub(game.JobId, -4) or "-"),
			96, 64, infoW, 18, 13, FONT, C.muted)
		label(gamePanel, "Place:  " .. tostring(game.PlaceId), 18, 88,
			300, 18, 13, FONT, C.muted)
		label(gamePanel, "Universe:  " .. tostring(game.GameId), 18,
			108, 300, 18, 13, FONT, C.muted)
		-- Server region: game.ServerRegion is filled
		-- only on the server (empty in client scripts),
		-- so this shows the real code when Roblox
		-- exposes it and an honest dash when it does
		-- not. Never guessed from ping or IP lookups.
		local regionCode = ""
		pcall(function()
			regionCode = tostring(game.ServerRegion or "")
		end)
		label(gamePanel, "Region:  "
			.. (regionCode ~= "" and regionCode or "-"),
			330, 108, 140, 18, 13, FONT, C.muted)
		homeRefs.gameTitle = gameTitle
		homeRefs.gameCreator = gameCreator

		local rootPlaceId = game.PlaceId
		homeRefs.setRootPlaceId = function(id) rootPlaceId = id end
		local function fetchServers()
			local url = "https://games.roblox.com/v1/games/"
				.. rootPlaceId
				.. "/servers/Public?sortOrder=Asc&limit=100"
			local ok, body = pcall(function()
				return game:HttpGet(url)
			end)
			if not ok or typeof(body) ~= "string" then
				ok, body = pcall(function()
					return HttpService:GetAsync(url)
				end)
			end
			if not ok or typeof(body) ~= "string" then return nil end
			local okJson, data = pcall(function()
				return HttpService:JSONDecode(body)
			end)
			if not okJson or typeof(data) ~= "table"
				or typeof(data.data) ~= "table" then
				return nil
			end
			return data.data
		end
		local function hopServer(lowest)
			task.spawn(function()
				local servers = fetchServers()
				if not servers then
					notify("Could not load the server list.")
					return
				end
				local candidates = {}
				for _, s in ipairs(servers) do
					if s.id ~= game.JobId
						and (s.playing or 0) < (s.maxPlayers or 0) then
						table.insert(candidates, s)
					end
				end
				if #candidates == 0 then
					notify("No other server is available.")
					return
				end
				local target
				if lowest then
					table.sort(candidates, function(a, b)
						return (a.playing or 0) < (b.playing or 0)
					end)
					target = candidates[1]
				else
					target = candidates[math.random(1, #candidates)]
				end
				pcall(function()
					TeleportService:TeleportToPlaceInstance(
						rootPlaceId, target.id, player)
				end)
			end)
		end
		local homeActions = {
			{ "Rejoin", function()
				pcall(function()
					if rootPlaceId ~= game.PlaceId then
						TeleportService:Teleport(rootPlaceId, player)
					elseif game.JobId ~= "" then
						TeleportService:TeleportToPlaceInstance(
							game.PlaceId, game.JobId, player)
					end
				end)
			end },
			{ "Server Hop", function() hopServer(false) end },
			{ "Copy Job ID", function()
				notify(seoulCopyText(game.JobId)
					and "Job ID copied."
					or "Could not copy Job ID.")
			end },
			{ "Copy Place ID", function()
				notify(seoulCopyText(tostring(game.PlaceId))
					and "Place ID copied."
					or "Could not copy Place ID.")
			end },
			{ "Copy Universe", function()
				notify(seoulCopyText(tostring(game.GameId))
					and "Universe ID copied."
					or "Could not copy Universe ID.")
			end },
			{ "Join Lowest Server", function() hopServer(true) end },
		}
		-- Grid: 296 wide = 144 + 8 + 144, right padding
		-- 18, top padding 12, rows 34 with 6px gaps.
		-- All six buttons share one identical style
		-- (base/hover/stroke/text); no primary/secondary
		-- tiers, so the grid reads as one even block and
		-- only the hovered button lifts.
		for i, a in ipairs(homeActions) do
			local col = (i - 1) % 2
			local row = math.floor((i - 1) / 2)
			local b = button(gamePanel, a[1],
				CW - 18 - 296 + col * (144 + 8),
				12 + row * (34 + 6), 144, 34, 13)
			b.TextXAlignment = Enum.TextXAlignment.Center
			b.BackgroundColor3 = C.panel2
			b:SetAttribute("SeoulBaseColor", seoulHex(C.element))
			b:SetAttribute("SeoulHoverColor", seoulHex(C.hover))
			b.TextColor3 = C.text
			local edge = b:FindFirstChildOfClass("UIStroke")
			if edge then
				edge.Color = C.outlineBright
				edge.Transparency = 0.05
			end
			b.MouseButton1Click:Connect(a[2])
		end

		-- Executor (auto-detected)
		local pot = frame(scroll, CX, 322, CW, 48, C.panel, 16)
		gradient(pot, C.panelTop,
			C.panel, 90)
		stroke(pot)
		local potChip = frame(pot, 16, 9, 30, 30,
			C.element, 12)
		stroke(potChip)
		icon(pot, "shield-check", 21, 14, 20, C.icon)
		local executorName = seoulDetectExecutor()
		label(pot, executorName or "Executor", 58, 6, 300, 20, 15,
			FONTB, C.text)
		label(pot, executorName
			and ("Executor detected: " .. executorName)
			or "Executor not detected", 58, 25, 460, 18, 13, FONT,
			C.muted)

		-- Join the community
		local com = frame(scroll, CX, 378, CW, 48, C.panel, 16)
		gradient(com, C.panelTop,
			C.panel, 90)
		stroke(com)
		local comChip = frame(com, 16, 9, 30, 30,
			C.element, 12)
		stroke(comChip)
		icon(com, "messages-square", 21, 14, 20,
			C.icon)
		label(com, "Join the community", 58, 6, 260, 20, 15, FONTB,
			C.text)
		label(com, config.Discord or "", 58, 25, 260, 18, 13, FONT,
			C.muted)
		local copyInvite = button(com, "Copy Invite", CW - 122, 9,
			104, 30, 13)
		copyInvite.MouseButton1Click:Connect(function()
			notify(seoulCopyText(config.Discord or "")
				and "Discord invite copied."
				or "Could not copy Discord invite.")
		end)

		home:_refitCanvas()

		-- Live Session Stats updates. Session counts from
		-- the CreateWindow timestamp (no wait drift) and
		-- every value is written immediately, then 4x a
		-- second. Ping/FPS read "-" until a real sample
		-- exists -- never a fake 0ms / 60.
		local fpsValue: number? = nil
		local RunService = game:GetService("RunService")
		local renderConnection
		renderConnection = RunService.RenderStepped
			:Connect(function(dt)
				if window._destroyed or not gui.Parent then
					renderConnection:Disconnect()
					return
				end
				if dt > 0 then
					local instant = 1 / dt
					fpsValue = fpsValue
						and (fpsValue * 0.95
							+ instant * 0.05)
						or instant
				end
			end)
		local function updateHomeStats()
			if window._destroyed or not gui.Parent then
				return false
			end
			local secs = math.floor(math.max(0,
				os.clock() - (window._createdAt
					or os.clock())))
			if secs < 60 then
				statValues.Session.Text = secs .. "s"
			elseif secs < 3600 then
				statValues.Session.Text =
					math.floor(secs / 60) .. "m "
						.. (secs % 60) .. "s"
			else
				statValues.Session.Text =
					math.floor(secs / 3600) .. "h "
						.. math.floor((secs % 3600) / 60)
						.. "m"
			end
			statValues.FPS.Text = fpsValue
				and tostring(math.floor(fpsValue + 0.5))
				or "-"
			local pingValue: number? = nil
			pcall(function()
				pingValue = game:GetService("Stats").Network
					.ServerStatsItem["Data Ping"]:GetValue()
			end)
			statValues.Ping.Text = (pingValue
				and pingValue > 0)
				and (tostring(math.floor(pingValue + 0.5))
					.. "ms")
				or "-"
			statValues.Players.Text = #Players:GetPlayers()
				.. "/" .. Players.MaxPlayers
			-- Active = flagged toggles currently on;
			-- Hide Name/Profile and Settings never count.
			local activeCount = 0
			for flag, element in pairs(SeoulFlagRegistry) do
				if element.Type == "Toggle" and element.Value
					and flag ~= "HideName"
					and flag ~= "HideAvatar"
					and string.sub(flag, 1, 8) ~= "Settings" then
					activeCount += 1
				end
			end
			statValues.Active.Text = tostring(activeCount)
			return true
		end
		task.spawn(function()
			while updateHomeStats() do
				task.wait(0.25)
			end
		end)
		task.spawn(function()
			while gui.Parent and not window._destroyed do
				local count = 0
				for _, other in ipairs(Players:GetPlayers()) do
					if other ~= player then
						local okFriend, isFriend = pcall(
							function()
								return player
									:IsFriendsWithAsync(
										other.UserId)
							end)
						if okFriend and isFriend then
							count += 1
						end
					end
				end
				if gui.Parent and not window._destroyed then
					statValues.Friends.Text = tostring(count)
				end
				task.wait(30)
			end
		end)
	end
	window._homeRefs = homeRefs

	-- Settings + confirm dialog ---------------------------
	-- Gear opens the Settings panel. Box order is the
	-- agreed one: Config, Game Optimized, then General.
	-- Anti-AFK stays always on with no toggle (Seoul Hub
	-- behaviour); the theme is not changed here.
	local RunService = game:GetService("RunService")
	local Lighting = game:GetService("Lighting")
	local GuiService = game:GetService("GuiService")
	local settingsState = {
		autoSave = true, autoLoad = true,
		activeConfig = nil,
		blackScreen = false, screenColor = "Black",
		fpsCap = 240,
		performance = false,
		autoExecute = false, autoHide = false,
		autoRejoin = false,
		uiScale = 100,
		clickSound = clickCfg.Enabled,
		clickVolume = math.floor(clickCfg.Volume * 100 + 0.5),
		confirmClose = window.ConfirmClose,
	}
	local settingsElements = {}
	local settingsConnections = {}
	local function trackConnection(connection)
		table.insert(settingsConnections, connection)
		return connection
	end
	-- Anti-AFK is always on, with no toggle: on idle, a
	-- brief virtual right-click resets the AFK timer
	-- without moving or jumping the character.
	pcall(function()
		local virtualUser = game:GetService("VirtualUser")
		trackConnection(player.Idled:Connect(function()
			pcall(function()
				virtualUser:CaptureController()
				virtualUser:ClickButton2(Vector2.new(0, 0))
			end)
		end))
	end)

	-- Popup (UI category, not an Element): the general
	-- modal behind Close / Delete / Reset confirmations.
	-- Dimmed window, centered card, icon + title, wrapped
	-- content, up to 3 buttons. Fully modal: tapping
	-- outside, the header X, or Escape never closes it;
	-- the user must pick a button. Popups queue: calling
	-- Popup while one is showing lines the next one up
	-- behind it instead of stacking or dropping it. On
	-- pick, the popup closes first, then the button
	-- Callback runs through SafeCallback (pcall), then
	-- the next queued popup shows -- so a Callback may
	-- safely open another Popup or Destroy the window,
	-- and a Callback error never leaves a stuck modal.
	-- Destroy clears the queue without firing Callbacks.
	-- Minimizing keeps the popup waiting inside the
	-- hidden Window; it is still there on Show.
	local showConfirm
	do
		local popupDim = frame(main, 0, 0, W, H,
			Color3.fromHex("#04070F"), 18)
		popupDim.BackgroundTransparency = 0.45
		popupDim.ZIndex = 70
		popupDim.Visible = false
		-- Backdrop absorbs every tap (modal), never closes.
		local popupBlocker = mk("TextButton", popupDim, {
			Text = "", Position = UDim2.fromOffset(0, 0),
			Size = UDim2.fromOffset(W, H),
			BackgroundTransparency = 1,
			AutoButtonColor = false, ZIndex = 70,
		})
		popupBlocker.Active = true
		popupBlocker.MouseButton1Click:Connect(function() end)

		local popupQueue = {}
		local popupCurrent = nil
		local popupCard = nil

		local function textLines(text, width, charW)
			local chars = math.max(8,
				math.floor(width / charW))
			local lines = 0
			for part in string.gmatch(
				tostring(text) .. "\n", "(.-)\n") do
				lines += math.max(1,
					math.ceil(#part / chars))
			end
			return math.max(1, lines)
		end

		local variantStyle = {
			Primary = function()
				return C.accent, C.tagTop,
					C.accentBright, C.text
			end,
			Secondary = function()
				return C.button, C.hover,
					C.outlineBright, C.text
			end,
			Tertiary = function()
				return C.deep, C.element,
					C.border, C.textSoft
			end,
			-- Semantic red: never follows the theme.
			Destructive = function()
				return Color3.fromHex("#7A2E3A"),
					SEOUL_CLOSE_HOVER_COLOR,
					Color3.fromHex("#C45A6E"), C.text
			end,
		}

		local showNextPopup
		local function closeCurrentPopup()
			popupCurrent = nil
			popupDim.Visible = false
			if popupCard then
				popupCard:Destroy()
				popupCard = nil
			end
		end

		local function renderPopup(entry)
			seoulSetHoverBlocked(true)
			local popupConfig = entry.Config
			local cardW = math.min(380, W - 32)
			local innerW = cardW - 48
			local hasIcon = popupConfig.Icon ~= nil
			local titleText = tostring(
				popupConfig.Title or "Popup")
			local contentText = tostring(
				popupConfig.Content or "")
			local titleW = innerW - (hasIcon and 32 or 0)
			local titleH = textLines(
				titleText, titleW, 9) * 22
			local contentLines = textLines(
				contentText, innerW, 6.5)
			local contentH = contentText == "" and 0
				or contentLines * 18
			-- Card never exceeds the Window: long content
			-- scrolls inside instead of overflowing.
			local maxContentH = math.max(54,
				H - 32 - 24 - titleH - 12 - 14 - 38 - 22)
			local scrolls = contentH > maxContentH
			local shownContentH = math.min(
				contentH, maxContentH)
			local cardH = 24 + titleH
				+ (contentH > 0 and 12 + shownContentH or 0)
				+ 14 + 38 + 22
			local card = frame(popupDim,
				(W - cardW) / 2, (H - cardH) / 2,
				cardW, cardH, C.panel, 16)
			card.ZIndex = 71
			gradient(card, C.panelTop, C.panel, 90)
			stroke(card, C.accent2)
			popupCard = card
			-- Clicks on the card itself do not close either.
			local cardBlocker = mk("TextButton", card, {
				Text = "",
				Position = UDim2.fromOffset(0, 0),
				Size = UDim2.fromOffset(cardW, cardH),
				BackgroundTransparency = 1,
				AutoButtonColor = false, ZIndex = 71,
			})
			cardBlocker.MouseButton1Click:Connect(
				function() end)
			if hasIcon then
				-- IconThemed tints a Lucide glyph with the
				-- accent; asset icons are never tinted.
				local popupIcon = makeStructureIcon(card,
					popupConfig.Icon, 24, 24, 22,
					popupConfig.IconThemed
						and C.accentBright or C.icon)
				popupIcon.ZIndex = 72
			end
			local popupTitleLabel = label(card, titleText,
				hasIcon and 56 or 24, 22, titleW, titleH,
				17, FONTB, C.text,
				hasIcon and Enum.TextXAlignment.Left
					or Enum.TextXAlignment.Center)
			popupTitleLabel.TextWrapped = true
			popupTitleLabel.TextYAlignment =
				Enum.TextYAlignment.Top
			popupTitleLabel.ZIndex = 72
			if contentH > 0 then
				local contentY = 22 + titleH + 12
				local contentParent = card
				local contentX, contentW = 24, innerW
				local contentLabelH = contentH
				if scrolls then
					local scroll = mk("ScrollingFrame",
						card, {
							Position = UDim2.fromOffset(
								24, contentY),
							Size = UDim2.fromOffset(
								innerW, shownContentH),
							BackgroundTransparency = 1,
							BorderSizePixel = 0,
							CanvasSize = UDim2.fromOffset(
								innerW - 8, contentH),
							ZIndex = 72,
						})
					contentParent = scroll
					contentX, contentW = 0, innerW - 8
					contentY = 0
				end
				local contentLabel = label(contentParent,
					contentText, contentX, contentY,
					contentW, contentLabelH, 13, FONT,
					C.muted,
					hasIcon and Enum.TextXAlignment.Left
						or Enum.TextXAlignment.Center)
				contentLabel.TextWrapped = true
				contentLabel.TextYAlignment =
					Enum.TextYAlignment.Top
				contentLabel.ZIndex = 72
			end
			local buttons = entry.Buttons
			local gap = 8
			local btnW = math.floor(
				(innerW - gap * (#buttons - 1))
				/ #buttons)
			local btnY = cardH - 22 - 38
			for i, btnConfig in ipairs(buttons) do
				local style = variantStyle[
					btnConfig.Variant] or variantStyle.Secondary
				local base, hover, edge, textColor =
					style()
				local btn = button(card, "",
					24 + (i - 1) * (btnW + gap), btnY,
					btnW, 38, 13)
				btn.ZIndex = 72
				btn:SetAttribute("SeoulHoverExempt", true)
				btn.BackgroundColor3 = base
				btn:SetAttribute("SeoulBaseColor",
					seoulHex(base))
				local closeLike = btnConfig.Icon == "x"
					or seoulIsCloseTitle(btnConfig.Title)
				if closeLike then
					-- Close/Cancel inside a Popup: red
					-- hover only; resting border and
					-- background stay the variant's.
					hover = SEOUL_CLOSE_HOVER_COLOR
				end
				btn:SetAttribute("SeoulHoverColor",
					seoulHex(hover))
				local btnStroke = btn:FindFirstChildOfClass(
					"UIStroke")
				if btnStroke then
					btnStroke.Color = edge
					btnStroke.Transparency = 0
				end
				btn:SetAttribute("SeoulHoverStrokeColor",
					seoulHex(edge))
				if closeLike then
					seoulCloseTextButtonHover(btn)
				end
				local btnTitle = tostring(
					btnConfig.Title or "OK")
				local hasBtnIcon = btnConfig.Icon ~= nil
				local textW = math.min(
					btnW - (hasBtnIcon and 30 or 12),
					math.ceil(#btnTitle * 7.5))
				local groupW = textW
					+ (hasBtnIcon and 22 or 0)
				local groupX = math.max(6,
					math.floor((btnW - groupW) / 2))
				if hasBtnIcon then
					local btnIcon = makeStructureIcon(btn,
						btnConfig.Icon, groupX, 11, 16,
						textColor)
					btnIcon.ZIndex = 73
				end
				local btnLabel = label(btn, btnTitle,
					groupX + (hasBtnIcon and 22 or 0), 0,
					textW, 38, 13, FONTM, textColor,
					Enum.TextXAlignment.Center)
				btnLabel.TextTruncate =
					Enum.TextTruncate.AtEnd
				btnLabel.ZIndex = 73
				if closeLike then
					seoulHover(btn, function()
						TweenService:Create(btnLabel,
							TweenInfo.new(0.15), {
								TextColor3 =
									Color3.new(1, 1, 1),
							}):Play()
					end, function()
						TweenService:Create(btnLabel,
							TweenInfo.new(0.15), {
								TextColor3 = textColor,
							}):Play()
					end)
				end
				btn.MouseButton1Click:Connect(function()
					if popupCurrent ~= entry then return end
					local callback = btnConfig.Callback
					local onClose = entry.OnClose
					closeCurrentPopup()
					-- Clear the owning Dialog first, so its
					-- Callback may Show() it again safely.
					if onClose then onClose() end
					if callback then
						SeoulSafeCallback(callback)
					end
					showNextPopup()
				end)
			end
			popupDim.Visible = true
		end

		showNextPopup = function()
			if popupCurrent or window._destroyed then
				return
			end
			local entry = table.remove(popupQueue, 1)
			if not entry then
				seoulSetHoverBlocked(false)
				return
			end
			popupCurrent = entry
			renderPopup(entry)
		end

		local function enqueuePopup(popupConfig, onClose)
			if window._destroyed then return nil end
			if typeof(popupConfig) ~= "table" then
				warn("[Seoul UI] Popup needs a popupConfig table")
				return nil
			end
			local buttons = {}
			if typeof(popupConfig.Buttons) == "table" then
				for _, btnConfig in ipairs(popupConfig.Buttons) do
					if typeof(btnConfig) == "table" then
						table.insert(buttons, btnConfig)
					end
				end
			end
			if #buttons == 0 then
				buttons = { {
					Title = "OK", Variant = "Primary",
				} }
			elseif #buttons > 3 then
				warn("[Seoul UI] Popup shows at most "
					.. "3 buttons; extra buttons ignored")
				while #buttons > 3 do
					table.remove(buttons)
				end
			end
			local entry = {
				Config = popupConfig, Buttons = buttons,
				OnClose = onClose,
			}
			table.insert(popupQueue, entry)
			showNextPopup()
			return entry
		end

		function window:Popup(popupConfig)
			return enqueuePopup(popupConfig) ~= nil
		end

		-- Dialog: reusable-object form of Popup (WindUI
		-- shape). Window:Dialog({ Icon, IconThemed, Title,
		-- Content, Buttons }) returns an object; nothing
		-- shows until Dialog:Show(). Show() queues on the
		-- same modal engine as Popup (centered card, dim,
		-- must pick a button, hover gate, Cancel red
		-- hover), so Dialogs and Popups line up in one
		-- queue and never stack. Close() is programmatic
		-- and safe whether queued, showing, or already
		-- closed; after closing, Show() works again.
		-- Destroy() closes and retires the object.
		function window:Dialog(dialogConfig)
			if typeof(dialogConfig) ~= "table" then
				warn("[Seoul UI] Dialog needs a config table")
				return nil
			end
			local buttons = {}
			if typeof(dialogConfig.Buttons) == "table" then
				for _, btnConfig in ipairs(dialogConfig.Buttons) do
					if typeof(btnConfig) == "table" then
						local copy = {}
						for k, v in pairs(btnConfig) do
							copy[k] = v
						end
						table.insert(buttons, copy)
					end
				end
			end
			local dialog = {
				Title = dialogConfig.Title or "Dialog",
				_entry = nil,
				_destroyed = false,
				_config = {
					Icon = dialogConfig.Icon,
					IconThemed = dialogConfig.IconThemed,
					Title = dialogConfig.Title or "Dialog",
					Content = dialogConfig.Content,
					Buttons = buttons,
				},
			}
			function dialog:IsOpen()
				return self._entry ~= nil
			end
			function dialog:Show()
				if self._destroyed or window._destroyed
					or self._entry then
					return false
				end
				local entry = enqueuePopup(self._config,
					function()
						self._entry = nil
					end)
				self._entry = entry
				return entry ~= nil
			end
			function dialog:Close()
				local entry = self._entry
				if not entry then return false end
				self._entry = nil
				if popupCurrent == entry then
					closeCurrentPopup()
					showNextPopup()
				else
					for i, queued in ipairs(popupQueue) do
						if queued == entry then
							table.remove(popupQueue, i)
							break
						end
					end
				end
				return true
			end
			function dialog:Destroy()
				if self._destroyed then return false end
				self:Close()
				self._destroyed = true
				return true
			end
			return dialog
		end

		-- Confirmations are Popups with Cancel + a
		-- destructive confirm button; same modal rules.
		showConfirm = function(title, text, okText, action)
			window:Popup({
				Title = title,
				Content = text,
				Buttons = {
					{ Title = "Cancel",
						Variant = "Tertiary" },
					{ Title = okText,
						Variant = "Destructive",
						Callback = action },
				},
			})
		end
		window._showConfirm = showConfirm

		window._cleanupPopup = function()
			for _, entry in ipairs(popupQueue) do
				if entry.OnClose then entry.OnClose() end
			end
			if popupCurrent and popupCurrent.OnClose then
				popupCurrent.OnClose()
			end
			popupQueue = {}
			closeCurrentPopup()
			seoulSetHoverBlocked(false)
		end
	end

	function window:_requestClose()
		if not settingsState.confirmClose then
			window:Destroy()
			return
		end
		showConfirm("Close " .. window.Title .. "?",
			"The menu will be unloaded completely.",
			"Close", function() window:Destroy() end)
	end

	-- Settings page: inset inside the tab content area
	-- (right of the sidebar, below the header) with a
	-- neat margin on every side, so its rounded corners
	-- sit fully inside the page and never touch the tab
	-- or window edges. Scrolls; the gear again or its X
	-- closes it back to the previous tab.
	local PANEL_MARGIN = 14
	local PANEL_W = W - SIDE_W - PANEL_MARGIN * 2
	local PANEL_H = H - CONTENT_TOP - PANEL_MARGIN * 2
	-- HCI edge system (whole Window, midnight blue kept):
	-- figure/ground separation is one clear step per layer
	-- (panel darkest, box one step lighter, field/button
	-- one step lighter again), every edge gets a brighter
	-- 1px stroke at consistent transparency, and clickable
	-- surfaces share one affordance (lighter fill + clear
	-- stroke + hover lift + accent stroke while active).
	-- EDGE colors read live from the theme palette C.
	local function styleEdge(obj, color, transparency)
		if not obj then return end
		local edge = obj:FindFirstChildOfClass("UIStroke")
		if not edge then
			edge = stroke(obj, color, 1, transparency)
		else
			edge.Color = color
			edge.Thickness = 1
			edge.Transparency = transparency
		end
		return edge
	end
	local function styleField(obj)
		if not obj then return end
		seoulAttrObjects[obj] = true
		obj.BackgroundColor3 = C.element
		obj:SetAttribute("SeoulBaseColor", seoulHex(C.element))
		obj:SetAttribute("SeoulHoverColor", seoulHex(C.hover))
		styleEdge(obj, C.outlineBright, 0.05)
	end
	-- Dim the page behind Settings so the panel reads
	-- as a separate sheet above the main menu, not as
	-- part of it. Covers the content area only; the
	-- sidebar and header (gear) stay undimmed.
	local settingsDim = frame(main, SIDE_W, CONTENT_TOP,
		W - SIDE_W, H - CONTENT_TOP, C.black, 18)
	settingsDim.BackgroundTransparency = 0.45
	settingsDim.ZIndex = 19
	settingsDim.Visible = false
	-- Modal dim: it sinks clicks on the page behind
	-- Settings (no accidental presses through it) but
	-- never closes Settings itself. It covers the
	-- content area only, so the header gear stays
	-- clickable above it.
	settingsDim.Active = true
	-- Square off every dim corner except the window's
	-- rounded bottom-right, so the dim itself never
	-- leaks into that corner cutout.
	for _, patchPos in ipairs({
		{ 0, 0 }, { W - SIDE_W - 18, 0 },
		{ 0, H - CONTENT_TOP - 18 },
	}) do
		local patch = frame(settingsDim, patchPos[1],
			patchPos[2], 18, 18, C.black, 0)
		patch.BackgroundTransparency = 0.45
		patch.ZIndex = 19
	end
	local panel = frame(main, SIDE_W + PANEL_MARGIN,
		CONTENT_TOP + PANEL_MARGIN,
		PANEL_W, PANEL_H, C.panel, 16)
	panel.ZIndex = 20
	panel.Active = true
	panel.ClipsDescendants = true
	panel.Visible = false
	-- One clear step lighter than the (dimmed) main
	-- page, still midnight blue; the boxes inside stay
	-- one step darker than the panel and fields one
	-- step lighter than the boxes, so every layer
	-- separates. Accent stroke marks the sheet edge.
	gradient(panel, C.sheetTop,
		C.sheet, 90)
	local panelEdge = styleEdge(panel, C.accentBright, 0)
	if panelEdge then panelEdge.Thickness = 1.5 end
	icon(panel, "settings", 18, 15, 18,
		C.icon).ZIndex = 23
	local panelTitle = label(panel, "Settings", 44, 0,
		200, 48, 15, FONTB, C.text)
	panelTitle.ZIndex = 23
	-- Close: same circular hover as the header icons
	-- (34px circle, red on hover, white X), inset 18px
	-- from the panel right edge and centered in the
	-- 48px header so it never crowds the top edge.
	local panelClose = mk("TextButton", panel, {
		Text = "",
		Position = UDim2.fromOffset(PANEL_W - 66, 0),
		Size = UDim2.fromOffset(48, 48),
		BackgroundTransparency = 1,
		AutoButtonColor = false, ZIndex = 23,
	})
	local panelCloseCircle = seoulCloseCircle(panelClose, 7, 7,
		34, 23)
	local panelCloseIcon = icon(panelClose, "x", 14, 14, 20,
		C.icon)
	panelCloseIcon.ZIndex = 24
	seoulCloseHover(panelClose, panelCloseCircle,
		panelCloseIcon, function() return C.icon end)
	local panelDivider = frame(panel, 18, 48, PANEL_W - 36, 1,
		C.border, 0)
	panelDivider.BackgroundTransparency = 0.15
	panelDivider.ZIndex = 23
	-- Viewport inset 10px left/right and 10px at the
	-- bottom of the panel: the scrollbar thumb stays
	-- inside the panel, clear of the accent stroke
	-- and the rounded corners (clipping is
	-- rectangular, so a flush frame leaks the thumb
	-- into the corner cutout). Boxes start at canvas
	-- x8 (CX), keeping the 18px visual margin; the
	-- thumb sits in that margin, 5px clear of a box.
	local settingsScroll = mk("ScrollingFrame", panel, {
		Position = UDim2.fromOffset(10, 56),
		Size = UDim2.fromOffset(PANEL_W - 20, PANEL_H - 66),
		BackgroundTransparency = 1, BorderSizePixel = 0,
		CanvasSize = UDim2.fromOffset(PANEL_W - 20,
			PANEL_H - 66),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
		ClipsDescendants = true, ZIndex = 21,
	})
	local BOX_W = PANEL_W - 36
	local boxY = 14
	local function makeBox(title, iconName, infoTitle, infoDesc)
		local box = frame(settingsScroll, CX, boxY, BOX_W, 100,
			C.panel, 16)
		box.ZIndex = 22
		box.ClipsDescendants = false
		gradient(box, C.panelTop,
			C.panel, 90)
		styleEdge(box, C.outlineBright, 0.05)
		icon(box, iconName, 18, 9, 18,
			C.icon).ZIndex = 23
		local boxTitleLabel = label(box, title, 44, 0,
			BOX_W - 62, 36, 15, FONTB, C.text)
		boxTitleLabel.ZIndex = 23
		local divider = frame(box, 18, 36, BOX_W - 36, 1,
			C.border, 0)
		divider.BackgroundTransparency = 0.15
		divider.ZIndex = 23
		local cursor = 42
		if infoTitle then
			local info = label(box, infoTitle, 18, 42,
				BOX_W - 36, 18, 14, FONTB, C.text)
			info.ZIndex = 23
			cursor = 60
			if infoDesc then
				local desc = label(box, infoDesc, 18, 60,
					BOX_W - 36, 18, 13, FONT, C.muted)
				desc.TextWrapped = true
				desc.TextYAlignment = Enum.TextYAlignment.Top
				desc.ZIndex = 23
				cursor = 84
			else
				cursor = 66
			end
		end
		local section = {
			Box = box, Title = title, _cursor = cursor,
			_count = 0, _y = boxY,
		}
		function section:_advance(height)
			local y = section._cursor
			section._cursor += height
			section._count += 1
			return y
		end
		-- Divider rule: only between two consecutive
		-- toggle rows. If either side is a slider,
		-- dropdown, input, button, information, or
		-- keybind, no divider; normal spacing separates
		-- those controls. One thin inset line in its
		-- own 9px slot between toggle rows.
		function section:_divider()
			if section._count == 0 then return end
			local line = frame(section.Box, 18,
				section._cursor + 4, BOX_W - 36, 1,
				C.border, 0)
			line.Name = "SettingsDivider"
			line.BackgroundTransparency = 0.15
			line.ZIndex = 23
			section._cursor += 9
		end
		-- Bottom padding matches the visual bottom of
		-- the last control: a toggle desc ends 11px
		-- above the cursor, so pad 6 leaves ~17px;
		-- boxes ending in a button pass 14.
		function section:_finish(pad)
			local height = section._cursor + (pad or 6)
			box.Size = UDim2.fromOffset(BOX_W, height)
			boxY = section._y + height + 14
			settingsScroll.CanvasSize = UDim2.fromOffset(
				PANEL_W - 20,
				math.max(PANEL_H - 66, boxY))
		end
		return section
	end
	local function addToggle(section, toggleConfig)
		-- Settings toggles carry no icon chip: title and
		-- desc start at the box padding (x18).
		toggleConfig.Icon = nil
		local y = section:_advance(56)
		toggleConfig.Parent = section.Box
		toggleConfig.Position = UDim2.fromOffset(0, y)
		toggleConfig.Width = BOX_W
		toggleConfig.ZIndex = 23
		-- Section:_divider draws the line between blocks;
		-- the toggle's own divider stays off (no doubles).
		toggleConfig.Divider = false
		-- Off pill one step brighter so its edge reads
		-- against the box (affordance / contrast).
		toggleConfig.TitleWidth = toggleConfig.TitleWidth
			or (BOX_W - 86)
		toggleConfig.DescWidth = toggleConfig.DescWidth
			or (BOX_W - 86)
		local toggle = SeoulToggle(toggleConfig)
		-- Hierarchy: title 15 bold white, desc 13 in the
		-- dimmer muted so control labels (13 medium,
		-- brighter) stay one step above descriptions.
		if toggle.DescLabel then
			toggle.DescLabel.TextColor3 = C.dim
		end
		return toggle
	end
	local function addSlider(section, sliderConfig)
		-- 62px cycle, but the slider content sits 12px
		-- into it: the label no longer crowds the
		-- control above (dropdown field bottom to label
		-- ~20px, toggle desc to label ~26px) and the
		-- knob bottom to the next toggle title is ~25px
		-- instead of a large dead gap under the track.
		local y = section:_advance(62)
		sliderConfig.Parent = section.Box
		sliderConfig.Position = UDim2.fromOffset(0, y)
		sliderConfig.Width = BOX_W
		sliderConfig.ZIndex = 23
		local slider = SeoulSlider(sliderConfig)
		styleField(slider.ValueBox)
		slider.Track.BackgroundColor3 = C.border
		if slider.TitleLabel then
			slider.TitleLabel.TextColor3 = C.muted
		end
		return slider
	end
	local function addStatus(section, text)
		local y = section:_advance(20)
		local status = label(section.Box, text, 18, y,
			BOX_W - 36, 18, 13, FONTM, C.muted)
		status.ZIndex = 23
		status.TextTruncate = Enum.TextTruncate.AtEnd
		return status
	end

	-- Config meta (autoload/autosave/active) lives beside
	-- the configs so Auto Load knows what to load before
	-- any config file is read.
	local manager = window.ConfigManager
	local function writeMeta()
		manager:WriteMeta({
			__autoload = settingsState.autoLoad,
			__autosave = settingsState.autoSave,
			__config = settingsState.activeConfig,
		})
	end
	local meta = manager:ReadMeta()
	if typeof(meta) == "table" then
		if typeof(meta.__autoload) == "boolean" then
			settingsState.autoLoad = meta.__autoload
		end
		if typeof(meta.__autosave) == "boolean" then
			settingsState.autoSave = meta.__autosave
		end
		if typeof(meta.__config) == "string" then
			settingsState.activeConfig = meta.__config
		end
	end

	-- 1. CONFIG ---------------------------------------------
	local configBox = makeBox("Config", "save",
		"Configuration",
		"Save, copy, load, and delete named config snapshots. "
			.. "Auto Save keeps only the last session updated.")
	local nameY = configBox:_advance(62)
	local nameLabel = label(configBox.Box, "Config Name",
		18, nameY, BOX_W - 36, 18, 13, FONTM, C.muted)
	nameLabel.ZIndex = 23
	local nameInput = mk("TextBox", configBox.Box, {
		Text = settingsState.activeConfig or "",
		PlaceholderText = "Config name",
		Position = UDim2.fromOffset(18, nameY + 20),
		Size = UDim2.fromOffset(BOX_W - 36, 34),
		BackgroundColor3 = C.panel2, BorderSizePixel = 0,
		TextSize = 13, Font = FONTM, TextColor3 = C.text,
		PlaceholderColor3 = C.muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false, ZIndex = 23,
	})
	corner(nameInput, 9)
	styleField(nameInput)
	nameInput.Focused:Connect(function()
		styleEdge(nameInput, C.accentBright, 0)
	end)
	nameInput.FocusLost:Connect(function()
		styleEdge(nameInput, C.outlineBright, 0.05)
	end)
	mk("UIPadding", nameInput, {
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 14),
	})
	local configDropdownY = configBox:_advance(62)
	local syncSelectedConfig
	-- Register the remembered selection before listing, so
	-- ListConfigs includes it even if listfiles misses it
	-- (it still checks the file exists: no ghost configs).
	if settingsState.activeConfig then
		manager:CreateConfig(settingsState.activeConfig)
	end
	local configDropdown = SeoulDropdown({
		Parent = configBox.Box,
		Position = UDim2.fromOffset(18, configDropdownY),
		Width = BOX_W - 36,
		Title = "Saved Configs",
		Values = manager:ListConfigs(),
		Value = settingsState.activeConfig,
		Placeholder = "No config selected",
		Scroll = settingsScroll,
		LabelZIndex = 23, FieldZIndex = 23,
		OnOpen = function(dropdown)
			styleEdge(dropdown.Field, C.accentBright, 0)
		end,
		OnClose = function(dropdown)
			styleEdge(dropdown.Field, C.outlineBright, 0.05)
		end,
		Callback = function(value)
			if syncSelectedConfig then
				syncSelectedConfig(value, true)
			end
		end,
	})
	styleField(configDropdown.Field)
	if configDropdown.Label then
		configDropdown.Label.TextColor3 = C.muted
	end
	local function typedName()
		return manager:SanitizeName(nameInput.Text)
	end
	-- ONE sync path for the selected config. The visible
	-- dropdown selection, nameInput, activeConfig, meta,
	-- and every button target must never diverge: set
	-- activeConfig FIRST (the old refresh updated the
	-- dropdown before activeConfig, so any list/Select
	-- hiccup left the display selected while Load still
	-- targeted the stale name; clicking the row again was
	-- the only path that re-synced activeConfig).
	syncSelectedConfig = function(name, updateInput)
		name = name and manager:SanitizeName(name) or nil
		if name == "" then name = nil end
		settingsState.activeConfig = name
		if name then manager:CreateConfig(name) end
		if updateInput ~= false then
			nameInput.Text = name or ""
		end
		pcall(function()
			configDropdown:Select(name, false)
		end)
		settingsState.activeConfig = name
		if updateInput ~= false then
			nameInput.Text = name or ""
		end
		writeMeta()
		return name
	end
	local function refreshConfigList(selectName)
		if selectName then
			syncSelectedConfig(selectName, true)
		end
		configDropdown:Refresh(manager:ListConfigs())
		if selectName then
			syncSelectedConfig(selectName, true)
		else
			-- Keep the current selection visibly synced
			-- after a failed action; do not touch a typed
			-- Copy/Save target in nameInput.
			pcall(function()
				configDropdown:Select(
					settingsState.activeConfig, false)
			end)
		end
	end
	-- Button target resolver: the VISIBLE dropdown
	-- selection wins, then activeConfig, then typed name.
	-- Resolving re-syncs all three before the action, so
	-- Load/Save/Copy/Delete never need a re-click.
	local function resolveSelectedConfig(updateInput)
		local drop = typeof(configDropdown.Value) == "string"
			and configDropdown.Value or nil
		local name = drop or settingsState.activeConfig
		if not name or name == "" then
			local typed = typedName()
			name = typed ~= "" and typed or nil
		end
		if name then
			syncSelectedConfig(name, updateInput)
		end
		return name
	end
	if settingsState.activeConfig then
		refreshConfigList(settingsState.activeConfig)
	end
	local configStatus
	local function configButton(text, col, row, action, cols)
		cols = cols or 3
		local btnW = (BOX_W - 36 - (cols - 1) * 8) / cols
		local btn = button(configBox.Box, text,
			18 + col * (btnW + 8), row, btnW, 34, 13)
		btn.ZIndex = 23
		styleField(btn)
		btn.MouseButton1Click:Connect(action)
		return btn
	end
	local buttonsY = configBox:_advance(42)
	-- One Save button: a new name creates the file and
	-- saves; an existing name overwrites that snapshot
	-- with the current settings. Status says which.
	configButton("Save", 0, buttonsY, function()
		local name = typedName()
		if name == "" then
			name = resolveSelectedConfig(true)
		end
		if not name or name == "" then
			configStatus.Text =
				"Type or select a config name first."
			return
		end
		local existed = manager:ConfigExists(name)
		local ok = manager:CreateConfig(name):Save()
		if ok then
			refreshConfigList(name)
			if settingsState.autoSave then
				manager:SaveSession()
			end
		else
			refreshConfigList(nil)
		end
		configStatus.Text = ok
			and ((existed and "Saved config: "
				or "Created config: ") .. name)
			or "Could not write config file."
	end, 2)
	configButton("Copy", 1, buttonsY, function()
		local source = resolveSelectedConfig(false)
		local target = typedName()
		if not source then
			configStatus.Text = "Select a config to copy first."
			return
		end
		if target == "" or target == source then
			configStatus.Text =
				"Type a new name for the copy."
			return
		end
		if manager:ConfigExists(target) then
			configStatus.Text = "Config already exists: " .. target
			return
		end
		local ok = manager:CopyConfig(source, target)
		if ok then
			refreshConfigList(target)
		else
			refreshConfigList(nil)
		end
		configStatus.Text = ok
			and ("Copied " .. source .. " to " .. target)
			or "Could not copy config file."
	end, 2)
	local buttons2Y = configBox:_advance(42)
	local loadButton = configButton("Load", 0, buttons2Y, function()
		local name = resolveSelectedConfig(true)
		if not name or name == "" then
			configStatus.Text = "Select a config to load first."
			return
		end
		-- Cancel any pending session save so it cannot
		-- capture the pre-Load state after the Load.
		settingsState._autoSaveToken =
			(settingsState._autoSaveToken or 0) + 1
		local ok = manager:CreateConfig(name):Load()
		if ok then
			refreshConfigList(name)
			local sessionOk = true
			if settingsState.autoSave then
				sessionOk = manager:SaveSession()
			end
			configStatus.Text = "Loaded config: " .. name
				.. (sessionOk and ""
					or " (session could not be saved)")
		else
			configStatus.Text = "Config not found: " .. name
		end
	end, 2)
	-- Hierarchy (HCI): Load is the primary action, Delete
	-- is destructive and reads as such before it is clicked.
	loadButton.BackgroundColor3 = C.hover
	loadButton:SetAttribute("SeoulBaseColor", seoulHex(C.hover))
	loadButton:SetAttribute("SeoulHoverColor", seoulHex(C.outlineBright))
	styleEdge(loadButton, C.accentBright, 0)
	local deleteButton = configButton("Delete", 1, buttons2Y, function()
		local name = resolveSelectedConfig(true)
		if not name or name == "" then
			configStatus.Text =
				"Select a config to delete first."
			return
		end
		showConfirm("Delete config?",
			"Config \"" .. name .. "\" will be deleted.",
			"Delete", function()
				local ok = manager:DeleteConfig(name)
				if ok and settingsState.activeConfig == name then
					syncSelectedConfig(nil, true)
				end
				refreshConfigList(nil)
				configStatus.Text = ok
					and ("Deleted config: " .. name)
					or "Could not delete config file."
			end)
	end, 2)
	deleteButton.BackgroundColor3 = Color3.fromHex("#3A2233")
	deleteButton.TextColor3 = Color3.fromHex("#FF8FA3")
	deleteButton:SetAttribute("SeoulBaseColor", "#3A2233")
	deleteButton:SetAttribute("SeoulHoverColor", "#5C2E3E")
	styleEdge(deleteButton, Color3.fromHex("#A34A5C"), 0)
	-- Status sits right under its buttons and is readable:
	-- feedback belongs next to the action (HCI rule 3).
	configStatus = addStatus(configBox, "No config action yet.")
	settingsElements.AutoSave = addToggle(configBox, {
		Title = "Auto Save", Icon = "save",
		Desc = "Save the last session on every change",
		Value = settingsState.autoSave,
		Flag = "SettingsAutoSave",
		Callback = function(on)
			settingsState.autoSave = on
			writeMeta()
		end,
	})
	configBox:_divider()
	settingsElements.AutoLoad = addToggle(configBox, {
		Title = "Auto Load", Icon = "folder-open",
		Desc = "Restore the last session when executed",
		Value = settingsState.autoLoad,
		Flag = "SettingsAutoLoad",
		Callback = function(on)
			settingsState.autoLoad = on
			writeMeta()
		end,
	})
	configBox:_finish()

	-- Auto Save: debounce Flag changes into the hidden
	-- last-session file ONLY. Named configs are snapshots
	-- and change only through Save/Copy/Delete manual
	-- actions, so Load always restores the exact preset.
	-- With Auto Save off nothing is written on change
	-- (toggling Auto Save itself saves once, so the off
	-- state itself is remembered in the session).
	SeoulFlagChanged = function(element)
		if window._loadingConfig or window._destroyed then
			return
		end
		local saveEvenIfOff = element
			and element.Flag == "SettingsAutoSave"
		if not settingsState.autoSave
			and not saveEvenIfOff then
			return
		end
		settingsState._autoSaveToken =
			(settingsState._autoSaveToken or 0) + 1
		local token = settingsState._autoSaveToken
		task.delay(0.5, function()
			if token ~= settingsState._autoSaveToken
				or window._destroyed
				or window._loadingConfig
				or (not settingsState.autoSave
					and not saveEvenIfOff) then
				return
			end
			manager:SaveSession()
		end)
	end

	-- 2. GAME OPTIMIZED -------------------------------------
	local optimizedBox = makeBox("Game Optimized", "gauge",
		"Performance",
		"Lower the render load so the game stays light "
			.. "while farming or idling.")
	-- Black/White Screen lives in its own ScreenGui with
	-- IgnoreGuiInset so it covers the FULL screen, topbar
	-- inset included (the old in-window overlay left the
	-- white top strip of game GUI showing). DisplayOrder
	-- sits above game GUI but below the Seoul UI
	-- window itself (999999).
	local screenGui = mk("ScreenGui", guiParent, {
		Name = "SeoulUIScreenOverlay",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 999990,
		ZIndexBehavior = Enum.ZIndexBehavior.Global,
	})
	local screenOverlay = mk("Frame", screenGui, {
		Position = UDim2.fromScale(0, 0),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromHex("#000000"),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Active = false,
		Visible = false,
		ZIndex = 1,
	})
	local function applyBlackScreen()
		local on = settingsState.blackScreen
		screenOverlay.BackgroundColor3 =
			settingsState.screenColor == "White"
			and Color3.fromHex("#FFFFFF") -- screen color, not theme
			or Color3.fromHex("#000000")
		screenOverlay.Visible = on
		pcall(function()
			RunService:Set3dRenderingEnabled(not on)
		end)
	end
	settingsElements.BlackScreen = addToggle(optimizedBox, {
		Title = "Black / White Screen", Icon = "monitor-off",
		Desc = "Stops 3D rendering. This menu stays on top; "
			.. "turn this toggle off to exit.",
		Value = settingsState.blackScreen,
		Flag = "SettingsBlackScreen",
		Callback = function(on)
			settingsState.blackScreen = on
			applyBlackScreen()
		end,
	})
	local screenColorY = optimizedBox:_advance(62)
	settingsElements.ScreenColor = SeoulDropdown({
		Parent = optimizedBox.Box,
		Position = UDim2.fromOffset(18, screenColorY),
		Width = BOX_W - 36,
		Title = "Screen Color",
		Values = { "Black", "White" },
		Value = settingsState.screenColor,
		Flag = "SettingsScreenColor",
		Scroll = settingsScroll,
		LabelZIndex = 23, FieldZIndex = 23,
		OnOpen = function(dropdown)
			styleEdge(dropdown.Field, C.accentBright, 0)
		end,
		OnClose = function(dropdown)
			styleEdge(dropdown.Field, C.outlineBright, 0.05)
		end,
		Callback = function(value)
			settingsState.screenColor = value
			if settingsState.blackScreen then
				applyBlackScreen()
			end
		end,
	})
	styleField(settingsElements.ScreenColor.Field)
	if settingsElements.ScreenColor.Label then
		settingsElements.ScreenColor.Label.TextColor3 =
			C.muted
	end
	-- Information block above FPS Cap (Jix reference):
	-- explains FPS Boost + FPS Cap in one place, so the
	-- FPS Boost row below needs no duplicate info.
	-- Text matches the real implementation: shadows,
	-- post effects, particles/trails and light shadows
	-- off, render quality lowest, original values
	-- restored when the toggle is turned off (no
	-- rejoin needed). Far right of
	-- the slider reads "Unlimited" in the value box.
	-- Geometry: 62 slot, title y+6 (14 below the Screen
	-- Color field), desc two lines y+24..56, then the
	-- slider label 18 below the desc.
	local fpsInfoY = optimizedBox:_advance(78)
	local fpsInfoTitle = label(optimizedBox.Box,
		"Information", 18, fpsInfoY + 6,
		BOX_W - 36, 18, 14, FONTB, C.text)
	fpsInfoTitle.ZIndex = 23
	local fpsInfoDesc = label(optimizedBox.Box,
		"FPS Boost turns off shadows, post effects, "
			.. "particles and light shadows, and sets "
			.. "render quality lowest. "
			.. "Turn it off to restore.\n"
			.. "FPS Cap limits frames per second "
			.. "(far right = Unlimited).",
		18, fpsInfoY + 24, BOX_W - 36, 48, 13, FONT,
		C.muted)
	fpsInfoDesc.TextWrapped = true
	fpsInfoDesc.TextYAlignment = Enum.TextYAlignment.Top
	fpsInfoDesc.ZIndex = 23
	local fpsCapStatus
	local function applyFpsCap(value)
		settingsState.fpsCap = value
		if typeof(setfpscap) ~= "function" then
			if fpsCapStatus then
				fpsCapStatus.Text =
					"FPS Cap needs executor setfpscap support."
			end
			return false
		end
		local target = value >= 241 and 1000 or value
		local ok = pcall(setfpscap, target)
		if fpsCapStatus then
			fpsCapStatus.Text = ok
				and ("FPS Cap applied: "
					.. (value >= 241 and "Unlimited"
						or tostring(value)))
				or "FPS Cap could not be applied."
		end
		return ok
	end
	settingsElements.FpsCap = addSlider(optimizedBox, {
		Title = "FPS Cap", Min = 30, Max = 241,
		Value = settingsState.fpsCap,
		Flag = "SettingsFpsCap",
		FormatValue = function(value)
			return value >= 241 and "Unlimited"
				or tostring(value)
		end,
		Callback = function(value)
			applyFpsCap(value)
		end,
	})
	-- No "drag to the far right" note: the value box
	-- already reads "Unlimited" at the far right, so a
	-- note row only added dead spacing. A status line
	-- exists only when the executor cannot apply the
	-- cap, tight under the track.
	if typeof(setfpscap) ~= "function" then
		fpsCapStatus = addStatus(optimizedBox,
			"FPS Cap needs executor setfpscap support.")
	end
	local performanceSaved = nil
	local performanceStatus = nil
	-- FPS Boost, stronger and honest. The old version
	-- only flipped GlobalShadows, Lighting post effects
	-- and SavedQualityLevel; on a preset that already
	-- has shadows/quality low (roAlt) and a game with
	-- no Lighting post effects, that changed nothing
	-- visible. Now it also: disables post effects in
	-- the camera, particles/trails/beams/smoke/fire/
	-- sparkles across the workspace (including ones
	-- spawned while on), light shadows, environment
	-- lighting scale, terrain water animation, and
	-- sets the live Rendering quality to lowest.
	-- Every original value is saved (and mirrored to
	-- getgenv) so off / Destroy / re-execute restores
	-- the game exactly. Status reports real counts.
	local function performanceEnv()
		if typeof(getgenv) == "function" then
			local okEnv, result = pcall(getgenv)
			if okEnv and typeof(result) == "table" then
				return result
			end
		end
		return nil
	end
	local function applyPerformance(on)
		settingsState.performance = on
		if on and not performanceSaved then
			local saved = {
				globalShadows = Lighting.GlobalShadows,
				instances = {},
				counts = { effects = 0, particles = 0,
					lights = 0 },
			}
			performanceSaved = saved
			pcall(function()
				saved.envDiffuse =
					Lighting.EnvironmentDiffuseScale
				saved.envSpecular =
					Lighting.EnvironmentSpecularScale
			end)
			pcall(function()
				saved.quality = UserSettings()
					:GetService("UserGameSettings")
					.SavedQualityLevel
			end)
			pcall(function()
				saved.renderQuality =
					settings().Rendering.QualityLevel
			end)
			local function saveProp(inst, prop, value)
				local props = saved.instances[inst]
				if not props then
					props = {}
					saved.instances[inst] = props
				end
				if props[prop] == nil then
					local ok, current = pcall(function()
						return inst[prop]
					end)
					if ok then props[prop] = current end
				end
				pcall(function() inst[prop] = value end)
			end
			local function degrade(inst)
				if inst:IsA("PostEffect") then
					if inst.Enabled then
						saved.counts.effects += 1
					end
					saveProp(inst, "Enabled", false)
				elseif inst:IsA("ParticleEmitter")
					or inst:IsA("Trail")
					or inst:IsA("Beam")
					or inst:IsA("Smoke")
					or inst:IsA("Fire")
					or inst:IsA("Sparkles") then
					if inst.Enabled then
						saved.counts.particles += 1
					end
					saveProp(inst, "Enabled", false)
				elseif inst:IsA("PointLight")
					or inst:IsA("SpotLight")
					or inst:IsA("SurfaceLight") then
					if inst.Shadows then
						saved.counts.lights += 1
					end
					saveProp(inst, "Shadows", false)
				end
			end
			for _, child in ipairs(Lighting:GetChildren()) do
				degrade(child)
			end
			local camera = workspace.CurrentCamera
			if camera then
				for _, child in
					ipairs(camera:GetChildren()) do
					degrade(child)
				end
			end
			for _, inst in
				ipairs(workspace:GetDescendants()) do
				degrade(inst)
			end
			-- Effects spawned while Boost is on (battle
			-- VFX etc.) are degraded too, and restored
			-- with everything else.
			saved.connection = workspace.DescendantAdded
				:Connect(function(inst)
					if performanceSaved == saved then
						degrade(inst)
					end
				end)
			pcall(function()
				Lighting.GlobalShadows = false
			end)
			pcall(function()
				Lighting.EnvironmentDiffuseScale = 0
				Lighting.EnvironmentSpecularScale = 0
			end)
			local terrain = workspace:FindFirstChildOfClass(
				"Terrain")
			if terrain then
				saved.terrain = {}
				for _, prop in ipairs({
					"WaterWaveSize", "WaterWaveSpeed",
					"WaterReflectance",
				}) do
					local ok, current = pcall(function()
						return terrain[prop]
					end)
					if ok then
						saved.terrain[prop] = current
						pcall(function()
							terrain[prop] = 0
						end)
					end
				end
			end
			pcall(function()
				UserSettings():GetService("UserGameSettings")
					.SavedQualityLevel =
					Enum.SavedQualitySetting.QualityLevel1
			end)
			pcall(function()
				settings().Rendering.QualityLevel =
					Enum.QualityLevel.Level01
			end)
			local env = performanceEnv()
			if env then
				env.__SeoulUIPerformanceSaved = saved
			end
			if performanceStatus then
				performanceStatus.Text =
					"FPS Boost on: shadows off, "
					.. saved.counts.effects
					.. " post effects, "
					.. saved.counts.particles
					.. " particle/trail effects, "
					.. saved.counts.lights
					.. " light shadows off, quality lowest."
			end
		elseif not on and performanceSaved then
			local saved = performanceSaved
			performanceSaved = nil
			if saved.connection then
				pcall(function()
					saved.connection:Disconnect()
				end)
			end
			pcall(function()
				Lighting.GlobalShadows = saved.globalShadows
			end)
			pcall(function()
				Lighting.EnvironmentDiffuseScale =
					saved.envDiffuse
				Lighting.EnvironmentSpecularScale =
					saved.envSpecular
			end)
			for inst, props in pairs(saved.instances) do
				for prop, value in pairs(props) do
					pcall(function()
						inst[prop] = value
					end)
				end
			end
			if saved.terrain then
				local terrain =
					workspace:FindFirstChildOfClass("Terrain")
				if terrain then
					for prop, value in
						pairs(saved.terrain) do
						pcall(function()
							terrain[prop] = value
						end)
					end
				end
			end
			if saved.quality then
				pcall(function()
					UserSettings()
						:GetService("UserGameSettings")
						.SavedQualityLevel = saved.quality
				end)
			end
			if saved.renderQuality then
				pcall(function()
					settings().Rendering.QualityLevel =
						saved.renderQuality
				end)
			end
			local env = performanceEnv()
			if env
				and env.__SeoulUIPerformanceSaved == saved then
				env.__SeoulUIPerformanceSaved = nil
			end
			if performanceStatus then
				performanceStatus.Text =
					"FPS Boost off: original graphics restored."
			end
		end
	end
	-- FPS Boost is a plain toggle row like the others
	-- (outside any sub-box), right after the FPS Cap
	-- slider, so no divider: dividers only sit between
	-- two consecutive toggle rows. The explanation
	-- lives in the Information block above FPS Cap
	-- (no duplication).
	settingsElements.Performance = addToggle(optimizedBox, {
		Title = "FPS Boost",
		Desc = "Shadows, effects and particles off, quality lowest",
		Value = settingsState.performance,
		-- Flag name kept so existing configs still load.
		Flag = "SettingsPerformanceMode",
		Callback = function(on)
			applyPerformance(on)
		end,
	})
	performanceStatus = addStatus(optimizedBox,
		"FPS Boost is off.")
	optimizedBox:_finish()

	-- 3. GENERAL --------------------------------------------
	local generalBox = makeBox("General", "settings",
		"Window",
		"Keys, automation, size, and sound for this window.")
	-- Custom Show/Hide Key row (keybind element).
	local keyY = generalBox:_advance(56)
	local keyTitle = label(generalBox.Box, "Show / Hide Key",
		18, keyY + 7, BOX_W - 164, 20, 15, FONTB, C.text)
	keyTitle.ZIndex = 23
	local keyDesc = label(generalBox.Box,
		"Click, then press the new key",
		18, keyY + 29, BOX_W - 164, 18, 13, FONT, C.dim)
	keyDesc.ZIndex = 23
	local keyButton = button(generalBox.Box,
		window.ToggleKey and window.ToggleKey.Name or "None",
		BOX_W - 128, keyY + 11, 110, 34, 13)
	keyButton.ZIndex = 23
	styleField(keyButton)
	local keyElement = {
		Type = "Keybind", Title = "Show / Hide Key",
		Value = window.ToggleKey
			and window.ToggleKey.Name or "RightShift",
		Flag = "SettingsShowHideKey",
	}
	function keyElement:Set(value, fireCallback)
		if typeof(value) ~= "string" then return end
		local ok, keyCode = pcall(function()
			return Enum.KeyCode[value]
		end)
		if not ok or not keyCode then return end
		keyElement.Value = value
		window.ToggleKey = keyCode
		keyButton.Text = value
		if fireCallback and SeoulFlagChanged then
			SeoulSafeCallback(SeoulFlagChanged, keyElement)
		end
	end
	function keyElement:Destroy()
		SeoulUnregisterFlag(keyElement)
	end
	SeoulRegisterFlag(keyElement)
	settingsElements.ShowHideKey = keyElement
	keyButton.MouseButton1Click:Connect(function()
		if window._capturingKey then return end
		window._capturingKey = true
		keyButton.Text = "Press a key..."
		local captureConnection
		captureConnection = UIS.InputBegan:Connect(
			function(input)
				if input.UserInputType
					~= Enum.UserInputType.Keyboard then
					return
				end
				captureConnection:Disconnect()
				window._capturingKey = false
				if input.KeyCode == Enum.KeyCode.Escape then
					keyButton.Text = keyElement.Value
					return
				end
				keyElement:Set(input.KeyCode.Name, true)
			end)
	end)
	local autoExecuteStatus
	local function queueFunction()
		if typeof(queue_on_teleport) == "function" then
			return queue_on_teleport
		end
		local env = nil
		if typeof(getgenv) == "function" then
			local okEnv, result = pcall(getgenv)
			if okEnv and typeof(result) == "table" then
				env = result
			end
		end
		local synTable = env and rawget(env, "syn") or nil
		if typeof(synTable) == "table"
			and typeof(synTable.queue_on_teleport) == "function" then
			return synTable.queue_on_teleport
		end
		return nil
	end
	local function applyAutoExecute(on)
		settingsState.autoExecute = on
		if not on then
			if autoExecuteStatus then
				autoExecuteStatus.Text =
					"Auto Execute is off."
			end
			return
		end
		local queue = queueFunction()
		if not queue then
			if autoExecuteStatus then
				autoExecuteStatus.Text =
					"Executor does not support queue_on_teleport."
			end
			return
		end
		if not config.AutoExecuteCode then
			if autoExecuteStatus then
				autoExecuteStatus.Text =
					"Set AutoExecuteCode in CreateWindow first."
			end
			return
		end
		local ok = pcall(queue, config.AutoExecuteCode)
		if autoExecuteStatus then
			autoExecuteStatus.Text = ok
				and "Queued to run again after teleport."
				or "Could not queue Auto Execute."
		end
	end
	settingsElements.AutoExecute = addToggle(generalBox, {
		Title = "Auto Execute", Icon = "play",
		Desc = "Run again automatically after teleport",
		Value = settingsState.autoExecute,
		Flag = "SettingsAutoExecute",
		Callback = function(on)
			applyAutoExecute(on)
		end,
	})
	autoExecuteStatus = addStatus(generalBox,
		queueFunction()
			and "Executor supports queue_on_teleport."
			or "Executor does not support queue_on_teleport.")
	trackConnection(player.OnTeleport:Connect(function()
		if settingsState.autoExecute then
			applyAutoExecute(true)
		end
	end))
	generalBox:_divider()
	settingsElements.AutoHide = addToggle(generalBox, {
		Title = "Auto Hide UI when Execute",
		Icon = "eye-off",
		Desc = "Start minimized to the launcher pill",
		Value = settingsState.autoHide,
		Flag = "SettingsAutoHideUI",
		Callback = function(on)
			settingsState.autoHide = on
		end,
	})
	local rejoining = false
	local function applyAutoRejoin(on)
		settingsState.autoRejoin = on
	end
	generalBox:_divider()
	settingsElements.AutoRejoin = addToggle(generalBox, {
		Title = "Auto Rejoin", Icon = "refresh-cw",
		Desc = "Rejoin this server after a disconnect",
		Value = settingsState.autoRejoin,
		Flag = "SettingsAutoRejoin",
		Callback = function(on)
			applyAutoRejoin(on)
		end,
	})
	local function tryAutoRejoin()
		if not settingsState.autoRejoin or rejoining
			or window._destroyed then
			return
		end
		rejoining = true
		task.delay(3, function()
			pcall(function()
				if game.JobId ~= "" then
					TeleportService:TeleportToPlaceInstance(
						game.PlaceId, game.JobId, player)
				else
					TeleportService:Teleport(
						game.PlaceId, player)
				end
			end)
			task.delay(10, function() rejoining = false end)
		end)
	end
	pcall(function()
		trackConnection(GuiService.ErrorMessageChanged:Connect(
			function()
				local message = ""
				pcall(function()
					local uiMessage = GuiService:GetUiMessage()
					if typeof(uiMessage) == "string" then
						message = uiMessage
					elseif typeof(uiMessage) == "table" then
						message = tostring(uiMessage.Message
							or uiMessage.Text or "")
					end
				end)
				if message and message ~= "" then
					tryAutoRejoin()
				end
			end))
	end)
	settingsElements.UIScale = addSlider(generalBox, {
		Title = "UI Scale", Min = 80, Max = 120,
		Value = settingsState.uiScale,
		Flag = "SettingsUIScale",
		FormatValue = function(value)
			return tostring(value) .. "%"
		end,
		Callback = function(value)
			settingsState.uiScale = value
			window:_setUserScale(value / 100)
		end,
	})
	settingsElements.ClickSound = addToggle(generalBox, {
		Title = "Click Sound", Icon = "volume-2",
		Desc = "Left click sound inside the window",
		Value = settingsState.clickSound,
		Flag = "SettingsClickSound",
		Callback = function(on)
			settingsState.clickSound = on
			window.ClickSound.Enabled = on
		end,
	})
	settingsElements.ClickVolume = addSlider(generalBox, {
		Title = "Click Volume", Min = 0, Max = 100,
		Value = settingsState.clickVolume,
		Flag = "SettingsClickVolume",
		FormatValue = function(value)
			return tostring(value) .. "%"
		end,
		Callback = function(value)
			settingsState.clickVolume = value
			window.ClickSound.Volume = value / 100
			if window._clickSound then
				window._clickSound.Volume = value / 100
			end
		end,
	})
	settingsElements.ConfirmClose = addToggle(generalBox, {
		Title = "Confirm Close", Icon = "shield-alert",
		Desc = "Ask before X destroys the menu",
		Value = settingsState.confirmClose,
		Flag = "SettingsConfirmClose",
		Callback = function(on)
			settingsState.confirmClose = on
			window.ConfirmClose = on
		end,
	})
	local resetY = generalBox:_advance(42)
	local resetButton = button(generalBox.Box,
		"Reset Settings", 18, resetY + 6, BOX_W - 36, 34, 13)
	resetButton.ZIndex = 23
	styleField(resetButton)
	-- Reset covers EVERY control in the Settings UI,
	-- all three sections including General, back to the
	-- CreateWindow defaults. The Click Sound defaults are
	-- captured now, before any toggle/config load can
	-- mutate clickCfg (window.ClickSound is that same
	-- table, so reading it at reset time would return
	-- the current value instead of the original).
	local defaultClickEnabled = clickCfg.Enabled
	local defaultClickVolume = clickCfg.Volume
	local defaultConfirmClose = config.ConfirmClose ~= false
	local defaultToggleKey = (config.ToggleKey
		and config.ToggleKey.Name) or "RightShift"
	local function resetSettings()
		-- Config
		settingsElements.AutoSave:Set(true, true)
		settingsElements.AutoLoad:Set(true, true)
		-- Game Optimized
		settingsElements.BlackScreen:Set(false, true)
		settingsElements.ScreenColor:Select("Black", true)
		settingsElements.FpsCap:Set(240, true)
		settingsElements.Performance:Set(false, true)
		-- General
		settingsElements.ShowHideKey:Set(defaultToggleKey, true)
		settingsElements.AutoExecute:Set(false, true)
		settingsElements.AutoHide:Set(false, true)
		settingsElements.AutoRejoin:Set(false, true)
		settingsElements.UIScale:Set(100, true)
		settingsElements.ClickSound:Set(defaultClickEnabled, true)
		settingsElements.ClickVolume:Set(
			math.floor(defaultClickVolume * 100 + 0.5), true)
		settingsElements.ConfirmClose:Set(
			defaultConfirmClose, true)
		-- Sliders only fire Callback when the value
		-- changes, so re-apply every side effect
		-- explicitly: the game/window state must match
		-- the defaults even if a control already showed
		-- its default value.
		applyBlackScreen()
		applyFpsCap(240)
		applyPerformance(false)
		applyAutoExecute(false)
		applyAutoRejoin(false)
		window:_setUserScale(1)
		window.ClickSound.Enabled = defaultClickEnabled
		window.ClickSound.Volume = defaultClickVolume
		if window._clickSound then
			window._clickSound.Volume = defaultClickVolume
		end
		window.ConfirmClose = defaultConfirmClose
		writeMeta()
		local hideName = SeoulFlagRegistry.HideName
		local hideAvatar = SeoulFlagRegistry.HideAvatar
		if hideName then hideName:Set(false, true) end
		if hideAvatar then
			hideAvatar:Set(false, true)
		end
		-- Auto Save is back on: store the reset result in
		-- the last-session file only. Named config
		-- snapshots are never overwritten or deleted by
		-- Reset.
		settingsState._autoSaveToken =
			(settingsState._autoSaveToken or 0) + 1
		if settingsState.autoSave then
			manager:SaveSession()
		end
		configStatus.Text = "Settings reset to defaults."
		notify("Settings reset to defaults.")
	end
	resetButton.MouseButton1Click:Connect(function()
		showConfirm("Reset Settings?",
			"All Settings, including General, return to "
				.. "defaults. Saved configs are kept.",
			"Reset", resetSettings)
	end)
	generalBox:_finish(14)
	-- Header Search can jump straight to a Settings section.
	local function setSettingsOpen(open)
		hideTooltip()
		if open then SeoulDropdownCloseAll() end
		settingsDim.Visible = open
		panel.Visible = open
		if not open then SeoulDropdownCloseAll() end
	end
	local function openSettingsAt(y)
		setSettingsOpen(true)
		settingsScroll.CanvasPosition =
			Vector2.new(0, math.max(0, y - 6))
	end
	window._searchTargets = {
		{ Title = "Settings", Keywords = "gear options",
			Action = function() openSettingsAt(0) end },
		{ Title = "Config", Keywords = "save load delete auto save auto load",
			Action = function() openSettingsAt(configBox._y) end },
		{ Title = "Game Optimized",
			Keywords = "black white screen fps cap boost performance",
			Action = function() openSettingsAt(optimizedBox._y) end },
		{ Title = "General",
			Keywords = "key auto execute hide rejoin scale click sound confirm close reset",
			Action = function() openSettingsAt(generalBox._y) end },
	}
	window.Settings = settingsState
	window.SettingsElements = settingsElements
	window._settingsPanel = panel

	window._toggleSettings = function()
		setSettingsOpen(not panel.Visible)
	end
	panelClose.MouseButton1Click:Connect(function()
		setSettingsOpen(false)
	end)
	-- Settings closes ONLY from its X (above) or the
	-- header gear toggle. Clicking the dim, the panel
	-- margin, the main page, the sidebar, or a tab
	-- never closes it. Dropdowns inside Settings
	-- still close on an outside tap through the
	-- dropdown registry's own handler, which does
	-- not touch the panel.
	-- Cleanup on Destroy: restore everything Settings
	-- changed and disconnect its connections.
	window._cleanupSettings = function()
		settingsState.blackScreen = false
		applyBlackScreen()
		applyPerformance(false)
		-- The full-screen helper is a separate ScreenGui;
		-- destroying the window GUI alone would leak it.
		pcall(function() screenGui:Destroy() end)
		if typeof(setfpscap) == "function" then
			pcall(setfpscap, 1000)
		end
		if SeoulFlagChanged then
			SeoulFlagChanged = nil
		end
		for _, connection in ipairs(settingsConnections) do
			connection:Disconnect()
		end
		settingsConnections = {}
		for _, element in pairs(settingsElements) do
			if element.Destroy then
				pcall(function() element:Destroy() end)
			end
		end
	end

	-- Auto Load + Auto Hide apply once, after the whole
	-- window (and every Flag) exists.
	task.defer(function()
		if window._destroyed then return end
		if settingsState.autoLoad then
			if manager:SessionExists() then
				manager:LoadSession()
			elseif settingsState.activeConfig
				and manager:ConfigExists(
					settingsState.activeConfig) then
				-- Legacy fallback: no session file yet,
				-- restore the selected named config and
				-- start the session from it.
				if manager:CreateConfig(
					settingsState.activeConfig):Load()
					and settingsState.autoSave then
					manager:SaveSession()
				end
			end
		end
		if settingsState.autoHide then
			window:Minimize()
		end
	end)


	-- Auto game name + abbreviation + creator. GameName is
	-- never custom: it always comes from the played game.
	-- The fetch itself started in parallel at the top of
	-- CreateWindow (Marketplace fallback racing the
	-- universe API); this only paints the latest known
	-- identity and stays registered for late answers.
	-- Until an answer lands the honest fallback is
	-- "Unknown game" / badge "-" -- never a stuck
	-- "Loading game..." or a fake "GAME" badge.
	local function applyGameInfo()
		if window._destroyed or not gui.Parent then return end
		local info = window._gameInfo
		if info.RootPlaceId and homeRefs.setRootPlaceId then
			homeRefs.setRootPlaceId(info.RootPlaceId)
		end
		local shownName = info.Name or "Unknown game"
		headSubtitle.Text = shownName
		if homeRefs.gameTitle then
			homeRefs.gameTitle.Text = shownName
		end
		if homeRefs.badgeLabel and not config.GameTag then
			homeRefs.badgeLabel.Text = info.Name
				and seoulGameAbbreviation(info.Name) or "-"
		end
		if homeRefs.gameCreator then
			homeRefs.gameCreator.Text = info.Creator
				and ("by " .. info.Creator) or "by unknown"
		end
	end
	window._gameInfo.Apply = applyGameInfo
	applyGameInfo()

	return window
end

return SeoulUI
