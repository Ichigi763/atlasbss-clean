--!nonstrict
-- ============================================================================
-- Phoros × SableUI v2.2 — Separate Preview Build (does NOT touch main!)
-- Uses Apple/iOS Frosted Dark Glass UI (SableUI v2.2) with live BSS stats,
-- all 10 Phoros tabs, Theme/Scale switcher, Status HUD, Bee & Amulet Modals,
-- Anti Lag + FPS Cap (pcall-safe for Real 3.5.2), and Field Anomaly toggles.
-- ============================================================================

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer

-- Load SableUI v2.2 from separate sable-ui-preview branch (pcall + compile check)
local SABLE_URL = "https://raw.githubusercontent.com/Ichigi763/atlasbss-clean/sable-ui-preview/SableUI.lua"
local okHttp, sableSrc = pcall(game.HttpGet, game, SABLE_URL)
assert(okHttp and type(sableSrc) == "string" and #sableSrc > 0, "Failed to fetch SableUI: " .. tostring(sableSrc))
local sableChunk, compileErr = loadstring(sableSrc)
assert(sableChunk, "Failed to compile SableUI: " .. tostring(compileErr))
local SableUI = sableChunk()
assert(type(SableUI) == "table" and type(SableUI.CreateWindow) == "function", "Invalid SableUI module")

local Window = SableUI.CreateWindow({
	Title = "Phoros",
	Version = "SableUI v2.2",
	Theme = "Dark",
	ToggleKey = Enum.KeyCode.RightShift,
	MobileButton = true,
})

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
		if h then
			return tonumber(h.Value)
		end
		return nil
	end)
	if ok then return val end
	return nil
end

local function fmtShort(n)
	n = tonumber(n) or 0
	local abs = math.abs(n)
	if abs >= 1e12 then return string.format("%.2fT", n / 1e12) end
	if abs >= 1e9 then return string.format("%.2fB", n / 1e9) end
	if abs >= 1e6 then return string.format("%.2fM", n / 1e6) end
	if abs >= 1e3 then return string.format("%.2fK", n / 1e3) end
	return string.format("%.0f", n)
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

-- Modals
local BeeModal = Window:AddBeeModal({
	Title = "Target Bees",
	Default = { "Buoyant Bee", "Tadpole Bee", "Fuzzy Bee" },
	Callback = function(list)
		Window:Notify({ Title = "Bees Updated", Description = table.concat(list, ", ") })
	end,
})

local AmuletModal = Window:AddAmuletModal({
	Title = "SSA / Amulet Setup",
	Stats = {
		{ Name = "Blue Pollen", Min = 60, Enabled = true, Suffix = "%" },
		{ Name = "Convert Rate", Min = 1.2, Enabled = true, Suffix = "x" },
		{ Name = "Crit Chance", Min = 6, Enabled = true, Suffix = "%" },
		{ Name = "Bee Ability Rate", Min = 5, Enabled = false, Suffix = "%" },
	},
	Callback = function(st)
		Window:Notify({ Title = "Amulet Saved", Description = tostring(st.Slot) .. " (" .. tostring(st.Passive1) .. ")" })
	end,
})

-- Exact 10 Phoros tabs
local Home = Window:AddTab({ Name = "Home", Icon = "⌂" })
Window:AddCategory("Activities")
local Farming = Window:AddTab({ Name = "Farming", Icon = "⌘" })
local Combat = Window:AddTab({ Name = "Combat", Icon = "⚔" })
local Quests = Window:AddTab({ Name = "Quests", Icon = "☑" })
local Planters = Window:AddTab({ Name = "Planters", Icon = "⚱" })
local Toys = Window:AddTab({ Name = "Toys", Icon = "▣" })
local RBC = Window:AddTab({ Name = "RBC", Icon = "❖" })
Window:AddCategory("Tools")
local Webhook = Window:AddTab({ Name = "Webhook", Icon = "✉" })
local Config = Window:AddTab({ Name = "Config", Icon = "⚙" })
local Debug = Window:AddTab({ Name = "Debug", Icon = "▥" })

-- HOME
local Hero = Home:AddHeroBanner()
local statSession = Hero:AddStat({ Label = "Session honey", Value = "0", Suffix = "" })
local statHourly = Hero:AddStat({ Label = "Honey per hour", Value = "0", Suffix = "" })
local metaUptime = Hero:AddMeta({ Label = "Uptime", Value = "00:00:00" })
local metaServer = Hero:AddMeta({ Label = "Server uptime", Value = "00:00:00" })
Hero:AddAction({
	Text = "Stop all",
	Icon = "⏻",
	Primary = true,
	Callback = function()
		state.running = false
		Window:Notify({ Title = "Stopped", Description = "All Phoros SableUI preview routines paused." })
	end,
})
Hero:AddAction({
	Text = "Reset session",
	Icon = "↺",
	Callback = function()
		state.startHoney = getHoney()
		state.startTime = os.clock()
		statSession:Set("0", "")
		statHourly:Set("0", "")
		metaUptime:Set("00:00:00")
		StatusHUD:SetLine("hph", "Hourly", "0/hr")
	end,
})

