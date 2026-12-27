--!nonstrict
-- Seoul UI Example
-- Home + Preview demonstration. The callbacks are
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
	-- Trying Seoul Violet; "Midnight Blue" and
	-- "Seoul Midnight" remain available via SetTheme.
	Theme = "Seoul Violet",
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

-- Preview is the only Tab in this example (the Home
-- page built by CreateWindow is shown first, opened
-- again from the sidebar logo; Preview becomes active
-- when clicked). One Tab Section per finished Element,
-- so each Element can be seen and tried on its own
-- page inside this example. Only Elements that are
-- really built get a Section (Dropdown, Toggle,
-- Tracker, Code, Slider, Button, Input, Keybind,
-- Paragraph, Colorpicker, Segmented, CardGrid,
-- Pager, Dialog, Notification). Divider and
-- Information have no Section of their own: Divider
-- is shown on the Tracker page and Information
-- inside the Paragraph and CardGrid pages, so all
-- 15 Elements appear. Preview controls
-- carry no Flag on purpose, so trying them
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

-- Divider directly on a Section: full page width,
-- display only (no Flag, no Callback).
PreviewTracker:Divider({
	Title = "Live Session",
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
    Theme = "Seoul Violet",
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
	Desc = "Information, image, thumbnail, buttons",
	Layout = "TwoColumn",
})
local PreviewParagraphMain = PreviewParagraph:Group({
	Title = "With Buttons", Icon = "panel-top",
	Column = 1,
})
PreviewParagraphMain:Paragraph({
	Title = "Auto Farm Information",
	Desc = "Choose a map and grass before turning on Auto Farm.",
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

-- Information is its own plain Element: bold Title
-- and wrapped muted Desc, no box of its own.
local PreviewParagraphInformation = PreviewParagraph:Group({
	Title = "Information", Icon = "info",
	Column = 2,
})
PreviewParagraphInformation:Information({
	Title = "Wild Information",
	Desc = "Farm Eleons in grass patches. Pick a grass yourself to lock it, or let Best Chance rotate.",
})
PreviewParagraphInformation:Information({
	Title = "Enraged Information",
	Desc = "Farm visible Enraged Eleons on this map, at or below the level limit. Empty selection means any.",
})
PreviewParagraphInformation:Information({
	Title = "Keeper Information",
	Desc = "Battle Keeper trainers up to your average team level, then again when their rest ends.",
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

local PreviewSegmented = Preview:Section({
	Title = "Segmented", Icon = "layout-grid",
	Desc = "Dynamic Group, icons, locked",
	Layout = "TwoColumn",
})
local PreviewSegmentedMain = PreviewSegmented:Group({
	Title = "Auto Farm", Icon = "target", Column = 1,
})
-- Dynamic Group example: every Element is created once
-- in this same Group, and the Segmented Callback only
-- shows/hides the set for the chosen Farm Target.
-- Hidden Elements take no height, so the Group and the
-- page canvas shrink/grow with no dead space, and each
-- choice keeps its value while switching back and
-- forth. Preview only: no Flag, nothing is saved.
local PreviewFarmElements = {
	Wild = {}, Enraged = {}, Keeper = {},
}
local function showPreviewFarmTarget(target)
	for name, elements in pairs(PreviewFarmElements) do
		for _, element in ipairs(elements) do
			element:SetVisible(name == target)
		end
	end
end
PreviewSegmentedMain:Segmented({
	Title = "Farm Target",
	Values = { "Wild", "Enraged", "Keeper" },
	Value = "Wild",
	Callback = function(value)
		-- Preview only: swap the Elements below.
		showPreviewFarmTarget(value)
	end,
})
table.insert(PreviewFarmElements.Wild,
	PreviewSegmentedMain:Dropdown({
		Title = "Select Grass",
		Values = { "Grass A", "Grass B", "Grass C" },
		Value = "Grass A",
		Callback = function(value)
			-- Preview only.
		end,
	}))
table.insert(PreviewFarmElements.Wild,
	PreviewSegmentedMain:Dropdown({
		Title = "Select Eleons",
		Values = { "Eleon A", "Eleon B", "Eleon C" },
		Value = {},
		Multi = true,
		Callback = function(values)
			-- Preview only.
		end,
	}))
table.insert(PreviewFarmElements.Wild,
	PreviewSegmentedMain:Toggle({
		Title = "Auto Farm Wild",
		Desc = "Grass encounters",
		Icon = "sprout",
		Value = false,
		Callback = function(value)
			-- Preview only.
		end,
	}))
table.insert(PreviewFarmElements.Enraged,
	PreviewSegmentedMain:Dropdown({
		Title = "Select Enraged",
		Values = { "Eleon A", "Eleon B", "Eleon C" },
		Value = {},
		Multi = true,
		Callback = function(values)
			-- Preview only.
		end,
	}))
table.insert(PreviewFarmElements.Enraged,
	PreviewSegmentedMain:Toggle({
		Title = "Shiny Only",
		Desc = "Skip non-shiny Enraged",
		Icon = "sparkles",
		Value = false,
		Callback = function(value)
			-- Preview only.
		end,
	}))
table.insert(PreviewFarmElements.Enraged,
	PreviewSegmentedMain:Toggle({
		Title = "Auto Farm Enraged",
		Desc = "Visible overworld Eleons",
		Icon = "flame",
		Value = false,
		Callback = function(value)
			-- Preview only.
		end,
	}))
table.insert(PreviewFarmElements.Keeper,
	PreviewSegmentedMain:Dropdown({
		Title = "Select Keeper",
		Values = { "Keeper A", "Keeper B", "Keeper C" },
		Value = {},
		Multi = true,
		Callback = function(values)
			-- Preview only.
		end,
	}))
table.insert(PreviewFarmElements.Keeper,
	PreviewSegmentedMain:Toggle({
		Title = "Auto Keeper",
		Desc = "Rematch ready Keepers",
		Icon = "swords",
		Value = false,
		Callback = function(value)
			-- Preview only.
		end,
	}))
showPreviewFarmTarget("Wild")
local PreviewSegmentedLocked = PreviewSegmented:Group({
	Title = "Variants", Icon = "lock", Column = 2,
})
PreviewSegmentedLocked:Segmented({
	Title = "Skill Mode",
	Desc = "Locked: clicks show a toast",
	Icon = "swords",
	Values = { "Smart", "Strongest" },
	Value = "Smart",
	Locked = true,
	Callback = function(value)
		-- Preview only: never fires while locked.
	end,
})
PreviewSegmentedLocked:Segmented({
	Title = "Heal Check",
	Values = {
		{ Title = "Lead", Value = "LeadOnly" },
		{ Title = "Team", Value = "WholeTeam" },
		{ Title = "Any", Value = "AnyMember" },
	},
	Value = "WholeTeam",
	Callback = function(value)
		-- Preview only: value differs from the label.
	end,
})
PreviewSegmentedLocked:Segmented({
	Title = "Movement Mode",
	Desc = "Two choices with icons",
	Values = {
		{ Title = "Teleport", Icon = "sparkles" },
		{ Title = "Walk", Icon = "mouse-pointer-click" },
	},
	Value = "Teleport",
	Callback = function(value)
		-- Preview only.
	end,
})

local PreviewCardGrid = Preview:Section({
	Title = "CardGrid", Icon = "layout-grid",
	Desc = "Slot cards, empty slots, locked",
})
local PreviewParty = PreviewCardGrid:Group({
	Title = "Party", Icon = "users",
	HeaderAction = {
		Title = "Open Eleon Storage",
		Icon = "archive", IconSize = 24,
		Width = 180, Height = 36, Y = 12,
		Callback = function()
			Window:Notify({
				Title = "Open Eleon Storage",
				Content = "Preview only.",
				Icon = "archive", Kind = "Info",
				Duration = 3,
			})
		end,
	},
})
PreviewParty:Information({
	Title = "Party Information",
	Desc = "Your active team. Party Eleons cannot be released.",
	TitleTextSize = 12, DescTextSize = 11,
	TitleHeight = 18, DescLineHeight = 15,
})
PreviewParty:CardGrid({
	Title = "Party",
	Columns = 3,
	Slots = 6,
	EmptyText = "Empty slot",
	CardHeight = 80, Gap = 8, ImageSize = 64,
	Padding = 8, TextGap = 8,
	TitleY = 8, DescY = 28, MetaY = 46,
	TitleTextSize = 13, DescTextSize = 11,
	MetaTextSize = 11, EmptyTextSize = 12,
	EmptyX = 16, EmptyY = 30,
	Background = "Tab", HoverBackground = "SheetTop",
	MetaColor = "Dim",
	Items = {
		{
			Title = "Scovello Lv.21",
			Desc = "Scorch · Headstrong",
			Meta = "HP 39",
			Icon = "flame",
			Value = "scovello",
		},
		{
			Title = "Telafold Lv.19",
			Desc = "Readjust · Imaginative",
			Meta = "HP 56",
			Icon = "sprout",
			Value = "telafold",
		},
		{
			Title = "Symphonifly Lv.17",
			Desc = "Unfiltered · Perceptive",
			Meta = "HP 53",
			Icon = "music",
			Value = "symphonifly",
		},
	},
	Callback = function(slot, item)
		Window:Notify({
			Title = "Slot " .. slot,
			Content = item and item.Title
				or "Empty slot",
			Icon = "layout-grid",
			Kind = "Info",
			Duration = 3,
		})
	end,
})
PreviewParty:Pager({
	Title = "Team",
	Compact = true, LabelWidth = 90,
	Value = 1,
	Min = 1,
	Max = 6,
	Format = "Team %d",
	Callback = function(value)
		Window:Notify({
			Title = "Team " .. value,
			Content = "Preview only: the grid keeps "
				.. "showing the same slots.",
			Icon = "users",
			Kind = "Info",
			Duration = 3,
		})
	end,
})
local PreviewCardGridLocked = PreviewCardGrid:Group({
	Title = "Locked Cards", Icon = "lock",
})
PreviewCardGridLocked:CardGrid({
	Title = "Locked Cards",
	Desc = "One locked card, one empty slot",
	Columns = 3,
	Slots = 3,
	EmptyText = "Empty slot",
	Items = {
		{
			Title = "Cutiquill Lv.5",
			Desc = "Preview card",
			Meta = "HP 18",
			Icon = "leaf",
			Value = "cutiquill",
		},
		{
			Title = "Locked Card",
			Desc = "Clicks show a toast",
			Meta = "Locked",
			Icon = "lock",
			Locked = true,
		},
	},
	Callback = function(slot, item)
		Window:Notify({
			Title = "Slot " .. slot,
			Content = item and item.Title
				or "Empty slot",
			Icon = "layout-grid",
			Kind = "Info",
			Duration = 3,
		})
	end,
})



local PreviewPager = Preview:Section({
	Title = "Pager", Icon = "arrow-left-right",
	Desc = "Previous / label / next, bounds, wrap, locked",
	Layout = "TwoColumn",
})
local PreviewPagerMain = PreviewPager:Group({
	Title = "Team + Box", Icon = "users", Column = 1,
})
PreviewPagerMain:Pager({
	Title = "Team",
	Value = 1,
	Min = 1,
	Max = 6,
	Format = "Team %d",
	Desc = "Arrows dim at Team 1 and Team 6",
	Callback = function(value)
		Window:Notify({
			Title = "Team " .. value,
			Content = "Preview only.",
			Icon = "users",
			Kind = "Info",
			Duration = 3,
		})
	end,
})
PreviewPagerMain:Pager({
	Title = "Box",
	Value = 1,
	Min = 1,
	Max = 4,
	Format = "Box %d",
	Wrap = true,
	Desc = "Wrap: Box 4 goes back to Box 1",
	Callback = function(value)
		Window:Notify({
			Title = "Box " .. value,
			Content = "Preview only.",
			Icon = "package",
			Kind = "Info",
			Duration = 3,
		})
	end,
})
local PreviewPagerValues = PreviewPager:Group({
	Title = "Page + Values", Icon = "file-text", Column = 2,
})
PreviewPagerValues:Pager({
	Title = "Difficulty",
	Values = { "Easy", "Normal", "Hard", "Expert" },
	Value = "Normal",
	Desc = "Values list, Callback gets the value",
	Callback = function(value)
		Window:Notify({
			Title = value,
			Content = "Preview only.",
			Icon = "gauge",
			Kind = "Info",
			Duration = 3,
		})
	end,
})
PreviewPagerValues:Pager({
	Title = "Page",
	Value = 2,
	Min = 1,
	Max = 5,
	Format = "Page %d",
	Locked = true,
	Desc = "Locked: clicks show a toast",
	Callback = function(value)
		-- Locked in Preview; never fires from clicks.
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
					.. "into one toast.",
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
-- Preview:Select()    -- Tab, by object; titles may repeat
-- PreviewPager:Select() -- Tab Section, same shape as Tab
-- PreviewPager:SetLayout("OneColumn") -- Groups stack
-- PreviewPager:SetLayout("TwoColumn") -- Groups left/right
-- Preview:Lock()      -- user click/Search blocked,
-- Preview:Unlock()    -- Select() from code still works
-- Preview:LockAll()   -- lock this tab's Elements
-- PreviewPagerMain:LockAll() -- lock one Group's Elements
-- PreviewPagerMain:Destroy() -- page reflows, canvas shrinks
-- Preview:Destroy()   -- Home can never be destroyed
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
-- themes: "Midnight Blue" (original default),
-- "Seoul Midnight" (richer navy), and "Seoul Violet"
-- (deep violet, active in this example).
-- SeoulUI:SetTheme("Midnight Blue") returns to the original.
-- SeoulUI:SetTheme("Seoul Midnight") returns to richer navy.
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
-- SeoulUI:SetTheme({ Name = "My Theme",
--     Accent = "#7C3AED" }) also registers the table
-- (unnamed tables become "Custom") and applies it;
-- re-setting a known name refreshes its values.

-- Config example (not auto-loaded):
-- local config = Window.ConfigManager:CreateConfig("example")
-- config:Save()  -- writes SeoulUI/SeoulHub/config/example.json
-- config:Load()  -- applies it and fires each Callback

return Window
