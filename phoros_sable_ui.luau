--!nonstrict
-- ============================================================================
-- Phoros × SableUI v2.2 — Complete 10-Tab Preview (does NOT touch main!)
-- Matches reference frosted glass design:
--   • Exact monochrome Lucide rbxassetid:// icons from main (Home=house!)
--   • True 24-triangle gap-free 3D metallic 6-point star (zero windmill gaps)
--   • Smooth 28-seg vector icons (zero tofu boxes, zero dashed arcs)
--   • Fixed LayoutOrder (Dark ⌄, Open Dashboard ↗, Join Discord ↗)
--   • ALL 10 tabs fully populated from never_atlas_clean.luau (v1.3.88)
-- ============================================================================

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer

-- Load SableUI v2.2 from separate sable-ui-preview branch (cache-busted + pcall-safe)
local SABLE_URL = "https://raw.githubusercontent.com/Ichigi763/atlasbss-clean/dc8f8fe/SableUI.lua"
local okHttp, sableSrc = pcall(game.HttpGet, game, SABLE_URL)
assert(okHttp and type(sableSrc) == "string" and #sableSrc > 0, "Failed to fetch SableUI: " .. tostring(sableSrc))
local sableChunk, compileErr = loadstring(sableSrc)
assert(sableChunk, "Failed to compile SableUI: " .. tostring(compileErr))
local SableUI = sableChunk()
assert(type(SableUI) == "table" and type(SableUI.CreateWindow) == "function", "Invalid SableUI module")

local Window = SableUI.CreateWindow({
	Title = "Phoros",
	Version = "v1.3.88",
	Theme = "Dark",
	Size = Vector2.new(960, 608),
	MinSize = Vector2.new(820, 480),
	SidebarWidth = 192,
	SearchIcon = "rbxassetid://10734943674", -- exact search icon from main
	ToggleKey = Enum.KeyCode.RightShift,
	MobileButton = true,
})

-- BSS field & planter option icons (sprite atlas cached as a custom asset; optional)
local BSS_ATLAS_COLS, BSS_ATLAS_CELL = 8, 40
local function LoadBssIconAtlas()
	local gca = (typeof(getcustomasset) == "function" and getcustomasset) or (typeof(getsynasset) == "function" and getsynasset)
	if not gca then return nil end
	local fname = "phoros_bss_icons_v1.png"
	local has = false
	if typeof(isfile) == "function" then
		local okf, res = pcall(isfile, fname)
		has = okf and res == true
	end
	if not has and typeof(writefile) == "function" then
		local ok, bytes = pcall(game.HttpGet, game, "https://raw.githubusercontent.com/Ichigi763/atlasbss-clean/sable-ui-preview/phoros_bss_icons.png")
		if ok and type(bytes) == "string" and #bytes > 500 then
			local okw = pcall(writefile, fname, bytes)
			has = okw
		end
	end
	if not has then return nil end
	local okAsset, asset = pcall(gca, fname)
	if okAsset and type(asset) == "string" and #asset > 0 then return asset end
	return nil
end
local bssAtlasAsset = LoadBssIconAtlas()
if bssAtlasAsset then
	local iconCells = {
		-- fields
		["Pine Tree Forest"] = 0, ["Blue Flower Field"] = 1, ["Bamboo Field"] = 2, ["Stump Field"] = 3,
		["Pepper Patch"] = 4, ["Coconut Field"] = 5, ["Sunflower Field"] = 6, ["Dandelion Field"] = 7,
		["Mushroom Field"] = 8, ["Clover Field"] = 9, ["Spider Field"] = 10, ["Strawberry Field"] = 11,
		["Rose Field"] = 12, ["Cactus Field"] = 13, ["Pumpkin Patch"] = 14, ["Pineapple Patch"] = 15,
		["Mountain Top Field"] = 16,
		-- planters
		["Paper Planter"] = 17, ["Ticket Planter"] = 18, ["Sticker Planter"] = 19, ["Festive Planter"] = 20,
		["Plastic Planter"] = 21, ["Candy Planter"] = 22, ["Red Clay Planter"] = 23, ["Blue Clay Planter"] = 24,
		["Tacky Planter"] = 25, ["Pesticide Planter"] = 26, ["Petal Planter"] = 27, ["Heat-Treated Planter"] = 28,
		["Hydroponic Planter"] = 29, ["The Planter Of Plenty"] = 30,
	}
	local map = {}
	for name, idx in pairs(iconCells) do
		map[name] = {
			Image = bssAtlasAsset,
			Offset = Vector2.new((idx % BSS_ATLAS_COLS) * BSS_ATLAS_CELL, math.floor(idx / BSS_ATLAS_COLS) * BSS_ATLAS_CELL),
			Size = Vector2.new(BSS_ATLAS_CELL, BSS_ATLAS_CELL),
		}
	end
	Window.OptionIcons = map
end


local StatusHUD = Window:CreateStatusWidget({ Title = "Phoros Active", Visible = false })
StatusHUD:SetLine("field", "Field", "Pine Tree Forest")
StatusHUD:SetLine("hph", "Hourly", "0")
StatusHUD:SetLine("fps", "FPS Cap", "40")

-- Shared preview state
local state = {
	running = false,
	field = "Pine Tree Forest",
	pattern = "CornerXSnake",
	fpsCap = 40,
	startHoney = nil,
	startTime = os.clock(),
	antiLag = false,
	origQuality = nil,
	origShadows = nil,
	origFogEnd = nil,
}

local function getHoney()
	local ok, val = pcall(function()
		local cs = LocalPlayer:FindFirstChild("CoreStats")
		local h = cs and cs:FindFirstChild("Honey")
		if h then return tonumber(h.Value) end
		return nil
	end)
	if ok then return val end
	return nil
end

local function fmtSplit(n)
	n = tonumber(n) or 0
	local abs = math.abs(n)
	if abs >= 1e12 then return string.format("%.2f", n / 1e12), "T" end
	if abs >= 1e9 then return string.format("%.2f", n / 1e9), "B" end
	if abs >= 1e6 then return string.format("%.2f", n / 1e6), "M" end
	if abs >= 1e3 then return string.format("%.2f", n / 1e3), "K" end
	return string.format("%.0f", n), ""
end

local function fmtTime(sec)
	sec = math.max(0, math.floor(sec))
	local h = math.floor(sec / 3600)
	local m = math.floor((sec % 3600) / 60)
	local s = sec % 60
	return string.format("%02d:%02d:%02d", h, m, s)
end

state.startHoney = getHoney()

local function applyFpsCap(fps)
	fps = math.clamp(math.floor(tonumber(fps) or 40), 1, 120)
	state.fpsCap = fps
	StatusHUD:SetLine("fps", "FPS Cap", tostring(fps))
	if typeof(setfpscap) == "function" then
		pcall(setfpscap, fps)
	elseif typeof(set_fps_cap) == "function" then
		pcall(set_fps_cap, fps)
	end
end

local function notifyPreview(title, desc)
	Window:Notify({ Title = title, Description = desc or "Preview mode (UI only)." })
end

-- Shared BSS option lists
local FIELDS = {
	"Pine Tree Forest", "Blue Flower Field", "Bamboo Field", "Stump Field",
	"Pepper Patch", "Coconut Field", "Sunflower Field", "Dandelion Field",
	"Mushroom Field", "Clover Field", "Spider Field", "Strawberry Field",
	"Rose Field", "Cactus Field", "Pumpkin Patch", "Pineapple Patch", "Mountain Top Field",
}
local FIELDS_NONE = { "None" }
for _, f in ipairs(FIELDS) do table.insert(FIELDS_NONE, f) end

local PLANTERS = {
	"Paper Planter", "Ticket Planter", "Sticker Planter", "Festive Planter",
	"Plastic Planter", "Candy Planter", "Red Clay Planter", "Blue Clay Planter",
	"Tacky Planter", "Pesticide Planter", "Petal Planter", "Heat-Treated Planter",
	"Hydroponic Planter", "The Planter Of Plenty",
}
local MASKS = { "Diamond Mask", "Demon Mask", "Gummy Mask", "Bubble Mask", "Fire Mask" }
local NECTARS = { "Comforting", "Motivating", "Satisfying", "Refreshing", "Invigorating" }
local TOKENS = {
	"Blue Boost", "Red Boost", "Focus", "Melody", "Baby Love", "Inspire",
	"Haste", "Token Link", "Rage", "Precision", "Fuzz Bombs", "Pollen Haze",
	"Inflate Balloon", "Surprise Party", "Mark Surge", "Honey Mark", "Pollen Mark",
	"Snowflake", "Gingerbread Bear", "Triangulate", "Inferno", "Summon Frog",
}
local LOBS = {
	"All", "Inspire", "Focus", "Melody", "Blue Boost", "Red Boost", "Baby Love",
	"Haste", "Token Link", "Rage", "Precision", "Flame Fuel", "Dark Heat", "Bear Morph", "Festive Gift",
}
local BEES = {
	"Buoyant Bee", "Tadpole Bee", "Fuzzy Bee", "Precise Bee", "Spicy Bee", "Vector Bee",
	"Bear Bee", "Cobalt Bee", "Crimson Bee", "Digital Bee", "Festive Bee", "Gummy Bee",
	"Photon Bee", "Puppy Bee", "Tabby Bee", "Vicious Bee", "Windy Bee",
	"Baby Bee", "Carpenter Bee", "Diamond Bee", "Music Bee", "Ninja Bee", "Shy Bee",
}
local QUEST_GIVERS = {
	"Black Bear", "Brown Bear", "Mother Bear", "Panda Bear", "Science Bear",
	"Dapper Bear", "Polar Bear", "Bucko Bee", "Riley Bee", "Honey Bee",
	"Spirit Bear", "Onett", "Bee Bear", "Gummy Bear", "Stick Bug",
}
local BOOSTERS = {
	"Blue Field Booster", "Red Field Booster", "Field Booster",
	"Blue Berry", "Strawberry", "Wealth Clock",
}

-- Modals
local BeeModal = Window:AddBeeModal({
	Title = "Target Bees",
	Default = { "Buoyant Bee", "Tadpole Bee", "Fuzzy Bee" },
	Callback = function(list)
		Window:Notify({ Title = "Bees Updated", Description = table.concat(list, ", ") })
	end,
})

local function makeAmuletModal(title, stats)
	return Window:AddAmuletModal({
		Title = title,
		Stats = stats,
		Callback = function(st)
			Window:Notify({ Title = title, Description = tostring(st.Slot) .. " (" .. tostring(st.Passive1) .. ")" })
		end,
	})
end

local StarAmuletModal = makeAmuletModal("Star Amulet", {
	{ Name = "Blue Pollen", Min = 60, Enabled = true, Suffix = "%" },
	{ Name = "Convert Rate", Min = 1.2, Enabled = true, Suffix = "x" },
	{ Name = "Crit Chance", Min = 6, Enabled = true, Suffix = "%" },
	{ Name = "Bee Ability Rate", Min = 5, Enabled = false, Suffix = "%" },
})
local MoonAmuletModal = makeAmuletModal("Moon Amulet", {
	{ Name = "Bond from Treats", Min = 10, Enabled = true, Suffix = "%" },
	{ Name = "Honey Per Pollen", Min = 6, Enabled = true, Suffix = "%" },
})
local KBAmuletModal = makeAmuletModal("King Beetle Amulet", {
	{ Name = "Convert Rate", Min = 10, Enabled = true, Suffix = "%" },
	{ Name = "Blue Field Pollen", Min = 20, Enabled = false, Suffix = "%" },
})
local AntAmuletModal = makeAmuletModal("Ant Amulet", {
	{ Name = "Crit Chance", Min = 2, Enabled = true, Suffix = "%" },
	{ Name = "Crit Power", Min = 30, Enabled = true, Suffix = "%" },
})
local ShellAmuletModal = makeAmuletModal("Shell Amulet", {
	{ Name = "Goo", Min = 10, Enabled = true, Suffix = "%" },
	{ Name = "Pollen", Min = 4, Enabled = true, Suffix = "%" },
})
local StickAmuletModal = makeAmuletModal("Stick Bug Amulet", {
	{ Name = "Convert Rate", Min = 10, Enabled = true, Suffix = "%" },
	{ Name = "Blue Pollen", Min = 15, Enabled = false, Suffix = "%" },
})
local CogAmuletModal = makeAmuletModal("Cog Amulet", {
	{ Name = "Blue Pollen", Min = 20, Enabled = true, Suffix = "%" },
	{ Name = "Bee Attack", Min = 3, Enabled = true, Suffix = "" },
})

-- Exact 10 Phoros tabs with corrected house icon on Home + farming icon on Farming
local Home = Window:AddTab({ Name = "Home", Icon = "rbxassetid://10723407389" })
Window:AddCategory("Activities")
local Farming = Window:AddTab({
	Name = "Farming", Icon = "rbxassetid://10734965572",
	PageTitle = "Farming", SearchPlaceholder = "Search settings",
	SubTabs = { "Field", "Tokens", "Priorities", "Convert", "Sprouts & Puffs" },
	DefaultSubTab = "Field",
})
local Combat = Window:AddTab({ Name = "Combat", Icon = "rbxassetid://10734975692" })
local Quests = Window:AddTab({ Name = "Quests", Icon = "rbxassetid://10709781824" })
local Planters = Window:AddTab({ Name = "Planters", Icon = "rbxassetid://10747362748" })
local Toys = Window:AddTab({ Name = "Toys", Icon = "rbxassetid://10747361919" })
local RBC = Window:AddTab({ Name = "RBC", Icon = "http://www.roblox.com/asset/?id=113324128574355" })
Window:AddCategory("Tools")
local Webhook = Window:AddTab({ Name = "Webhook", Icon = "rbxassetid://10723426722" })
local Config = Window:AddTab({ Name = "Config", Icon = "rbxassetid://10734950309" })
local Debug = Window:AddTab({ Name = "Debug", Icon = "rbxassetid://10709782845" })

-- ============================================================================
-- 1. HOME
-- ============================================================================
local Hero = Home:AddHeroBanner()
local statSession = Hero:AddStat({ Label = "Session honey", Value = "0", Suffix = "" })
local statHourly = Hero:AddStat({ Label = "Honey per hour", Value = "0", Suffix = "" })
local metaUptime = Hero:AddMeta({ Label = "Uptime", Value = "00:00:00" })
local metaServer = Hero:AddMeta({ Label = "Server uptime", Value = "00:00:00" })
Hero:AddAction({
	Text = "Stop all",
	Icon = "rbxassetid://10734930466",
	Primary = true,
	Callback = function()
		state.running = false
		Window:Notify({ Title = "Stopped", Description = "All Phoros SableUI routines paused." })
	end,
})
Hero:AddAction({
	Text = "Reset session stats",
	Icon = "rbxassetid://10734940376",
	Callback = function()
		state.startHoney = getHoney()
		state.startTime = os.clock()
		statSession:Set("0", "")
		statHourly:Set("0", "")
		metaUptime:Set("00:00:00")
		StatusHUD:SetLine("hph", "Hourly", "0/hr")
	end,
})

local HomeCtrl = Home:AddSection({ Title = "Session controls", Side = "Left" })
HomeCtrl:AddSwitch({ Name = "Status widget", Callback = function(v) StatusHUD:SetVisible(v) end })
HomeCtrl:AddSwitch({ Name = "FPS monitor", Callback = function(v) notifyPreview("FPS monitor", v and "ON (preview)" or "OFF") end })
HomeCtrl:AddSlider({ Name = "Menu Scale", Min = 50, Max = 200, Default = 100, Step = 5, Suffix = "%", Callback = function(v) Window:SetScale(v / 100) end })
local ThemeDD = HomeCtrl:AddDropdown({ Name = "Theme", Options = { "Dark", "White", "Midnight", "Sand", "Pine" }, Default = "Dark", Callback = function(v) Window:SetTheme(v) end })
Window._OnThemeSet = function(name) if ThemeDD then ThemeDD:Set(name, true) end end
HomeCtrl:AddButton({ Name = "Open theme gallery", Style = "Secondary", Callback = function() Window:ShowThemePicker() end })
HomeCtrl:AddSwitch({ Name = "Console", Callback = function(v) notifyPreview("Console", v and "ON (preview)" or "OFF") end })
HomeCtrl:AddSwitch({ Name = "Auto rejoin" })
HomeCtrl:AddSwitch({ Name = "Relaunch", ShowChevron = true })

Home:AddDashboardCard({ Side = "Right", Callback = function() notifyPreview("Phoros × SableUI", "Separate preview — main (v1.3.88) untouched.") end })
Home:AddDiscordCard({ Side = "Right", Callback = function() notifyPreview("Discord", "Add your invite link to copy automatically.") end })
Home:AddExitCard({ Side = "Right" })

-- ============================================================================
-- 2. FARMING
-- ============================================================================
local FarmMain = Farming:AddFolder({ Title = "Farming", Side = "Left", DefaultOpen = true, SubTab = "Field" })
FarmMain:AddDropdown({ Name = "Field", Options = FIELDS, Default = "Pine Tree Forest", Searchable = true, Callback = function(v) state.field = v; StatusHUD:SetLine("field", "Field", v) end })
FarmMain:AddDropdown({ Name = "Field 2", Options = FIELDS_NONE, Default = "None", Searchable = true })
FarmMain:AddDropdown({ Name = "Field 3", Options = FIELDS_NONE, Default = "None", Searchable = true })
FarmMain:AddSlider({ Name = "Field Interval (minutes)", Min = 1, Max = 60, Default = 15 })
FarmMain:AddSwitch({ Name = "Autofarm", Callback = function(v) state.running = v; notifyPreview("Autofarm", v and "ON" or "OFF") end })
FarmMain:AddSwitch({ Name = "Auto Sprinkler", Default = true })
FarmMain:AddSwitch({ Name = "Auto Dig", Default = true })

local FarmSet = Farming:AddFolder({ Title = "Farm Settings", Side = "Left", DefaultOpen = false, SubTab = "Tokens" })
for _, nm in ipairs({
	"Auto Pop Star", "Auto Scorching Star", "Auto Line Up X-Flame", "Auto Gummy Star",
	"Farm Blooms", "Farm Petals", "Farm Bubbles", "Farm Coconuts", "Farm Combo Coconuts",
	"Change Field During Combo (Alt)", "Farm Duped Tokens", "Farm Fires", "Farm Fireflies",
	"Farm Fuzz Bombs", "Farm Lobs", "Prioritize Inspire Lobs", "Farm Leaves", "Farm Marks",
	"Farm Meteor Showers", "Farm Precise", "Farm Precise Mark", "Track Precise",
	"Farm Puppy Ball", "Farm Showers", "Farm Triangulate", "Farm Under Clouds",
	"Farm Under Balloons", "Ignore Honey Tokens", "Farm Near Position",
}) do FarmSet:AddSwitch({ Name = nm }) end
FarmSet:AddSlider({ Name = "Maximum Scorching Score", Min = 0, Max = 250, Default = 120 })
FarmSet:AddSlider({ Name = "Min Scorching Tokens To Line Up", Min = 0, Max = 29, Default = 10 })
FarmSet:AddSlider({ Name = "Maximum Combo Amount", Min = 0, Max = 20, Default = 0 })
FarmSet:AddSlider({ Name = "Smiley Token Wait (secs)", Min = 0, Max = 8, Default = 3 })
FarmSet:AddSlider({ Name = "Min Time For Precise (secs)", Min = 0, Max = 60, Default = 5 })
FarmSet:AddDropdown({ Name = "Field Position", Options = { "Left", "Right", "Center" }, Default = "Center" })
FarmSet:AddDropdown({ Name = "Allowed Lobs", Options = LOBS, Default = { "All" }, Multi = true, Searchable = true })
FarmSet:AddDropdown({ Name = "Priority Tokens", Options = TOKENS, Default = { "Blue Boost", "Melody", "Baby Love" }, Multi = true, Searchable = true })
FarmSet:AddDropdown({ Name = "Allowed Duped Tokens", Options = TOKENS, Default = {}, Multi = true, Searchable = true })

local ConvSet = Farming:AddFolder({ Title = "Convert Settings", Side = "Left", DefaultOpen = true, SubTab = "Convert" })
ConvSet:AddSwitch({ Name = "Convert Honey", Default = true })
ConvSet:AddSlider({ Name = "Convert Honey At (%)", Min = 1, Max = 100, Default = 100 })
ConvSet:AddSwitch({ Name = "Convert Hive Balloon", Default = true })
ConvSet:AddSlider({ Name = "Convert Balloon At (mins)", Min = 5, Max = 55, Default = 45 })
ConvSet:AddSwitch({ Name = "Wait Before Converting" })
ConvSet:AddSlider({ Name = "Time To Wait (secs)", Min = 1, Max = 60, Default = 5 })
ConvSet:AddSwitch({ Name = "Stand In Precise Crosshair" })
ConvSet:AddSlider({ Name = "Crosshair At (%)", Min = 1, Max = 100, Default = 80 })
ConvSet:AddSwitch({ Name = "Use Coconut To Convert" })
ConvSet:AddSlider({ Name = "Use Coconut At (%)", Min = 1, Max = 100, Default = 95 })
ConvSet:AddSwitch({ Name = "Use Snowflake To Convert" })
ConvSet:AddSlider({ Name = "Use Snowflake At (%)", Min = 1, Max = 100, Default = 95 })
ConvSet:AddSwitch({ Name = "Instant Convert" })
ConvSet:AddDropdown({ Name = "Instant Convert Type", Options = { "Honey Wreath", "Micro Converter", "Ticket Converters", "Whirligig" }, Default = {}, Multi = true })
ConvSet:AddDropdown({ Name = "Default Mask", Options = MASKS, Default = "Diamond Mask" })
for _, nm in ipairs({
	"Auto Honey Mask For Balloon", "Auto Honey Mask For Honey Wreath", "Collect Festive Blessing",
	"Convert Only When In Field", "Convert Balloon When Bag Full", "Convert Balloon + 6x Bloat",
	"Maintain Cool Breeze When Converting", "Use Enzymes For Balloon", "Reset When Converting",
}) do ConvSet:AddSwitch({ Name = nm }) end

local NatroSet = Farming:AddFolder({ Title = "Natro Patterns", Side = "Right", DefaultOpen = true, SubTab = "Tokens" })
NatroSet:AddSwitch({ Name = "Use Pattern" })
NatroSet:AddDropdown({ Name = "Pattern", Options = { "CornerXSnake", "Tideshift", "Diamond", "Square", "E_lol" }, Default = "CornerXSnake" })
NatroSet:AddDropdown({ Name = "Pattern Start", Options = { "Top Left", "Top Right", "Center", "Bottom Left", "Bottom Right" }, Default = "Center" })
NatroSet:AddDropdown({ Name = "Sprinkler Position", Options = { "Top", "Center", "Bottom" }, Default = "Center" })
NatroSet:AddDropdown({ Name = "Allowed Fields", Options = FIELDS, Default = {}, Multi = true, Searchable = true })
NatroSet:AddTextBox({ Name = "Import Pattern", Placeholder = "Paste pattern data..." })
NatroSet:AddTextBox({ Name = "Delete Pattern", Placeholder = "Pattern name..." })
NatroSet:AddButton({ Name = "Export Pattern", Style = "Secondary", Callback = function() notifyPreview("Export Pattern") end })

local FaceSet = Farming:AddFolder({ Title = "Face Settings", Side = "Left", DefaultOpen = true, SubTab = "Field" })
for _, nm in ipairs({
	"Face Balloons (Tidal Surge)", "Face Golden Balloons (Tidal Surge)", "Face Bubbles",
	"Face Golden Bubbles", "Face Blooms", "Face Center", "Face Fires", "Refresh Flames", "Farm With Shift Lock",
}) do FaceSet:AddSwitch({ Name = nm }) end
FaceSet:AddDropdown({ Name = "Face Method", Options = { "Shift Lock", "BodyGyro" }, Default = "Shift Lock" })
FaceSet:AddDropdown({ Name = "Shift Lock Direction", Options = { "North", "East", "South", "West" }, Default = "North" })

local GuideSet = Farming:AddFolder({ Title = "Guiding Star Settings", Side = "Right", DefaultOpen = true, SubTab = "Field" })
GuideSet:AddSwitch({ Name = "Auto Guiding Star" })
GuideSet:AddDropdown({ Name = "Allowed Fields", Options = FIELDS, Default = {}, Multi = true, Searchable = true })

local GuideAlt = Farming:AddFolder({ Title = "Guiding Star (Alt)", Side = "Right", DefaultOpen = true, SubTab = "Priorities" })
GuideAlt:AddSwitch({ Name = "Enable Alt" })
GuideAlt:AddDropdown({ Name = "Mode", Options = { "Planters only", "Planters + Farm" }, Default = "Planters only" })
GuideAlt:AddDropdown({ Name = "Priority 1", Options = FIELDS_NONE, Default = "None", Searchable = true })
GuideAlt:AddDropdown({ Name = "Priority 2", Options = FIELDS_NONE, Default = "None", Searchable = true })
GuideAlt:AddDropdown({ Name = "Priority 3", Options = FIELDS_NONE, Default = "None", Searchable = true })
GuideAlt:AddDropdown({ Name = "Allowed Planters", Options = PLANTERS, Default = {}, Multi = true, Searchable = true })
GuideAlt:AddButton({ Name = "Confirm last star as mine", Style = "Secondary", Callback = function() notifyPreview("Guiding Star") end })

local SproutSet = Farming:AddFolder({ Title = "Sprout Settings", Side = "Left", DefaultOpen = true, SubTab = "Sprouts & Puffs" })
SproutSet:AddSwitch({ Name = "Farm Sprouts" })
SproutSet:AddDropdown({ Name = "Allowed Fields", Options = FIELDS, Default = {}, Multi = true, Searchable = true })
SproutSet:AddDropdown({ Name = "Sprout Rarity", Options = { "Basic", "Rare", "Moon", "Gummy", "Epic+" }, Default = {}, Multi = true })
SproutSet:AddSwitch({ Name = "Auto Plant Sprouts" })
SproutSet:AddSwitch({ Name = "Collect Tokens" })
SproutSet:AddSwitch({ Name = "Plant During Day Only" })
SproutSet:AddSwitch({ Name = "Plant During Night Only" })
SproutSet:AddTextBox({ Name = "Amount To Plant", Placeholder = "1" })

local PuffSet = Farming:AddFolder({ Title = "Puffshrooms", Side = "Right", DefaultOpen = true, SubTab = "Sprouts & Puffs" })
PuffSet:AddSwitch({ Name = "Farm Puffshrooms" })
PuffSet:AddSwitch({ Name = "High Level Priority" })
PuffSet:AddSwitch({ Name = "Maintain 100x Blessing" })
PuffSet:AddSlider({ Name = "Minimum Level", Min = 1, Max = 30, Default = 1 })
PuffSet:AddSlider({ Name = "Maximum Level", Min = 1, Max = 30, Default = 30 })
PuffSet:AddSlider({ Name = "Minimum Time (secs)", Min = 1, Max = 60, Default = 10 })
PuffSet:AddDropdown({ Name = "Minimum Rarity", Options = { "Common", "Rare", "Epic" }, Default = "Common" })
PuffSet:AddDropdown({ Name = "Allowed Fields", Options = FIELDS, Default = {}, Multi = true, Searchable = true })
PuffSet:AddDropdown({ Name = "Priority Fields", Options = FIELDS, Default = {}, Multi = true, Searchable = true })

local FollowSet = Farming:AddFolder({ Title = "Follow Player", Side = "Left", DefaultOpen = true, SubTab = "Priorities" })
FollowSet:AddDropdown({ Name = "Follow Player", Options = { "None" }, Default = "None" })
FollowSet:AddDropdown({ Name = "Allowed Fields", Options = FIELDS, Default = {}, Multi = true, Searchable = true })

local BadgeSet = Farming:AddFolder({ Title = "Badges", Side = "Right", DefaultOpen = true, SubTab = "Field" })
BadgeSet:AddSwitch({ Name = "Farm Badges" })
BadgeSet:AddSwitch({ Name = "Auto Claim Badges" })
BadgeSet:AddDropdown({ Name = "Allowed Badges", Options = FIELDS, Default = {}, Multi = true, Searchable = true })
BadgeSet:AddDropdown({ Name = "Priority", Options = { "Highest Level", "Lowest Level", "Lowest Pollen Needed" }, Default = "Highest Level" })

-- ============================================================================
-- 3. COMBAT
-- ============================================================================
local CombatMain = Combat:AddFolder({ Title = "Combat", Side = "Left", DefaultOpen = true })
CombatMain:AddSwitch({ Name = "Auto Demon Mask" })
CombatMain:AddButton({ Name = "Equip Demon Mask & Return", Style = "Secondary", Callback = function() notifyPreview("Demon Mask") end })
CombatMain:AddDropdown({ Name = "Demon Mask Whitelist", Options = { "Tunnel Bear", "King Beetle", "Coconut Crab", "Vicious Bee", "Windy Bee", "Mondo Chick", "Commando Chick", "Stick Bug", "Snowbear", "RBC" }, Default = {}, Multi = true })
CombatMain:AddSwitch({ Name = "Auto Stingers" })
CombatMain:AddDropdown({ Name = "Stingers Whitelist", Options = { "Tunnel Bear", "King Beetle", "Coconut Crab", "Vicious Bee", "Windy Bee", "Mondo Chick", "Stick Bug", "RBC" }, Default = {}, Multi = true })
CombatMain:AddSwitch({ Name = "Auto Star Saw" })
CombatMain:AddDropdown({ Name = "Star Saw Whitelist", Options = { "Tunnel Bear", "King Beetle", "Coconut Crab", "Vicious Bee", "Windy Bee", "Mondo Chick", "Stick Bug", "RBC" }, Default = {}, Multi = true })

local Bosses = Combat:AddFolder({ Title = "Bosses", Side = "Left", DefaultOpen = true })
Bosses:AddSwitch({ Name = "Wait For Baby Love" })
Bosses:AddSwitch({ Name = "Auto Kill Tunnel Bear" })
Bosses:AddSwitch({ Name = "Auto Kill King Beetle" })
Bosses:AddSwitch({ Name = "Auto King Beetle Amulet" })
Bosses:AddSwitch({ Name = "Auto Keep Old" })
Bosses:AddButton({ Name = "King Beetle Amulet", Style = "Secondary", Callback = function() KBAmuletModal:Open() end })

local Mobs = Combat:AddFolder({ Title = "Monsters", Side = "Left", DefaultOpen = false })
for _, nm in ipairs({ "Auto Avoid Mobs", "Auto Kill Aphid", "Auto Kill Ladybug", "Auto Kill Rhino Beetle", "Auto Kill Spider", "Auto Kill Mantis", "Auto Kill Scorpion", "Auto Kill Werewolf" }) do
	Mobs:AddSwitch({ Name = nm })
end

local Vicious = Combat:AddFolder({ Title = "Vicious Bee", Side = "Left", DefaultOpen = false })
Vicious:AddSwitch({ Name = "Auto Kill Vicious Bee" })
Vicious:AddSwitch({ Name = "Gifted Vicious Only" })
Vicious:AddSlider({ Name = "Min Level", Min = 1, Max = 12, Default = 1 })
Vicious:AddSlider({ Name = "Max Level", Min = 1, Max = 12, Default = 12 })

local Coco = Combat:AddFolder({ Title = "Coconut Crab", Side = "Left", DefaultOpen = false })
Coco:AddSwitch({ Name = "Auto Kill Coconut Crab" })
Coco:AddDropdown({ Name = "Kill Method", Options = { "Walk" }, Default = "Walk" })
Coco:AddSwitch({ Name = "Auto Oil" })

local Mondo = Combat:AddFolder({ Title = "Mondo Chick", Side = "Left", DefaultOpen = false })
Mondo:AddSwitch({ Name = "Auto Kill Mondo Chick" })
Mondo:AddSwitch({ Name = "Collect Mondo Chick Loot" })
Mondo:AddSlider({ Name = "Kill At (minutes)", Min = 1, Max = 15, Default = 5 })
Mondo:AddSwitch({ Name = "Prepare To Kill Mondo Chick" })
Mondo:AddSlider({ Name = "Time Before Spawn (secs)", Min = 1, Max = 60, Default = 15 })

local Timers = Combat:AddFolder({ Title = "Boss Timers", Side = "Right", DefaultOpen = true })
Timers:AddLabel({ Text = "Tunnel Bear: Ready" })
Timers:AddLabel({ Text = "King Beetle: Ready" })
Timers:AddLabel({ Text = "Coconut Crab: Ready" })
Timers:AddLabel({ Text = "Stump Snail: Ready" })

local Windy = Combat:AddFolder({ Title = "Windy Bee", Side = "Right", DefaultOpen = false })
Windy:AddSwitch({ Name = "Auto Kill Windy Bee" })
Windy:AddSwitch({ Name = "Auto Donate Cloud Vials" })
Windy:AddSlider({ Name = "Min Level", Min = 1, Max = 25, Default = 1 })
Windy:AddSlider({ Name = "Max Level", Min = 1, Max = 25, Default = 25 })

local Ant = Combat:AddFolder({ Title = "Ant Challenge", Side = "Right", DefaultOpen = false })
for _, nm in ipairs({ "Auto Ant Challenge", "Smart Dodge & Scoring", "Use Jump / Glider Dodge", "Predictive Lawnmower Dodge", "Smart Token Scoring", "Auto Buy Ant Pass", "Auto Ant Amulet", "Auto Keep Old" }) do
	Ant:AddSwitch({ Name = nm })
end
Ant:AddButton({ Name = "Ant Amulet", Style = "Secondary", Callback = function() AntAmuletModal:Open() end })

local Snail = Combat:AddFolder({ Title = "Stump Snail", Side = "Right", DefaultOpen = false })
Snail:AddSwitch({ Name = "Train Stump Snail" })
Snail:AddSwitch({ Name = "Auto Shell Amulet" })
Snail:AddSwitch({ Name = "Auto Keep Old" })
Snail:AddButton({ Name = "Shell Amulet", Style = "Secondary", Callback = function() ShellAmuletModal:Open() end })

local Comm = Combat:AddFolder({ Title = "Commando Chick", Side = "Right", DefaultOpen = false })
Comm:AddSwitch({ Name = "Auto Kill Commando Chick" })
Comm:AddDropdown({ Name = "Kill Method", Options = { "Walk" }, Default = "Walk" })
Comm:AddSwitch({ Name = "Respawn When Shell" })
Comm:AddSwitch({ Name = "Help Alt" })

local Stick = Combat:AddFolder({ Title = "Stick Bug Challenge", Side = "Right", DefaultOpen = false })
for _, nm in ipairs({ "Auto Stick Bug", "Tween In Circle", "Destroy Totems", "Collect Loot", "Auto Spawn", "Use Tickets", "Maintain Nymph Blessing", "Auto Stick Bug Amulet", "Auto Keep Old" }) do
	Stick:AddSwitch({ Name = nm })
end
Stick:AddButton({ Name = "Stick Bug Amulet", Style = "Secondary", Callback = function() StickAmuletModal:Open() end })

local CombatBm = Combat:AddFolder({ Title = "Beesmas", Side = "Right", DefaultOpen = false })
CombatBm:AddSwitch({ Name = "Auto Snowbear" })
CombatBm:AddSwitch({ Name = "Auto Robo Party" })
CombatBm:AddSwitch({ Name = "Auto Spawn Robo Party" })
CombatBm:AddDropdown({ Name = "Mobs To Kill", Options = { "Party Cogmower", "Party Cogturret", "Party Mechsquito", "Party Mega Mechsquito" }, Default = {}, Multi = true })

-- ============================================================================
-- 4. QUESTS
-- ============================================================================
local QMain = Quests:AddFolder({ Title = "Quests", Side = "Left", DefaultOpen = true })
QMain:AddSwitch({ Name = "Auto Quest" })
QMain:AddDropdown({ Name = "Auto Claim Quests", Options = QUEST_GIVERS, Default = { "Polar Bear", "Bucko Bee" }, Multi = true, Searchable = true })

local QMainT = Quests:AddFolder({ Title = "Main Quest Toggles", Side = "Left", DefaultOpen = true })
for _, nm in ipairs({ "Auto Bee Bear", "Auto Gummy Bear", "Auto Stick Bug", "Auto Black Bear", "Auto Mother Bear", "Auto Panda Bear", "Auto Science Bear", "Auto Dapper Bear", "Auto Onett", "Auto Spirit Bear" }) do
	QMainT:AddSwitch({ Name = nm })
end

local QRep = Quests:AddFolder({ Title = "Repeatable Quest Toggles", Side = "Left", DefaultOpen = false })
for _, nm in ipairs({ "Auto Black Bear", "Auto Brown Bear", "Auto Bucko Bee", "Auto Riley Bee", "Auto Honey Bee", "Auto Polar Bear" }) do
	QRep:AddSwitch({ Name = nm })
end

local QPrio = Quests:AddFolder({ Title = "Quest Priorities", Side = "Right", DefaultOpen = true })
QPrio:AddSwitch({ Name = "Claim Ready Immediately" })
QPrio:AddButton({ Name = "Reset Order", Style = "Secondary", Callback = function() notifyPreview("Quest Order Reset") end })

local QSet = Quests:AddFolder({ Title = "Quest Settings", Side = "Right", DefaultOpen = true })
QSet:AddDropdown({ Name = "Best Blue Field", Options = FIELDS, Default = "Pine Tree Forest", Searchable = true })
QSet:AddDropdown({ Name = "Best Red Field", Options = FIELDS, Default = "Pepper Patch", Searchable = true })
QSet:AddDropdown({ Name = "Best White Field", Options = FIELDS, Default = "Coconut Field", Searchable = true })
QSet:AddDropdown({ Name = "Goo Method", Options = { "Passive", "Gumdrops" }, Default = "Passive" })
QSet:AddSwitch({ Name = "Do Xmas Quests" })
QSet:AddDropdown({ Name = "Xmas Quest Mode", Options = { "All", "Xmas Only" }, Default = "All" })
for _, nm in ipairs({ "Farm Pollen", "Farm Goo", "Farm Mobs", "Farm Ants", "Farm Rage Tokens", "Farm Puffshrooms", "Farm Blooms", "Farm Fireflies", "Do Duped Tokens", "Do Wind Shrine", "Do Memory Match", "Share Jelly Beans", "Craft Items", "Use Toys", "Use Tools", "Plant Planters" }) do
	QSet:AddSwitch({ Name = nm })
end
QSet:AddDropdown({ Name = "Allowed Planters", Options = PLANTERS, Default = {}, Multi = true, Searchable = true })

local QFeed = Quests:AddFolder({ Title = "Feed Settings", Side = "Right", DefaultOpen = false })
QFeed:AddSwitch({ Name = "Feed Bees" })
QFeed:AddSwitch({ Name = "Level Up Bees" })
QFeed:AddSwitch({ Name = "Purchase Treats To Level Up" })
QFeed:AddSwitch({ Name = "Use Royal Jelly" })
QFeed:AddDropdown({ Name = "Allowed Bees To RJ", Options = BEES, Default = {}, Multi = true, Searchable = true })

-- ============================================================================
-- 5. PLANTERS
-- ============================================================================
local PMain = Planters:AddFolder({ Title = "Planters", Side = "Left", DefaultOpen = true })
PMain:AddSwitch({ Name = "Auto Planters" })
PMain:AddDropdown({ Name = "Method", Options = { "Manual", "Nectar", "Cycles" }, Default = "Nectar" })

for idx = 1, 3 do
	local pf = Planters:AddFolder({ Title = "Planter " .. idx, Side = "Left", DefaultOpen = (idx == 1) })
	pf:AddSwitch({ Name = "Auto Harvest" })
	pf:AddSwitch({ Name = "Auto Plant" })
	pf:AddSwitch({ Name = "Farm In Field" })
	pf:AddSwitch({ Name = "Don't Harvest Smoking" })
	pf:AddDropdown({ Name = "Planter", Options = PLANTERS, Default = PLANTERS[math.min(idx + 5, #PLANTERS)], Searchable = true })
	pf:AddDropdown({ Name = "Field 1", Options = FIELDS, Default = "Pine Tree Forest", Searchable = true })
	pf:AddDropdown({ Name = "Field 2", Options = FIELDS_NONE, Default = "None", Searchable = true })
	pf:AddSwitch({ Name = "Harvest At Percentage" })
	pf:AddSlider({ Name = "Harvest At (%)", Min = 1, Max = 100, Default = 100 })
	pf:AddSwitch({ Name = "Harvest After Time" })
	pf:AddSlider({ Name = "Time To Harvest (hours)", Min = 1, Max = 16, Default = 4 })
end

local PNectar = Planters:AddFolder({ Title = "Nectar", Side = "Left", DefaultOpen = false })
PNectar:AddSwitch({ Name = "Farm In Field" })
PNectar:AddSwitch({ Name = "Don't Harvest Smoking" })
PNectar:AddSwitch({ Name = "Ignore Field Degradation" })
PNectar:AddDropdown({ Name = "Preset", Options = { "Blue", "Red", "White", "Custom" }, Default = "Blue" })
PNectar:AddDropdown({ Name = "Allowed Planters", Options = PLANTERS, Default = {}, Multi = true, Searchable = true })
PNectar:AddDropdown({ Name = "Allowed Fields", Options = FIELDS, Default = {}, Multi = true, Searchable = true })
for _, nec in ipairs(NECTARS) do
	PNectar:AddSwitch({ Name = "Farm " .. nec .. " Nectar", Default = true })
	PNectar:AddSlider({ Name = nec .. " Priority", Min = 1, Max = 5, Default = 3 })
	PNectar:AddSlider({ Name = nec .. " Min (hours)", Min = 1, Max = 24, Default = 18 })
end

local PTimers = Planters:AddFolder({ Title = "Planter Timers", Side = "Right", DefaultOpen = true })
PTimers:AddLabel({ Text = "Slot 1: Empty" })
PTimers:AddLabel({ Text = "Slot 2: Empty" })
PTimers:AddLabel({ Text = "Slot 3: Empty" })

local PMonthly = Planters:AddFolder({ Title = "Monthly Rewards", Side = "Right", DefaultOpen = true })
PMonthly:AddSwitch({ Name = "Auto Monthly Rewards" })
PMonthly:AddSwitch({ Name = "Farm Super Smoothie" })
PMonthly:AddSwitch({ Name = "Farm Swirled Wax" })
PMonthly:AddSwitch({ Name = "Farm Caustic Wax" })
PMonthly:AddDropdown({ Name = "Swirled Wax Planters", Options = PLANTERS, Default = {}, Multi = true, Searchable = true })
PMonthly:AddDropdown({ Name = "Caustic Wax Planters", Options = PLANTERS, Default = {}, Multi = true, Searchable = true })
PMonthly:AddButton({ Name = "Print Timers", Style = "Secondary", Callback = function() notifyPreview("Planter Timers") end })

-- ============================================================================
-- 6. TOYS & PROGRESSION
-- ============================================================================
local TMain = Toys:AddFolder({ Title = "Toys", Side = "Left", DefaultOpen = true })
TMain:AddSwitch({ Name = "Auto Toys" })
TMain:AddSwitch({ Name = "Allow Gather Interrupt" })
TMain:AddSlider({ Name = "Amount Of Conversions", Min = 1, Max = 10, Default = 3 })
TMain:AddDropdown({ Name = "Gather Interrupt Whitelist", Options = { "Combat", "Planters", "Toys" }, Default = { "Combat" }, Multi = true })
TMain:AddButton({ Name = "Reset Timers", Style = "Secondary", Callback = function() notifyPreview("Timers Reset") end })

local TBoost = Toys:AddFolder({ Title = "Boosters", Side = "Left", DefaultOpen = false })
TBoost:AddSwitch({ Name = "Auto Boosters" })
TBoost:AddSwitch({ Name = "Require Field Booster" })
TBoost:AddDropdown({ Name = "Allowed Fields", Options = FIELDS, Default = {}, Multi = true, Searchable = true })
TBoost:AddDropdown({ Name = "Allowed Boosters", Options = BOOSTERS, Default = {}, Multi = true })
TBoost:AddSlider({ Name = "Min Field Boost To Farm", Min = 1, Max = 4, Default = 1 })
TBoost:AddSlider({ Name = "Wanted Field Boost", Min = 1, Max = 4, Default = 2 })

local TDisp = Toys:AddFolder({ Title = "Dispensers", Side = "Left", DefaultOpen = false })
for _, nm in ipairs({ "Auto Blueberry Dispenser", "Auto Honey Dispenser", "Auto Strawberry Dispenser", "Auto Treat Dispenser", "Auto Coconut Dispenser", "Auto Ant Pass Dispenser", "Auto Robo Pass Dispenser", "Auto Royal Jelly Dispenser", "Auto Glue Dispenser" }) do
	TDisp:AddSwitch({ Name = nm })
end

local TMem = Toys:AddFolder({ Title = "Memory Match", Side = "Left", DefaultOpen = false })
for _, nm in ipairs({ "Auto Memory Match", "Auto Mega Memory Match", "Auto Night Memory Match", "Auto Extreme Memory Match", "Auto Winter Memory Match" }) do
	TMem:AddSwitch({ Name = nm })
end

local TShrine = Toys:AddFolder({ Title = "Wind Shrine", Side = "Left", DefaultOpen = false })
TShrine:AddSwitch({ Name = "Auto Wind Shrine" })
TShrine:AddSwitch({ Name = "Farm Winds" })
TShrine:AddDropdown({ Name = "Allowed Fields", Options = FIELDS, Default = {}, Multi = true, Searchable = true })
TShrine:AddTextBox({ Name = "Item Name", Placeholder = "Cloud Vial" })
TShrine:AddTextBox({ Name = "Amount", Placeholder = "1" })
TShrine:AddButton({ Name = "Check Favour", Style = "Secondary", Callback = function() notifyPreview("Wind Shrine Favour") end })

local TMat = Toys:AddFolder({ Title = "Materials & Stickers", Side = "Left", DefaultOpen = false })
TMat:AddSwitch({ Name = "Auto Use Materials" })
TMat:AddSwitch({ Name = "Auto Sticker Stacker" })
TMat:AddDropdown({ Name = "Stack Method", Options = { "Tickets", "Stickers" }, Default = "Stickers" })
TMat:AddTextBox({ Name = "Add Sticker", Placeholder = "Sticker name..." })
TMat:AddSwitch({ Name = "Auto Delete Stickers" })
TMat:AddSwitch({ Name = "Auto Sticker Printer" })
TMat:AddSwitch({ Name = "Auto Collect Hidden Stickers" })
TMat:AddSwitch({ Name = "Auto Progression" })

local AnomSec = Toys:AddFolder({ Title = "Field Anomalies (v1.3.88)", Side = "Right", DefaultOpen = true })
AnomSec:AddSwitch({ Name = "Auto Field Anomalies" })
AnomSec:AddSwitch({ Name = "Auto Activate Runes" })
AnomSec:AddSwitch({ Name = "Auto Change Rune Shape" })
AnomSec:AddSwitch({ Name = "Dodge Waves & Beams" })
AnomSec:AddSwitch({ Name = "Bamboo Parkour (No Glider, 1.0s settle)" })
AnomSec:AddSwitch({ Name = "Place Sprinkler Under Bamboo" })
AnomSec:AddDropdown({ Name = "Allowed Anomalies", Options = { "Bramble", "Sunflower Beams", "Bamboo" }, Default = { "Bramble", "Sunflower Beams", "Bamboo" }, Multi = true })
AnomSec:AddDropdown({ Name = "Anomaly Priority", Options = { "Nearest", "Bramble", "Sunflower Beams", "Bamboo" }, Default = "Nearest" })
AnomSec:AddButton({ Name = "Refresh Runes & Status", Style = "Secondary", Callback = function() notifyPreview("Runes Refreshed") end })

local HiveSec = Toys:AddFolder({ Title = "Hive & Combos", Side = "Right", DefaultOpen = false })
HiveSec:AddSlider({ Name = "Target level", Min = 2, Max = 25, Default = 18 })
HiveSec:AddSlider({ Name = "Bees per batch", Min = 1, Max = 50, Default = 5 })
HiveSec:AddSwitch({ Name = "Auto Level Hive" })
local ComboRow = HiveSec:AddHorizontalAlignment()
ComboRow:AddButton({ Name = "Scan Combos", Style = "Secondary", Callback = function() notifyPreview("Scan Hive Combos") end })
ComboRow:AddButton({ Name = "Copy Report", Style = "Secondary", Callback = function() notifyPreview("Copied Report") end })

local BeesmasToys = Toys:AddFolder({ Title = "Beesmas & Misc", Side = "Right", DefaultOpen = false })
for _, nm in ipairs({ "Auto Beesmas Feast", "Auto Candles", "Auto Gingerbread House", "Auto Onett's Lid Art", "Auto Samovar", "Auto Stockings", "Auto Snow Machine", "Auto Gummy Beacon", "Auto Honeystorm", "Auto Wealth Clock", "Auto Sprout Summoner", "Auto Meteor Shower" }) do
	BeesmasToys:AddSwitch({ Name = nm })
end

local ProgSec = Toys:AddFolder({ Title = "Blue Hive Plan & Progression", Side = "Right", DefaultOpen = false })
ProgSec:AddDropdown({ Name = "Main Blue Gifted", Options = { "Stage minimum", "Types only", "All Gifted" }, Default = "Stage minimum" })
ProgSec:AddSwitch({ Name = "Buy equipment" })
ProgSec:AddSwitch({ Name = "Buy hive slots" })
ProgSec:AddSwitch({ Name = "Buy planters" })
ProgSec:AddSwitch({ Name = "Buy event bees" })
ProgSec:AddSwitch({ Name = "Craft missing items" })
ProgSec:AddSwitch({ Name = "Auto Nectar Condenser" })
ProgSec:AddSwitch({ Name = "Auto Moon Amulet" })
ProgSec:AddSwitch({ Name = "Auto Star Amulet" })
ProgSec:AddSwitch({ Name = "Roll Double Passive" })
local AmRow = ProgSec:AddHorizontalAlignment()
AmRow:AddButton({ Name = "Moon Amulet", Style = "Secondary", Callback = function() MoonAmuletModal:Open() end })
AmRow:AddButton({ Name = "Star Amulet", Style = "Secondary", Callback = function() StarAmuletModal:Open() end })

local RJSec = Toys:AddFolder({ Title = "Royal Jelly & Mutations", Side = "Right", DefaultOpen = false })
RJSec:AddButton({ Name = "Select Bees / Position", Style = "Secondary", Callback = function() BeeModal:Open() end })
RJSec:AddSwitch({ Name = "Auto Royal Jelly" })
RJSec:AddSwitch({ Name = "Stop On Any Gifted" })
RJSec:AddDropdown({ Name = "Bee Types", Options = BEES, Default = {}, Multi = true, Searchable = true })
RJSec:AddDropdown({ Name = "Stop On Bee Rarity", Options = { "Common", "Rare", "Epic", "Legendary", "Mythic" }, Default = { "Mythic" }, Multi = true })
RJSec:AddSwitch({ Name = "Auto Gifted Basic Bee" })
RJSec:AddSwitch({ Name = "Auto Mutations" })
RJSec:AddSlider({ Name = "Bitterberry Amount", Min = 1, Max = 200, Default = 50 })

-- ============================================================================
-- 7. RBC
-- ============================================================================
local RbcMain = RBC:AddFolder({ Title = "Robo Bear Challenge", Side = "Left", DefaultOpen = true })
RbcMain:AddSwitch({ Name = "Auto RBC" })
RbcMain:AddDropdown({ Name = "Preset", Options = { "Blue", "Red", "White" }, Default = "Blue" })
RbcMain:AddDropdown({ Name = "Drives To Buy", Options = { "Blue", "Red", "White", "Glitched" }, Default = {}, Multi = true })
RbcMain:AddDropdown({ Name = "Drives To Use", Options = { "Blue", "Red", "White", "Glitched" }, Default = {}, Multi = true })
RbcMain:AddSwitch({ Name = "Quit After Round" })
RbcMain:AddSwitch({ Name = "Disable RBC After Round" })
RbcMain:AddSlider({ Name = "Maximum Round", Min = 4, Max = 25, Default = 15 })
RbcMain:AddSwitch({ Name = "Auto Buy Robo Pass" })
RbcMain:AddSlider({ Name = "Purchase Cooldown (mins)", Min = 0, Max = 120, Default = 30 })
RbcMain:AddSwitch({ Name = "Maintain 10x Precision" })
RbcMain:AddSwitch({ Name = "Reroll Bees For Digital" })
RbcMain:AddSwitch({ Name = "Kill Gold Cogmowers" })
RbcMain:AddSwitch({ Name = "Auto Use Materials" })

local RbcQ = RBC:AddFolder({ Title = "Quest Settings", Side = "Right", DefaultOpen = true })
RbcQ:AddDropdown({ Name = "Best Blue Field", Options = FIELDS, Default = "Pine Tree Forest", Searchable = true })
RbcQ:AddDropdown({ Name = "Best Red Field", Options = FIELDS, Default = "Pepper Patch", Searchable = true })
RbcQ:AddDropdown({ Name = "Best White Field", Options = FIELDS, Default = "Coconut Field", Searchable = true })
RbcQ:AddDropdown({ Name = "Goo Method", Options = { "Passive", "Gumdrops" }, Default = "Passive" })
RbcQ:AddSwitch({ Name = "Choose Highest Cog Quest" })
RbcQ:AddSwitch({ Name = "Allow Convert For Cogs" })
RbcQ:AddSwitch({ Name = "Reroll If Hive Color Not Met" })

local RbcUp = RBC:AddFolder({ Title = "Upgrade & Equipment", Side = "Right", DefaultOpen = false })
RbcUp:AddSwitch({ Name = "Buy Cog Upgrades" })
RbcUp:AddSwitch({ Name = "Auto Buy Upgrades" })
RbcUp:AddSwitch({ Name = "Reroll After Buying" })
RbcUp:AddSlider({ Name = "Maximum Rerolls", Min = 0, Max = 5, Default = 2 })
RbcUp:AddSwitch({ Name = "Auto Equip Mask" })
RbcUp:AddDropdown({ Name = "Best Blue Mask", Options = MASKS, Default = "Diamond Mask" })
RbcUp:AddSwitch({ Name = "Auto Equip Tool" })
RbcUp:AddSwitch({ Name = "Auto Cog Amulet" })
RbcUp:AddSwitch({ Name = "Auto Keep Old" })
RbcUp:AddButton({ Name = "Cog Amulet", Style = "Secondary", Callback = function() CogAmuletModal:Open() end })

-- ============================================================================
-- 8. WEBHOOK
-- ============================================================================
local WhMain = Webhook:AddFolder({ Title = "Webhook", Side = "Left", DefaultOpen = true })
WhMain:AddSwitch({ Name = "Enable Webhook" })
WhMain:AddTextBox({ Name = "Webhook URL", Placeholder = "https://discord.com/api/webhooks/..." })
WhMain:AddSlider({ Name = "Webhook Interval (minutes)", Min = 1, Max = 60, Default = 15 })
WhMain:AddButton({ Name = "Send Test", Style = "Secondary", Callback = function() notifyPreview("Webhook", "No request sent (preview).") end })

local WhGraph = Webhook:AddFolder({ Title = "Graph Settings", Side = "Left", DefaultOpen = false })
WhGraph:AddSwitch({ Name = "Enabled" })
WhGraph:AddSwitch({ Name = "Natro Macro Branding" })
WhGraph:AddTextBox({ Name = "Webhook URL", Placeholder = "https://discord.com/api/webhooks/..." })
WhGraph:AddButton({ Name = "Send Test", Style = "Secondary", Callback = function() notifyPreview("Graph Test") end })
WhGraph:AddButton({ Name = "Copy graph data", Style = "Secondary", Callback = function() notifyPreview("Graph Data Copied") end })

local WhDash = Webhook:AddFolder({ Title = "Dashboard Settings", Side = "Left", DefaultOpen = false })
WhDash:AddSwitch({ Name = "Enabled" })
WhDash:AddTextBox({ Name = "API Key", Placeholder = "Enter API key..." })
WhDash:AddButton({ Name = "Copy Link", Style = "Secondary", Callback = function() notifyPreview("Dashboard Link Copied") end })

local WhSet = Webhook:AddFolder({ Title = "Webhook Settings", Side = "Right", DefaultOpen = true })
for _, nm in ipairs({ "Send Balloon Pollen", "Send Nectars", "Send Planters", "Send Items", "Send Console", "Send Stickers", "Send Beequips", "Send Quest Done", "Send Digital Bee Drives", "Send Dapper Bear Shop", "Send Disconnect" }) do
	WhSet:AddSwitch({ Name = nm })
end
WhSet:AddTextBox({ Name = "Disconnect Ping ID", Placeholder = "Discord User ID" })

-- ============================================================================
-- 9. CONFIG
-- ============================================================================
local MovSec = Config:AddFolder({ Title = "Movement", Side = "Left", DefaultOpen = true })
MovSec:AddDropdown({ Name = "Movement", Options = { "Walk" }, Default = "Walk" })
MovSec:AddSwitch({ Name = "Use Red Cannon", Default = true })
MovSec:AddSwitch({ Name = "Use Jump Shortcuts", Default = true })
MovSec:AddSwitch({ Name = "Use Smart Glider", Default = true })
MovSec:AddSlider({ Name = "Tween Speed", Min = 1, Max = 40, Default = 20 })

local AppSec = Config:AddFolder({ Title = "Appearance", Side = "Left", DefaultOpen = true })
AppSec:AddDropdown({ Name = "Theme", Options = { "Dark", "OLED", "Midnight", "Frosted" }, Default = "Dark", Callback = function(v) Window:SetTheme(v) end })
AppSec:AddSlider({ Name = "Window scale (%)", Min = 70, Max = 125, Default = 100, Step = 5, Suffix = "%", Callback = function(v) Window:SetScale(v / 100) end })
AppSec:AddSlider({ Name = "Snow count", Min = 0, Max = 90, Default = 0 })
AppSec:AddSlider({ Name = "Snow speed (%)", Min = 20, Max = 250, Default = 100 })
AppSec:AddTextBox({ Name = "Title Bar Text", Placeholder = "Phoros" })
AppSec:AddButton({ Name = "Reset Appearance", Style = "Secondary", Callback = function() Window:SetTheme("Dark"); Window:SetScale(1) end })

local CfgSet = Config:AddFolder({ Title = "Settings", Side = "Right", DefaultOpen = true })
CfgSet:AddDropdown({ Name = "Selected Config", Options = { "Default", "Blue", "Red" }, Default = "Default" })
local CfgBtns = CfgSet:AddHorizontalAlignment()
CfgBtns:AddButton({ Name = "Save Active", Style = "Primary", Callback = function() notifyPreview("Saved Config") end })
CfgBtns:AddButton({ Name = "Refresh", Style = "Secondary" })
CfgSet:AddTextBox({ Name = "Autoload For Username", Placeholder = "Username..." })
CfgSet:AddTextBox({ Name = "Rename Config", Placeholder = "New name..." })
CfgSet:AddTextBox({ Name = "Paste config JSON here", Placeholder = "{ ... }" })
local CfgIO = CfgSet:AddHorizontalAlignment()
CfgIO:AddButton({ Name = "Export", Style = "Secondary" })
CfgIO:AddButton({ Name = "Import", Style = "Secondary" })
CfgIO:AddButton({ Name = "Delete", Style = "Danger" })

local HkSec = Config:AddFolder({ Title = "Hotkeys", Side = "Right", DefaultOpen = false })
HkSec:AddLabel({ Text = "GUI Key: RightShift | Pause: F6" })
local HkRow = HkSec:AddHorizontalAlignment()
HkRow:AddButton({ Name = "Bind GUI key", Style = "Secondary" })
HkRow:AddButton({ Name = "Bind pause", Style = "Secondary" })
HkSec:AddButton({ Name = "Reset hotkeys", Style = "Secondary" })

-- ============================================================================
-- 10. DEBUG & ANTI LAG
-- ============================================================================
local DbgSec = Debug:AddFolder({ Title = "Debug", Side = "Left", DefaultOpen = true })
local posLbl = DbgSec:AddLabel({ Text = "Position: loading..." })
DbgSec:AddSwitch({ Name = "Island" })
DbgSec:AddDropdown({ Name = "Island Panels", Options = { "Monitor", "Farming" }, Default = { "Monitor" }, Multi = true })
for _, nm in ipairs({ "Anonymous Mode", "Farm Multiple Fields", "Mobile Toggle Button", "Disable Roblox Leave Menu", "Show Phoros Console", "Auto Rejoin", "Rejoin Previous Server (Beta)" }) do
	DbgSec:AddSwitch({ Name = nm })
end
DbgSec:AddButton({ Name = "Test Previous Server", Style = "Secondary", Callback = function() notifyPreview("Previous Server") end })
DbgSec:AddButton({ Name = "Unload Phoros", Style = "Danger", Callback = function() Window:Destroy() end })

local AntiLag = Debug:AddFolder({ Title = "Anti Lag", Side = "Right", DefaultOpen = true })
AntiLag:AddSwitch({
	Name = "Anti Lag (pcall-safe)",
	Callback = function(on)
		state.antiLag = on
		if on then
			if state.origQuality == nil then pcall(function() state.origQuality = settings().Rendering.QualityLevel end) end
			if state.origShadows == nil then pcall(function() state.origShadows = Lighting.GlobalShadows end) end
			if state.origFogEnd == nil then pcall(function() state.origFogEnd = Lighting.FogEnd end) end
			pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
			pcall(function()
				Lighting.GlobalShadows = false
				Lighting.FogEnd = math.huge
			end)
		else
			if state.origQuality ~= nil then pcall(function() settings().Rendering.QualityLevel = state.origQuality end) end
			if state.origShadows ~= nil then pcall(function() Lighting.GlobalShadows = state.origShadows end) end
			if state.origFogEnd ~= nil then pcall(function() Lighting.FogEnd = state.origFogEnd end) end
		end
	end,
})
AntiLag:AddSlider({ Name = "FPS Cap", Min = 1, Max = 120, Default = 40, Step = 1, Suffix = " fps", Callback = function(v) applyFpsCap(v) end })
for _, nm in ipairs({ "Ultra FPS", "Hide Fuzz Bombs", "Hide Tokens", "Only Hide Honey Tokens", "Hide Particles", "Hide Precise Targets", "Hide Duped Tokens", "Hide Marks", "Hide Bees", "Hide Flowers", "Destroy Balloons", "Destroy Textures", "Destroy Decorations", "Disable 3D Rendering", "Hide Other Players", "Hide BSS UI" }) do
	AntiLag:AddSwitch({ Name = nm })
end
applyFpsCap(40)

-- Live stats updater (stops cleanly on Window:Destroy())
task.spawn(function()
	while not Window.Destroyed and Window.ScreenGui and Window.ScreenGui.Parent and task.wait(1.0) do
		if Window.Destroyed or not Window.ScreenGui or not Window.ScreenGui.Parent then break end
		pcall(function()
			local elapsed = math.max(1, os.clock() - state.startTime)
			local curHoney = getHoney()
			if curHoney ~= nil then
				if state.startHoney == nil then state.startHoney = curHoney end
				local gained = curHoney - state.startHoney
				local hph = (gained / elapsed) * 3600
				local sNum, sSuf = fmtSplit(gained)
				local hNum, hSuf = fmtSplit(hph)
				statSession:Set(sNum, sSuf)
				statHourly:Set(hNum, hSuf)
				StatusHUD:SetLine("hph", "Hourly", hNum .. hSuf .. "/hr")
			end
			metaUptime:Set(fmtTime(elapsed))
			metaServer:Set(fmtTime(workspace.DistributedGameTime))
			local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			if hrp then
				posLbl:SetText(string.format("Position: %.1f, %.1f, %.1f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z))
			end
		end)
	end
end)

Window:Notify({ Title = "Phoros × SableUI", Description = "All 10 tabs loaded! Press RightShift to toggle." })
return Window