local HomeCtrl = Home:AddSection({ Title = "Session & Appearance", Side = "Left" })
HomeCtrl:AddSwitch({
	Name = "Status HUD Widget",
	Callback = function(v) StatusHUD:SetVisible(v) end,
})
HomeCtrl:AddSlider({
	Name = "Menu Scale",
	Min = 70, Max = 125, Default = 100, Step = 5, Suffix = "%",
	Callback = function(v) Window:SetScale(v / 100) end,
})
HomeCtrl:AddDropdown({
	Name = "Theme",
	Options = { "Dark", "OLED", "Midnight", "Frosted" },
	Default = "Dark",
	Callback = function(v) Window:SetTheme(v) end,
})

Home:AddDashboardCard({
	Side = "Right",
	Callback = function()
		Window:Notify({ Title = "Phoros × SableUI", Description = "Separate UI preview — main (v1.3.88) untouched." })
	end,
})
Home:AddExitCard({ Side = "Right" })

-- FARMING
local FarmMain = Farming:AddFolder({ Title = "Autofarm & Field", Side = "Left", DefaultOpen = true })
FarmMain:AddSwitch({
	Name = "Auto Farm (preview)",
	Callback = function(v)
		state.running = v
		Window:Notify({ Title = "Auto Farm", Description = v and "ON" or "OFF" })
	end,
})
FarmMain:AddDropdown({
	Name = "Field",
	Options = {
		"Pine Tree Forest", "Blue Flower Field", "Bamboo Field", "Stump Field",
		"Pepper Patch", "Coconut Field", "Sunflower Field", "Dandelion Field",
		"Mushroom Field", "Clover Field", "Spider Field", "Strawberry Field",
		"Rose Field", "Cactus Field", "Pumpkin Patch", "Pineapple Patch", "Mountain Top Field",
	},
	Default = "Pine Tree Forest",
	Searchable = true,
	Callback = function(v)
		state.field = v
		StatusHUD:SetLine("field", "Field", v)
	end,
})
FarmMain:AddDropdown({
	Name = "Pattern",
	Options = { "CornerXSnake", "Spiral", "Snake", "Lines", "Stationary" },
	Default = "CornerXSnake",
	Callback = function(v) state.pattern = v end,
})

local FarmModals = Farming:AddFolder({ Title = "Tokens, Hive & Amulets", Side = "Right", DefaultOpen = true })
FarmModals:AddDropdown({
	Name = "Priority Tokens",
	Options = { "Blue Boost", "Red Boost", "Balloons", "Bubbles", "Inspire", "Melody", "Focus", "Baby Love", "Fuzz Bombs" },
	Default = { "Blue Boost", "Melody", "Baby Love" },
	Multi = true,
	Searchable = true,
})
local ModalRow = FarmModals:AddHorizontalAlignment()
ModalRow:AddButton({ Name = "Pick Bees", Style = "Secondary", Callback = function() BeeModal:Open() end })
ModalRow:AddButton({ Name = "Amulet Setup", Style = "Secondary", Callback = function() AmuletModal:Open() end })

-- COMBAT
local CombatSec = Combat:AddSection({ Title = "Bosses & Mobs", Side = "Full" })
CombatSec:AddSwitch({ Name = "Kill Tunnel Bear (legit route)" })
CombatSec:AddSwitch({ Name = "Kill King Beetle" })
CombatSec:AddSwitch({ Name = "Kill Coconut Crab" })
CombatSec:AddSwitch({ Name = "Kill Stump Snail" })

-- QUESTS
local QuestSec = Quests:AddSection({ Title = "Auto Quests", Side = "Full" })
QuestSec:AddSwitch({ Name = "Auto Quest" })
QuestSec:AddSwitch({ Name = "Auto Claim Polar Bear" })

-- PLANTERS
local PlanterSec = Planters:AddSection({ Title = "Planters & Nectar", Side = "Full" })
PlanterSec:AddSwitch({ Name = "Auto Planters" })
PlanterSec:AddDropdown({ Name = "Nectar Preset", Options = { "Blue", "Red", "White", "Balanced" }, Default = "Blue" })

