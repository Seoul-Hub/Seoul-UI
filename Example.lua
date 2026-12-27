--!nonstrict
-- Seoul UI Example
-- Battle + Preview demonstration. The callbacks are
-- empty on purpose: connect real game logic inside
-- each Callback. Preview controls carry no Flag, so
-- trying them never writes into a saved config.

local SeoulUI = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/Seoul-Hub/Seoul-UI/main/SeoulUI.lua"))()

local Window = SeoulUI:CreateWindow({
	Title = "Seoul Hub",
	Tag = { Icon = "sparkles", Text = "v0.1.0 beta" },
	Logo = "moon",
	Discord = "discord.gg/eb6FD25UQ",
	Home = true,
	NameType = "DisplayName", -- or "Username"
	SidebarProfile = { Avatar = true, Username = true, Text = "v0.1.0 beta" },
	Folder = "SeoulHub",
	-- Richer midnight blue; use "Midnight Blue" for the
	-- original palette, or SeoulUI:SetTheme(...) live.
	Theme = "Seoul Midnight",
	Size = UDim2.fromOffset(920, 518),
	ToggleKey = Enum.KeyCode.RightShift,
	-- Left click sound inside the window.
	-- false = default Seoul Hub sound (it does not mute).
	-- true = custom click enabled; with no Id it still
	-- plays the default Seoul Hub sound.
	-- Custom: ClickSound = { Id = 123456789, Volume = 0.5 }
	-- (a plain number or "rbxassetid://..." also works).
	-- Mute:   ClickSound = { Enabled = false }
	ClickSound = false,
	-- X asks before destroying; false = destroy at once.
	ConfirmClose = true,
	-- Clicks/taps/scroll on the Window do not pass
	-- through to the game (Settings > General toggle,
	-- saved in config). Keyboard movement still works.
	BlockGameInput = true,
	-- Auto Execute queues this code after teleport when
	-- the executor supports queue_on_teleport, e.g.
	-- AutoExecuteCode = 'loadstring(game:HttpGet("..."))()',
})

-- Home custom content: a Live Session divider and a
-- headingless Tracker below the built-in Home blocks,
-- exactly like SeoulHub. Example values only.
Window.Home:Divider({ Title = "Live Session" })
Window.Home:Tracker({
	Title = "Tracker",
	Icon = "moon",
	RightText = "Lobby",
	RightIcon = "map-pin",
	Columns = {
		{ Title = "", Rows = {
			{ Label = "Level", Value = "Lv. 21",
				RichText = true },
			{ Label = "Coins", Value = "12,400",
				RichText = true },
			{ Label = "Wins", Value = "320",
				RichText = true },
		} },
		{ Title = "", Rows = {
			{ Label = "Lead", Value = "Scovello Lv. 21",
				RichText = true, TextSize = 11 },
			{ Label = "Playtime", Value = "2.5 h",
				RichText = true },
		} },
	},
})

-- Battle example, in the final structure terms:
-- Battle is a Tab, Farm/Heal/Catch are Tab Sections,
-- Auto Farm/Auto Battle are Groups, the Tracker
-- above them and the dropdowns/toggles inside them
-- are Elements. The Home page
-- (built by CreateWindow, opened from the sidebar
-- logo) is shown first with no sidebar Tab active;
-- Battle becomes active when clicked. The callbacks
-- are empty on purpose: this file only demonstrates
-- the library, connect real game logic inside each
-- Callback.
local Battle = Window:Tab({
	Title = "Battle",
	Icon = "swords",
	Desc = "Farm, heal and catch",
})