-- TOYS & FIELD ANOMALIES
local AnomSec = Toys:AddFolder({ Title = "Field Anomalies (v1.3.88)", Side = "Left", DefaultOpen = true })
AnomSec:AddSwitch({ Name = "Auto Field Anomalies" })
AnomSec:AddSwitch({ Name = "Dodge Bramble Waves" })
AnomSec:AddSwitch({ Name = "Bamboo Parkour (No Glider, 1.0s settle)" })
AnomSec:AddSwitch({ Name = "Place Sprinkler Under Bamboo" })
AnomSec:AddDropdown({ Name = "Allowed", Options = { "Bramble", "Sunflower Beams", "Bamboo" }, Default = { "Bramble", "Sunflower Beams", "Bamboo" }, Multi = true })

local ToysSec = Toys:AddFolder({ Title = "Dispensers & Boosters", Side = "Right", DefaultOpen = true })
ToysSec:AddSwitch({ Name = "Wealth Clock" })
ToysSec:AddSwitch({ Name = "Blueberry / Strawberry Dispenser" })
ToysSec:AddSwitch({ Name = "Field Boosters" })

-- RBC
local RbcSec = RBC:AddSection({ Title = "Robo Bear Challenge", Side = "Full" })
RbcSec:AddSwitch({ Name = "Auto RBC" })

-- WEBHOOK
local WhSec = Webhook:AddSection({ Title = "Discord Webhook", Side = "Full" })
WhSec:AddTextBox({ Name = "Webhook URL", Placeholder = "https://discord.com/api/webhooks/..." })
WhSec:AddButton({ Name = "Send Test", Style = "Secondary", Callback = function() Window:Notify({ Title = "Webhook", Description = "Preview mode — no request sent." }) end })

-- CONFIG (with pcall-safe Anti Lag + FPS Cap!)
local AntiLag = Config:AddFolder({ Title = "Anti Lag & Performance", Side = "Left", DefaultOpen = true })
AntiLag:AddSwitch({
	Name = "Anti Lag (pcall-safe)",
	Callback = function(on)
		state.antiLag = on
		if on then
			if state.origQuality == nil then
				pcall(function() state.origQuality = settings().Rendering.QualityLevel end)
			end
			if state.origShadows == nil then
				pcall(function() state.origShadows = Lighting.GlobalShadows end)
			end
			if state.origFogEnd == nil then
				pcall(function() state.origFogEnd = Lighting.FogEnd end)
			end
			pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
			pcall(function()
				Lighting.GlobalShadows = false
				Lighting.FogEnd = math.huge
			end)
		else
			if state.origQuality ~= nil then
				pcall(function() settings().Rendering.QualityLevel = state.origQuality end)
			end
			if state.origShadows ~= nil then
				pcall(function() Lighting.GlobalShadows = state.origShadows end)
			end
			if state.origFogEnd ~= nil then
				pcall(function() Lighting.FogEnd = state.origFogEnd end)
			end
		end
	end,
})
AntiLag:AddSlider({
	Name = "FPS Cap",
	Min = 1, Max = 120, Default = 40, Step = 1, Suffix = " fps",
	Callback = function(v) applyFpsCap(v) end,
})
applyFpsCap(40)

local ProfSec = Config:AddFolder({ Title = "Profiles", Side = "Right", DefaultOpen = true })
ProfSec:AddTextBox({ Name = "Profile Name", Placeholder = "blue_hive_sable" })
local ProfRow = ProfSec:AddHorizontalAlignment()
ProfRow:AddButton({ Name = "Save", Style = "Primary", Callback = function() Window:Notify({ Title = "Saved", Description = "Profile saved (preview)." }) end })
ProfRow:AddButton({ Name = "Load", Style = "Secondary" })
ProfRow:AddButton({ Name = "Delete", Style = "Danger" })

-- DEBUG
local DbgSec = Debug:AddSection({ Title = "Diagnostics & Nav", Side = "Full" })
local posLbl = DbgSec:AddLabel({ Text = "Position: loading..." })
DbgSec:AddButton({
	Name = "Unload SableUI Preview",
	Style = "Danger",
	Callback = function() Window:Destroy() end,
})

-- Live stats updater (stops cleanly on Window:Destroy())
task.spawn(function()
	while not Window.Destroyed and Window.ScreenGui and Window.ScreenGui.Parent and task.wait(1.0) do
		if Window.Destroyed or not Window.ScreenGui or not Window.ScreenGui.Parent then
			break
		end
		pcall(function()
			local elapsed = math.max(1, os.clock() - state.startTime)
			local curHoney = getHoney()
			if curHoney ~= nil then
				if state.startHoney == nil then
					state.startHoney = curHoney
				end
				local gained = curHoney - state.startHoney
				local hph = (gained / elapsed) * 3600
				statSession:Set(fmtShort(gained), "")
				statHourly:Set(fmtShort(hph), "")
				StatusHUD:SetLine("hph", "Hourly", fmtShort(hph) .. "/hr")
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

Window:Notify({ Title = "Phoros × SableUI", Description = "Loaded! Press RightShift to toggle." })
return Window