local Farm = Battle:Section({
	Title = "Farm", Icon = "sprout",
	Desc = "Wild, Enraged and Keeper farming",
	Layout = "TwoColumn",
})
-- Tracker Element on the Farm Section, so it
-- renders below the Section buttons, full width
-- above the two Groups, on the Farm page only.
-- (Battle:Tracker on the Tab itself would render
-- above the Section buttons, always visible.)
-- The values below are example starting data
-- only, not live game data: update them from real
-- logic with Tracker:Set("Auto Farm", "State", ...)
-- or pass Refresh + a Data function returning
-- { RightText = ..., Columns = ... }.
local Tracker = Farm:Tracker({
	Title = "Status",
	Icon = "activity",
	RightText = "Lobby",
	RightIcon = "map-pin",
	Columns = {
		{
			Title = "Auto Farm",
			Rows = {
				{ Label = "State", Value = "Idle" },
				{ Label = "Target", Value = "Wild" },
				{ Label = "Grass", Value = "-" },
				{ Label = "Time", Value = "Day" },
				{ Label = "Battles", Value = 0 },
				{ Label = "Fled", Value = 0 },
			},
		},
		{
			Title = "Session",
			Rows = {
				{ Label = "Wins", Value = "+0" },
				{ Label = "Caught", Value = "+0" },
				{ Label = "Coins", Value = "+0" },
				{ Label = "Shiny", Value = 0 },
				{ Label = "Per Hour",
					Value = "0 battles · 0 XP" },
				{ Label = "Lead",
					Value = "Scovello Lv. 21" },
			},
		},
		{
			Title = "Catch",
			Rows = {
				{ Label = "Chance", Value = "-" },
				{ Label = "Best Plate",
					Value = "Hexaplate" },
				{ Label = "Throws", Value = 0 },
				{ Label = "Plates Used", Value = 0 },
				{ Label = "Reason", Value = "-" },
				{ Label = "Wanted", Value = "70% Smart" },
			},
		},
	},
})
-- Manual update example (same value, nothing changes):
Tracker:Set("Auto Farm", "State", "Idle")
local AutoFarm = Farm:Group({
	Title = "Auto Farm", Icon = "crosshair", Column = 1,
})
-- Search shows by default; Search = false hides the
-- search box, and SetSearchEnabled(true/false) toggles
-- it at runtime. Values may carry a custom icon each:
--   Values = {
--       { Title = "Map 1", Icon = "map" },
--       { Title = "Map 2",
--           Icon = "rbxassetid://123456789" },
--       { Title = "Map 3", Icon = 123456789 },
--   },
--   Search = false,
--   Callback = function(value)
--       -- value is the selected Title/Value.
--   end,
-- The example below keeps the defaults.
AutoFarm:Dropdown({
	Title = "Select Map",
	Values = { "Map 1", "Map 2", "Map 3" },
	Placeholder = "Select a map",
	Flag = "BattleSelectMap",
	Callback = function(value)
		-- Connect map selection logic here.
	end,
})
AutoFarm:Toggle({
	Title = "Auto Farm",
	Desc = "Farm wild encounters automatically",
	Icon = "play",
	Value = false,
	Flag = "BattleAutoFarm",
	Callback = function(on)
		-- Connect auto farm logic here.
	end,
})
local AutoBattle = Farm:Group({
	Title = "Auto Battle", Icon = "swords", Column = 2,
})
AutoBattle:Dropdown({
	Title = "Select Skill Mode",
	Values = { "Smart", "Strongest" },
	Value = "Smart",
	Flag = "BattleSkillMode",
	Callback = function(value)
		-- Connect skill mode logic here.
	end,
})
AutoBattle:Toggle({
	Title = "Auto Battle",
	Desc = "Battle automatically in encounters",
	Icon = "swords",
	Value = false,
	Flag = "BattleAutoBattle",
	Callback = function(on)
		-- Connect auto battle logic here.
	end,
})

local Heal = Battle:Section({
	Title = "Heal", Icon = "heart-pulse",
})
local AutoHeal = Heal:Group({
	Title = "Auto Heal", Icon = "heart-pulse",
})
AutoHeal:Toggle({
	Title = "Auto Heal",
	Desc = "Heal the team when health is low",
	Icon = "heart",
	Value = false,
	Flag = "BattleAutoHeal",
	Callback = function(on)
		-- Connect auto heal logic here.
	end,
})
AutoHeal:Dropdown({
	Title = "Heal Check",
	Values = { "Lead", "Whole Team", "Any Team Member" },
	Value = "Whole Team",
	Flag = "BattleHealCheck",
	Callback = function(value)
		-- Connect heal check logic here.
	end,
})

local Catch = Battle:Section({
	Title = "Catch", Icon = "target",
})
local AutoCatch = Catch:Group({
	Title = "Auto Catch", Icon = "target",
})
AutoCatch:Toggle({
	Title = "Auto Catch",
	Desc = "Catch selected encounters automatically",
	Icon = "crosshair",
	Value = false,
	Flag = "BattleAutoCatch",
	Callback = function(on)
		-- Connect auto catch logic here.
	end,
})
AutoCatch:Toggle({
	Title = "Catch Every Shiny",
	Desc = "Always try to catch shiny encounters",
	Icon = "sparkles",
	Value = false,
	Flag = "BattleCatchEveryShiny",
	Callback = function(on)
		-- Connect shiny catch logic here.
	end,
})

-- Preview Tab: one Tab Section per finished Element,
-- so each Element can be seen and tried on its own
-- page inside this example. Only Elements that are
-- really built get a Section (Dropdown, Toggle,
-- Tracker, Code, Slider, Button, Input, Keybind,
-- Paragraph, Colorpicker, Dialog, Notification);
-- Information/Segmented join
-- later when their own stage is done. Preview
-- controls carry no Flag on purpose, so trying them
-- never writes into a saved config.
local Preview = Window:Tab({
	Title = "Preview",
	Icon = "eye",
	Desc = "One preview page per Element",
})
-- Direct Tab Tracker: above the Section buttons and
-- visible on every Preview Section. Example values
-- only, not live game data.
Preview:Tracker({
	Title = "Tab Tracker",
	Icon = "activity",
	RightText = "Tab",
	RightIcon = "map-pin",
	Columns = {
		{
			Title = "Placement",
			Rows = {
				{ Label = "Container", Value = "Tab" },
				{ Label = "Position", Value = "Above Sections" },
			},
		},
		{
			Title = "Visibility",
			Rows = {
				{ Label = "Dropdown", Value = "Visible" },
				{ Label = "Toggle", Value = "Visible" },
			},
		},
		{
			Title = "Search",
			Rows = {
				{ Label = "Query", Value = "Tab Tracker" },
				{ Label = "Scroll", Value = "Top" },
			},
		},
	},
})

local PreviewDropdown = Preview:Section({
	Title = "Dropdown", Icon = "list",
	Desc = "Search, custom icons, multi-select",
	Layout = "TwoColumn",
})
local PreviewDropdownSearch = PreviewDropdown:Group({
	Title = "Search + Icons", Icon = "search", Column = 1,
})
PreviewDropdownSearch:Dropdown({
	Title = "Search with Icons",
	Values = {
		{ Title = "Map", Icon = "map" },
		{ Title = "Fortune Star",
			Icon = "rbxassetid://100878635345503" },
		{ Title = "Locked Star", Icon = 77118607619561 },
		{ Title = "Compass", Icon = "compass" },
	},
	Value = "Map",
	Search = true,
	Callback = function(value)
		-- Preview only: value is the selected Title.
	end,
})
local PreviewDropdownVariants = PreviewDropdown:Group({
	Title = "Variants", Icon = "list", Column = 2,
})
PreviewDropdownVariants:Dropdown({
	Title = "Without Search",
	Values = { "Smart", "Strongest" },
	Value = "Smart",
	Search = false,
	Callback = function(value)
		-- Preview only: no search box in the list.
	end,
})
PreviewDropdownVariants:Dropdown({
	Title = "Multi Select",
	Values = { "Common", "Rare", "Legendary", "Mythical" },
	Value = { "Common", "Rare" },
	Multi = true,
	Callback = function(values)
		-- Preview only: values is the selected list.
	end,
})

local PreviewToggle = Preview:Section({
	Title = "Toggle", Icon = "toggle-left",
	Desc = "On, off, locked and validated rows",
})
local PreviewToggleGroup = PreviewToggle:Group({
	Title = "Toggle Variants", Icon = "toggle-left",
})
PreviewToggleGroup:Toggle({
	Title = "Toggle On",
	Desc = "Starts switched on",
	Icon = "play",
	Value = true,
	Callback = function(on)
		-- Preview only.
	end,
})
PreviewToggleGroup:Toggle({
	Title = "Toggle Off",
	Desc = "Starts switched off",
	Icon = "pause",
	Value = false,
	Callback = function(on)
		-- Preview only.
	end,
})
PreviewToggleGroup:Toggle({
	Title = "Locked Toggle",
	Desc = "User clicks are blocked",
	Icon = "lock",
	Value = false,
	Locked = true,
	Callback = function(on)
		-- Preview only: never fires from a click.
	end,
})
PreviewToggleGroup:Toggle({
	Title = "Validated Toggle",
	Desc = "Validate refuses turning this on",
	Icon = "shield",
	Value = false,
	Validate = function(nextValue)
		if nextValue then
			return false,
				"Preview: complete the requirement first."
		end
		return true
	end,
	Callback = function(on)
		-- Preview only.
	end,
})

local PreviewTracker = Preview:Section({
	Title = "Tracker", Icon = "activity",
	Desc = "Runtime stats, three columns",
})
-- Section Tracker: below the Section buttons and
-- only on this Section page. Example variables only,
-- not live game data: real
-- logic changes its own variables and Data returns
-- the latest values every Refresh seconds.
local previewState = "Idle"
local previewBattles = 0
local previewWins = 0
PreviewTracker:Tracker({
	Title = "Section Tracker",
	Icon = "activity",
	RightText = "Section",
	RightIcon = "map-pin",
	Refresh = 1,
	Data = function()
		return {
			RightText = "Section",
			Columns = {
				{
					Title = "Auto Farm",
					Rows = {
						{ Label = "State",
							Value = previewState },
						{ Label = "Battles",
							Value = previewBattles },
						{ Label = "Fled", Value = 0 },
					},
				},
				{
					Title = "Session",
					Rows = {
						{ Label = "Wins",
							Value = "+" .. previewWins },
						{ Label = "Caught", Value = "+0" },
						{ Label = "Coins", Value = "+0" },
					},
				},
				{
					Title = "Catch",
					Rows = {
						{ Label = "Chance", Value = "-" },
						{ Label = "Throws", Value = 0 },
						{ Label = "Wanted",
							Value = "70% Smart" },
					},
				},
			},
		}
	end,
})

local PreviewCode = Preview:Section({
	Title = "Code", Icon = "code",
	Desc = "Copyable code block",
	Layout = "TwoColumn",
})
local PreviewCodeCopy = PreviewCode:Group({
	Title = "Copyable", Icon = "copy", Column = 1,
})
PreviewCodeCopy:Code({
	Title = "Loadstring",
	Icon = "code",
	Code = [[local message = "Hello from Seoul UI"
print(message)
-- Long lines scroll sideways, never wrap.]],
	Copy = true,
	Callback = function()
		-- Preview only: runs after a successful copy.
	end,
})
local PreviewCodeDisplay = PreviewCode:Group({
	Title = "Display Only", Icon = "eye", Column = 2,
})
PreviewCodeDisplay:Code({
	Title = "Copy Hidden",
	Icon = "code",
	Code = [[local config = {
    Theme = "Seoul Midnight",
}]],
	Copy = false,
	Callback = function()
		-- Preview only: button hidden, Code:Copy()
		-- from code would still attempt the copy.
	end,
})

local PreviewSlider = Preview:Section({
	Title = "Slider", Icon = "sliders-horizontal",
	Desc = "Drag, type a value, float step, locked",
	Layout = "TwoColumn",
})
local PreviewSliderMain = PreviewSlider:Group({
	Title = "Slider Variants", Icon = "sliders-horizontal",
	Column = 1,
})
PreviewSliderMain:Slider({
	Title = "Heal When",
	Desc = "Heal below this team HP",
	Icon = "heart-pulse",
	Min = 5, Max = 95, Value = 40, Step = 1,
	Suffix = "%",
	Callback = function(value)
		-- Preview only: value is the stepped number.
	end,
})
PreviewSliderMain:Slider({
	Title = "Float Step",
	Desc = "Step 0.1, drag or type",
	Icon = "gauge",
	Min = 0, Max = 2, Value = 0.5, Step = 0.1,
	Callback = function(value)
		-- Preview only.
	end,
})
local PreviewSliderLocked = PreviewSlider:Group({
	Title = "Locked", Icon = "lock", Column = 2,
})
PreviewSliderLocked:Slider({
	Title = "Locked Slider",
	Desc = "Drag and typing are blocked",
	Icon = "lock",
	Min = 0, Max = 100, Value = 70, Step = 5,
	Locked = true,
	Callback = function(value)
		-- Preview only: never fires from user input.
	end,
})

local PreviewButton = Preview:Section({
	Title = "Button", Icon = "mouse-pointer-click",
	Desc = "Primary, secondary, destructive, locked",
	Layout = "TwoColumn",
})
local PreviewButtonMain = PreviewButton:Group({
	Title = "Variants", Icon = "mouse-pointer-click",
	Column = 1,
})
PreviewButtonMain:Button({
	Title = "Rejoin",
	Desc = "Primary action",
	Icon = "rotate-ccw",
	Variant = "Primary",
	Callback = function()
		-- Preview only.
	end,
})
PreviewButtonMain:Button({
	Title = "Copy Job ID",
	Desc = "Secondary action",
	Icon = "copy",
	Variant = "Secondary",
	Callback = function()
		-- Preview only.
	end,
})
local PreviewButtonLocked = PreviewButton:Group({
	Title = "Destructive + Locked", Icon = "lock",
	Column = 2,
})
PreviewButtonLocked:Button({
	Title = "Delete Config",
	Desc = "Destructive action",
	Icon = "trash-2",
	Variant = "Destructive",
	Callback = function()
		-- Preview only.
	end,
})
PreviewButtonLocked:Button({
	Title = "Locked Button",
	Desc = "Clicks show a locked toast",
	Icon = "lock",
	Locked = true,
	Callback = function()
		-- Preview only: never fires from a click.
	end,
})

local PreviewInput = Preview:Section({
	Title = "Input", Icon = "text-cursor-input",
	Desc = "Single line, textarea, locked",
	Layout = "TwoColumn",
})
local PreviewInputMain = PreviewInput:Group({
	Title = "Input Variants", Icon = "text-cursor-input",
	Column = 1,
})
PreviewInputMain:Input({
	Title = "Search Eleon",
	Desc = "Callback fires when editing finishes",
	Icon = "search",
	Value = "",
	Placeholder = "Enter text...",
	Type = "Input",
	Callback = function(value)
		-- Preview only: value is the finished text.
	end,
})
PreviewInputMain:Input({
	Title = "Notes",
	Desc = "Textarea grows, then scrolls",
	Icon = "notebook-pen",
	Value = "First line\nSecond line",
	Placeholder = "Write notes...",
	Type = "Textarea",
	Callback = function(value)
		-- Preview only.
	end,
})
local PreviewInputLocked = PreviewInput:Group({
	Title = "Locked", Icon = "lock", Column = 2,
})
PreviewInputLocked:Input({
	Title = "Locked Input",
	Desc = "Editing and clearing are blocked",
	Icon = "lock",
	Value = "Read only",
	Placeholder = "Enter text...",
	Type = "Input",
	Locked = true,
	Callback = function(value)
		-- Preview only: never fires from editing.
	end,
})

local PreviewKeybind = Preview:Section({
	Title = "Keybind", Icon = "keyboard",
	Desc = "Click, then press a key; Escape cancels",
	Layout = "TwoColumn",
})
local PreviewKeybindMain = PreviewKeybind:Group({
	Title = "Capture", Icon = "keyboard", Column = 1,
})
PreviewKeybindMain:Keybind({
	Title = "Preview Key",
	Desc = "Click, then press the new key",
	Icon = "keyboard",
	Value = Enum.KeyCode.G,
	Callback = function(key)
		-- Preview only: key is Enum.KeyCode. This
		-- does not change the Window Show/Hide key.
	end,
})
local PreviewKeybindLocked = PreviewKeybind:Group({
	Title = "Locked", Icon = "lock", Column = 2,
})
PreviewKeybindLocked:Keybind({
	Title = "Locked Keybind",
	Desc = "Capture is blocked",
	Icon = "lock",
	Value = Enum.KeyCode.H,
	Locked = true,
	Callback = function(key)
		-- Preview only: never fires from capture.
	end,
})

local PreviewParagraph = Preview:Section({
	Title = "Paragraph", Icon = "panel-top",
	Desc = "Image, thumbnail, buttons, locked",
	Layout = "TwoColumn",
})
local PreviewParagraphMain = PreviewParagraph:Group({
	Title = "With Buttons", Icon = "panel-top",
	Column = 1,
})
PreviewParagraphMain:Paragraph({
	Title = "Auto Farm Information",
	Desc = "Choose a map and grass before turning on Auto Farm. Paragraph is separate from the smaller Information block.",
	Icon = "info",
	Image = "rbxassetid://100878635345503",
	ImageSize = 30,
	Buttons = {
		{
			Title = "Open Guide",
			Icon = "book-open",
			Variant = "Primary",
			Callback = function()
				-- Preview only.
			end,
		},
		{
			Title = "Dismiss",
			Icon = "x",
			Callback = function()
				-- Preview only.
			end,
		},
	},
})
local PreviewParagraphThumb = PreviewParagraph:Group({
	Title = "Thumbnail + Locked", Icon = "image",
	Column = 2,
})
PreviewParagraphThumb:Paragraph({
	Title = "Fortune Star",
	Desc = "Thumbnail above the title and description.",
	Thumbnail = "rbxassetid://100878635345503",
	ThumbnailSize = 80,
	Locked = true,
	Buttons = {
		{
			Title = "Locked Action",
			Icon = "lock",
			Callback = function()
				-- Preview only: locked toast instead.
			end,
		},
	},
})

local PreviewColorpicker = Preview:Section({
	Title = "Colorpicker", Icon = "palette",
	Desc = "SV area, hue, transparency, hex and RGB",
	Layout = "TwoColumn",
})
local PreviewColorpickerMain = PreviewColorpicker:Group({
	Title = "Pick a Color", Icon = "palette", Column = 1,
})
PreviewColorpickerMain:Colorpicker({
	Title = "Accent Color",
	Desc = "Apply commits, Cancel keeps the old color",
	Icon = "palette",
	Value = Color3.fromRGB(53, 112, 232),
	Transparency = 0,
	Callback = function(color, transparency)
		-- Preview only: runs after Apply.
	end,
})
PreviewColorpickerMain:Colorpicker({
	Title = "Shiny Alert",
	Desc = "Starts half transparent",
	Icon = "sparkles",
	Value = Color3.fromRGB(69, 216, 242),
	Transparency = 0.5,
	Callback = function(color, transparency)
		-- Preview only.
	end,
})
local PreviewColorpickerLocked =
	PreviewColorpicker:Group({
		Title = "Locked", Icon = "lock", Column = 2,
	})
PreviewColorpickerLocked:Colorpicker({
	Title = "Locked Color",
	Desc = "The picker cannot open",
	Icon = "lock",
	Value = Color3.fromRGB(122, 46, 58),
	Transparency = 0,
	Locked = true,
	Callback = function(color, transparency)
		-- Preview only: never fires from the picker.
	end,
})

local PreviewDialog = Preview:Section({
	Title = "Dialog", Icon = "message-square",
	Desc = "Reusable modal, Confirm and destructive",
	Layout = "TwoColumn",
})
local PreviewDialogConfirm = PreviewDialog:Group({
	Title = "Confirm", Icon = "circle-check", Column = 1,
})
local previewConfirmDialog = Window:Dialog({
	Icon = "circle-check",
	IconThemed = true,
	Title = "Apply changes?",
	Content = "This Dialog object can be shown again "
		.. "after it closes. Cancel keeps everything "
		.. "as it is.",
	Buttons = {
		{
			Title = "Cancel",
			Variant = "Tertiary",
			Callback = function()
				Window:Notify({
					Title = "Dialog cancelled",
					Content = "Nothing was changed.",
					Kind = "Info",
				})
			end,
		},
		{
			Title = "Confirm",
			Icon = "check",
			Variant = "Primary",
			Callback = function()
				Window:Notify({
					Title = "Confirmed",
					Content = "The Dialog Callback ran.",
					Kind = "Success",
				})
			end,
		},
	},
})
PreviewDialogConfirm:Button({
	Title = "Show Confirm Dialog",
	Desc = "Confirm / Cancel, reusable object",
	Icon = "message-square",
	Variant = "Primary",
	Callback = function()
		previewConfirmDialog:Show()
	end,
})
local PreviewDialogDestructive = PreviewDialog:Group({
	Title = "Destructive", Icon = "trash-2", Column = 2,
})
local previewDeleteDialog = Window:Dialog({
	Icon = "triangle-alert",
	Title = "Delete everything?",
	Content = "This cannot be undone.",
	Buttons = {
		{
			Title = "Cancel",
			Variant = "Tertiary",
			Callback = function()
				-- Preview only.
			end,
		},
		{
			Title = "Delete",
			Icon = "trash-2",
			Variant = "Destructive",
			Callback = function()
				Window:Notify({
					Title = "Deleted",
					Content = "Preview only: nothing "
						.. "was really deleted.",
					Kind = "Error",
				})
			end,
		},
	},
})
PreviewDialogDestructive:Button({
	Title = "Show Delete Dialog",
	Desc = "Destructive variant, Cancel hover red",
	Icon = "trash-2",
	Variant = "Destructive",
	Callback = function()
		previewDeleteDialog:Show()
	end,
})

local PreviewNotification = Preview:Section({
	Title = "Notification", Icon = "bell",
	Desc = "Modern toast, kinds, merge, long content",
	Layout = "TwoColumn",
})
local PreviewNotifyKinds = PreviewNotification:Group({
	Title = "Kinds", Icon = "bell", Column = 1,
})
PreviewNotifyKinds:Button({
	Title = "Info",
	Desc = "Default kind, accent chip",
	Icon = "info",
	Callback = function()
		SeoulUI:Notify({
			Title = "Information",
			Content = "A calm heads-up that fades away.",
			Kind = "Info",
			Duration = 4,
		})
	end,
})
PreviewNotifyKinds:Button({
	Title = "Success",
	Desc = "Green chip and progress",
	Icon = "circle-check",
	Callback = function()
		SeoulUI:Notify({
			Title = "Config saved",
			Content = "Your settings are stored safely.",
			Kind = "Success",
			Duration = 4,
		})
	end,
})
PreviewNotifyKinds:Button({
	Title = "Warning",
	Desc = "Yellow chip, needs attention",
	Icon = "triangle-alert",
	Callback = function()
		SeoulUI:Notify({
			Title = "Complete first",
			Content = "Choose a map and grass first.",
			Kind = "Warning",
			Duration = 5,
		})
	end,
})
PreviewNotifyKinds:Button({
	Title = "Error",
	Desc = "Red chip, something failed",
	Icon = "circle-x",
	Callback = function()
		SeoulUI:Notify({
			Title = "Could not load",
			Content = "Check your connection and retry.",
			Kind = "Error",
			Duration = 5,
		})
	end,
})
local PreviewNotifyMore = PreviewNotification:Group({
	Title = "More", Icon = "sparkles", Column = 2,
})
PreviewNotifyMore:Button({
	Title = "Long Content",
	Desc = "Wrapped text, taller toast",
	Icon = "align-left",
	Callback = function()
		Window:Notify({
			Title = "A longer notification title "
				.. "that wraps neatly",
			Content = "Hover this toast to pause its "
				.. "progress bar. The text wraps inside "
				.. "the card, the close X stays reachable, "
				.. "and the same entry lands in the bell "
				.. "Notifications log as unread.",
			Icon = "sparkles",
			Kind = "Info",
			Duration = 8,
		})
	end,
})
PreviewNotifyMore:Button({
	Title = "Spam Merge ×5",
	Desc = "Five identical toasts merge into one",
	Icon = "layers",
	Callback = function()
		for _ = 1, 5 do
			Window:Notify({
				Title = "Shiny found",
				Content = "Identical repeats merge "
					.. "with an ×N badge.",
				Icon = "sparkles",
				Kind = "Success",
				Duration = 5,
			})
		end
	end,
})
PreviewNotifyMore:Button({
	Title = "Custom Icon",
	Desc = "Asset id icon in the chip",
	Icon = "image",
	Callback = function()
		Window:Notify({
			Title = "Fortune Star",
			Content = "Asset icons are never tinted.",
			Icon = "rbxassetid://100878635345503",
			Kind = "Info",
			Duration = 4,
		})
	end,
})

-- UI structure API reminders:
-- Window:SelectHome() -- Home page (sidebar logo click)
-- Battle:Select()     -- Tab, by object; titles may repeat
-- Farm:Select()       -- Tab Section, same shape as Tab
-- Farm:SetLayout("OneColumn") -- Groups stack top-to-bottom
-- Farm:SetLayout("TwoColumn") -- Groups left/right
-- Battle:Lock()       -- user click/Search blocked,
-- Battle:Unlock()     -- Select() from code still works
-- Battle:LockAll()    -- lock this tab's Elements
-- AutoFarm:LockAll()  -- lock one Group's Elements
-- AutoFarm:Destroy()  -- page reflows, canvas shrinks
-- Battle:Destroy()    -- Home can never be destroyed
-- Icons also accept "rbxassetid://..." or a numeric id.

-- Popup example (UI category, modal; not shown on
-- execute). SeoulUI:Popup targets the current Window;
-- Window:Popup is the same popup bound to this Window.
-- Buttons: at most 3, Variant Primary / Secondary /
-- Tertiary / Destructive, Icon accepts a Lucide name,
-- "rbxassetid://..." or a numeric id. No Buttons means
-- one Primary "OK". The user must pick a button: tap
-- outside, header X and Escape never close it. On pick
-- the popup closes first, then Callback runs (pcall),
-- then the next queued Popup shows.
-- SeoulUI:Popup({
--     Title = "Delete everything?",
--     Icon = "triangle-alert",
--     Content = "This cannot be undone.",
--     Buttons = {
--         {
--             Title = "Cancel",
--             Variant = "Tertiary",
--             Callback = function()
--                 -- ...
--             end,
--         },
--         {
--             Title = "Continue",
--             Icon = "arrow-right",
--             Variant = "Primary",
--             Callback = function()
--                 -- ...
--             end,
--         },
--         {
--             Title = "Delete",
--             Variant = "Destructive",
--             Callback = function()
--                 -- ...
--             end,
--         },
--     },
-- })

-- Dialog example (UI category): reusable Popup object.
-- local dialog = Window:Dialog({
--     Icon = "bird", IconThemed = true,
--     Title = "Dialog Title", Content = "Content Text",
--     Buttons = {
--         {
--             Title = "Confirm", Variant = "Primary",
--             Callback = function()
--                 -- ...
--             end,
--         },
--         {
--             Title = "Cancel", Variant = "Tertiary",
--             Callback = function()
--                 -- ...
--             end,
--         },
--     },
-- })
-- dialog:Show()   -- queues on the Popup modal engine
-- dialog:Close()  -- programmatic, safe anytime
-- dialog:Destroy()

-- Notification example (UI category): modern toast at
-- the bottom-right + bell log entry. Kind is Info /
-- Success / Warning / Error; Duration clamps 1..15.
-- SeoulUI:Notify({
--     Title = "Notification Title",
--     Content = "Notification Content example!",
--     Icon = "bird", Duration = 3, Kind = "Info",
-- })
-- Window:Notify({ Title = "Saved", Kind = "Success" })

-- Theme example (API only, no Settings picker). Built-in
-- themes: "Midnight Blue" (original default) and
-- "Seoul Midnight" (richer navy, active in this example).
-- SeoulUI:SetTheme("Midnight Blue") returns to the original.
-- SeoulUI:AddTheme({
--     Name = "My Theme",
--     Accent = SeoulUI:Gradient({
--         ["0"] = { Color = Color3.fromHex("#7C3AED"), Transparency = 0 },
--         ["100"] = { Color = Color3.fromHex("#C084FC"), Transparency = 0 },
--     }, { Rotation = 45 }),
--     Background = Color3.fromHex("#12081F"),
--     Panel = Color3.fromHex("#1E1033"),
--     Element = Color3.fromHex("#2E1A4D"),
--     Button = Color3.fromHex("#2E1A4D"),
--     Outline = Color3.fromHex("#4C2A85"),
--     Text = Color3.fromHex("#FFFFFF"),
--     Muted = Color3.fromHex("#C4B5FD"),
--     Icon = Color3.fromHex("#A78BFA"),
-- })
-- SeoulUI:SetTheme("My Theme")  -- recolors the whole UI live
-- SeoulUI:SetTheme("Midnight Blue")  -- back to default
-- local name, tokens = SeoulUI:GetTheme()  -- active name + tokens
-- print(name, tokens.Accent, SeoulUI:GetThemes())
-- local off = SeoulUI:OnThemeChanged(function(themeName)
--     print("Theme is now", themeName)
-- end)
-- off()  -- unsubscribe
-- SeoulUI:RemoveTheme("My Theme")  -- not while active;
-- built-in themes can never be removed. Colors may be Color3
-- or "#RRGGBB" strings; unknown tokens / wrong values warn
-- and are ignored, SetTheme of an unknown name warns and
-- changes nothing. CreateWindow also accepts
-- Theme = "My Theme" or a partial theme table.

-- Config example (not auto-loaded):
-- local config = Window.ConfigManager:CreateConfig("example")
-- config:Save()  -- writes SeoulUI/SeoulHub/config/example.json
-- config:Load()  -- applies it and fires each Callback

return Window
