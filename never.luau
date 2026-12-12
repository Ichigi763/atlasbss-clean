-- Never V0.3 - clean Bee Swarm Simulator suite with an Atlas v1.0 style UI.
-- loadstring(game:HttpGet("https://raw.githubusercontent.com/Ichigi763/atlasbss-clean/main/never.luau"))()

local NEVER_VERSION = "V0.3"

local NeverUI = (function()
-- NeverUI — Atlas v1.0 look, rebuilt from live Atlas UI dumps.
-- Metrics/colors/fonts/assets below come from atlas_ui_dump_new.json (Home)
-- and atlas_ui_dump_farming.json (Farming), not from screenshots.

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")

local NeverUI = {}
NeverUI.__index = NeverUI

local C = {
	Window = Color3.fromRGB(21, 22, 23),
	Main = Color3.fromRGB(41, 74, 122),
	Sidebar = Color3.fromRGB(30, 30, 30),
	Divider = Color3.fromRGB(56, 56, 56),
	Folder = Color3.fromRGB(42, 42, 42),
	Control = Color3.fromRGB(52, 53, 56),
	Fill = Color3.fromRGB(65, 67, 71),
	Text = Color3.fromRGB(237, 237, 237),
	Label = Color3.fromRGB(255, 255, 255),
	Muted = Color3.fromRGB(200, 200, 200),
}

local ARROW = "https://www.roblox.com/Thumbs/Asset.ashx?width=420&height=420&assetId=4731371541"
local CHEVRON = "rbxassetid://4744658743"
local SEARCH = "rbxassetid://10734943674"
local INFO = "rbxassetid://10723415903"

local TAB_ICONS = {
	Home = "rbxassetid://10723415903",
	Farming = "rbxassetid://10723407389",
	Combat = "rbxassetid://10734975692",
	Quests = "rbxassetid://10709781824",
	Planters = "rbxassetid://10747362748",
	Toys = "rbxassetid://10747361919",
	RBC = "http://www.roblox.com/asset/?id=113324128574355",
	Webhook = "rbxassetid://10723426722",
	Config = "rbxassetid://10734950309",
	Debug = "rbxassetid://10709782845",
}

local FIELD_ICONS = {
	["None"] = "rbxassetid://10747384394",
	["Bamboo Field"] = "rbxassetid://2908768829",
	["Blue Flower Field"] = "rbxassetid://2908768899",
	["Cactus Field"] = "rbxassetid://2908768937",
	["Clover Field"] = "rbxassetid://2908768973",
	["Coconut Field"] = "rbxassetid://2908769010",
	["Dandelion Field"] = "rbxassetid://2908769047",
	["Mountain Top Field"] = "rbxassetid://2908769086",
	["Mushroom Field"] = "rbxassetid://2908769124",
	["Pepper Patch"] = "http://www.roblox.com/asset/?id=3835712489",
	["Pine Tree Forest"] = "rbxassetid://2908769190",
	["Pineapple Patch"] = "rbxassetid://2908769153",
	["Pumpkin Patch"] = "rbxassetid://2908769220",
	["Rose Field"] = "rbxassetid://2908818982",
	["Spider Field"] = "rbxassetid://2908769301",
	["Strawberry Field"] = "rbxassetid://2908769330",
	["Stump Field"] = "rbxassetid://2908769372",
	["Sunflower Field"] = "rbxassetid://2908769405",
}

local function create(className, props, parent)
	local inst = Instance.new(className)
	if props then
		for k, v in pairs(props) do
			pcall(function()
				inst[k] = v
			end)
		end
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function corner(inst, radius)
	create("UICorner", { CornerRadius = UDim.new(0, radius or 4) }, inst)
end

local function textWidth(text)
	local ok, size = pcall(function()
		return TextService:GetTextSize(text, 13, Enum.Font.GothamBold, Vector2.new(1000, 20))
	end)
	if ok and size then
		return math.ceil(size.X)
	end
	return #tostring(text) * 7
end

function NeverUI:CreateWindow(options)
	options = type(options) == "table" and options or {}
	local Window = {}
	Window._tabs = {}
	Window._connections = {}

	local title = tostring(options.Title or "Never")
	if options.Version and options.Version ~= "" then
		title = title .. " " .. tostring(options.Version)
	end

	local guiParent = CoreGui
	if gethui then
		pcall(function()
			local hui = gethui()
			if hui then guiParent = hui end
		end)
	end

	local screenGui = create("ScreenGui", {
		Name = "NeverUI",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Global,
		DisplayOrder = 100,
	})
	pcall(function() screenGui.Parent = guiParent end)
	if not screenGui.Parent then
		local lp = Players.LocalPlayer
		local pg = lp and lp:FindFirstChildOfClass("PlayerGui")
		if pg then screenGui.Parent = pg end
	end
	Window.ScreenGui = screenGui

	local main = create("Frame", {
		Name = "Window",
		Position = UDim2.fromOffset(5, 100),
		Size = UDim2.fromOffset(750, 400),
		BackgroundColor3 = C.Window,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
	}, screenGui)
	corner(main, 5)
	Window.MainFrame = main

	local bar = create("Frame", {
		Name = "Bar",
		Size = UDim2.new(1, 0, 0, 25),
		BackgroundColor3 = C.Main,
		BorderSizePixel = 0,
	}, main)
	corner(bar, 5)

	create("TextLabel", {
		Name = "Title",
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(0.5, -10, 0, 25),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = title,
		TextColor3 = C.Label,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, bar)

	create("Frame", {
		Name = "Accent",
		Position = UDim2.new(0, 0, 0.85, 0),
		Size = UDim2.new(1, 0, 0, 4),
		BackgroundColor3 = C.Main,
		BorderSizePixel = 0,
	}, bar)

	local indicator = create("ImageButton", {
		Name = "Indicator",
		Position = UDim2.new(1, -25, 0, 3),
		Size = UDim2.fromOffset(20, 20),
		BackgroundTransparency = 1,
		Image = ARROW,
		ImageColor3 = Color3.new(1, 1, 1),
		Rotation = 90,
		AutoButtonColor = false,
	}, bar)

	local sidebar = create("Frame", {
		Name = "TabButtons",
		Position = UDim2.fromOffset(0, 25),
		Size = UDim2.new(0, 90, 1, -25),
		BackgroundColor3 = C.Sidebar,
		BorderSizePixel = 0,
	}, main)
	corner(sidebar, 5)

	local tabScroll = create("ScrollingFrame", {
		Name = "ScrollingFrame",
		Position = UDim2.fromOffset(5, 5),
		Size = UDim2.new(1, -5, 1, -5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(0, 0, 0, 0),
	}, sidebar)
	create("UIPadding", {
		PaddingBottom = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
	}, tabScroll)
	create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 4),
	}, tabScroll)

	local searchBox = create("Frame", {
		Name = "SearchBox",
		Size = UDim2.new(1, 0, 0, 23),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.96,
		BorderSizePixel = 0,
		LayoutOrder = 1,
	}, tabScroll)
	corner(searchBox, 4)

	local searchInput = create("TextBox", {
		Name = "TextBox",
		Size = UDim2.new(1, 0, 0, 23),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Font = Enum.Font.GothamBold,
		Text = "",
		PlaceholderText = "Search",
		PlaceholderColor3 = C.Muted,
		TextColor3 = C.Text,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Center,
		ClearTextOnFocus = false,
	}, searchBox)

	create("ImageLabel", {
		Name = "SearchIcon",
		Position = UDim2.fromOffset(5, 5),
		Size = UDim2.fromOffset(12, 12),
		BackgroundTransparency = 1,
		Image = SEARCH,
		ImageColor3 = Color3.new(1, 1, 1),
	}, searchBox)

	local divider = create("Frame", {
		Name = "Divider",
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = C.Divider,
		BorderSizePixel = 0,
		LayoutOrder = 2,
	}, tabScroll)

	local function track(conn)
		table.insert(Window._connections, conn)
		return conn
	end

	local function getGuiInset()
		if not screenGui.IgnoreGuiInset or not GuiService then
			return 0, 0
		end
		local ok, topLeftInset = pcall(function()
			return GuiService:GetGuiInset()
		end)
		if ok and topLeftInset then
			local ix = type(topLeftInset.X) == "number" and topLeftInset.X or 0
			local iy = type(topLeftInset.Y) == "number" and topLeftInset.Y or 0
			return ix, iy
		end
		return 0, 0
	end

	local TAB_MATCH_TEXT = Color3.fromRGB(255, 255, 255)
	local TAB_DIM_TEXT = Color3.fromRGB(110, 114, 122)

	local function matchesQuery(text, q)
		if q == "" then
			return true
		end
		return string.find(string.lower(tostring(text or "")), q, 1, true) ~= nil
	end

	local function sectionMatches(section, q)
		if section._hidden then
			return false
		end
		if q == "" then
			return true
		end
		if matchesQuery(section._name, q) then
			return true
		end
		for _, control in ipairs(section._controls) do
			if matchesQuery(control, q) then
				return true
			end
		end
		return false
	end

	local function tabMatches(tab, q)
		if q == "" then
			return true
		end
		if matchesQuery(tab._name, q) then
			return true
		end
		for _, section in ipairs(tab._sections) do
			if sectionMatches(section, q) then
				return true
			end
		end
		return false
	end

	local function getTabBgTransparency(tab, isFiltering, hovered)
		if isFiltering then
			if tab._active then
				return 0.85
			end
			if hovered then
				return tab._matched and 0.87 or 0.94
			end
			return tab._matched and 0.90 or 0.98
		end
		if tab._active then
			return 0.85
		end
		return hovered and 0.93 or 0.96
	end

	local function setTabBgTransparency(tab, targetBg, animate)
		if not tab._button then return end
		if tab._bgTween then
			pcall(function() tab._bgTween:Cancel() end)
			tab._bgTween = nil
		end
		if animate then
			local ok, tw = pcall(function()
				return TweenService:Create(tab._button, TweenInfo.new(0.15, Enum.EasingStyle.Linear), { BackgroundTransparency = targetBg })
			end)
			if ok and tw then
				tab._bgTween = tw
				tw:Play()
				return
			end
		end
		tab._button.BackgroundTransparency = targetBg
	end

	local function applyFilter(animateBg)
		local q = string.lower(searchInput.Text or "")
		local isFiltering = q ~= ""

		for _, tab in ipairs(Window._tabs) do
			for _, section in ipairs(tab._sections) do
				section._frame.Visible = sectionMatches(section, q)
			end

			local matched = not isFiltering or tabMatches(tab, q)
			tab._matched = matched
			local btn = tab._button
			if btn then
				if isFiltering then
					if matched then
						btn.TextColor3 = TAB_MATCH_TEXT
						btn.TextTransparency = 0
					else
						btn.TextColor3 = TAB_DIM_TEXT
						btn.TextTransparency = 0.55
					end
				else
					btn.TextColor3 = C.Text
					btn.TextTransparency = 0
				end
				setTabBgTransparency(tab, getTabBgTransparency(tab, isFiltering, tab._hovered == true), animateBg == true)
			end
			if tab._icon then
				if isFiltering then
					if matched then
						tab._icon.ImageColor3 = TAB_MATCH_TEXT
						tab._icon.ImageTransparency = 0
					else
						tab._icon.ImageColor3 = TAB_DIM_TEXT
						tab._icon.ImageTransparency = 0.55
					end
				else
					tab._icon.ImageColor3 = Color3.new(1, 1, 1)
					tab._icon.ImageTransparency = 0
				end
			end
		end
	end
	track(searchInput:GetPropertyChangedSignal("Text"):Connect(function()
		applyFilter(false)
	end))
	Window.ApplyFilter = applyFilter

	local dragging, dragStart, startPos = false, nil, nil
	track(bar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = main.Position
		end
	end))
	track(UserInputService.InputChanged:Connect(function(input)
		if not dragging or not dragStart then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Position - dragStart
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))

	local resize = create("Frame", {
		Name = "Resize",
		Position = UDim2.new(1, -20, 1, -20),
		Size = UDim2.fromOffset(20, 20),
		BackgroundTransparency = 1,
		Active = true,
	}, main)
	local resizing = false
	track(resize.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			resizing = true
		end
	end))
	local savedHeight = 400
	local windowOpen = true
	local sizeTween = nil
	track(UserInputService.InputChanged:Connect(function(input)
		if not resizing then return end
		local mouse = UserInputService:GetMouseLocation()
		local x = mouse.X - main.AbsolutePosition.X
		local y = mouse.Y - main.AbsolutePosition.Y
		if x >= 500 and y >= 300 then
			savedHeight = y
			main.Size = UDim2.fromOffset(x, y)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			resizing = false
		end
	end))

	local function setWindowOpen(open)
		open = open == true
		if open == windowOpen then
			return
		end
		windowOpen = open
		indicator.Rotation = open and 90 or 180
		if sizeTween then
			pcall(function() sizeTween:Cancel() end)
			sizeTween = nil
		end
		local targetHeight = open and savedHeight or 25
		sizeTween = TweenService:Create(main, TweenInfo.new(0.1, Enum.EasingStyle.Linear), { Size = UDim2.new(0, main.AbsoluteSize.X, 0, targetHeight) })
		sizeTween:Play()
		sidebar.Visible = open
		resize.Visible = open
		for _, tab in ipairs(Window._tabs) do
			for _, column in pairs(tab._columns) do
				column.scroll.Visible = open and tab._active
			end
		end
	end
	indicator.MouseButton1Click:Connect(function()
		setWindowOpen(not windowOpen)
	end)

	function Window:Notify(titleText, text, duration)
		local toast = create("Frame", {
			Position = UDim2.new(1, -360, 1, -90),
			Size = UDim2.fromOffset(340, 60),
			BackgroundColor3 = C.Window,
			BorderSizePixel = 0,
			ZIndex = 50,
		}, screenGui)
		corner(toast, 5)
		create("Frame", {
			Size = UDim2.new(0, 4, 1, 0),
			BackgroundColor3 = C.Main,
			BorderSizePixel = 0,
			ZIndex = 51,
		}, toast)
		create("TextLabel", {
			Position = UDim2.fromOffset(14, 8),
			Size = UDim2.new(1, -20, 0, 18),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			Text = tostring(titleText or "Never"),
			TextColor3 = C.Label,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 51,
		}, toast)
		create("TextLabel", {
			Position = UDim2.fromOffset(14, 28),
			Size = UDim2.new(1, -20, 0, 24),
			BackgroundTransparency = 1,
			Font = Enum.Font.Gotham,
			Text = tostring(text or ""),
			TextColor3 = C.Muted,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			ZIndex = 51,
		}, toast)
		task.delay(duration or 4, function()
			if toast and toast.Parent then
				toast:Destroy()
			end
		end)
	end

	function Window:AddTab(name)
		local tabName = tostring(name or "Tab")
		local Tab = {}
		Tab._name = tabName
		Tab._sections = {}
		Tab._controls = {}
		Tab._columns = {}
		Tab._active = false
		Tab._matched = true
		Tab._hovered = false
		Tab._bgTween = nil

		local button = create("TextButton", {
			Name = "Tab_" .. tabName,
			Size = UDim2.new(1, 0, 0, 23),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.96,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "        " .. tabName,
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			TextColor3 = C.Text,
			TextTransparency = 0,
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = #self._tabs + 3,
		}, tabScroll)
		corner(button, 4)

		local icon = TAB_ICONS[tabName]
		if icon then
			Tab._icon = create("ImageLabel", {
				Name = "TabIcon",
				Position = UDim2.fromOffset(5, 5),
				Size = UDim2.fromOffset(12, 12),
				BackgroundTransparency = 1,
				Image = icon,
				ImageColor3 = Color3.new(1, 1, 1),
				ImageTransparency = 0,
			}, button)
		end
		Tab._button = button

		local COLUMN_LAYOUT = {
			full = { position = UDim2.new(0, 95, 0, 30), size = UDim2.new(1, -95, 1, -30) },
			left = { position = UDim2.new(0, 95, 0, 30), size = UDim2.new(0.5, -47, 1, -30) },
			right = { position = UDim2.new(0.5, 48, 0, 30), size = UDim2.new(0.5, -47, 1, -30) },
		}

		local function getColumn(side)
			local key = COLUMN_LAYOUT[side] and side or "left"
			if Tab._columns[key] then
				return Tab._columns[key]
			end
			local layout = COLUMN_LAYOUT[key]

			local scroll = create("ScrollingFrame", {
				Name = "Tab",
				Position = layout.position,
				Size = layout.size,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ScrollBarThickness = 2,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.new(0, 0, 0, 0),
				Visible = Tab._active == true,
			}, main)
			create("UIPadding", { PaddingBottom = UDim.new(0, 5) }, scroll)

			local inner = create("Frame", {
				Name = "Frame",
				Size = UDim2.new(1, -5, 0, 0),
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.Y,
			}, scroll)
			create("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 5),
			}, inner)

			Tab._columns[key] = { scroll = scroll, inner = inner, count = 0 }
			return Tab._columns[key]
		end

		function Tab:AddSection(sectionName, side, defaultOpen)
			local column = getColumn(side)
			column.count = column.count + 1

			local Section = {}
			Section._name = tostring(sectionName or "Section")
			Section._controls = {}
			Section._open = defaultOpen == true

			local folder = create("Frame", {
				Name = "Folder",
				Size = UDim2.new(1, 0, 0, 0),
				BackgroundTransparency = 1,
				LayoutOrder = column.count,
				AutomaticSize = Enum.AutomaticSize.Y,
			}, column.inner)
			create("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, -2),
			}, folder)

			local header = create("TextButton", {
				Name = "TextButton",
				Size = UDim2.new(1, 0, 0, 23),
				BackgroundColor3 = C.Folder,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Text = "   " .. Section._name,
				Font = Enum.Font.GothamBold,
				TextSize = 13,
				TextColor3 = C.Muted,
				TextXAlignment = Enum.TextXAlignment.Left,
				LayoutOrder = 1,
				ZIndex = 2,
			}, folder)
			corner(header, 4)

			local arrow = create("ImageLabel", {
				Name = "Indicator",
				Position = UDim2.new(1, -25, 0, 1),
				Size = UDim2.fromOffset(20, 20),
				BackgroundTransparency = 1,
				Image = ARROW,
				ImageColor3 = Color3.new(1, 1, 1),
				Rotation = Section._open and 90 or 180,
				ZIndex = 2,
			}, header)

			local box = create("Frame", {
				Name = "Box",
				Size = UDim2.new(1, 0, 0, 0),
				BackgroundColor3 = Color3.fromRGB(163, 162, 165),
				BackgroundTransparency = 0.96,
				BorderSizePixel = 0,
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = 2,
			}, folder)
			corner(box, 4)
			create("UIPadding", {
				PaddingTop = UDim.new(0, 12),
				PaddingLeft = UDim.new(0, 10),
				PaddingBottom = UDim.new(0, 6),
			}, box)
			create("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 4),
			}, box)

			local function setOpen(open)
				Section._open = open
				TweenService:Create(arrow, TweenInfo.new(0.15, Enum.EasingStyle.Linear), { Rotation = open and 90 or 180 }):Play()
				box.Visible = open
			end
			setOpen(Section._open)
			header.MouseButton1Click:Connect(function()
				setOpen(not Section._open)
			end)

			Section._frame = folder
			Section._box = box
			function Section:SetOpen(open)
				setOpen(open == true)
			end
			function Section:SetVisible(visible)
				Section._hidden = visible ~= true
				if folder then
					folder.Visible = not Section._hidden
				end
				if (searchInput.Text or "") ~= "" then
					Window.ApplyFilter(false)
				end
			end

			local function register(text)
				local entry = tostring(text or "")
				table.insert(Section._controls, entry)
				table.insert(Tab._controls, entry)
				if (searchInput.Text or "") ~= "" then
					Window.ApplyFilter(false)
				end
				return #Section._controls, #Tab._controls
			end

			function Section:AddLabel(text)
				local labelText = tostring(text or "")
				local secIdx, tabIdx = register(labelText)
				local label = create("TextLabel", {
					Name = "Label",
					Size = UDim2.new(1, 0, 0, 17),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamMedium,
					Text = labelText,
					TextColor3 = C.Label,
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Left,
				}, box)
				local data = { _label = label }
				function data:Set(value)
					local nextText = tostring(value or "")
					label.Text = nextText
					if secIdx then
						Section._controls[secIdx] = nextText
					end
					if tabIdx then
						Tab._controls[tabIdx] = nextText
					end
					if (searchInput.Text or "") ~= "" then
						Window.ApplyFilter(false)
					end
				end
				function data:Get()
					return label.Text
				end
				return data
			end

			function Section:AddButton(cfg)
				cfg = cfg or {}
				local buttonText = tostring(cfg.Title or "Button")
				register(buttonText)
				local button = create("TextButton", {
					Name = "Button",
					Size = UDim2.fromOffset(textWidth(buttonText) + 20, 20),
					BackgroundColor3 = C.Main,
					BorderSizePixel = 0,
					AutoButtonColor = false,
					Font = Enum.Font.GothamBold,
					Text = buttonText,
					TextColor3 = C.Label,
					TextSize = 13,
				}, box)
				corner(button, 4)
				button.MouseButton1Click:Connect(function()
					if type(cfg.Callback) == "function" then
						pcall(cfg.Callback)
					end
				end)
				return { _button = button }
			end

			function Section:AddSpacer(height)
				create("Frame", {
					Name = "Spacer",
					Size = UDim2.new(1, 0, 0, tonumber(height) or 10),
					BackgroundTransparency = 1,
				}, box)
			end

			function Section:AddTextBox(cfg)
				cfg = cfg or {}
				local boxTitle = tostring(cfg.Title or "")
				register(boxTitle)

				local frame = create("Frame", {
					Name = "TextBox",
					Size = cfg.Full and UDim2.new(1, -15, 0, 20) or UDim2.fromOffset(tonumber(cfg.Width) or 200, 20),
					BackgroundColor3 = C.Control,
					BorderSizePixel = 0,
					ClipsDescendants = true,
				}, box)
				corner(frame, 4)

				local input = create("TextBox", {
					Name = "TextBox",
					Position = UDim2.fromOffset(10, 0),
					Size = UDim2.new(1, -10, 1, 0),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Font = Enum.Font.GothamBold,
					Text = tostring(cfg.Default or ""),
					PlaceholderText = boxTitle,
					PlaceholderColor3 = C.Muted,
					TextColor3 = C.Muted,
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Left,
					ClearTextOnFocus = false,
				}, frame)

				input.FocusLost:Connect(function()
					if type(cfg.Callback) == "function" then
						pcall(cfg.Callback, input.Text)
					end
				end)

				local data = { _input = input }
				function data:Set(value, silent)
					input.Text = tostring(value or "")
					if not silent and type(cfg.Callback) == "function" then
						pcall(cfg.Callback, input.Text)
					end
				end
				function data:Get()
					return input.Text
				end
				return data
			end

			function Section:AddToggle(cfg)
				cfg = cfg or {}
				local toggleTitle = tostring(cfg.Title or "Toggle")
				register(toggleTitle)

				local row = create("Frame", {
					Name = "Switch",
					Size = UDim2.new(1, -20, 0, 20),
					BackgroundTransparency = 1,
				}, box)

				local data = { _value = cfg.Default == true }

				local button = create("TextButton", {
					Name = "Switch",
					Size = UDim2.fromOffset(20, 20),
					BackgroundColor3 = C.Main,
					BackgroundTransparency = 0.4,
					BorderSizePixel = 0,
					AutoButtonColor = false,
					Font = Enum.Font.SourceSans,
					Text = data._value and utf8.char(10003) or "",
					TextColor3 = C.Label,
					TextSize = 18,
					TextXAlignment = Enum.TextXAlignment.Center,
				}, row)
				corner(button, 4)

				local titleBtn = create("TextButton", {
					Name = "Title",
					Position = UDim2.new(0, 26, 0, 0),
					Size = UDim2.new(1, cfg.Info and -44 or -26, 0, 20),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					AutoButtonColor = false,
					Font = Enum.Font.GothamMedium,
					Text = toggleTitle,
					TextColor3 = C.Muted,
					TextSize = 13,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
				}, row)

				if cfg.Info then
					local indicator = create("ImageButton", {
						Name = "Indicator",
						Position = UDim2.new(1, -15, 0, 3),
						Size = UDim2.fromOffset(15, 15),
						BackgroundTransparency = 1,
						AutoButtonColor = false,
						Image = INFO,
						ImageColor3 = Color3.new(1, 1, 1),
						ImageTransparency = 0.5,
					}, row)
					indicator.MouseButton1Click:Connect(function()
						local msg = type(cfg.Info) == "string" and cfg.Info or (toggleTitle .. " info")
						Window:Notify(toggleTitle, msg, 3)
					end)
				end

				local function apply(state, silent)
					data._value = state == true
					button.Text = data._value and utf8.char(10003) or ""
					if not silent and type(cfg.Callback) == "function" then
						pcall(cfg.Callback, data._value)
					end
				end
				apply(data._value, true)
				button.MouseButton1Click:Connect(function()
					apply(not data._value, false)
				end)
				titleBtn.MouseButton1Click:Connect(function()
					apply(not data._value, false)
				end)

				function data:Set(state, silent)
					apply(state == true, silent == true)
				end
				function data:Get()
					return data._value
				end
				return data
			end

			function Section:AddSlider(cfg)
				cfg = cfg or {}
				local sliderTitle = tostring(cfg.Title or "Slider")
				register(sliderTitle)
				local minValue = tonumber(cfg.Min) or 0
				local maxValue = tonumber(cfg.Max) or 100
				local step = tonumber(cfg.Step) or 1
				local value = math.clamp(tonumber(cfg.Default) or minValue, minValue, maxValue)
				local data = { _value = value }

				local frame = create("Frame", {
					Name = "Slider",
					Size = UDim2.new(1, -15, 0, 20),
					BackgroundColor3 = C.Control,
					BorderSizePixel = 0,
				}, box)
				corner(frame, 4)

				local fill = create("Frame", {
					Name = "Indicator",
					Size = UDim2.new(0, 45, 0, 20),
					BackgroundColor3 = C.Fill,
					BorderSizePixel = 0,
				}, frame)
				corner(fill, 4)

				local trackBtn = create("TextButton", {
					Name = "Button",
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
					AutoButtonColor = false,
					Text = "",
				}, frame)

				create("TextLabel", {
					Name = "Title",
					Position = UDim2.new(0, 0, 0.5, -10),
					Size = UDim2.new(1, -48, 0, 20),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = "   " .. sliderTitle,
					TextColor3 = C.Muted,
					TextSize = 13,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
				}, frame)

				local valueLabel = create("TextLabel", {
					Name = "Value",
					Position = UDim2.new(1, -45, 0.5, -10),
					Size = UDim2.fromOffset(45, 20),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = tostring(value),
					TextColor3 = C.Muted,
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Center,
				}, frame)

				local function render()
					local alpha = 0
					if maxValue > minValue then
						alpha = math.clamp((data._value - minValue) / (maxValue - minValue), 0, 1)
					end
					fill.Size = UDim2.new(alpha, 0, 1, 0)
					valueLabel.Text = tostring(data._value)
				end

				local draggingSlider = false
				local activeTouch = nil
				local savedScrolling = nil

				local function getGuiInsetX()
					local insetX = getGuiInset()
					return insetX
				end

				local function setDragging(active, touchInput)
					if active then
						if not draggingSlider and column and column.scroll then
							local okScroll, prev = pcall(function()
								return column.scroll.ScrollingEnabled
							end)
							if okScroll and type(prev) == "boolean" then
								savedScrolling = prev
								pcall(function()
									column.scroll.ScrollingEnabled = false
								end)
							end
						end
						draggingSlider = true
						activeTouch = touchInput
					else
						draggingSlider = false
						activeTouch = nil
						if savedScrolling ~= nil and column and column.scroll then
							local restore = savedScrolling
							savedScrolling = nil
							pcall(function()
								column.scroll.ScrollingEnabled = restore
							end)
						end
					end
				end

				local function updateFromPosX(inputPosX)
					if type(inputPosX) ~= "number" then return end
					local barAbsPosX = frame.AbsolutePosition.X
					local barAbsSizeX = math.max(frame.AbsoluteSize.X, 1)
					local alpha = math.clamp((inputPosX - barAbsPosX) / barAbsSizeX, 0, 1)
					if alpha >= 0.985 then
						alpha = 1
					elseif alpha <= 0.015 then
						alpha = 0
					end
					local raw
					if alpha == 0 then
						raw = minValue
					elseif alpha == 1 then
						raw = maxValue
					else
						raw = minValue + alpha * (maxValue - minValue)
						if step > 0 then
							raw = math.floor((raw / step) + 0.5) * step
							if step % 1 ~= 0 then
								raw = tonumber(string.format("%.10g", raw)) or raw
							end
						end
					end
					raw = math.clamp(raw, minValue, maxValue)
					if raw ~= data._value then
						data._value = raw
						render()
						if type(cfg.Callback) == "function" then
							pcall(cfg.Callback, raw)
						end
					end
				end

				local function updateFromInput(input)
					if input and input.Position and type(input.Position.X) == "number" then
						updateFromPosX(input.Position.X + getGuiInsetX())
						return
					end
					local ok, mouse = pcall(function()
						return UserInputService:GetMouseLocation()
					end)
					if ok and mouse and type(mouse.X) == "number" then
						updateFromPosX(mouse.X)
					end
				end

				local function isTrackedTouch(input)
					return input and input.UserInputType == Enum.UserInputType.Touch and (activeTouch == nil or input == activeTouch)
				end

				track(trackBtn.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						setDragging(true, nil)
						updateFromInput(input)
					elseif input.UserInputType == Enum.UserInputType.Touch then
						setDragging(true, input)
						updateFromInput(input)
					end
				end))
				track(UserInputService.InputChanged:Connect(function(input)
					if not draggingSlider then return end
					if (input.UserInputType == Enum.UserInputType.MouseMovement and activeTouch == nil) or isTrackedTouch(input) then
						updateFromInput(input)
					end
				end))
				track(UserInputService.InputEnded:Connect(function(input)
					if not draggingSlider then return end
					if (input.UserInputType == Enum.UserInputType.MouseButton1 and activeTouch == nil) or isTrackedTouch(input) then
						if input.UserInputState ~= Enum.UserInputState.Cancel then
							updateFromInput(input)
						end
						setDragging(false)
					end
				end))
				pcall(function()
					local touchMovedSig = UserInputService.TouchMoved
					if touchMovedSig then
						track(touchMovedSig:Connect(function(touch)
							if draggingSlider and (activeTouch == nil or touch == activeTouch) then
								updateFromInput(touch)
							end
						end))
					end
					local touchPanSig = UserInputService.TouchPan
					if touchPanSig then
						track(touchPanSig:Connect(function(touchPositions, _, _, state)
							if not draggingSlider or activeTouch == nil then return end
							if state ~= Enum.UserInputState.Cancel and type(touchPositions) == "table" and #touchPositions == 1 and touchPositions[1] and type(touchPositions[1].X) == "number" then
								updateFromPosX(touchPositions[1].X + getGuiInsetX())
							end
						end))
					end
					local touchEndedSig = UserInputService.TouchEnded
					if touchEndedSig then
						track(touchEndedSig:Connect(function(touch)
							if draggingSlider and (activeTouch == nil or touch == activeTouch) then
								if touch and touch.UserInputState ~= Enum.UserInputState.Cancel then
									updateFromInput(touch)
								end
								setDragging(false)
							end
						end))
					end
					local focusSig = UserInputService.WindowFocusReleased
					if focusSig then
						track(focusSig:Connect(function()
							if draggingSlider then
								setDragging(false)
							end
						end))
					end
				end)

				render()
				function data:Set(newValue, silent)
					data._value = math.clamp(tonumber(newValue) or data._value, minValue, maxValue)
					render()
					if not silent and type(cfg.Callback) == "function" then
						pcall(cfg.Callback, data._value)
					end
				end
				function data:Get()
					return data._value
				end
				function data:SetVisible(visible)
					frame.Visible = visible == true
				end
				return data
			end

			function Section:AddDropdown(cfg)
				cfg = cfg or {}
				local dropdownTitle = tostring(cfg.Title or "Dropdown")
				register(dropdownTitle)
				local options = cfg.Options or {}
				local value = cfg.Default or options[1] or ""
				local showValue = cfg.ShowValue ~= false
				local icons = if cfg.Icons == false then nil else (cfg.Icons or FIELD_ICONS)
				local data = { _value = value, _options = options }
				local frameWidth = tonumber(cfg.Width) or 200
				local listHeight = math.min(#options * 20, 200)
				local isOpen = false
				local multi = cfg.Multi == true
				local buildOptions
				local selectedMap = {}
				local function applySelectionTable(tbl)
					for k in pairs(selectedMap) do
						selectedMap[k] = nil
					end
					if type(tbl) == "table" then
						for k, v in pairs(tbl) do
							if type(k) == "number" and v ~= nil and v ~= false then
								selectedMap[v] = true
							elseif type(k) ~= "number" and v == true then
								selectedMap[k] = true
							end
						end
					end
				end
				if multi then
					if cfg.Selected ~= nil then
						applySelectionTable(cfg.Selected)
					elseif type(cfg.Default) == "table" and next(cfg.Default) ~= nil then
						applySelectionTable(cfg.Default)
					elseif cfg.SelectAll then
						for _, option in ipairs(options) do
							selectedMap[option] = true
						end
					end
				end

				local frame = create("Frame", {
					Name = "Dropdown",
					Size = UDim2.fromOffset(frameWidth, 20),
					BackgroundTransparency = 1,
				}, box)

				local function displayText()
					if multi then
						return "   " .. dropdownTitle
					end
					if showValue and value and value ~= "" then
						return "   " .. dropdownTitle .. ": " .. tostring(value)
					end
					return "   " .. dropdownTitle
				end

				local button = create("TextButton", {
					Name = "TextButton",
					Size = UDim2.new(1, 0, 0, 20),
					BackgroundColor3 = C.Control,
					BorderSizePixel = 0,
					AutoButtonColor = false,
					Font = Enum.Font.GothamBold,
					Text = displayText(),
					TextColor3 = C.Muted,
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}, frame)
				corner(button, 4)

				local indicator = create("TextLabel", {
					Name = "Indicator",
					Position = UDim2.new(1, -20, 0, 0),
					Size = UDim2.fromOffset(16, 20),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = "▼",
					TextColor3 = C.Muted,
					TextSize = 10,
					TextXAlignment = Enum.TextXAlignment.Center,
					TextYAlignment = Enum.TextYAlignment.Center,
					Rotation = 0,
					ZIndex = 2,
				}, button)

				local boxFrame = create("Frame", {
					Name = "Box",
					Position = UDim2.fromOffset(0, 24),
					Size = UDim2.new(1, 0, 1, -24),
					BackgroundColor3 = C.Control,
					BorderSizePixel = 0,
					Visible = false,
					ZIndex = 5,
				}, frame)
				corner(boxFrame, 4)

				local objects = create("ScrollingFrame", {
					Name = "Objects",
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ScrollBarThickness = 2,
					CanvasSize = UDim2.new(0, 0, 0, 0),
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					ZIndex = 6,
				}, boxFrame)
				create("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 0),
				}, objects)
				corner(objects, 4)

				local function setOpen(open)
					isOpen = open == true
					boxFrame.Visible = isOpen
					indicator.Rotation = isOpen and 180 or 0
					TweenService:Create(frame, TweenInfo.new(0.15, Enum.EasingStyle.Linear), {
						Size = UDim2.new(0, frameWidth, 0, isOpen and (24 + listHeight) or 20),
					}):Play()
				end
				track(UserInputService.InputBegan:Connect(function(input)
					if isOpen and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
						local p = input.Position
						local px, py = p.X, p.Y
						local fp = frame.AbsolutePosition
						local fs = frame.AbsoluteSize
						local bp = boxFrame.AbsolutePosition
						local bs = boxFrame.AbsoluteSize
						local inHeader = (px >= fp.X and px <= fp.X + fs.X and py >= fp.Y and py <= fp.Y + fs.Y)
						local inBox = boxFrame.Visible and (px >= bp.X and px <= bp.X + bs.X and py >= bp.Y and py <= bp.Y + bs.Y)
						if not inHeader and not inBox then
							task.defer(function()
								if isOpen then
									setOpen(false)
								end
							end)
						end
					end
				end))

				local function selectedList()
					local list = {}
					for _, option in ipairs(data._options) do
						if selectedMap[option] then
							table.insert(list, option)
						end
					end
					return list
				end

				local function choose(option)
					if multi then
						selectedMap[option] = not selectedMap[option] or nil
						buildOptions()
						if type(cfg.Callback) == "function" then
							pcall(cfg.Callback, selectedList())
						end
						return
					end
					value = option
					data._value = option
					button.Text = displayText()
					setOpen(false)
					if type(cfg.Callback) == "function" then
						pcall(cfg.Callback, option)
					end
				end

				button.MouseButton1Click:Connect(function()
					setOpen(not isOpen)
				end)

				local optionButtons = {}

				buildOptions = function()
					for _, btn in ipairs(optionButtons) do
						btn:Destroy()
					end
					optionButtons = {}
					for index, option in ipairs(data._options) do
						local hasIcon = icons and icons[option]
						local checked = multi and selectedMap[option]
						local textX = (hasIcon and (multi and 40 or 25)) or (multi and 20 or 6)
						local optionButton = create("TextButton", {
							Name = "DropdownButton",
							Size = UDim2.new(1, 0, 0, 20),
							BackgroundColor3 = C.Main,
							BackgroundTransparency = 1,
							BorderSizePixel = 0,
							AutoButtonColor = false,
							Text = "",
							LayoutOrder = index,
							ZIndex = 6,
						}, objects)
						corner(optionButton, 4)
						if multi then
							create("TextLabel", {
								Name = "CheckLabel",
								Position = UDim2.new(0, 4, 0, 0),
								Size = UDim2.new(0, 14, 1, 0),
								BackgroundTransparency = 1,
								Font = Enum.Font.GothamBold,
								Text = checked and "✓" or "",
								TextColor3 = C.Muted,
								TextSize = 13,
								TextXAlignment = Enum.TextXAlignment.Center,
								ZIndex = 7,
							}, optionButton)
						end
						if hasIcon then
							create("ImageLabel", {
								Name = "ImageLabel",
								Position = UDim2.new(0, multi and 20 or 5, 0.5, -7),
								Size = UDim2.fromOffset(15, 15),
								BackgroundTransparency = 1,
								Image = icons[option],
								ImageColor3 = Color3.new(1, 1, 1),
								ZIndex = 7,
							}, optionButton)
						end
						create("TextLabel", {
							Name = "OptionText",
							Position = UDim2.new(0, textX, 0, 0),
							Size = UDim2.new(1, -textX, 1, 0),
							BackgroundTransparency = 1,
							Font = Enum.Font.GothamBold,
							Text = tostring(option),
							TextColor3 = C.Muted,
							TextSize = 14,
							TextXAlignment = Enum.TextXAlignment.Left,
							TextTruncate = Enum.TextTruncate.AtEnd,
							ZIndex = 7,
						}, optionButton)
						optionButton.MouseButton1Click:Connect(function()
							choose(option)
						end)
						optionButton.MouseEnter:Connect(function()
							optionButton.BackgroundTransparency = 0.6
						end)
						optionButton.MouseLeave:Connect(function()
							optionButton.BackgroundTransparency = 1
						end)
						table.insert(optionButtons, optionButton)
					end
					listHeight = math.min(#data._options * 20, 200)
					if isOpen then
						frame.Size = UDim2.new(0, frameWidth, 0, 24 + listHeight)
					else
						frame.Size = UDim2.new(0, frameWidth, 0, 20)
					end
				end

				buildOptions()

				function data:Set(option, silent)
					if multi then
						applySelectionTable(option)
						buildOptions()
						if not silent and type(cfg.Callback) == "function" then
							pcall(cfg.Callback, selectedList())
						end
						return
					end
					if option ~= nil then
						value = option
						data._value = option
						button.Text = displayText()
						if not silent and type(cfg.Callback) == "function" then
							pcall(cfg.Callback, option)
						end
					end
				end
				function data:Get()
					if multi then
						return selectedList()
					end
					return data._value
				end
				function data:Refresh(newOptions, default)
					local prevCount = #data._options
					data._options = newOptions or {}
					if multi then
						if type(default) == "table" then
							applySelectionTable(default)
						elseif cfg.SelectAll and prevCount == 0 then
							for _, option in ipairs(data._options) do
								selectedMap[option] = true
							end
						end
					elseif default ~= nil then
						value = default
						data._value = default
						button.Text = displayText()
					end
					buildOptions()
				end
				function data:SetVisible(visible)
					frame.Visible = visible == true
				end
				return data
			end

			table.insert(Tab._sections, Section)
			if (searchInput.Text or "") ~= "" then
				Window.ApplyFilter(false)
			end
			return Section
		end

		function Tab:Select()
			for _, other in ipairs(Window._tabs) do
				other._active = false
				for _, column in pairs(other._columns) do
					column.scroll.Visible = false
				end
			end
			Tab._active = true
			Window._activeTab = Tab
			for _, column in pairs(Tab._columns) do
				column.scroll.Visible = windowOpen
			end
			Window.ApplyFilter(true)
		end

		button.MouseEnter:Connect(function()
			Tab._hovered = true
			if not Tab._active then
				local isFiltering = (searchInput.Text or "") ~= ""
				setTabBgTransparency(Tab, getTabBgTransparency(Tab, isFiltering, true), true)
			end
		end)
		button.MouseLeave:Connect(function()
			Tab._hovered = false
			if not Tab._active then
				local isFiltering = (searchInput.Text or "") ~= ""
				setTabBgTransparency(Tab, getTabBgTransparency(Tab, isFiltering, false), true)
			end
		end)

		button.MouseButton1Click:Connect(function()
			Tab:Select()
		end)

		table.insert(self._tabs, Tab)
		if #self._tabs == 1 then
			Tab:Select()
		elseif (searchInput.Text or "") ~= "" then
			Window.ApplyFilter(false)
		end
		return Tab
	end

	function Window:SetVisible(state)
		screenGui.Enabled = state ~= false
	end

	function Window:Destroy()
		for _, conn in ipairs(Window._connections) do
			pcall(function() conn:Disconnect() end)
		end
		Window._connections = {}
		pcall(function() screenGui:Destroy() end)
	end

	local toggleKey = options.ToggleKey or Enum.KeyCode.RightShift
	track(UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == toggleKey and not UserInputService:GetFocusedTextBox() then
			Window:SetVisible(not screenGui.Enabled)
		end
	end))

	return Window
end

return NeverUI

end)()

local NeverEngine = (function()
--[[
    Never V0.2 - Bee Swarm Simulator Core Engine
    Pure Roblox Luau | Janitor-style Cleanup | UI-Bindable State
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer

-- UI-Bindable State Table (defaults applied; mutate directly or bind via Engine:SetState)
local State = {
    -- Core Farming & Movement
    StopEverything = false,
    AutoFarm = false,
    AutoSprinkler = false,
    AutoDig = false,
    SelectedField = "Sunflower Field",
    MovementMode = "Tween", -- "Tween" | "Walk"
    TweenSpeed = 65,
    UseRedCannon = false,
    UseJumpShortcuts = false,
    DynamicWalkSpeed = false,
    WalkSpeedMultiplier = 1.5,
    RunWithoutAutofarm = false,
    FastShowerTween = false,
    FastCoconutTween = false,
    FastTweenToRares = false,
    UsePattern = false,
    NatroPattern = "CornerXSnake",
    NatroPatternStart = "Center",
    PatternLength = 6,
    PatternWidth = 4,
    FieldPosition = "Left",
    AutoClaimBadges = false,

    -- Token Collection
    CollectTokens = true,
    PrioritizeTokenLinks = true,
    SmileyWait = 2,
    CollectStickers = true,
    IgnoreTreats = false,

    -- Particle Farming
    FarmBubbles = false,
    FarmLeaves = false,
    FarmMarks = false,
    FarmPrecise = false,
    FarmFuzzBombs = false,
    FarmCoconuts = false,
    FarmShowers = false,
    FarmMeteorShowers = false,

    -- Hive & Conversion
    AutoConvert = false,
    ConvertBalloons = false,
    ConvertBalloonAt = 100,
    StandInPrecise = false,

    -- Hazard Avoidance
    AvoidViciousSpikes = true,
    AvoidWindSpinners = true,

    -- Combat
    KillVicious = false,
    KillWindy = false,
    KillCommando = false,
    KillCrab = false,
    KillTunnelBear = false,
    KillKingBeetle = false,
    KillMondo = false,
    CollectMondoLoot = false,
    PrepareMondo = false,
    MondoKillAtMinutes = 15,
    MondoPrepareSeconds = 20,
    KillAphid = true,
    KillLadybug = false,
    KillRhino = false,
    KillSpider = false,
    KillMantis = false,
    KillScorpion = false,
    KillWerewolf = false,
    ViciousMinLevel = 1,
    ViciousMaxLevel = 12,
    GiftedViciousOnly = false,
    WindyMinLevel = 1,
    WindyMaxLevel = 25,
    CrabKillMethod = "Walk",
    CommandoKillMethod = "Walk",
    RespawnWhenShell = false,
    LootOnlyIfDropped = true,
    AutoQuest = false,

    -- Auto Planters
    AutoPlanters = false,
    PlanterMethod = "Manual",
    PlanterHarvest1 = false, PlanterPlant1 = false, PlanterNoSmoke1 = false, PlanterName1 = "Plastic Planter", PlanterField1 = "Dandelion Field", PlanterHarvPct1 = true, PlanterHarvVal1 = 100,
    PlanterHarvest2 = false, PlanterPlant2 = false, PlanterNoSmoke2 = false, PlanterName2 = "Plastic Planter", PlanterField2 = "Dandelion Field", PlanterHarvPct2 = true, PlanterHarvVal2 = 100,
    PlanterHarvest3 = false, PlanterPlant3 = false, PlanterNoSmoke3 = false, PlanterName3 = "Plastic Planter", PlanterField3 = "Dandelion Field", PlanterHarvPct3 = true, PlanterHarvVal3 = 100,
    NectarNoSmoke = false, NectarIgnoreDeg = true, NectarAllowedPlanters = {}, NectarAllowedFields = {}, NectarHarvPct = true, NectarHarvVal = 100,
    FarmNectar_Comforting = true, FarmNectar_Motivating = true, FarmNectar_Satisfying = true, FarmNectar_Refreshing = true, FarmNectar_Invigorating = true,
    NectarPriority_Comforting = 1, NectarPriority_Motivating = 2, NectarPriority_Satisfying = 3, NectarPriority_Refreshing = 4, NectarPriority_Invigorating = 5,
    NectarMinHours_Comforting = 16, NectarMinHours_Motivating = 16, NectarMinHours_Satisfying = 16, NectarMinHours_Refreshing = 16, NectarMinHours_Invigorating = 16,
    CycleHarvPct = true, CycleHarvVal = 100, CycleNoSmoke = false,
    CyclePlanter1 = "None", CycleField1 = "Dandelion Field",
    CyclePlanter2 = "None", CycleField2 = "Dandelion Field",
    CyclePlanter3 = "None", CycleField3 = "Dandelion Field",

    -- World Objectives
    FarmSprouts = false,
    AutoPlantSprouts = false,
    PlantDayOnly = false,
    PlantNightOnly = false,
    PlantAmount = 0,
    CollectHiddenStickers = false,
    FarmPuffshrooms = false,
    PuffHighLevelPriority = false,
    PuffMinLevel = 1,
    PuffMaxLevel = 15,
    PuffMinTime = 30,
    PuffMinRarity = "Common",
    PuffPriorityFields = {},
    AutoGuidingStar = false,
    GuidingStarAllowedFields = {},
    FollowPlayerName = "None",
    FaceCenter = false,
    FaceBubbles = false,
    FaceFires = false,
    FaceBlooms = false,
    RefreshFlames = false,
    FaceMethod = "BodyGyro",

    -- Anti-Lag
    HideTokens = false,
    HideParticles = false,
    HideBees = false,
    HideFlowers = false,
    DestroyBalloons = false,
    DestroyTextures = false,
    DestroyDecorations = false,
    AntiLag = false,

    -- Memory Match
    AutoMemoryMatch = false,
    AutoMegaMM = false,
    AutoNightMM = false,
    AutoExtremeMM = false,

    -- Player Utilities
    WalkSpeedEnabled = false,
    WalkSpeed = 50,
    FlyEnabled = false,
    FlySpeed = 70,
    SafeZones = true,

    -- Masks & Cosmetics
    AutoHoneyMask = false,
    AutoDiamondMask = false,
    AutoDemonMask = false,

    -- Automation Extras
    AutoGiftedBasic = false,
    AutoStickerStacker = false,
    AutoDeleteStickers = false,
    GatherInterrupt = true,
    UsePortals = false,
    AutoToys = false,
    AutoBoosters = false,
    ToysGatherInterrupt = true,
    AutoGummyBeacon = false,
}

-- Constants
local TOKEN_LINK_ID = "1629547638"
local HONEY_TOKEN_ID = "1472135114"
local TREAT_TOKEN_ID = "1472256444"
local TOKEN_LINK_TEXTURE = "rbxassetid://" .. TOKEN_LINK_ID
local HONEY_TOKEN_TEXTURE = "rbxassetid://" .. HONEY_TOKEN_ID
local function extractAssetId(tex: any): string?
    if type(tex) ~= "string" or tex == "" then
        return nil
    end
    return string.match(tex, "%d+")
end
local DEFAULT_FIELD_RADIUS = 45
local NEARBY_TOKEN_RADIUS = 32
local VICIOUS_SPIKE_RADIUS = 8
local VICIOUS_SPIKE_LINGER = 2.0
local SPINNER_AVOID_RADIUS = 20
local WIND_AVOID_RADIUS = 22
local STUMP_SNAIL_AVOID_RADIUS = 22
local MONDO_CHICK_AVOID_RADIUS = 26
local COMMANDO_SHELL_RESPAWN_COOLDOWN = 15
local DIG_INTERVAL = 0.12
local WANDER_INTERVAL = 0.25
local HIVE_TOGGLE_COOLDOWN = 2.5
local PRECISE_SWEEP_COOLDOWN = 2.0
local PUFF_PRIORITY_THROTTLE = 0.75
local MASK_INTERVAL = 10
local MASK_RETRY_COOLDOWN = 15

-- Tokens worth crossing a field for; boosted unless PrioritizeTokens is explicitly off
local PRIORITY_TOKEN_BOOSTS: { [string]: number } = {
    ["Bear Morph"] = 900,
    ["Beesmas Cheer"] = 850,
    ["Festive Blessing"] = 800,
    ["Festive Gift"] = 950,
    ["Honey Gift"] = 780,
    ["Pollen Haze"] = 700,
    ["Token Link"] = 850,
}

local FIELD_BEE_REQ: { [string]: number } = {
    ["Sunflower Field"] = 0,
    ["Dandelion Field"] = 0,
    ["Mushroom Field"] = 0,
    ["Blue Flower Field"] = 0,
    ["Clover Field"] = 0,
    ["Spider Field"] = 5,
    ["Strawberry Field"] = 5,
    ["Bamboo Field"] = 5,
    ["Pineapple Patch"] = 10,
    ["Stump Field"] = 10,
    ["Cactus Field"] = 15,
    ["Pumpkin Patch"] = 15,
    ["Pine Tree Forest"] = 15,
    ["Rose Field"] = 15,
    ["Mountain Top Field"] = 25,
    ["Coconut Field"] = 35,
    ["Pepper Patch"] = 35,
}

-- All 17 Bee Swarm Simulator fields with fallback CFrames
local FIELD_FALLBACKS: { [string]: CFrame } = {
    ["Sunflower Field"] = CFrame.new(-208, 4, 176),
    ["Dandelion Field"] = CFrame.new(-30, 4, 221),
    ["Mushroom Field"] = CFrame.new(-89, 4, 111),
    ["Blue Flower Field"] = CFrame.new(146, 4, 99),
    ["Clover Field"] = CFrame.new(157, 33, 196),
    ["Spider Field"] = CFrame.new(-43, 20, -13),
    ["Strawberry Field"] = CFrame.new(-178, 20, -9),
    ["Bamboo Field"] = CFrame.new(132, 20, -25),
    ["Pineapple Patch"] = CFrame.new(256, 68, -207),
    ["Stump Field"] = CFrame.new(424, 96, -174),
    ["Cactus Field"] = CFrame.new(-188, 68, -101),
    ["Pumpkin Patch"] = CFrame.new(-194, 68, -183),
    ["Pine Tree Forest"] = CFrame.new(-328, 68, -187),
    ["Rose Field"] = CFrame.new(-327, 20, 129),
    ["Mountain Top Field"] = CFrame.new(77, 176, -165),
    ["Pepper Patch"] = CFrame.new(-488, 123, 535),
    ["Coconut Field"] = CFrame.new(-254, 71, 469),
}

local FIELD_COLORS: { [string]: string } = {
    ["Blue Flower Field"] = "Blue",
    ["Bamboo Field"] = "Blue",
    ["Pine Tree Forest"] = "Blue",
    ["Stump Field"] = "Blue",
    ["Mushroom Field"] = "Red",
    ["Strawberry Field"] = "Red",
    ["Rose Field"] = "Red",
    ["Pepper Patch"] = "Red",
}

-- Janitor-style Cleanup Manager
local Cleanup = {
    _items = {} :: { { item: any, method: string? } },
}

function Cleanup:Add(item: any, cleanupMethod: string?)
    table.insert(self._items, { item = item, method = cleanupMethod })
    return item
end

function Cleanup:AddConnection(connection: RBXScriptConnection): RBXScriptConnection
    return self:Add(connection, "Disconnect")
end

function Cleanup:AddTask(thread: thread): thread
    return self:Add(thread, "cancel")
end

function Cleanup:Destroy()
    for i = #self._items, 1, -1 do
        local entry = self._items[i]
        local item = entry.item
        local method = entry.method

        if typeof(item) == "RBXScriptConnection" then
            if item.Connected then
                item:Disconnect()
            end
        elseif typeof(item) == "thread" then
            pcall(task.cancel, item)
        elseif typeof(item) == "Instance" then
            if item.Parent then
                item:Destroy()
            end
        elseif type(item) == "function" then
            pcall(item)
        elseif type(item) == "table" and method and type(item[method]) == "function" then
            pcall(item[method], item)
        elseif typeof(item) == "Tween" then
            pcall(function()
                item:Cancel()
                item:Destroy()
            end)
        end
    end
    table.clear(self._items)
end

-- Engine Table & Runtime State
local Engine = {
    State = State,
    Cleanup = Cleanup,
    _running = false,
    _isRespawning = false,
    _isMoving = false,
    _converting = false,
    _activeTween = nil :: Tween?,
    _moveGeneration = 0,
    _lastDigTime = 0,
    _lastWanderTime = 0,
    _lastHiveToggle = 0,
    _lastPollenSample = 0,
    _lastPollenTime = 0,
    _startTime = 0,
    _startHoney = 0,
    _defaultWalkSpeed = nil :: number?,
    _noclipParts = {} :: { [BasePart]: boolean },
    _safeZoneCache = {} :: { [BasePart]: boolean },
    _safeZonesApplied = nil :: boolean?,
    _flyAttachment = nil :: Attachment?,
    _flyVelocity = nil :: LinearVelocity?,
    _flyOrientation = nil :: AlignOrientation?,
    _trackedSpikes = {} :: { [Instance]: Vector3 },
    _lingeringSpikes = {} :: { { pos: Vector3, expireAt: number } },
    _collectedTokens = {} :: { [Instance]: number },
    _lastBloomCount = 0,
    _bloomPoppedUntil = 0,
    _activeCombatMob = nil :: { keyword: string, pos: Vector3, at: number }?,
    _bossLoot = nil :: { pos: Vector3, radius: number, killedAt: number?, untilAt: number, prioTokenLink: boolean, noTokenLink: boolean, ignoreTreats: boolean? }?,
    _questField = nil :: string?,
    _questCacheAt = nil :: number?,
    _lastPlanterStepAt = nil :: number?,
    _degradedFields = {} :: { [string]: number },
    _questStats = nil :: any,
    _questRefreshing = false,
    _questRefreshGen = 0,
    _questClaimAt = 0,
    _cachedBeeCount = nil :: number?,
    _cachedBeeCountAt = nil :: number?,
    _toyLastFired = {} :: { [string]: number },
    _lastBoosterAt = nil :: number?,
    _lastActiveSproutField = nil :: string?,
    _lastActiveSproutAt = 0,
    _sproutLootField = nil :: string?,
    _sproutLootUntil = 0,
    _lastMondoSeenAt = 0,
    _mondoLootUntil = 0,
    _lastMobJumpAt = 0,
    _lastAntiLagHeavyAt = 0,
    _lastEquipAt = 0,
    _spawnerVisitedAt = {} :: { [Instance]: number },
    _preciseVisited = {} :: { [string]: number },
    _preciseLastPos = nil :: Vector3?,
    _maskRetryAt = 0,
    _maskEquippedAt = {} :: { [string]: number },
    _puffTargetPos = nil :: Vector3?,
    _puffTargetAt = 0,
    _lastPortalAt = 0,
    _lastGiftedBasicAt = 0,
    _lastStickerAt = 0,
    _mmKnownCards = {} :: { [Instance]: string },
    _lastMMCheckAt = 0,
    _lastMMClickAt = 0,
    _lastMMActiveAt = 0,
    _mmActiveBoard = nil :: Instance?,
    _planterRecords = {} :: { [number]: { id: number, owner: any, pos: Vector3, name: string, field: string } },
    _statusText = "Idle",
    _onStatusLog = nil :: ((string) -> ())?,
}

function Engine:SetActionStatus(msg: string)
    if self._statusText == msg then
        return
    end
    self._statusText = msg
    if self._onStatusLog then
        pcall(self._onStatusLog, msg)
    end
end

function Engine:SetState(newState: { [string]: any })
    State = newState
    self.State = newState
end

-- Character & CoreStats Helpers
local function getCharacter(): Model?
    return LocalPlayer and LocalPlayer.Character or nil
end

local function getHumanoid(char: Model?): Humanoid?
    local character = char or getCharacter()
    if not character then
        return nil
    end
    local hum = character:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health > 0 then
        return hum
    end
    return nil
end

local function getRootPart(char: Model?): BasePart?
    local character = char or getCharacter()
    if not character then
        return nil
    end
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if hrp and hrp:IsA("BasePart") then
        return hrp
    end
    return nil
end

local function getInstancePosition(obj: Instance): Vector3?
    if obj:IsA("BasePart") then
        return obj.Position
    elseif obj:IsA("Model") then
        if obj.PrimaryPart then
            return obj.PrimaryPart.Position
        end
        local part = obj:FindFirstChildWhichIsA("BasePart", true)
        if part then
            return part.Position
        end
    end
    return nil
end

local function getMaxPollen(): number
    local char = getCharacter()
    local lbl = char and char:FindFirstChild("ProgressLabel", true)
    if lbl then
        local txt = tostring((lbl :: any).Text or "")
        local capMatch = string.match(txt, "([%d,]+)%s*$")
        if capMatch then
            local clean = string.gsub(capMatch, ",", "")
            local parsed = tonumber(clean)
            if parsed and parsed > 0 then
                return parsed
            end
        end
    end
    local coreStats = LocalPlayer and LocalPlayer:FindFirstChild("CoreStats")
    local capacityVal = coreStats and coreStats:FindFirstChild("Capacity")
    if capacityVal and (capacityVal:IsA("NumberValue") or capacityVal:IsA("IntValue")) then
        return capacityVal.Value
    end
    return 0
end

local function getCoreStats(): (number, number, number)
    local coreStats = LocalPlayer and LocalPlayer:FindFirstChild("CoreStats")
    if not coreStats then
        return 0, 0, 0
    end

    local pollenVal = coreStats:FindFirstChild("Pollen")
    local honeyVal = coreStats:FindFirstChild("Honey")

    local pollen = if pollenVal and (pollenVal:IsA("NumberValue") or pollenVal:IsA("IntValue")) then pollenVal.Value else 0
    local capacity = getMaxPollen()
    local honey = if honeyVal and (honeyVal:IsA("NumberValue") or honeyVal:IsA("IntValue")) then honeyVal.Value else 0

    return pollen, capacity, honey
end

-- Live Stats Helper
local function updateHoneyTracker()
    local _, _, currentHoney = getCoreStats()
    if Engine._lastHoney == nil then
        if currentHoney > 0 then
            Engine._lastHoney = currentHoney
        end
        return
    end
    if currentHoney > Engine._lastHoney then
        local delta = currentHoney - Engine._lastHoney
        Engine._sessionHoney = (Engine._sessionHoney or 0) + delta
        Engine._hourlyBuckets = Engine._hourlyBuckets or {}
        local hourIdx = math.floor(math.max(0, os.clock() - (Engine._startTime or os.clock())) / 3600) + 1
        Engine._hourlyBuckets[hourIdx] = (Engine._hourlyBuckets[hourIdx] or 0) + delta
    end
    Engine._lastHoney = currentHoney
end

function Engine:GetStats(): { uptimeSeconds: number, sessionHoney: number, honeyPerHour: number, hourlyBuckets: { number } }
    updateHoneyTracker()
    local uptimeSeconds = if self._running and self._startTime > 0 then math.max(0, os.clock() - self._startTime) else 0
    local sessionHoney = self._sessionHoney or 0
    local honeyPerHour = if uptimeSeconds > 0 then (sessionHoney / uptimeSeconds) * 3600 else 0

    return {
        uptimeSeconds = uptimeSeconds,
        sessionHoney = sessionHoney,
        honeyPerHour = honeyPerHour,
        hourlyBuckets = Engine._hourlyBuckets or {},
    }
end

-- Noclip & Velocity Helpers
local function zeroAssemblyVelocity(character: Model)
    for _, descendant in ipairs(character:GetDescendants()) do
        if descendant:IsA("BasePart") then
            descendant.AssemblyLinearVelocity = Vector3.zero
            descendant.AssemblyAngularVelocity = Vector3.zero
        end
    end
end

local function setCharacterNoclip(enabled: boolean)
    local character = getCharacter()
    if enabled then
        if not character then
            return
        end
        for _, descendant in ipairs(character:GetDescendants()) do
            if descendant:IsA("BasePart") then
                if Engine._noclipParts[descendant] == nil then
                    Engine._noclipParts[descendant] = descendant.CanCollide
                end
                descendant.CanCollide = false
            end
        end
    else
        for part, originalCanCollide in pairs(Engine._noclipParts) do
            if part and part.Parent then
                part.CanCollide = originalCanCollide
            end
        end
        table.clear(Engine._noclipParts)
    end
end

function Engine:CancelMovement()
    self._moveGeneration += 1
    self._isMoving = false

    if self._activeTween then
        pcall(function()
            self._activeTween:Cancel()
            self._activeTween:Destroy()
        end)
        self._activeTween = nil
    end

    setCharacterNoclip(false)

    local char = getCharacter()
    local hum = getHumanoid(char)
    local hrp = getRootPart(char)
    if hum and hrp then
        hum:MoveTo(hrp.Position)
    end
end

-- Dynamic Field Resolution
local function getFieldData(fieldName: string): (CFrame, Vector3)
    local flowerZones = Workspace:FindFirstChild("FlowerZones")
    if flowerZones then
        local zone = flowerZones:FindFirstChild(fieldName)
        if zone and zone:IsA("BasePart") then
            return zone.CFrame * CFrame.new(0, 3.5, 0), zone.Size
        end
    end

    local fallback = FIELD_FALLBACKS[fieldName] or FIELD_FALLBACKS["Sunflower Field"]
    return fallback * CFrame.new(0, 3.5, 0), Vector3.new(DEFAULT_FIELD_RADIUS * 2, 4, DEFAULT_FIELD_RADIUS * 2)
end

-- Movement Helper (Tween | Walk)
function Engine:MoveTo(targetCFrame: CFrame, forceMode: string?, targetInst: Instance?): boolean
    local char = getCharacter()
    local hum = getHumanoid(char)
    local hrp = getRootPart(char)
    if not char or not hum or not hrp then
        self._isMoving = false
        return false
    end

    self:CancelMovement()
    local myGen = self._moveGeneration
    self._isMoving = true

    local mode = forceMode or State.MovementMode or "Tween"
    local completed = false

    if mode == "Walk" then
        self._fastTweenBoost = false
        setCharacterNoclip(false)
        local reached = false
        local waitDone = false

        local conn = hum.MoveToFinished:Connect(function(didReach: boolean)
            if didReach then
                reached = true
                waitDone = true
            end
        end)

        -- Use PathfindingService for longer inter-field walks (> 35 studs); keep direct MoveTo inside fields
        local directDist = (hrp.Position - targetCFrame.Position).Magnitude
        local waypoints: { Vector3 }? = nil
        local waypointJumps: { boolean }? = nil
        if directDist > 35 and not targetInst then
            local PathfindingService = game:GetService("PathfindingService")
            local okPath, path = pcall(function()
                local p = PathfindingService:CreatePath({
                    AgentRadius = 2.5,
                    AgentHeight = 5,
                    AgentCanJump = true,
                    WaypointSpacing = 10,
                })
                p:ComputeAsync(hrp.Position, targetCFrame.Position)
                return p
            end)
            if okPath and path and path.Status == Enum.PathStatus.Success then
                local wps = path:GetWaypoints()
                if #wps >= 2 then
                    waypoints = {}
                    waypointJumps = {}
                    for i = 2, #wps do
                        table.insert(waypoints, wps[i].Position)
                        table.insert(waypointJumps, wps[i].Action == Enum.PathWaypointAction.Jump)
                    end
                end
            end
        end

        local wpIdx = 1
        local activeTarget = if waypoints and waypoints[1] then waypoints[1] else targetCFrame.Position
        if waypoints and waypointJumps and waypointJumps[1] then
            hum.Jump = true
        end
        hum:MoveTo(activeTarget)

        local startTime = os.clock()
        local lastMoveIssue = startTime
        local lastPos = hrp.Position
        local lastProgressTime = startTime
        local maxDuration = math.max(2.5, directDist / math.max(hum.WalkSpeed, 16) + (if waypoints then 6 else 2))

        while self._running and not self._isRespawning and self._moveGeneration == myGen and not waitDone do
            if not getHumanoid(char) or not getRootPart(char) then
                break
            end
            if targetInst and (not targetInst.Parent or (targetInst:IsA("BasePart") and targetInst.Transparency >= 0.8 and not State.HideTokens)) then
                self._collectedTokens[targetInst] = os.clock() + 2.5
                reached = true
                break
            end
            local now = os.clock()
            if now - startTime > maxDuration then
                break
            end
            if waypoints and wpIdx < #waypoints then
                local wpDist = Vector3.new(hrp.Position.X - activeTarget.X, 0, hrp.Position.Z - activeTarget.Z).Magnitude
                if wpDist <= 5.5 then
                    wpIdx += 1
                    activeTarget = waypoints[wpIdx]
                    if waypointJumps and waypointJumps[wpIdx] then
                        hum.Jump = true
                    end
                    hum:MoveTo(activeTarget)
                    lastMoveIssue = now
                end
            end
            if now - lastMoveIssue >= 0.25 then
                lastMoveIssue = now
                hum:MoveTo(activeTarget)
            end
            if State.UseJumpShortcuts then
                if (hrp.Position - lastPos).Magnitude > 1.5 then
                    lastPos = hrp.Position
                    lastProgressTime = now
                elseif now - lastProgressTime > 0.6 then
                    hum.Jump = true
                    lastProgressTime = now
                end
            end
            local flatDist = Vector3.new(hrp.Position.X - targetCFrame.Position.X, 0, hrp.Position.Z - targetCFrame.Position.Z).Magnitude
            if flatDist <= 3.5 and math.abs(hrp.Position.Y - targetCFrame.Position.Y) <= 10 then
                if targetInst then
                    self._collectedTokens[targetInst] = now + 2.5
                end
                reached = true
                break
            end
            RunService.Heartbeat:Wait()
        end

        if conn.Connected then
            conn:Disconnect()
        end
        completed = reached
    else
        local speed = math.max(tonumber(State.TweenSpeed) or 65, 1)
        if self._fastTweenBoost then
            speed = math.max(speed * 1.8, 130)
            self._fastTweenBoost = false
        end
        local distance = (hrp.Position - targetCFrame.Position).Magnitude

        if distance <= 1.5 then
            hrp.CFrame = CFrame.new(targetCFrame.Position) * hrp.CFrame.Rotation
            zeroAssemblyVelocity(char)
            completed = true
        else
            local duration = distance / speed
            local goalCFrame = CFrame.new(targetCFrame.Position) * hrp.CFrame.Rotation
            local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
            local tween = TweenService:Create(hrp, tweenInfo, { CFrame = goalCFrame })
            self._activeTween = tween

            local tweenFinished = false
            local finishedConn = tween.Completed:Connect(function(playbackState)
                tweenFinished = true
                if playbackState == Enum.PlaybackState.Completed then
                    completed = true
                end
            end)

            setCharacterNoclip(true)
            zeroAssemblyVelocity(char)
            tween:Play()

            while self._running and not self._isRespawning and self._moveGeneration == myGen and not tweenFinished do
                if not getHumanoid(char) or not getRootPart(char) then
                    break
                end
                setCharacterNoclip(true)
                zeroAssemblyVelocity(char)
                RunService.Heartbeat:Wait()
            end

            if finishedConn.Connected then
                finishedConn:Disconnect()
            end

            if self._activeTween == tween then
                pcall(function()
                    tween:Cancel()
                    tween:Destroy()
                end)
                self._activeTween = nil
            end

            if self._moveGeneration == myGen then
                if char.Parent then
                    zeroAssemblyVelocity(char)
                end
                setCharacterNoclip(false)
            end
        end
    end

    if self._moveGeneration == myGen then
        self._isMoving = false
    end

    return completed
end

-- Hive Discovery & Auto-Convert Helpers
local function findPlayerHive(): (Instance?, Instance?, CFrame?)
    local hivePlatforms = Workspace:FindFirstChild("HivePlatforms")
    if not hivePlatforms then
        return nil, nil, nil
    end

    for _, platform in ipairs(hivePlatforms:GetChildren()) do
        local playerRef = platform:FindFirstChild("PlayerRef")
        if playerRef and playerRef:IsA("ObjectValue") and playerRef.Value == LocalPlayer then
            local hiveObj = platform:FindFirstChild("Hive")
            local hive: Instance? = if hiveObj and hiveObj:IsA("ObjectValue") then hiveObj.Value else hiveObj
            local spawnPos: CFrame? = nil

            if hive then
                local spawnVal = hive:FindFirstChild("SpawnPos")
                if spawnVal then
                    if spawnVal:IsA("CFrameValue") then
                        spawnPos = spawnVal.Value
                    elseif spawnVal:IsA("Vector3Value") then
                        spawnPos = CFrame.new(spawnVal.Value)
                    elseif spawnVal:IsA("BasePart") then
                        spawnPos = spawnVal.CFrame
                    end
                end
            end

            if not spawnPos then
                if platform:IsA("BasePart") then
                    spawnPos = platform.CFrame
                else
                    local pos = getInstancePosition(platform)
                    if pos then
                        spawnPos = CFrame.new(pos)
                    end
                end
            end

            return platform, hive, spawnPos
        end
    end

    return nil, nil, nil
end

local function claimFreeHive()
    if findPlayerHive() then
        return
    end
    local hivePlatforms = Workspace:FindFirstChild("HivePlatforms")
    if not hivePlatforms then
        return
    end
    for _, platform in ipairs(hivePlatforms:GetChildren()) do
        local playerRef = platform:FindFirstChild("PlayerRef")
        if playerRef and playerRef:IsA("ObjectValue") and playerRef.Value == nil then
            local hiveObj = platform:FindFirstChild("Hive")
            local hive: Instance? = if hiveObj and hiveObj:IsA("ObjectValue") then hiveObj.Value else hiveObj
            local hiveId = hive and tonumber(string.match(hive.Name, "%d+")) or tonumber(string.match(platform.Name, "%d+"))
            local pos = getInstancePosition(platform)
            if pos then
                Engine:MoveTo(CFrame.new(pos + Vector3.new(0, 3, 0)))
            end
            local events = ReplicatedStorage:FindFirstChild("Events")
            local claimEvent = events and events:FindFirstChild("ClaimHive")
            if claimEvent and claimEvent:IsA("RemoteEvent") and hiveId then
                pcall(function()
                    claimEvent:FireServer(hiveId)
                end)
            end
            return
        end
    end
end

local function hasActiveHiveBalloon(hivePos: Vector3): boolean
    local balloons = Workspace:FindFirstChild("Balloons")
    if not balloons then
        return false
    end
    local hiveBalloons = balloons:FindFirstChild("HiveBalloons")
    if not hiveBalloons then
        return false
    end

    for _, balloon in ipairs(hiveBalloons:GetChildren()) do
        local pos = getInstancePosition(balloon)
        if pos then
            local flatDist = Vector3.new(pos.X - hivePos.X, 0, pos.Z - hivePos.Z).Magnitude
            if flatDist <= 35 then
                return true
            end
        end
    end

    return false
end

local function fireToggleHoneyMaking()
    local events = ReplicatedStorage:FindFirstChild("Events")
    local cmd = if events then events:FindFirstChild("PlayerHiveCommand") else nil
    if cmd and cmd:IsA("RemoteEvent") then
        pcall(function()
            cmd:FireServer("ToggleHoneyMaking")
        end)
    end
end

-- Particle Classifier & Spike Linger Tracker
type ParticleScanResult = {
    hazards: { { pos: Vector3, radius: number } },
    targets: { { pos: Vector3, priority: number, kind: string } },
    precise: { Vector3 },
    marks: { Vector3 },
    triangulates: { Vector3 },
}

local function updateAndClassifyParticles(center: Vector3, fieldSize: Vector3): ParticleScanResult
    local result: ParticleScanResult = {
        hazards = {},
        targets = {},
        precise = {},
        marks = {},
        triangulates = {},
    }

    local now = os.clock()
    local particles = Workspace:FindFirstChild("Particles")
    local seenSpikes: { [Instance]: boolean } = {}
    local fieldRadius = math.max(fieldSize.X, fieldSize.Z) * 0.5 + 10

    if particles then
        for _, item in ipairs(particles:GetChildren()) do
            local pos = getInstancePosition(item)
            if not pos then
                continue
            end

            local name = item.Name
            local flatDistFromCenter = Vector3.new(pos.X - center.X, 0, pos.Z - center.Z).Magnitude
            local inFieldBounds = flatDistFromCenter <= fieldRadius and math.abs(pos.Y - center.Y) <= 35

            if name == "WarningDisk" and item:IsA("BasePart") then
                local sizeX = item.Size.X
                local brickColorName = item.BrickColor.Name

                if brickColorName == "Royal purple" then
                    if State.FarmMeteorShowers and inFieldBounds then
                        table.insert(result.targets, { pos = pos, priority = 850, kind = "Meteor" })
                    end
                elseif math.abs(sizeX - 10) < 0.5 then
                    -- Vicious spike hazard (track for 2s linger on removal)
                    seenSpikes[item] = true
                    Engine._trackedSpikes[item] = pos
                    if State.AvoidViciousSpikes then
                        table.insert(result.hazards, { pos = pos, radius = VICIOUS_SPIKE_RADIUS })
                    end
                elseif sizeX < 10 then
                    if State.FarmShowers and inFieldBounds then
                        table.insert(result.targets, { pos = pos, priority = 780, kind = "StarShower" })
                    end
                elseif sizeX > 20 and sizeX < 40 then
                    if State.FarmCoconuts and inFieldBounds then
                        table.insert(result.targets, { pos = pos, priority = 760, kind = "Coconut" })
                    end
                end
            elseif name == "Spinner" then
                if State.AvoidWindSpinners then
                    table.insert(result.hazards, { pos = pos, radius = SPINNER_AVOID_RADIUS })
                end
            elseif name == "Gust" or name == "TornadoInstance" then
                if State.AvoidWindSpinners then
                    table.insert(result.hazards, { pos = pos, radius = WIND_AVOID_RADIUS })
                end
            elseif name == "Crosshair" and inFieldBounds then
                if State.FarmPrecise or State.StandInPrecise then
                    -- collected separately so the farm step can sweep every mark
                    table.insert(result.precise, pos)
                end
            elseif name == "AreaRing" and inFieldBounds then
                table.insert(result.marks, pos)
                if State.FarmMarks then
                    table.insert(result.targets, { pos = pos, priority = 620, kind = "Mark" })
                end
            elseif name == "Bubble" and inFieldBounds then
                if State.FarmBubbles then
                    table.insert(result.targets, { pos = pos, priority = 650, kind = "Bubble" })
                end
            elseif name == "DustBunnyInstance" and inFieldBounds then
                if State.FarmFuzzBombs then
                    table.insert(result.targets, { pos = pos, priority = 640, kind = "FuzzBomb" })
                end
            elseif (name == "Fire" or name == "Flame") and inFieldBounds then
                if State.FarmFires or State.RefreshFlames then
                    table.insert(result.targets, { pos = pos, priority = 635, kind = "Fire" })
                end
            elseif string.find(string.lower(name), "petal", 1, true) and inFieldBounds then
                if State.FarmPetals and not (Engine._collectedTokens[item] and now < Engine._collectedTokens[item]) then
                    local petalPrio = if now < (Engine._bloomPoppedUntil or 0) then 1400 else 980
                    table.insert(result.targets, { pos = pos, priority = petalPrio, kind = "Petal", inst = item })
                end
            elseif string.find(string.lower(name), "bloom", 1, true) and inFieldBounds then
                if State.FarmBlooms then
                    table.insert(result.targets, { pos = pos, priority = 1150, kind = "Bloom" })
                end
            elseif string.find(string.lower(name), "leaf", 1, true) and inFieldBounds then
                if State.FarmLeaves then
                    table.insert(result.targets, { pos = pos, priority = 645, kind = "Leaf" })
                end
            elseif string.find(name, "Cloud", 1, true) and inFieldBounds then
                if State.FarmUnderClouds then
                    table.insert(result.targets, { pos = pos, priority = 590, kind = "Cloud" })
                end
            elseif (name == "Triangle" or string.find(name, "Triangulate", 1, true)) and inFieldBounds then
                if State.FarmTriangulate then
                    table.insert(result.triangulates, pos)
                    table.insert(result.targets, { pos = pos, priority = 660, kind = "Triangulate" })
                end
            elseif (string.find(string.lower(name), "puppy", 1, true) or string.find(string.lower(name), "tennis", 1, true)
                or string.find(string.lower(name), "reindeer", 1, true)
                or (string.find(string.lower(name), "ball", 1, true) and not string.find(string.lower(name), "balloon", 1, true))) and inFieldBounds then
                if State.FarmPuppyBall then
                    table.insert(result.targets, { pos = pos, priority = 920, kind = "PuppyBall" })
                end
            end
        end
    end

    -- Puppy/Reindeer/Tennis balls also spawn as direct Workspace children in BSS
    if State.FarmPuppyBall then
        for _, child in ipairs(Workspace:GetChildren()) do
            local lname = string.lower(child.Name)
            if (string.find(lname, "reindeerball", 1, true) or string.find(lname, "tennisball", 1, true) or string.find(lname, "puppyball", 1, true)) then
                local pos = getInstancePosition(child)
                if pos then
                    local flatDistFromCenter = Vector3.new(pos.X - center.X, 0, pos.Z - center.Z).Magnitude
                    if flatDistFromCenter <= fieldRadius and math.abs(pos.Y - center.Y) <= 35 then
                        table.insert(result.targets, { pos = pos, priority = 920, kind = "PuppyBall" })
                    end
                end
            end
        end
    end

    -- Detect removed Vicious spikes -> add 2s linger zone
    for spikeInst, lastPos in pairs(Engine._trackedSpikes) do
        if not seenSpikes[spikeInst] or not spikeInst.Parent then
            Engine._trackedSpikes[spikeInst] = nil
            table.insert(Engine._lingeringSpikes, {
                pos = lastPos,
                expireAt = now + VICIOUS_SPIKE_LINGER,
            })
        end
    end

    -- Prune expired linger spikes and register active ones as hazards
    for i = #Engine._lingeringSpikes, 1, -1 do
        local entry = Engine._lingeringSpikes[i]
        if now >= entry.expireAt then
            table.remove(Engine._lingeringSpikes, i)
        elseif State.AvoidViciousSpikes then
            table.insert(result.hazards, { pos = entry.pos, radius = VICIOUS_SPIKE_RADIUS })
        end
    end

    -- Boss body hazards: sprouts/puffs/vicious/windy keep clear unless we are training/killing them
    local monsters = Workspace:FindFirstChild("Monsters")
    if monsters then
        for _, mob in ipairs(monsters:GetChildren()) do
            local mobPos = getInstancePosition(mob)
            local mobHum = mob:FindFirstChildOfClass("Humanoid")
            if mobPos and (not mobHum or mobHum.Health > 0) then
                local lowerName = string.lower(mob.Name)
                if string.find(lowerName, "stump snail", 1, true) and not State.TrainStumpSnail then
                    table.insert(result.hazards, { pos = mobPos, radius = STUMP_SNAIL_AVOID_RADIUS })
                elseif string.find(lowerName, "mondo chick", 1, true) and not State.KillMondo then
                    table.insert(result.hazards, { pos = mobPos, radius = MONDO_CHICK_AVOID_RADIUS })
                end
            end
        end
    end

    -- Scan PoppablePlants (Blooms) in Workspace.Happenings.PoppablePlants
    if State.FarmBlooms or State.FarmPetals then
        local halfX, halfZ = fieldSize.X * 0.5, fieldSize.Z * 0.5
        local happenings = Workspace:FindFirstChild("Happenings")
        local poppable = happenings and happenings:FindFirstChild("PoppablePlants")
        local bloomCount = 0
        if poppable and State.FarmBlooms then
            for _, plant in ipairs(poppable:GetChildren()) do
                local pos = getInstancePosition(plant)
                if pos then
                    local inField = math.abs(pos.X - center.X) <= halfX
                        and math.abs(pos.Z - center.Z) <= halfZ
                        and math.abs(pos.Y - center.Y) <= 24
                    if inField then
                        bloomCount += 1
                        table.insert(result.targets, { pos = pos, priority = 1150, kind = "Bloom" })
                    end
                end
            end
        end
        if bloomCount < (Engine._lastBloomCount or 0) then
            Engine._bloomPoppedUntil = now + 10
        end
        Engine._lastBloomCount = bloomCount
    end

    return result
end

local function isPositionNearHazard(position: Vector3, hazards: { { pos: Vector3, radius: number } }): boolean
    for _, hazard in ipairs(hazards) do
        local flatDist = Vector3.new(position.X - hazard.pos.X, 0, position.Z - hazard.pos.Z).Magnitude
        if flatDist <= hazard.radius then
            return true
        end
    end
    return false
end

-- Token Collector Scanner
local function isInSelectedList(list: any, item: string): boolean
    if type(list) ~= "table" or #list == 0 then
        return true
    end
    for _, v in ipairs(list) do
        if v == item then
            return true
        end
    end
    return false
end

local getNearestFieldName: (pos: Vector3) -> string?
local isFieldUnlocked: (fieldName: string) -> boolean

local function getBestToken(
    fieldCenter: Vector3,
    fieldSize: Vector3,
    playerPos: Vector3,
    hazards: { { pos: Vector3, radius: number } },
    sproutLootMode: boolean?,
    lootCfg: { pos: Vector3, radius: number, killedAt: number?, untilAt: number, prioTokenLink: boolean, noTokenLink: boolean, ignoreTreats: boolean? }?
): (BasePart?, number)
    if not State.CollectTokens and not sproutLootMode and not lootCfg then
        return nil, -math.huge
    end

    local collectibles = Workspace:FindFirstChild("Collectibles")
    if not collectibles then
        return nil, -math.huge
    end

    local fieldRadius = math.max(fieldSize.X, fieldSize.Z) * 0.5 + 8
    local bestToken: BasePart? = nil
    local bestScore = -math.huge

    local now = os.clock()
    for _, child in ipairs(collectibles:GetChildren()) do
        if child:IsA("BasePart") and (State.HideTokens or child.Transparency < 0.8) then
            local skipUntil = Engine._collectedTokens[child]
            if skipUntil then
                if now < skipUntil then
                    continue
                else
                    Engine._collectedTokens[child] = nil
                end
            end
            -- Cap on duped token wait/focus: skip a link we already camped for SmileyWait seconds
            if Engine._tokenLinkSkipPart == child and (Engine._tokenLinkSkipUntil or 0) > os.clock() then
                continue
            end
            local tokenPos = child.Position
            local distFromPlayer = (tokenPos - playerPos).Magnitude
            local distFromField = Vector3.new(tokenPos.X - fieldCenter.X, 0, tokenPos.Z - fieldCenter.Z).Magnitude

            local inField = distFromField <= fieldRadius and math.abs(tokenPos.Y - fieldCenter.Y) <= 24
            local isNearby = distFromPlayer <= NEARBY_TOKEN_RADIUS

            local isSticker = child:FindFirstChild("Spots") ~= nil
            local tokenLabel = tostring(child:GetAttribute("TokenName") or child:GetAttribute("Name") or "")
            local isSelectedRare = false
            if State.FastTweenToRares and type(State.RaresList) == "table" and #State.RaresList > 0 then
                if (isSticker and isInSelectedList(State.RaresList, "Sticker")) or (tokenLabel ~= "" and isInSelectedList(State.RaresList, tokenLabel)) then
                    local rareField = getNearestFieldName(tokenPos)
                    if not rareField or isFieldUnlocked(rareField) then
                        isSelectedRare = true
                    end
                end
            end

            if inField or isNearby or isSelectedRare then
                if isSticker and not State.CollectStickers and not isSelectedRare then
                    continue
                end

                if not isPositionNearHazard(tokenPos, hazards) then
                    local frontDecal = child:FindFirstChild("FrontDecal")
                    local texture = if frontDecal and frontDecal:IsA("Decal") then frontDecal.Texture else ""
                    local texId = extractAssetId(texture)
                    local isHoney = (texId == HONEY_TOKEN_ID or texture == HONEY_TOKEN_TEXTURE)
                    if State.IgnoreHoneyTokens and isHoney and not isSelectedRare then
                        continue
                    end
                    local labelLower = string.lower(tokenLabel)
                    local skipTreats = State.IgnoreTreats or (lootCfg and lootCfg.ignoreTreats == true)
                    local isSpecialTreat = string.find(labelLower, "star treat", 1, true) ~= nil
                        or string.find(labelLower, "atomic treat", 1, true) ~= nil
                    local isPlainTreat = (not isSpecialTreat) and (
                        texId == TREAT_TOKEN_ID
                        or texture == "rbxassetid://1472256444"
                        or labelLower == "treat"
                        or string.find(string.lower(child.Name), "treat", 1, true) ~= nil
                    )
                    if skipTreats and isPlainTreat and not isSelectedRare then
                        continue
                    end
                    local isTokenLink = (texId == TOKEN_LINK_ID or texture == TOKEN_LINK_TEXTURE)
                    local isBeeAbility = (child.BrickColor.Name == "Pastel blue-green") and not isSticker and not isTokenLink
                    local isResourceDrop = not isBeeAbility and not isHoney and not isTokenLink

                    local score = 600 - distFromPlayer * 3
                    if isSelectedRare then
                        score += 5000
                    end
                    if lootCfg then
                        if lootCfg.prioTokenLink and isTokenLink then
                            score += 2500
                        elseif not lootCfg.noTokenLink and isTokenLink and State.PrioritizeTokenLinks then
                            score += 2200
                        end
                        if isResourceDrop or isSticker then
                            score += 2200
                        elseif isBeeAbility then
                            score -= 200
                        end
                    elseif sproutLootMode then
                        if isResourceDrop or isSticker then
                            score += 1800
                        elseif isTokenLink then
                            score += 1200
                        elseif isBeeAbility then
                            score -= 350
                        end
                    end
                    if isSticker and State.CollectStickers then
                        score += 500
                    end
                    if not lootCfg and isTokenLink and State.PrioritizeTokenLinks then
                        score += 2200
                    end
                    if tokenLabel ~= "" then
                        local priorityBoost = PRIORITY_TOKEN_BOOSTS[tokenLabel]
                        if priorityBoost and State.PrioritizeTokens ~= false then
                            score += priorityBoost
                        end
                        if isInSelectedList(State.PriorityTokens, tokenLabel) and type(State.PriorityTokens) == "table" and #State.PriorityTokens > 0 then
                            score += 650
                        end
                        if State.FastTweenToRares and isInSelectedList(State.RaresList, tokenLabel) and type(State.RaresList) == "table" and #State.RaresList > 0 then
                            score += 1200
                        end
                    end

                    if score > bestScore then
                        bestScore = score
                        bestToken = child
                    end
                end
            end
        end
    end

    return bestToken, bestScore
end

-- World Objectives: Sprouts, Hidden Stickers, Monsters
getNearestFieldName = function(pos: Vector3): string?
    local nearestField: string? = nil
    local nearestDist = math.huge
    for fieldName, cf in pairs(FIELD_FALLBACKS) do
        local d = (cf.Position - pos).Magnitude
        if d < nearestDist then
            nearestDist = d
            nearestField = fieldName
        end
    end
    return nearestField
end

local SPROUT_RARITY_RANK: { [string]: number } = {
    Basic = 1,
    Rare = 2,
    Moon = 3,
    Epic = 4,
    Gummy = 5,
    Festive = 6,
    Legendary = 7,
    Debug = 8,
    Supreme = 9,
}

local function getPlayerBeeCount(): number
    local now = os.clock()
    if Engine._cachedBeeCount and Engine._cachedBeeCount > 0 and Engine._cachedBeeCountAt and (now - Engine._cachedBeeCountAt) < 10 then
        return Engine._cachedBeeCount
    end
    local statsLoadedZero = false
    if type(Engine._questStats) == "table" and type(Engine._questStats.UnlockedCells) == "number" then
        if Engine._questStats.UnlockedCells > 0 then
            Engine._cachedBeeCount = Engine._questStats.UnlockedCells
            Engine._cachedBeeCountAt = now
            return Engine._questStats.UnlockedCells
        end
        statsLoadedZero = true
    end
    local honeycombs = Workspace:FindFirstChild("Honeycombs")
    if honeycombs and LocalPlayer then
        for _, hive in ipairs(honeycombs:GetChildren()) do
            local owner = hive:FindFirstChild("Owner")
            if owner and owner:IsA("ObjectValue") and owner.Value == LocalPlayer then
                local cells = hive:FindFirstChild("Cells")
                if cells then
                    local count = 0
                    for _, cell in ipairs(cells:GetChildren()) do
                        local cellType = cell:FindFirstChild("CellType")
                        if cellType and cellType:IsA("StringValue") and cellType.Value ~= "" and cellType.Value ~= "Empty" then
                            count += 1
                        end
                    end
                    if count > 0 then
                        Engine._cachedBeeCount = count
                        Engine._cachedBeeCountAt = now
                        return count
                    end
                    return Engine._cachedBeeCount or 0
                end
            end
        end
    end
    if statsLoadedZero then
        return Engine._cachedBeeCount or 0
    end
    return Engine._cachedBeeCount or 50
end

isFieldUnlocked = function(fieldName: string): boolean
    local req = FIELD_BEE_REQ[fieldName] or 0
    if req <= 0 then
        return true
    end
    return getPlayerBeeCount() >= req
end

-- Smart Auto Quest: resolve the field named by the active quest description
local QUEST_REFRESH_INTERVAL = 8

-- Longest names first so "Blue Flower Field" wins over a shorter partial match
local QUEST_FIELD_ORDER: { string } = (function(): { string }
    local list: { string } = {}
    for fieldName in pairs(FIELD_FALLBACKS) do
        table.insert(list, fieldName)
    end
    table.sort(list, function(a: string, b: string): boolean
        return #a > #b
    end)
    return list
end)()

-- Bounded recursive harvest of quest strings (descriptions + task keys)
local function collectQuestTexts(value: any, out: { string }, depth: number)
    if depth > 6 or #out >= 64 then
        return
    end
    local kind = typeof(value)
    if kind == "string" then
        table.insert(out, value)
    elseif kind == "table" then
        for key, nested in pairs(value) do
            if typeof(key) == "string" then
                table.insert(out, key)
            end
            collectQuestTexts(nested, out, depth + 1)
        end
    end
end

local function pickQuestField(): string?
    local stats = Engine._questStats
    if type(stats) ~= "table" then
        return nil
    end
    local quests = (stats :: any).Quests
    if type(quests) ~= "table" then
        return nil
    end
    local texts: { string } = {}
    collectQuestTexts(quests, texts, 0)
    if #texts == 0 then
        return nil
    end
    local joined = string.lower(table.concat(texts, " | "))
    for _, fieldName in ipairs(QUEST_FIELD_ORDER) do
        if string.find(joined, string.lower(fieldName), 1, true) and isFieldUnlocked(fieldName) then
            return fieldName
        end
    end
    return nil
end

-- Non-blocking: the InvokeServer refresh runs in its own thread, never in Heartbeat
local function getQuestTargetField(): string?
    local now = os.clock()
    if (not Engine._questCacheAt or (now - Engine._questCacheAt) >= QUEST_REFRESH_INTERVAL) and not Engine._questRefreshing then
        Engine._questCacheAt = now
        Engine._questRefreshing = true
        Engine._questRefreshGen = (Engine._questRefreshGen or 0) + 1
        local gen = Engine._questRefreshGen
        task.delay(6, function()
            if Engine._questRefreshGen == gen and Engine._questRefreshing then
                Engine._questRefreshing = false
            end
        end)
        task.spawn(function()
            local events = ReplicatedStorage:FindFirstChild("Events")
            local retrieve = events and events:FindFirstChild("RetrievePlayerStats")
            local fetchedStats: any = nil
            if retrieve and retrieve:IsA("RemoteFunction") then
                local ok, stats = pcall(function()
                    return retrieve:InvokeServer()
                end)
                if ok and type(stats) == "table" then
                    fetchedStats = stats
                end
            end
            if Engine._questRefreshGen ~= gen then
                return
            end
            if fetchedStats then
                Engine._questStats = fetchedStats
            end
            Engine._questField = pickQuestField()
            Engine._questRefreshing = false
        end)
    end
    return Engine._questField
end

local function getSproutRarity(sprout: Instance): string
    local attr = sprout:GetAttribute("SproutType") or sprout:GetAttribute("Rarity")
    local text = tostring(attr or sprout.Name)
    for _, desc in ipairs(sprout:GetDescendants()) do
        if desc:IsA("TextLabel") and desc.Text ~= "" then
            text ..= " " .. desc.Text
        end
    end
    local lower = string.lower(text)
    if string.find(lower, "supreme", 1, true) then return "Supreme" end
    if string.find(lower, "debug", 1, true) then return "Debug" end
    if string.find(lower, "legendary", 1, true) then return "Legendary" end
    if string.find(lower, "festive", 1, true) then return "Festive" end
    if string.find(lower, "gummy", 1, true) then return "Gummy" end
    if string.find(lower, "epic", 1, true) then return "Epic" end
    if string.find(lower, "moon", 1, true) then return "Moon" end
    if string.find(lower, "rare", 1, true) then return "Rare" end
    return "Basic"
end

local function isSproutRarityAllowed(rarity: string): boolean
    local list = State.SproutRarity
    if type(list) ~= "table" or #list == 0 then
        return true
    end
    local rank = SPROUT_RARITY_RANK[rarity] or 1
    for _, v in ipairs(list) do
        if v == rarity then
            return true
        elseif v == "Epic+" and rank >= (SPROUT_RARITY_RANK.Epic or 4) then
            return true
        end
    end
    return false
end

local function getActiveSproutInfo(): (Vector3?, string?)
    if not State.FarmSprouts then
        return nil, nil
    end
    local sprouts = Workspace:FindFirstChild("Sprouts")
    if not sprouts then
        return nil, nil
    end

    local bestPos: Vector3? = nil
    local bestField: string? = nil
    local bestRank = -1

    for _, sprout in ipairs(sprouts:GetChildren()) do
        local pos = getInstancePosition(sprout)
        if pos then
            local fieldName = getNearestFieldName(pos)
            local allowed = not fieldName or (isFieldUnlocked(fieldName) and isInSelectedList(State.SproutAllowedFields, fieldName))
            if allowed then
                local rarity = getSproutRarity(sprout)
                if isSproutRarityAllowed(rarity) then
                    local rank = SPROUT_RARITY_RANK[rarity] or 1
                    if rank > bestRank then
                        bestRank = rank
                        bestPos = pos
                        bestField = fieldName
                    end
                end
            end
        end
    end
    return bestPos, bestField
end

local function getActiveSproutPosition(): Vector3?
    local pos = getActiveSproutInfo()
    return pos
end

local PUFF_RARITY_RANK = { Common = 1, Rare = 2, Epic = 3, Legendary = 4, Mythic = 5 }

local function getActivePuffshroomPosition(): Vector3?
    if not State.FarmPuffshrooms then
        return nil
    end
    local happenings = Workspace:FindFirstChild("Happenings")
    local folder = (happenings and happenings:FindFirstChild("Puffshrooms")) or Workspace:FindFirstChild("Puffshrooms")
    if not folder then
        return nil
    end

    local minLevel = tonumber(State.PuffMinLevel) or 1
    local maxLevel = tonumber(State.PuffMaxLevel) or 30
    local minRank = PUFF_RARITY_RANK[tostring(State.PuffMinRarity or "Common")] or 1

    -- small throttle: keep the current pick briefly so priority fields do not thrash
    local now = os.clock()
    if Engine._puffTargetPos and (now - (Engine._puffTargetAt or 0)) < PUFF_PRIORITY_THROTTLE then
        return Engine._puffTargetPos
    end

    local bestPos: Vector3? = nil
    local bestScore = -math.huge

    for _, puff in ipairs(folder:GetChildren()) do
        local pos = getInstancePosition(puff)
        if pos then
            local nameLower = string.lower(puff.Name)
            local level = tonumber(string.match(puff.Name, "%d+")) or 1
            local okAttr, lvlAttr = pcall(function()
                return puff:GetAttribute("Level")
            end)
            if okAttr and type(lvlAttr) == "number" then
                level = lvlAttr
            end

            local rank = 1
            if string.find(nameLower, "mythic", 1, true) then
                rank = 5
            elseif string.find(nameLower, "legendary", 1, true) then
                rank = 4
            elseif string.find(nameLower, "epic", 1, true) then
                rank = 3
            elseif string.find(nameLower, "rare", 1, true) then
                rank = 2
            end

            local puffField = getNearestFieldName(pos)
            if level >= minLevel and level <= maxLevel and rank >= minRank and (not puffField or isInSelectedList(State.PuffAllowedFields, puffField)) then
                local score = rank * 100 + (State.PuffHighLevelPriority and level * 10 or -level)
                local priorityFields = State.PuffPriorityFields
                if puffField and type(priorityFields) == "table" and #priorityFields > 0 and isInSelectedList(priorityFields, puffField) then
                    score += 500
                end
                if score > bestScore then
                    bestScore = score
                    bestPos = pos
                end
            end
        end
    end
    Engine._puffTargetPos = bestPos
    Engine._puffTargetAt = now
    return bestPos
end

local function getGuidingStarField(): string?
    local particles = Workspace:FindFirstChild("Particles")
    local fieldDecos = Workspace:FindFirstChild("FieldDecos")
    local containers = {}
    if particles then table.insert(containers, particles) end
    if fieldDecos then table.insert(containers, fieldDecos) end

    for _, container in ipairs(containers) do
        for _, child in ipairs(container:GetChildren()) do
            local lower = string.lower(child.Name)
            if string.find(lower, "guiding", 1, true) then
                local pos = getInstancePosition(child)
                if pos then
                    local nearestField: string? = nil
                    local nearestDist = math.huge
                    for fieldName, cf in pairs(FIELD_FALLBACKS) do
                        local d = (cf.Position - pos).Magnitude
                        if d < nearestDist then
                            nearestDist = d
                            nearestField = fieldName
                        end
                    end
                    if nearestField and nearestDist < 120
                        and isInSelectedList(State.GuidingAllowedFields, nearestField)
                        and isInSelectedList(State.GuidingStarAllowedFields, nearestField) then
                        return nearestField
                    end
                end
            end
        end
    end
    return nil
end

local function getFollowPlayerPosition(): Vector3?
    local targetName = State.FollowPlayerName
    if not targetName or targetName == "None" then
        return nil
    end
    local targetPlr = Players:FindFirstChild(targetName)
    if not targetPlr or targetPlr == LocalPlayer then
        return nil
    end
    local char = targetPlr.Character
    local targetHrp = char and char:FindFirstChild("HumanoidRootPart")
    local targetHum = char and char:FindFirstChildOfClass("Humanoid")
    -- Dead/respawning target: hold position instead of chasing a corpse, resumes on respawn
    if targetHum and targetHum.Health <= 0 then
        return nil
    end
    if targetHrp and targetHrp:IsA("BasePart") then
        local fieldName = getNearestFieldName(targetHrp.Position)
        if fieldName and not isInSelectedList(State.FollowAllowedFields, fieldName) then
            return nil
        end
        return targetHrp.Position
    end
    return nil
end

local lastPlantAttempt = 0
local function countFieldSprouts(fieldName: string): number
    local sprouts = Workspace:FindFirstChild("Sprouts")
    if not sprouts then
        return 0
    end
    local n = 0
    for _, sprout in ipairs(sprouts:GetChildren()) do
        local pos = getInstancePosition(sprout)
        if pos and getNearestFieldName(pos) == fieldName then
            n += 1
        end
    end
    return n
end

local function stepAutoPlantSprout()
    if not State.AutoPlantSprouts then
        return
    end
    local amount = tonumber(State.PlantAmount) or 0
    if amount <= 0 then
        return
    end
    local now = os.clock()
    if now - lastPlantAttempt < 5 then
        return
    end

    local hrp = getRootPart()
    local hum = getHumanoid()
    if not hrp or not hum or hum.FloorMaterial == Enum.Material.Air then
        return
    end
    local targetField = State.SelectedField or "Dandelion Field"
    local fieldCF, fieldSize = getFieldData(targetField)
    local flatDist = Vector3.new(hrp.Position.X - fieldCF.Position.X, 0, hrp.Position.Z - fieldCF.Position.Z).Magnitude
    if flatDist > math.max(fieldSize.X, fieldSize.Z) * 0.5 + 5 or math.abs(hrp.Position.Y - fieldCF.Position.Y) > 24 then
        return
    end

    local okTime, clockTime = pcall(function()
        return Lighting.ClockTime
    end)
    local isDay = not okTime or (clockTime >= 6 and clockTime < 18)
    if State.PlantDayOnly and not isDay then
        return
    end
    if State.PlantNightOnly and isDay then
        return
    end

    local beforeCount = countFieldSprouts(targetField)
    if beforeCount > 0 then
        return
    end

    lastPlantAttempt = now
    local events = ReplicatedStorage:FindFirstChild("Events")
    local cmd = events and events:FindFirstChild("PlayerActivesCommand")
    if cmd and cmd:IsA("RemoteEvent") then
        pcall(function()
            cmd:FireServer({ Name = "Magic Bean" })
        end)
        task.delay(0.8, function()
            if countFieldSprouts(targetField) > beforeCount then
                State.PlantAmount = math.max(0, (tonumber(State.PlantAmount) or 1) - 1)
            end
        end)
    end
end

local lastBadgeClaim = 0
local function stepBadges()
    if not State.AutoClaimBadges then
        return
    end
    local now = os.clock()
    if now - lastBadgeClaim < 3 then
        return
    end
    lastBadgeClaim = now
    local events = ReplicatedStorage:FindFirstChild("Events")
    local badgeEvent = events and events:FindFirstChild("BadgeEvent")
    if not badgeEvent or not badgeEvent:IsA("RemoteEvent") then
        return
    end
    local list = type(State.AllowedBadges) == "table" and State.AllowedBadges or {}
    for _, badgeName in ipairs(list) do
        pcall(function()
            badgeEvent:FireServer("Collect", badgeName)
        end)
    end
end

-- Mask Equipping (no shop UI, remote only)
local function getEventsFolder(): Instance?
    return ReplicatedStorage:FindFirstChild("Events")
end

-- Remote calls run in their own thread so a yielding InvokeServer cannot stall Heartbeat
local function callEvent(event: Instance, method: string, ...: any)
    local args = table.pack(...)
    task.spawn(function()
        pcall(function()
            (event :: any)[method](event, table.unpack(args, 1, args.n))
        end)
    end)
end

-- Smart Auto Quest: accept/claim whatever quest remotes the game exposes
local QUEST_CLAIM_INTERVAL = 15
local QUEST_REMOTES = { "CompleteQuest", "GiveQuest" }

local function stepAutoQuest()
    if not State.AutoQuest then
        return
    end
    local now = os.clock()
    if now - (Engine._questClaimAt or 0) < QUEST_CLAIM_INTERVAL then
        return
    end
    Engine._questClaimAt = now

    local events = ReplicatedStorage:FindFirstChild("Events")
    if not events then
        return
    end
    for _, remoteName in ipairs(QUEST_REMOTES) do
        local remote = events:FindFirstChild(remoteName)
        if remote and (remote:IsA("RemoteEvent") or remote:IsA("RemoteFunction")) then
            callEvent(remote, if remote:IsA("RemoteFunction") then "InvokeServer" else "FireServer")
        end
    end
end

local function equipAccessory(accessoryName: string): boolean
    local events = getEventsFolder()
    local packageEvent = events and events:FindFirstChild("ItemPackageEvent")
    if not packageEvent or not packageEvent:IsA("RemoteFunction") then
        return false
    end
    callEvent(packageEvent, "InvokeServer", "Equip", { Category = "Accessory", Type = accessoryName })
    return true
end

local lastMaskAttempt = 0
local function stepAutoMask()
    if not (State.AutoHoneyMask or State.AutoDiamondMask or State.AutoDemonMask) then
        return
    end
    local now = os.clock()
    if now - lastMaskAttempt < MASK_INTERVAL then
        return
    end
    if (Engine._maskRetryAt or 0) > now then
        return
    end
    lastMaskAttempt = now

    local wanted = "Honey Mask"
    if State.AutoDemonMask then
        wanted = "Demon Mask"
    elseif State.AutoDiamondMask then
        wanted = "Diamond Mask"
    end

    local equippedAt = Engine._maskEquippedAt[wanted]
    if equippedAt and (now - equippedAt) < 120 then
        return
    end

    if equipAccessory(wanted) then
        Engine._maskEquippedAt[wanted] = now
        return
    end

    -- keep a mask on while the wanted one is unavailable; retry later
    if wanted ~= "Honey Mask" and equipAccessory("Honey Mask") then
        Engine._maskEquippedAt["Honey Mask"] = now
    end
    Engine._maskRetryAt = now + MASK_RETRY_COOLDOWN
end

-- Gifted Basic Bee hatch loop
local function hasGiftedBasicBee(): boolean
    local honeycombs = Workspace:FindFirstChild("Honeycombs")
    if not honeycombs or not LocalPlayer then
        return false
    end
    for _, hive in ipairs(honeycombs:GetChildren()) do
        local owner = hive:FindFirstChild("Owner")
        if owner and owner:IsA("ObjectValue") and owner.Value == LocalPlayer then
            local cells = hive:FindFirstChild("Cells")
            if cells then
                for _, cell in ipairs(cells:GetChildren()) do
                    local cellType = cell:FindFirstChild("CellType")
                    if cellType and cellType:IsA("StringValue") then
                        local lower = string.lower(cellType.Value)
                        local gifted = cell:GetAttribute("Gifted")
                        if string.find(lower, "basic", 1, true) and (gifted == true or string.find(lower, "gifted", 1, true)) then
                            return true
                        end
                    end
                end
            end
            return false
        end
    end
    return false
end

local function stepAutoGiftedBasic()
    if not State.AutoGiftedBasic then
        return
    end
    local now = os.clock()
    if now - Engine._lastGiftedBasicAt < 10 then
        return
    end
    Engine._lastGiftedBasicAt = now
    if hasGiftedBasicBee() then
        return
    end
    local events = getEventsFolder()
    local eggEvent = events and events:FindFirstChild("EggEvent")
    if not eggEvent then
        return
    end
    if eggEvent:IsA("RemoteFunction") then
        callEvent(eggEvent, "InvokeServer", "Basic Egg", "Royal Jelly")
    elseif eggEvent:IsA("RemoteEvent") then
        callEvent(eggEvent, "FireServer", "Basic Egg", "Royal Jelly")
    end
end

-- Sticker Stacker / sticker cleanup
local function getStickerEvent(): Instance?
    local events = getEventsFolder()
    return events and events:FindFirstChild("StickerEvent")
end

local function fireStickerAction(action: string, ...: any)
    local stickerEvent = getStickerEvent()
    if not stickerEvent then
        return
    end
    if stickerEvent:IsA("RemoteFunction") then
        callEvent(stickerEvent, "InvokeServer", action, ...)
    elseif stickerEvent:IsA("RemoteEvent") then
        callEvent(stickerEvent, "FireServer", action, ...)
    end
end

local function stepStickers()
    if not (State.AutoStickerStacker or State.AutoDeleteStickers) then
        return
    end
    local now = os.clock()
    if now - Engine._lastStickerAt < 6 then
        return
    end
    Engine._lastStickerAt = now

    if State.AutoStickerStacker then
        fireStickerAction("Stack")
    end

    if State.AutoDeleteStickers and LocalPlayer then
        local fired = 0
        for _, child in ipairs(LocalPlayer:GetChildren()) do
            if fired >= 20 then
                break
            end
            if string.find(string.lower(child.Name), "sticker", 1, true) then
                for _, sticker in ipairs(child:GetChildren()) do
                    if fired >= 20 then
                        break
                    end
                    fired += 1
                    fireStickerAction("Delete", sticker.Name)
                end
            end
        end
    end
end

local lastAntiLagSweep = 0
local function stepAntiLag()
    if not (State.AntiLag or State.HideTokens or State.HideParticles or State.HideBees or State.HideFlowers or State.HideMarks or State.HidePreciseTargets or State.HideDupedTokens or State.DestroyBalloons or State.DestroyTextures or State.DestroyDecorations) then
        return
    end
    local now = os.clock()
    if now - lastAntiLagSweep < 1.0 then
        return
    end
    lastAntiLagSweep = now

    if State.HideTokens or State.HideDupedTokens then
        local collectibles = Workspace:FindFirstChild("Collectibles")
        if collectibles then
            for _, item in ipairs(collectibles:GetChildren()) do
                local isDuped = item:GetAttribute("Duped") == true or string.find(string.lower(item.Name), "duped", 1, true) ~= nil
                if State.HideTokens or (State.HideDupedTokens and isDuped) then
                    if item:IsA("BasePart") then
                        pcall(function() item.Transparency = 1 end)
                    end
                    for _, desc in ipairs(item:GetDescendants()) do
                        if desc:IsA("BasePart") or desc:IsA("Decal") then
                            pcall(function() desc.Transparency = 1 end)
                        end
                    end
                end
            end
        end
    end
    if State.HideParticles or State.AntiLag then
        local particles = Workspace:FindFirstChild("Particles")
        if particles then
            for _, item in ipairs(particles:GetDescendants()) do
                if item:IsA("ParticleEmitter") or item:IsA("Trail") or item:IsA("Beam") then
                    pcall(function() item.Enabled = false end)
                end
            end
        end
    end
    if State.HideMarks or State.HidePreciseTargets then
        local particles = Workspace:FindFirstChild("Particles")
        if particles then
            for _, item in ipairs(particles:GetChildren()) do
                if (State.HideMarks and item.Name == "AreaRing") or (State.HidePreciseTargets and item.Name == "Crosshair") then
                    if item:IsA("BasePart") then
                        pcall(function() item.Transparency = 1 end)
                    end
                    for _, desc in ipairs(item:GetDescendants()) do
                        if desc:IsA("BasePart") or desc:IsA("Decal") then
                            pcall(function() desc.Transparency = 1 end)
                        end
                    end
                end
            end
        end
    end
    if State.HideBees then
        local bees = Workspace:FindFirstChild("Bees")
        if bees then
            pcall(function()
                for _, item in ipairs(bees:GetDescendants()) do
                    if item:IsA("BasePart") or item:IsA("Decal") then
                        item.Transparency = 1
                    elseif item:IsA("BillboardGui") then
                        item.Enabled = false
                    elseif item:IsA("ParticleEmitter") or item:IsA("Trail") then
                        item.Enabled = false
                    end
                end
            end)
        end
    end
    if State.HideFlowers then
        local flowers = Workspace:FindFirstChild("Flowers")
        if flowers then
            pcall(function()
                for _, item in ipairs(flowers:GetDescendants()) do
                    if item:IsA("BasePart") or item:IsA("Decal") or item:IsA("Texture") then
                        item.Transparency = 1
                    end
                end
            end)
        end
    end
    if State.DestroyBalloons then
        local balloons = Workspace:FindFirstChild("Balloons")
        if balloons then
            pcall(function()
                for _, folder in ipairs(balloons:GetChildren()) do
                    if folder:IsA("Folder") or folder:IsA("Model") then
                        for _, item in ipairs(folder:GetChildren()) do
                            if not (State.ConvertBalloons and folder.Name == "HiveBalloons") then
                                item:Destroy()
                            end
                        end
                    end
                end
            end)
        end
    end
    if State.DestroyTextures or State.AntiLag then
        local map = Workspace:FindFirstChild("Map")
        if map then
            pcall(function()
                for _, item in ipairs(map:GetDescendants()) do
                    if item:IsA("Texture") or item:IsA("Decal") then
                        item:Destroy()
                    end
                end
            end)
        end
    end
    if State.AntiLag then
        local now = os.clock()
        if now - (Engine._lastAntiLagHeavyAt or 0) >= 3.0 then
            Engine._lastAntiLagHeavyAt = now
            local lighting = game:GetService("Lighting")
            pcall(function()
                lighting.GlobalShadows = false
                lighting.FogEnd = 9e9
                for _, eff in ipairs(lighting:GetChildren()) do
                    if eff:IsA("PostEffect") then
                        (eff :: any).Enabled = false
                    elseif eff:IsA("Atmosphere") then
                        (eff :: any).Density = 0
                    end
                end
            end)
            local terrain = Workspace:FindFirstChildOfClass("Terrain")
            if terrain then
                pcall(function()
                    terrain.WaterWaveSize = 0
                    terrain.WaterWaveSpeed = 0
                    terrain.WaterReflectance = 0
                    terrain.WaterTransparency = 0
                    (terrain :: any).Decoration = false
                end)
            end
            local map = Workspace:FindFirstChild("Map")
            if map then
                pcall(function()
                    for _, item in ipairs(map:GetDescendants()) do
                        if item:IsA("BasePart") then
                            item.CastShadow = false
                            item.Material = Enum.Material.SmoothPlastic
                            item.Reflectance = 0
                        elseif item:IsA("ParticleEmitter") or item:IsA("Trail") or item:IsA("Smoke") or item:IsA("Fire") or item:IsA("Sparkles") then
                            (item :: any).Enabled = false
                        end
                    end
                end)
            end
        end
    end
    if State.DestroyDecorations then
        local decos = Workspace:FindFirstChild("FieldDecos")
        if decos then
            for _, item in ipairs(decos:GetChildren()) do
                pcall(function() item:Destroy() end)
            end
        end
    end
end

local function updateFacing(hrp: BasePart, fieldCenter: Vector3, particleScan: any)
    local targetPos: Vector3? = nil
    if State.FaceCenter then
        targetPos = fieldCenter
    elseif State.FaceBubbles or State.FaceFires or State.FaceBlooms or State.RefreshFlames then
        local wantBubble = State.FaceBubbles == true
        local wantFire = State.FaceFires == true or State.RefreshFlames == true
        local wantBloom = State.FaceBlooms == true
        local bestDist = math.huge
        for _, pTarget in ipairs(particleScan.targets) do
            local kind = pTarget.kind
            local matches = (kind == "Bubble" and wantBubble)
                or (kind == "Fire" and wantFire)
                or (kind == "Bloom" and wantBloom)
            if matches then
                local d = (pTarget.pos - hrp.Position).Magnitude
                if d < bestDist then
                    bestDist = d
                    targetPos = pTarget.pos
                end
            end
        end
    end
    if targetPos then
        local flat = Vector3.new(targetPos.X, hrp.Position.Y, targetPos.Z)
        if (flat - hrp.Position).Magnitude > 1 then
            pcall(function()
                hrp.CFrame = CFrame.lookAt(hrp.Position, flat)
            end)
        end
    end
end

local function getNearestHiddenSticker(playerPos: Vector3, hazards: { { pos: Vector3, radius: number } }): Vector3?
    if not State.CollectHiddenStickers then
        return nil
    end
    local hiddenStickers = Workspace:FindFirstChild("HiddenStickers")
    if not hiddenStickers then
        return nil
    end

    local bestPos: Vector3? = nil
    local bestDist = math.huge

    for _, sticker in ipairs(hiddenStickers:GetChildren()) do
        local pos = getInstancePosition(sticker)
        if pos and not isPositionNearHazard(pos, hazards) then
            local dist = (pos - playerPos).Magnitude
            if dist < bestDist then
                bestDist = dist
                bestPos = pos
            end
        end
    end

    return bestPos
end

local function getMondoTarget(): (CFrame?, boolean)
    local monsters = Workspace:FindFirstChild("Monsters")
    local mondoAlivePos: Vector3? = nil
    if monsters then
        for _, mob in ipairs(monsters:GetChildren()) do
            if string.find(string.lower(mob.Name), "mondo", 1, true) then
                local mobHum = mob:FindFirstChildOfClass("Humanoid")
                if not mobHum or mobHum.Health > 0 then
                    mondoAlivePos = getInstancePosition(mob)
                    break
                end
            end
        end
    end

    local okTime, srvTime = pcall(function()
        return Workspace:GetServerTimeNow()
    end)
    local unixNow = if okTime and type(srvTime) == "number" and srvTime > 0 then math.floor(srvTime) else os.time()

    local now = os.clock()
    if mondoAlivePos then
        Engine._lastMondoSeenAt = now
        if State.KillMondo then
            local secIntoHour = unixNow % 3600
            local killAtSec = (tonumber(State.MondoKillAtMinutes) or 15) * 60
            if secIntoHour <= killAtSec then
                return CFrame.new(mondoAlivePos + Vector3.new(0, 14, 10)), false
            end
        end
    elseif (Engine._lastMondoSeenAt or 0) > 0 and (now - Engine._lastMondoSeenAt) < 3 then
        Engine._lastMondoSeenAt = 0
        local hrp = getRootPart()
        local mtCF = FIELD_FALLBACKS["Mountain Top Field"]
        if State.CollectMondoLoot and (not hrp or (hrp.Position - mtCF.Position).Magnitude <= 220) then
            Engine._mondoLootUntil = now + 15
        end
    end

    if (Engine._mondoLootUntil or 0) > now and State.CollectMondoLoot then
        return FIELD_FALLBACKS["Mountain Top Field"], true
    end

    if State.PrepareMondo then
        local secIntoHour = unixNow % 3600
        local secUntilSpawn = (3600 - secIntoHour) % 3600
        local prepSec = tonumber(State.MondoPrepareSeconds) or 20
        if secUntilSpawn <= prepSec then
            return FIELD_FALLBACKS["Mountain Top Field"], false
        end
    end

    return nil, false
end

local function isSpawnerReady(spawner: Instance): boolean
    for _, desc in ipairs(spawner:GetDescendants()) do
        if desc:IsA("TextLabel") and desc.Visible then
            local bb = desc:FindFirstAncestorWhichIsA("BillboardGui")
            if bb and not bb.Enabled then
                continue
            end
            local txt = desc.Text or ""
            local lower = string.lower(txt)
            if string.match(txt, "%d+:%d+") or string.match(txt, "^%s*%d+s%s*$") or string.find(lower, "respawn", 1, true) or string.find(lower, "cooldown", 1, true) then
                return false
            end
        end
    end
    return true
end

local function getMonsterLevel(mob: Instance): number?
    local okAttr, lvl = pcall(function()
        return mob:GetAttribute("Level") or mob:GetAttribute("Lvl") or mob:GetAttribute("BeeLevel")
    end)
    if okAttr and type(lvl) == "number" then
        return lvl
    end
    local nameLower = string.lower(mob.Name)
    local nameLevel = string.match(nameLower, "lv%.?%s*(%d+)") or string.match(nameLower, "level%s*(%d+)")
    if nameLevel then
        return tonumber(nameLevel)
    end
    for _, desc in ipairs(mob:GetDescendants()) do
        if desc:IsA("TextLabel") and desc.Text ~= "" then
            local found = string.match(string.lower(desc.Text), "lv%.?%s*(%d+)")
            if found then
                return tonumber(found)
            end
        end
    end
    return nil
end

local function isMonsterGifted(mob: Instance): boolean
    local okAttr, gifted = pcall(function()
        return mob:GetAttribute("Gifted")
    end)
    if okAttr and gifted == true then
        return true
    end
    if string.find(string.lower(mob.Name), "gifted", 1, true) then
        return true
    end
    for _, desc in ipairs(mob:GetDescendants()) do
        if desc:IsA("TextLabel") and string.find(string.lower(desc.Text), "gifted", 1, true) then
            return true
        end
    end
    return false
end

type MonsterCheck = {
    enabled: boolean,
    keyword: string,
    spawnerKey: string,
    offset: Vector3,
    minLevel: number?,
    maxLevel: number?,
    giftedOnly: boolean?,
    methodKey: string?,
}

local function isMonsterAllowed(cfg: MonsterCheck, mob: Instance): boolean
    if cfg.minLevel or cfg.maxLevel then
        local level = getMonsterLevel(mob)
        if level then
            if cfg.minLevel and level < cfg.minLevel then
                return false
            end
            if cfg.maxLevel and level > cfg.maxLevel then
                return false
            end
        end
    end
    if cfg.giftedOnly and not isMonsterGifted(mob) then
        return false
    end
    return true
end

local function getKillMethod(cfg: MonsterCheck): string?
    if not cfg.methodKey then
        return nil
    end
    return if tostring(State[cfg.methodKey] or "Walk") == "Tween" then "Tween" else "Walk"
end

local function getTargetMonsterOffset(hrpPos: Vector3?): (CFrame?, string?, boolean)
    local monsters = Workspace:FindFirstChild("Monsters")
    local checks: { MonsterCheck } = {
        {
            enabled = State.KillVicious,
            keyword = "vicious",
            spawnerKey = "",
            offset = Vector3.new(0, 14, 10),
            minLevel = tonumber(State.ViciousMinLevel) or 1,
            maxLevel = tonumber(State.ViciousMaxLevel) or 12,
            giftedOnly = State.GiftedViciousOnly == true,
        },
        {
            enabled = State.KillWindy,
            keyword = "windy",
            spawnerKey = "",
            offset = Vector3.new(0, 12, 12),
            minLevel = tonumber(State.WindyMinLevel) or 1,
            maxLevel = tonumber(State.WindyMaxLevel) or 25,
        },
        { enabled = State.KillCommando, keyword = "commando", spawnerKey = "commando", offset = Vector3.new(0, 10, 12), methodKey = "CommandoKillMethod" },
        { enabled = State.KillCrab, keyword = "coconut crab", spawnerKey = "coconutcrab", offset = Vector3.new(0, 18, 16), methodKey = "CrabKillMethod" },
        { enabled = State.KillTunnelBear, keyword = "tunnel bear", spawnerKey = "tunnelbear", offset = Vector3.new(0, 12, 14) },
        { enabled = State.KillKingBeetle, keyword = "king beetle", spawnerKey = "king beetle", offset = Vector3.new(0, 10, 12) },
        { enabled = State.KillAphid, keyword = "aphid", spawnerKey = "", offset = Vector3.new(0, 2, 16) },
        { enabled = State.KillLadybug, keyword = "ladybug", spawnerKey = "ladybug", offset = Vector3.new(0, 2, 16) },
        { enabled = State.KillRhino, keyword = "rhino", spawnerKey = "rhino", offset = Vector3.new(0, 2, 16) },
        { enabled = State.KillSpider, keyword = "spider", spawnerKey = "spider", offset = Vector3.new(0, 2, 16) },
        { enabled = State.KillMantis, keyword = "mantis", spawnerKey = "mantis", offset = Vector3.new(0, 2, 16) },
        { enabled = State.KillScorpion, keyword = "scorpion", spawnerKey = "rosebush", offset = Vector3.new(0, 2, 16) },
        { enabled = State.KillWerewolf, keyword = "werewolf", spawnerKey = "werewolf", offset = Vector3.new(0, 2, 16) },
    }

    local isGroundKite = {
        aphid = true, ladybug = true, rhino = true, spider = true,
        mantis = true, scorpion = true, werewolf = true,
    }

    local now = os.clock()
    if monsters then
        for _, cfg in ipairs(checks) do
            if cfg.enabled then
                for _, mob in ipairs(monsters:GetChildren()) do
                    if string.find(string.lower(mob.Name), cfg.keyword, 1, true) then
                        local mobHum = mob:FindFirstChildOfClass("Humanoid")
                        if not mobHum or mobHum.Health > 0 then
                            local mobPos = getInstancePosition(mob)
                            if mobPos and isMonsterAllowed(cfg, mob) then
                                Engine._pendingSpawner = nil
                                Engine._activeCombatMob = { keyword = cfg.keyword, pos = mobPos, at = now }
                                Engine:SetActionStatus("Combat: killing " .. tostring(cfg.keyword))
                                local method = getKillMethod(cfg)
                                if isGroundKite[cfg.keyword] and hrpPos and method ~= "Tween" then
                                    local flatAway = Vector3.new(hrpPos.X - mobPos.X, 0, hrpPos.Z - mobPos.Z)
                                    local flatDist = flatAway.Magnitude
                                    if flatDist >= 12 and flatDist <= 22 then
                                        -- safe kiting range: stay put so bees kill it without taking contact damage
                                        return CFrame.new(hrpPos), method, false
                                    end
                                    local dir = if flatDist > 0.1 then flatAway.Unit else Vector3.new(0, 0, 1)
                                    local kitePos = Vector3.new(mobPos.X + dir.X * 16, mobPos.Y + 2, mobPos.Z + dir.Z * 16)
                                    return CFrame.new(kitePos), method, true
                                end
                                return CFrame.new(mobPos + cfg.offset), method, true
                            end
                        end
                    end
                end
            end
        end
    end

    -- Check if active combat mob just died -> start per-boss loot window
    if Engine._activeCombatMob and (now - Engine._activeCombatMob.at) < 3 then
        local dead = Engine._activeCombatMob
        Engine._activeCombatMob = nil
        local kw = dead.keyword
        Engine:SetActionStatus("Combat: looting " .. tostring(kw))
        if kw == "coconut crab" then
            Engine._bossLoot = { pos = dead.pos, radius = 65, killedAt = now, untilAt = now + 12, prioTokenLink = true, noTokenLink = false }
        elseif kw == "tunnel bear" then
            Engine._bossLoot = { pos = dead.pos, radius = 45, killedAt = now, untilAt = now + 12, prioTokenLink = true, noTokenLink = false }
        elseif kw == "king beetle" or kw == "commando" then
            Engine._bossLoot = { pos = dead.pos, radius = 55, killedAt = now, untilAt = now + 10, prioTokenLink = false, noTokenLink = false }
        elseif kw ~= "stump snail" then
            Engine._bossLoot = { pos = dead.pos, radius = 45, killedAt = now, untilAt = now + 6, prioTokenLink = false, noTokenLink = false }
        end
    end

    -- Hold at recently visited spawner briefly so BSS finishes spawning the mob before flying back to field
    local pending = Engine._pendingSpawner
    if pending then
        local dist = hrpPos and (hrpPos - pending.pos).Magnitude or math.huge
        if dist <= 16 then
            if not pending.arrivedAt then
                pending.arrivedAt = now
                Engine:SetActionStatus("Combat: waiting spawn " .. tostring(pending.keyword))
            end
            if (now - pending.arrivedAt) < 2.8 then
                return CFrame.new(pending.pos + Vector3.new(0, 3, 0)), pending.method, false
            else
                -- Truly empty spawner: back off for 120s instead of looping every 20s
                Engine._spawnerVisitedAt[pending.spawner] = now + 120
                Engine._pendingSpawner = nil
            end
        elseif (now - pending.startedAt) < 15 then
            return CFrame.new(pending.pos + Vector3.new(0, 3, 0)), pending.method, true
        else
            Engine._spawnerVisitedAt[pending.spawner] = now + 60
            Engine._pendingSpawner = nil
        end
    end

    local spawners = Workspace:FindFirstChild("MonsterSpawners")
    if spawners then
        for _, cfg in ipairs(checks) do
            if cfg.enabled and cfg.spawnerKey ~= "" then
                for _, spawner in ipairs(spawners:GetChildren()) do
                    if string.find(string.lower(spawner.Name), cfg.spawnerKey, 1, true) then
                        local cooldownUntil = Engine._spawnerVisitedAt[spawner] or 0
                        if now >= cooldownUntil and isSpawnerReady(spawner) then
                            local spPos = getInstancePosition(spawner)
                            if spPos then
                                Engine._pendingSpawner = {
                                    spawner = spawner,
                                    pos = spPos,
                                    keyword = cfg.keyword,
                                    method = getKillMethod(cfg),
                                    startedAt = now,
                                    arrivedAt = nil,
                                }
                                Engine:SetActionStatus("Combat: going to " .. tostring(cfg.keyword))
                                return CFrame.new(spPos + Vector3.new(0, 3, 0)), getKillMethod(cfg), true
                            end
                        end
                    end
                end
            end
        end
    end

    return nil, nil, false
end

local function stepAvoidMobsJump(hrp: BasePart, hum: Humanoid)
    if not State.AvoidViciousSpikes or hum.PlatformStand or hum.FloorMaterial == Enum.Material.Air then
        return
    end
    local now = os.clock()
    if now - (Engine._lastMobJumpAt or 0) < 0.25 then
        return
    end
    local monsters = Workspace:FindFirstChild("Monsters")
    if not monsters then
        return
    end
    for _, mob in ipairs(monsters:GetChildren()) do
        local mobHum = mob:FindFirstChildOfClass("Humanoid")
        if not mobHum or mobHum.Health > 0 then
            local mobPos = getInstancePosition(mob)
            if mobPos then
                local flatDist = Vector3.new(mobPos.X - hrp.Position.X, 0, mobPos.Z - hrp.Position.Z).Magnitude
                local dy = math.abs(mobPos.Y - hrp.Position.Y)
                if flatDist <= 16 and dy <= 8 then
                    Engine._lastMobJumpAt = now
                    pcall(function()
                        hum.Jump = true
                        hum:ChangeState(Enum.HumanoidStateType.Jumping)
                    end)
                    return
                end
            end
        end
    end
end

-- SafeZones Helper
local function setSafeZoneInstance(target: Instance?, disableTouch: boolean)
    if not target then
        return
    end

    local function applyPart(part: BasePart)
        if disableTouch then
            if Engine._safeZoneCache[part] == nil then
                Engine._safeZoneCache[part] = part.CanTouch
            end
            part.CanTouch = false
        else
            local original = Engine._safeZoneCache[part]
            if original ~= nil then
                part.CanTouch = original
                Engine._safeZoneCache[part] = nil
            end
        end
    end

    if target:IsA("BasePart") then
        applyPart(target)
    end
    for _, desc in ipairs(target:GetDescendants()) do
        if desc:IsA("BasePart") then
            applyPart(desc)
        end
    end
end

local function updateSafeZones(enabled: boolean)
    if Engine._safeZonesApplied == enabled then
        return
    end
    Engine._safeZonesApplied = enabled

    local decorations = Workspace:FindFirstChild("Decorations")
    if decorations then
        setSafeZoneInstance(decorations:FindFirstChild("Diamond Mask Hall"), enabled)
        local beeZone30 = decorations:FindFirstChild("30BeeZone")
        if beeZone30 then
            setSafeZoneInstance(beeZone30:FindFirstChild("Pit"), enabled)
        end
    end
end

-- WalkSpeed Enforcer
local function updateWalkSpeed()
    local hum = getHumanoid()
    if not hum then
        return
    end

    if Engine._defaultWalkSpeed == nil then
        Engine._defaultWalkSpeed = hum.WalkSpeed
    end

    if State.WalkSpeedEnabled then
        local targetSpeed = tonumber(State.WalkSpeed) or 50
        if State.DynamicWalkSpeed then
            targetSpeed = targetSpeed * (tonumber(State.WalkSpeedMultiplier) or 1.5)
        end
        if hum.WalkSpeed ~= targetSpeed then
            hum.WalkSpeed = targetSpeed
        end
    elseif State.DynamicWalkSpeed then
        local mult = tonumber(State.WalkSpeedMultiplier) or 1.5
        local base = Engine._defaultWalkSpeed or 16
        local targetSpeed = base * mult
        if hum.WalkSpeed ~= targetSpeed then
            hum.WalkSpeed = targetSpeed
        end
    else
        if Engine._defaultWalkSpeed and hum.WalkSpeed ~= Engine._defaultWalkSpeed then
            hum.WalkSpeed = Engine._defaultWalkSpeed
        end
    end
end

-- Smooth Fly Controller
local function destroyFlyConstraints()
    if Engine._flyVelocity then
        pcall(function()
            Engine._flyVelocity:Destroy()
        end)
        Engine._flyVelocity = nil
    end
    if Engine._flyOrientation then
        pcall(function()
            Engine._flyOrientation:Destroy()
        end)
        Engine._flyOrientation = nil
    end
    if Engine._flyAttachment then
        pcall(function()
            Engine._flyAttachment:Destroy()
        end)
        Engine._flyAttachment = nil
    end

    local hum = getHumanoid()
    if hum and hum.PlatformStand then
        hum.PlatformStand = false
    end
end

local function updateFly()
    local char = getCharacter()
    local hum = getHumanoid(char)
    local hrp = getRootPart(char)

    if not State.FlyEnabled or not char or not hum or not hrp then
        if Engine._flyVelocity or Engine._flyOrientation or Engine._flyAttachment then
            destroyFlyConstraints()
        end
        return
    end

    if not Engine._flyAttachment or Engine._flyAttachment.Parent ~= hrp then
        destroyFlyConstraints()

        local att = Instance.new("Attachment")
        att.Name = "NeverFlyAttachment"
        att.Parent = hrp
        Engine._flyAttachment = att

        local lv = Instance.new("LinearVelocity")
        lv.Name = "NeverFlyVelocity"
        lv.Attachment0 = att
        lv.MaxForce = math.huge
        lv.RelativeTo = Enum.ActuatorRelativeTo.World
        lv.VectorVelocity = Vector3.zero
        lv.Parent = hrp
        Engine._flyVelocity = lv

        local ao = Instance.new("AlignOrientation")
        ao.Name = "NeverFlyOrientation"
        ao.Attachment0 = att
        ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
        ao.MaxTorque = math.huge
        ao.Responsiveness = 45
        ao.CFrame = hrp.CFrame
        ao.Parent = hrp
        Engine._flyOrientation = ao
    end

    hum.PlatformStand = true

    local camera = Workspace.CurrentCamera
    if not camera then
        return
    end

    local moveVector = Vector3.zero
    local camCFrame = camera.CFrame
    local forward = camCFrame.LookVector
    local right = camCFrame.RightVector

    if not UserInputService:GetFocusedTextBox() then
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then
            moveVector += forward
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then
            moveVector -= forward
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then
            moveVector += right
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then
            moveVector -= right
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            moveVector += Vector3.new(0, 1, 0)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
            moveVector -= Vector3.new(0, 1, 0)
        end
    end

    local speed = tonumber(State.FlySpeed) or 70
    if moveVector.Magnitude > 0 then
        Engine._flyVelocity.VectorVelocity = moveVector.Unit * speed
    else
        Engine._flyVelocity.VectorVelocity = Vector3.zero
        hrp.AssemblyLinearVelocity = Vector3.zero
    end

    local flatLook = Vector3.new(forward.X, 0, forward.Z)
    local lookDir = if flatLook.Magnitude > 0.01 then flatLook else hrp.CFrame.LookVector
    Engine._flyOrientation.CFrame = CFrame.lookAt(Vector3.zero, lookDir)
end

-- Auto-Dig Trigger (continuous everywhere while AutoDig is ON)
local function triggerAutoDig()
    if not State.AutoDig then
        return
    end

    local now = os.clock()
    if now - Engine._lastDigTime < DIG_INTERVAL then
        return
    end
    Engine._lastDigTime = now

    local char = getCharacter()
    local hum = getHumanoid(char)
    if char and hum and not char:FindFirstChildOfClass("Tool") and (now - (Engine._lastEquipAt or 0) >= 1.0) then
        local bp = LocalPlayer and LocalPlayer:FindFirstChild("Backpack")
        if bp then
            local chosenTool: Tool? = nil
            for _, item in ipairs(bp:GetChildren()) do
                if item:IsA("Tool") then
                    local lower = string.lower(item.Name)
                    local isConsumable = string.find(lower, "sprinkler", 1, true)
                        or string.find(lower, "bean", 1, true)
                        or string.find(lower, "planter", 1, true)
                        or string.find(lower, "glider", 1, true)
                        or string.find(lower, "stinger", 1, true)
                        or string.find(lower, "gumdrop", 1, true)
                        or string.find(lower, "coconut", 1, true)
                    if not isConsumable then
                        chosenTool = item
                        break
                    end
                end
            end
            if chosenTool then
                Engine._lastEquipAt = now
                pcall(function()
                    hum:EquipTool(chosenTool)
                end)
            end
        end
    end

    local events = ReplicatedStorage:FindFirstChild("Events")
    local toolCollect = if events then events:FindFirstChild("ToolCollect") else nil

    if toolCollect and toolCollect:IsA("RemoteEvent") then
        pcall(function()
            toolCollect:FireServer()
        end)
    end

    local localCollect = if events then events:FindFirstChild("LocalCollect") else nil
    if localCollect and localCollect:IsA("BindableEvent") then
        pcall(function()
            localCollect:Fire()
        end)
    end
    if char then
        local tool = char:FindFirstChildOfClass("Tool")
        if tool then
            local toolLocalCollect = tool:FindFirstChild("LocalCollect")
            if toolLocalCollect and toolLocalCollect:IsA("RemoteEvent") then
                pcall(function()
                    toolLocalCollect:FireServer()
                end)
            elseif toolLocalCollect and toolLocalCollect:IsA("BindableEvent") then
                pcall(function()
                    toolLocalCollect:Fire()
                end)
            end
            pcall(function()
                tool:Activate()
            end)
        end
    end
end

-- Non-blocking Move Dispatch with pcall guard & watchdog timestamp
local function dispatchMove(targetCFrame: CFrame, forceMode: string?, targetInst: Instance?)
    if Engine._isMoving then
        return
    end
    if Engine._bossLoot and now < (Engine._bossLoot.untilAt or 0) then
        return
    end
    Engine._isMoving = true
    Engine._moveStartedAt = os.clock()
    task.spawn(function()
        if Engine._running and not Engine._isRespawning then
            local ok, err = pcall(function()
                Engine:MoveTo(targetCFrame, forceMode, targetInst)
            end)
            if not ok then
                Engine._isMoving = false
                if Engine._onStatusLog then
                    pcall(Engine._onStatusLog, "MoveTo err: " .. tostring(err))
                end
            end
        else
            Engine._isMoving = false
        end
    end)
end

local function firePlayerActive(activeName: string)
    local events = ReplicatedStorage:FindFirstChild("Events")
    local cmd = events and events:FindFirstChild("PlayerActivesCommand")
    if cmd and cmd:IsA("RemoteEvent") then
        pcall(function()
            cmd:FireServer({ Name = activeName })
        end)
    end
end

local function isCurrentlyMakingHoney(): boolean
    local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local sg = pg and pg:FindFirstChild("ScreenGui")
    if not sg then
        return false
    end
    for _, desc in ipairs(sg:GetDescendants()) do
        if (desc:IsA("TextLabel") or desc:IsA("TextButton")) and desc.Visible then
            local t = desc.Text
            if type(t) == "string" and string.find(t, "Stop Making Honey", 1, true) then
                return true
            end
        end
    end
    return false
end

-- Auto-Convert Flow
local function stepAutoConvert(hrp: BasePart): boolean
    local pollen, capacity = getCoreStats()
    local bagPct = if capacity > 0 then (pollen / capacity) * 100 else 0

    if State.UseCoconutConvert and bagPct >= (tonumber(State.CoconutAt) or 85) then
        local now = os.clock()
        if now - (Engine._lastCoconutActive or 0) >= 10 then
            Engine._lastCoconutActive = now
            firePlayerActive("Coconut")
        end
    end

    if State.InstantConvert and bagPct >= (tonumber(State.ConvertHoneyAt) or 100) then
        local now = os.clock()
        if now - (Engine._lastInstantConvert or 0) >= 8 then
            Engine._lastInstantConvert = now
            local convType = tostring(State.InstantConvertType or "Micro Converter")
            if convType == "Ticket Converters" then
                local events = ReplicatedStorage:FindFirstChild("Events")
                local toyEvent = events and events:FindFirstChild("ToyEvent")
                if toyEvent and toyEvent:IsA("RemoteEvent") then
                    pcall(function()
                        toyEvent:FireServer("Instant Converter")
                    end)
                end
            else
                local activeName = convType == "Whirligig" and "Whirligig" or "Micro-Converter"
                firePlayerActive(activeName)
            end
        end
    end

    if not State.AutoConvert and not State.ConvertBalloons then
        Engine._converting = false
        return false
    end

    local percent = math.clamp(tonumber(State.ConvertHoneyAt) or 100, 1, 100)
    local isFull = capacity > 0 and pollen >= (capacity * math.min(percent / 100, 0.995))

    local _, _, hiveSpawn = findPlayerHive()
    local balloonActive = State.ConvertBalloons and hiveSpawn ~= nil and hasActiveHiveBalloon(hiveSpawn.Position)
    local balloonAt = math.clamp(tonumber(State.ConvertBalloonAt) or 100, 1, 100)
    local balloonConvert = balloonActive and (bagPct >= balloonAt or isFull)
    local balloonInProgress = balloonActive and Engine._converting

    -- Balloons convert on their own even with AutoConvert off, and finish what they started
    if not State.AutoConvert and not balloonConvert and not balloonInProgress then
        Engine._converting = false
        return false
    end

    if not Engine._converting then
        if Engine._convertRetryAt and os.clock() < Engine._convertRetryAt then
            return false
        end
        if State.ConvertOnlyInField then
            local fCF, fSize = getFieldData(State.SelectedField or "Dandelion Field")
            local fDist = Vector3.new(hrp.Position.X - fCF.Position.X, 0, hrp.Position.Z - fCF.Position.Z).Magnitude
            if fDist > math.max(fSize.X, fSize.Z) * 0.5 + 8 or math.abs(hrp.Position.Y - fCF.Position.Y) > 24 then
                return false
            end
        end
        if isFull or balloonConvert then
            Engine._converting = true
            Engine._convertStartedAt = os.clock()
            Engine._lastPollenSample = pollen
            Engine._lastPollenTime = os.clock()
            Engine._lastHiveToggle = 0
            Engine._hiveToggleFired = false
            Engine._convertWaitUntil = nil
            Engine:CancelMovement()
            if State.ResetWhenConverting then
                if hiveSpawn and (hrp.Position - hiveSpawn.Position).Magnitude > 25 then
                    local hum = getHumanoid()
                    if hum then
                        hum.Health = 0
                        return true
                    end
                end
            end
        else
            return false
        end
    end

    local spawnPos = hiveSpawn
    if not spawnPos then
        Engine._converting = false
        return false
    end

    if pollen <= 0 and not balloonActive then
        Engine._converting = false
        Engine._convertWaitUntil = nil
        return false
    end

    local hiveTarget = spawnPos * CFrame.new(0, 4, 0)
    local distToHive = (hrp.Position - hiveTarget.Position).Magnitude
    local nowConv = os.clock()
    if Engine._convertStartedAt and (nowConv - Engine._convertStartedAt) >= 45 and not isCurrentlyMakingHoney() then
        Engine._converting = false
        Engine._convertRetryAt = nowConv + 10
        Engine._convertStartedAt = nil
        return false
    end

    if distToHive > 6 then
        Engine._hiveToggleFired = false
        Engine:SetActionStatus("Moving to hive to convert")
        if not Engine._isMoving then
            dispatchMove(hiveTarget)
        end
        return true
    end

    local now = os.clock()
    if State.WaitBeforeConverting and not Engine._hiveToggleFired then
        if not Engine._convertWaitUntil then
            Engine._convertWaitUntil = now + (tonumber(State.ConvertWaitTime) or 15)
            Engine:SetActionStatus("Waiting before convert")
            return true
        elseif now < Engine._convertWaitUntil then
            return true
        end
    end
    if not Engine._hiveToggleFired then
        Engine._hiveToggleFired = true
        Engine._lastPollenSample = pollen
        Engine._lastPollenTime = now
        Engine:SetActionStatus("Converting honey")
        if not isCurrentlyMakingHoney() then
            fireToggleHoneyMaking()
        end
        return true
    end

    if pollen < Engine._lastPollenSample then
        Engine._lastPollenSample = pollen
        Engine._lastPollenTime = now
    elseif (now - Engine._lastPollenTime >= 5.0) and (now - (Engine._lastHiveToggle or 0) >= 5.0) then
        if not isCurrentlyMakingHoney() then
            Engine._lastHiveToggle = now
            Engine._lastPollenTime = now
            fireToggleHoneyMaking()
        else
            Engine._lastPollenTime = now
        end
    end

    return true
end

local PATTERN_OFFSETS: { [string]: { { number } } } = {
    CornerXSnake = { { -1, -1 }, { 1, -1 }, { 1, -0.33 }, { -1, -0.33 }, { -1, 0.33 }, { 1, 0.33 }, { 1, 1 }, { -1, 1 } },
    Square = { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } },
    Diamond = { { 0, -1 }, { 1, 0 }, { 0, 1 }, { -1, 0 } },
    Tideshift = { { -1, -0.5 }, { 0, -1 }, { 1, -0.5 }, { 1, 0.5 }, { 0, 1 }, { -1, 0.5 } },
    E_lol = { { -1, -1 }, { 1, -1 }, { -1, 0 }, { 1, 0 }, { -1, 1 }, { 1, 1 } },
}

local function getNextPatternPoint(fieldCFrame: CFrame, fieldSize: Vector3): Vector3
    local patName = tostring(State.NatroPattern or "CornerXSnake")
    local pts = PATTERN_OFFSETS[patName] or PATTERN_OFFSETS.CornerXSnake
    Engine._patternStep = ((Engine._patternStep or 0) % #pts) + 1
    local pt = pts[Engine._patternStep]
    local scaleX = math.clamp((tonumber(State.PatternWidth) or 4) / 6, 0.3, 1.0)
    local scaleZ = math.clamp((tonumber(State.PatternLength) or 6) / 8, 0.3, 1.0)
    local halfX = math.max((fieldSize.X * 0.5 - 6) * scaleX, 6)
    local halfZ = math.max((fieldSize.Z * 0.5 - 6) * scaleZ, 6)
    local anchorX = 0
    if State.FieldPosition == "Left" then
        anchorX = -fieldSize.X * 0.15
    elseif State.FieldPosition == "Right" then
        anchorX = fieldSize.X * 0.15
    end
    return Vector3.new(
        fieldCFrame.Position.X + anchorX + pt[1] * halfX,
        fieldCFrame.Position.Y,
        fieldCFrame.Position.Z + pt[2] * halfZ
    )
end

-- Geometry helpers for Precise TSP & Triangulate area maximization
local function flatDistXZ(a: Vector3, b: Vector3): number
    local dx = a.X - b.X
    local dz = a.Z - b.Z
    return math.sqrt(dx * dx + dz * dz)
end

local function triangleAreaXZ(a: Vector3, b: Vector3, c: Vector3): number
    return 0.5 * math.abs((b.X - a.X) * (c.Z - a.Z) - (c.X - a.X) * (b.Z - a.Z))
end

local function pointInTriangleXZ(p: Vector3, a: Vector3, b: Vector3, c: Vector3): boolean
    local function sign(p1: Vector3, p2: Vector3, p3: Vector3): number
        return (p1.X - p3.X) * (p2.Z - p3.Z) - (p2.X - p3.X) * (p1.Z - p3.Z)
    end
    local d1 = sign(p, a, b)
    local d2 = sign(p, b, c)
    local d3 = sign(p, c, a)
    local hasNeg = (d1 < 0) or (d2 < 0) or (d3 < 0)
    local hasPos = (d1 > 0) or (d2 > 0) or (d3 > 0)
    return not (hasNeg and hasPos)
end

-- Exact shortest tour (TSP) for up to 6 points; nearest-neighbor fallback for larger sets
local function computeOptimalPreciseTour(startPos: Vector3, points: { Vector3 }): ({ Vector3 }, number)
    local n = #points
    if n == 0 then
        return {}, 0
    end
    if n == 1 then
        return { points[1] }, flatDistXZ(startPos, points[1])
    end
    if n > 6 then
        local remaining = table.clone(points)
        local order: { Vector3 } = {}
        local cur = startPos
        local total = 0
        while #remaining > 0 do
            local bestIdx = 1
            local bestD = math.huge
            for i, p in ipairs(remaining) do
                local d = flatDistXZ(cur, p)
                if d < bestD then
                    bestD = d
                    bestIdx = i
                end
            end
            total += bestD
            cur = remaining[bestIdx]
            table.insert(order, cur)
            table.remove(remaining, bestIdx)
        end
        return order, total
    end

    local used = table.create(n, false)
    local curOrder: { Vector3 } = table.create(n)
    local bestOrder: { Vector3 } = {}
    local bestTotal = math.huge

    local function permute(depth: number, prev: Vector3, accDist: number)
        if accDist >= bestTotal then
            return
        end
        if depth > n then
            bestTotal = accDist
            bestOrder = table.clone(curOrder)
            return
        end
        for i = 1, n do
            if not used[i] then
                used[i] = true
                local p = points[i]
                curOrder[depth] = p
                permute(depth + 1, p, accDist + flatDistXZ(prev, p))
                used[i] = false
            end
        end
    end

    permute(1, startPos, 0)
    return bestOrder, bestTotal
end

-- Triangulate area maximizer: stretch triangle (Player, VectorBee, Token) to enclose maximum area & marks
local function stepTriangulate(hrp: BasePart, fieldCenter: Vector3, fieldSize: Vector3, scan: ParticleScanResult): boolean
    if not State.FarmTriangulate or #scan.triangulates == 0 then
        return false
    end
    local triPos = scan.triangulates[1]
    -- Estimate Vector Bee anchor: closest own/active bee to triPos, otherwise field center opposite offset
    local beePos: Vector3? = nil
    local beesFolder = Workspace:FindFirstChild("Bees")
    if beesFolder then
        local bestBeeDist = math.huge
        for _, bee in ipairs(beesFolder:GetChildren()) do
            local pos = getInstancePosition(bee)
            if pos then
                local d = flatDistXZ(pos, triPos)
                if d < bestBeeDist then
                    bestBeeDist = d
                    beePos = pos
                end
            end
        end
    end
    local anchorB = beePos or fieldCenter

    local halfX = math.max(8, fieldSize.X * 0.5 - 3)
    local halfZ = math.max(8, fieldSize.Z * 0.5 - 3)
    local steps = { -1, -0.5, 0, 0.5, 1 }
    local bestPos: Vector3? = nil
    local bestScore = -1

    for _, sx in ipairs(steps) do
        for _, sz in ipairs(steps) do
            if math.abs(sx) == 1 or math.abs(sz) == 1 then
                local cand = Vector3.new(fieldCenter.X + sx * halfX, hrp.Position.Y, fieldCenter.Z + sz * halfZ)
                if not isPositionNearHazard(cand, scan.hazards) then
                    local area = triangleAreaXZ(cand, anchorB, triPos)
                    local marksInside = 0
                    for _, markPos in ipairs(scan.marks) do
                        if pointInTriangleXZ(markPos, cand, anchorB, triPos) then
                            marksInside += 1
                        end
                    end
                    local score = area * (1 + marksInside * 1.25)
                    if score > bestScore then
                        bestScore = score
                        bestPos = cand
                    end
                end
            end
        end
    end

    if bestPos and flatDistXZ(hrp.Position, bestPos) > 4.0 then
        dispatchMove(CFrame.new(bestPos.X, hrp.Position.Y, bestPos.Z), "Walk")
        return true
    end
    return false
end

-- Precise Crosshair Sweep: optimal TSP path, touch-verified tracking, reachability check, optional hold
local function preciseKey(pos: Vector3): string
    return string.format("%d:%d", math.floor(pos.X / 2), math.floor(pos.Z / 2))
end

local function stepPrecise(hrp: BasePart, scan: ParticleScanResult): boolean
    if not (State.FarmPrecise or State.StandInPrecise) then
        return false
    end
    local marks = scan.precise
    if #marks == 0 then
        table.clear(Engine._preciseVisited)
        return false
    end

    local now = os.clock()
    local visited = Engine._preciseVisited
    for key, at in pairs(visited) do
        if now - at > 20 then
            visited[key] = nil
        end
    end

    -- Confirm actual touch before moving on (prevents skipping marks if interrupted)
    for _, pos in ipairs(marks) do
        if flatDistXZ(hrp.Position, pos) <= 3.5 then
            local key = preciseKey(pos)
            visited[key] = now
            Engine._preciseLastPos = pos
        end
    end

    local pollen, capacity = getCoreStats()
    local pct = if capacity > 0 then (pollen / capacity) * 100 else 0
    local standAt = tonumber(State.StandInPreciseAt) or 75
    local wantStand = State.StandInPrecise and pct >= standAt

    local unvisited: { Vector3 } = {}
    for _, pos in ipairs(marks) do
        if not isPositionNearHazard(pos, scan.hazards) then
            local key = preciseKey(pos)
            local seenAt = visited[key]
            if wantStand then
                if not seenAt then
                    table.insert(unvisited, pos)
                end
            else
                if not seenAt or now - seenAt >= PRECISE_SWEEP_COOLDOWN then
                    table.insert(unvisited, pos)
                end
            end
        end
    end

    if #unvisited > 0 then
        local tour, totalDist = computeOptimalPreciseTour(hrp.Position, unvisited)
        local hum = getHumanoid()
        local speed = if hum then math.max(hum.WalkSpeed, 16) else 28
        local estTime = totalDist / speed
        -- If full tour fits inside ~5.5s Target Practice window (or standing in precise), follow optimal order
        -- Otherwise still go to the first target on the shortest path unless it's absurdly far
        local nextPos = tour[1]
        if nextPos and (wantStand or estTime <= 7.5 or flatDistXZ(hrp.Position, nextPos) <= 35) then
            Engine._preciseLastPos = nextPos
            if flatDistXZ(hrp.Position, nextPos) > 2.5 then
                dispatchMove(CFrame.new(nextPos.X, hrp.Position.Y, nextPos.Z), "Walk")
                return true
            end
        end
    end

    if wantStand then
        local standPos = Engine._preciseLastPos
        if standPos then
            local flatDist = flatDistXZ(hrp.Position, standPos)
            if flatDist > 1.5 then
                dispatchMove(CFrame.new(standPos.X, hrp.Position.Y, standPos.Z), "Walk")
                return true
            end
            return true
        end
    end
    return false
end

-- Portal Shortcut for long field trips
local PORTAL_CONTAINERS = { "Happenings", "Map", "Toys" }

local function getNearestPortal(destPos: Vector3, fromPos: Vector3): (Vector3?, Instance?)
    local bestPos: Vector3? = nil
    local bestInst: Instance? = nil
    local bestDist = math.huge
    local directDist = (fromPos - destPos).Magnitude

    local function consider(inst: Instance)
        local pos = getInstancePosition(inst)
        if not pos then
            return
        end
        local toPortal = (pos - fromPos).Magnitude
        local remaining = (destPos - pos).Magnitude
        if toPortal <= 140 and remaining < directDist and toPortal < bestDist then
            bestDist = toPortal
            bestPos = pos
            bestInst = inst
        end
    end

    for _, child in ipairs(Workspace:GetChildren()) do
        if string.find(string.lower(child.Name), "portal", 1, true) then
            consider(child)
        end
    end
    for _, containerName in ipairs(PORTAL_CONTAINERS) do
        local container = Workspace:FindFirstChild(containerName)
        if container then
            for _, child in ipairs(container:GetChildren()) do
                if string.find(string.lower(child.Name), "portal", 1, true) then
                    consider(child)
                end
            end
        end
    end

    return bestPos, bestInst
end

local function usePortal(portalInst: Instance): boolean
    local prompt = portalInst:FindFirstChildWhichIsA("ProximityPrompt", true)
    if not prompt then
        return false
    end
    local ok = pcall(function()
        prompt:InputHoldBegin()
    end)
    if ok then
        task.delay(0.4, function()
            pcall(function()
                prompt:InputHoldEnd()
            end)
        end)
    end
    return ok
end

-- Commando Chick hides in a Shell / goes Invulnerable: reset once so it respawns
local function tryRespawnForCommandoShell(hum: Humanoid): boolean
    if not (State.KillCommando and State.RespawnWhenShell) then
        return false
    end
    local monsters = Workspace:FindFirstChild("Monsters")
    if not monsters then
        return false
    end
    for _, mob in ipairs(monsters:GetChildren()) do
        if string.find(string.lower(mob.Name), "commando", 1, true) then
            local shelled = mob:FindFirstChild("Shell", true) ~= nil
            local invulnerable = mob:GetAttribute("Invulnerable") == true
            if shelled or invulnerable then
                local now = os.clock()
                if now - (Engine._lastShellRespawnAt or 0) >= COMMANDO_SHELL_RESPAWN_COOLDOWN then
                    Engine._lastShellRespawnAt = now
                    pcall(function()
                        hum.Health = 0
                    end)
                    return true
                end
            end
            break
        end
    end
    return false
end

-- Auto-Farm Step (non-blocking dispatch from Heartbeat)
local function stepAutoFarm()
    if (not State.AutoFarm and not State.RunWithoutAutofarm) or Engine._isRespawning then
        Engine._converting = false
        return
    end
    if os.clock() - (Engine._lastMMActiveAt or 0) < 2.0 then
        return
    end

    local hrp = getRootPart()
    local hum = getHumanoid()
    if not hrp or not hum then
        return
    end

    stepAvoidMobsJump(hrp, hum)

    -- Keep Mondo death detection active even while moving
    local mondoTarget, mondoLoot = getMondoTarget()

    -- 1. Auto-Convert Priority
    if stepAutoConvert(hrp) then
        return
    end

    if Engine._isMoving then
        return
    end
    if Engine._bossLoot and now < (Engine._bossLoot.untilAt or 0) then
        return
    end

    -- Determine active farming center & bounds (Sprout / Sprout Loot / Mondo / Puffshroom / Guiding Star / SelectedField)
    local field2 = State.Field2
    local field3 = State.Field3
    local rotateInterval = tonumber(State.FieldInterval) or 10
    if State.FarmMultipleFields and rotateInterval > 0 and ((field2 and field2 ~= "None") or (field3 and field3 ~= "None")) then
        local maxFields = (field2 and field2 ~= "None" and field3 and field3 ~= "None") and 3 or 2
        local now = os.clock()
        if not Engine._fieldRotateAt then
            Engine._fieldRotateAt = now + rotateInterval * 60
            Engine._fieldIndex = 1
        elseif now >= Engine._fieldRotateAt then
            Engine._fieldIndex = ((Engine._fieldIndex or 1) % maxFields) + 1
            Engine._fieldRotateAt = now + rotateInterval * 60
        end
    else
        Engine._fieldIndex = 1
        Engine._fieldRotateAt = nil
    end
    local fieldName = State.SelectedField or "Sunflower Field"
    if Engine._fieldIndex == 2 and field2 and field2 ~= "None" then
        fieldName = field2
    elseif Engine._fieldIndex == 3 and field3 and field3 ~= "None" then
        fieldName = field3
    end
    local fieldCFrame, fieldSize = getFieldData(fieldName)
    local sproutLootMode = false
    local nowClock = os.clock()
    local sproutPos, sproutField = getActiveSproutInfo()
    local activeBossLoot = if Engine._bossLoot and nowClock < Engine._bossLoot.untilAt then Engine._bossLoot else nil
    if not activeBossLoot then
        Engine._bossLoot = nil
    end

    if sproutPos then
        if sproutField then
            fieldName = sproutField
            Engine._lastActiveSproutField = sproutField
            Engine._lastActiveSproutAt = nowClock
        end
        fieldCFrame = CFrame.new(sproutPos.X, sproutPos.Y + 3.5, sproutPos.Z)
        fieldSize = Vector3.new(60, 10, 60)
    else
        if Engine._lastActiveSproutField and (nowClock - (Engine._lastActiveSproutAt or 0)) < 3 then
            Engine._sproutLootField = Engine._lastActiveSproutField
            Engine._sproutLootUntil = nowClock + 18
            Engine._lastActiveSproutField = nil
        end
        if Engine._sproutLootField and nowClock < (Engine._sproutLootUntil or 0) then
            fieldName = Engine._sproutLootField
            fieldCFrame, fieldSize = getFieldData(fieldName)
            sproutLootMode = true
        elseif activeBossLoot then
            fieldCFrame = CFrame.new(activeBossLoot.pos)
            fieldSize = Vector3.new(activeBossLoot.radius * 2, 18, activeBossLoot.radius * 2)
            sproutLootMode = true
        elseif mondoTarget then
            fieldName = "Mountain Top Field"
            fieldCFrame, fieldSize = getFieldData("Mountain Top Field")
            sproutLootMode = mondoLoot
            if mondoLoot then
                Engine._mondoLootKilledAt = Engine._mondoLootKilledAt or nowClock
                activeBossLoot = { pos = fieldCFrame.Position, radius = 65, killedAt = Engine._mondoLootKilledAt, untilAt = Engine._mondoLootUntil or (nowClock + 15), prioTokenLink = false, noTokenLink = true }
            elseif (hrp.Position - mondoTarget.Position).Magnitude > 14 then
                dispatchMove(mondoTarget)
                return
            end
        else
            Engine._sproutLootField = nil
            local puffPos = getActivePuffshroomPosition()
            local questField = if State.AutoQuest then getQuestTargetField() else nil
            if puffPos then
                fieldCFrame = CFrame.new(puffPos.X, puffPos.Y + 3.5, puffPos.Z)
                fieldSize = Vector3.new(55, 10, 55)
            elseif questField then
                fieldName = questField
                fieldCFrame, fieldSize = getFieldData(questField)
            elseif State.AutoGuidingStar then
                local guidingField = getGuidingStarField()
                if guidingField then
                    fieldName = guidingField
                    fieldCFrame, fieldSize = getFieldData(guidingField)
                end
            end
        end
    end

    if State.FollowPlayerName and State.FollowPlayerName ~= "None" and not State.HideOtherPlayers then
        local followPos = getFollowPlayerPosition()
        if followPos then
            if (hrp.Position - followPos).Magnitude > 8 then
                dispatchMove(CFrame.new(followPos))
            end
            return
        end
    end

    -- Always update particles & hazard linger tracking
    local particleScan = updateAndClassifyParticles(fieldCFrame.Position, fieldSize)
    updateFacing(hrp, fieldCFrame.Position, particleScan)

    -- 2. Monster Combat Priority (paused during active sprout/boss/mondo loot collection)
    if not sproutLootMode then
        if tryRespawnForCommandoShell(hum) then
            return
        end
        local monsterTarget, monsterMethod, shouldMoveMob = getTargetMonsterOffset(hrp.Position)
        if monsterTarget then
            if shouldMoveMob and (hrp.Position - monsterTarget.Position).Magnitude > 4 then
                dispatchMove(monsterTarget, monsterMethod)
            end
            return
        end
    end

    -- 3. Hidden Stickers Priority
    local hiddenStickerPos = getNearestHiddenSticker(hrp.Position, particleScan.hazards)
    if hiddenStickerPos then
        dispatchMove(CFrame.new(hiddenStickerPos + Vector3.new(0, 3, 0)))
        return
    end

    -- 4. Escape active hazard if player is standing inside one
    if isPositionNearHazard(hrp.Position, particleScan.hazards) then
        local halfX = math.max((fieldSize.X * 0.5) - 6, 8)
        local halfZ = math.max((fieldSize.Z * 0.5) - 6, 8)
        for _ = 1, 8 do
            local escapePos = Vector3.new(
                fieldCFrame.Position.X + (math.random() * 2 - 1) * halfX,
                fieldCFrame.Position.Y,
                fieldCFrame.Position.Z + (math.random() * 2 - 1) * halfZ
            )
            if not isPositionNearHazard(escapePos, particleScan.hazards) then
                dispatchMove(CFrame.new(escapePos), "Walk")
                return
            end
        end
    end

    -- 5. Move to active field / sprout only if actually outside bounds (generous margin; walk back if nearby, tween only if far)
    local localRel = fieldCFrame:PointToObjectSpace(hrp.Position)
    local halfX = math.max(fieldSize.X * 0.5, 25)
    local halfZ = math.max(fieldSize.Z * 0.5, 25)
    local horizontalDistToField = Vector3.new(hrp.Position.X - fieldCFrame.Position.X, 0, hrp.Position.Z - fieldCFrame.Position.Z).Magnitude
    local verticalDistToField = math.abs(hrp.Position.Y - fieldCFrame.Position.Y)
    local farOutsideField = math.abs(localRel.X) > (halfX + 14) or math.abs(localRel.Z) > (halfZ + 14) or verticalDistToField > 24

    if farOutsideField then
        if State.UsePortals and horizontalDistToField > 180 and (os.clock() - (Engine._lastPortalAt or 0) >= 25) then
            local portalPos, portalInst = getNearestPortal(fieldCFrame.Position, hrp.Position)
            if portalPos and portalInst then
                Engine._lastPortalAt = os.clock()
                Engine._isMoving = true
                task.spawn(function()
                    pcall(function()
                        local okMove = Engine:MoveTo(CFrame.new(portalPos + Vector3.new(0, 3, 0)))
                        if okMove and Engine._running and not Engine._isRespawning then
                            usePortal(portalInst)
                            task.wait(1.2)
                        end
                    end)
                    Engine._isMoving = false
                end)
                return
            end
        end
        local cannonReady = (not Engine._cannonRetryAt) or os.clock() >= Engine._cannonRetryAt
        if State.UseRedCannon and cannonReady and horizontalDistToField > 180 and (os.clock() - (Engine._lastCannonAt or 0) >= 6) then
            local toys = Workspace:FindFirstChild("Toys")
            local cannon = toys and toys:FindFirstChild("Red Cannon")
            local cannonPos = cannon and getInstancePosition(cannon)
            local landingEst = Vector3.new(77, 181, -165)
            local cannonDist = cannonPos and (hrp.Position - cannonPos).Magnitude or math.huge
            local directDist = (hrp.Position - fieldCFrame.Position).Magnitude
            local savedDist = cannonDist + (landingEst - fieldCFrame.Position).Magnitude + 50
            if cannonPos and cannonDist < 160 and directDist > savedDist then
                Engine._lastCannonAt = os.clock()
                Engine._isMoving = true
                task.spawn(function()
                    local okMove = Engine:MoveTo(CFrame.new(cannonPos + Vector3.new(0, 3, 0)))
                    Engine._isMoving = true
                    local startPos = hrp.Position
                    local events = ReplicatedStorage:FindFirstChild("Events")
                    local toyEvent = events and events:FindFirstChild("ToyEvent")
                    local okFire = false
                    if okMove and toyEvent and toyEvent:IsA("RemoteEvent") then
                        okFire = pcall(function()
                            toyEvent:FireServer("Red Cannon")
                        end)
                    end
                    local launched = false
                    if okFire then
                        local t0 = os.clock()
                        while Engine._running and not Engine._isRespawning and (os.clock() - t0) < 2 do
                            local curHrp = getRootPart()
                            if curHrp and ((curHrp.Position - startPos).Magnitude > 40 or curHrp.Position.Y > startPos.Y + 30) then
                                launched = true
                                break
                            end
                            RunService.Heartbeat:Wait()
                        end
                    end
                    if not launched then
                        -- Retry after 60s instead of permanently disabling for the whole session
                        Engine._cannonRetryAt = os.clock() + 60
                    else
                        -- Steer with Glider / Parachute toward target field (no tween)
                        Engine:SetActionStatus("Glider: steering to field")
                        local curHum = getHumanoid()
                        if curHum then
                            task.wait(0.25)
                            -- Trigger glider deploy (double-jump signal / Jump)
                            pcall(function()
                                curHum.Jump = true
                                task.wait(0.1)
                                curHum.Jump = true
                            end)
                            local gStart = os.clock()
                            while Engine._running and not Engine._isRespawning and (os.clock() - gStart) < 12 do
                                local cHrp = getRootPart()
                                local cHum = getHumanoid()
                                if not cHrp or not cHum then
                                    break
                                end
                                local delta = Vector3.new(fieldCFrame.Position.X - cHrp.Position.X, 0, fieldCFrame.Position.Z - cHrp.Position.Z)
                                local distFlat = delta.Magnitude
                                if distFlat <= 14 or cHum.FloorMaterial ~= Enum.Material.Air and (os.clock() - gStart) > 1.2 then
                                    break
                                end
                                if distFlat > 1 then
                                    cHum:Move(delta.Unit, false)
                                end
                                RunService.Heartbeat:Wait()
                            end
                            local endHum = getHumanoid()
                            if endHum then
                                endHum:Move(Vector3.zero, false)
                            end
                        end
                    end
                    Engine._isMoving = false
                    if Engine._running and not Engine._isRespawning then
                        local cHrp = getRootPart()
                        if cHrp and (Vector3.new(cHrp.Position.X - fieldCFrame.Position.X, 0, cHrp.Position.Z - fieldCFrame.Position.Z).Magnitude > 22) then
                            dispatchMove(fieldCFrame)
                        end
                    end
                end)
                return
            end
        end
        if horizontalDistToField <= 65 and verticalDistToField <= 16 then
            dispatchMove(fieldCFrame, "Walk")
        else
            dispatchMove(fieldCFrame)
        end
        return
    end

    -- 5b. Precise Crosshair sweep (optimal TSP tour, touch-verified tracking)
    if stepPrecise(hrp, particleScan) then
        Engine:SetActionStatus("Precise: sweeping targets")
        return
    end

    -- 5c. Triangulate area maximizer (stretch triangle across maximum AreaRings/marks)
    if stepTriangulate(hrp, fieldCFrame.Position, fieldSize, particleScan) then
        Engine:SetActionStatus("Triangulate: maximizing area")
        return
    end

    -- 6. Collect best Token or Particle Target inside field (or global FastTweenToRares)
    local bestToken, tokenScore = getBestToken(fieldCFrame.Position, fieldSize, hrp.Position, particleScan.hazards, sproutLootMode, activeBossLoot)
    if activeBossLoot and State.LootOnlyIfDropped ~= false and not bestToken and (nowClock - (activeBossLoot.killedAt or nowClock)) >= 2.5 then
        Engine._bossLoot = nil
        Engine._mondoLootUntil = 0
        return
    end
    local bestParticlePos: Vector3? = nil
    local bestParticleKind: string? = nil
    local bestParticleInst: Instance? = nil
    local bestParticleScore = -math.huge

    for _, pTarget in ipairs(particleScan.targets) do
        if not isPositionNearHazard(pTarget.pos, particleScan.hazards) then
            local dist = (pTarget.pos - hrp.Position).Magnitude
            local score = pTarget.priority - dist
            if score > bestParticleScore then
                bestParticleScore = score
                bestParticlePos = pTarget.pos
                bestParticleKind = pTarget.kind
                bestParticleInst = (pTarget :: any).inst
            end
        end
    end

    -- Duped token (Token Link) focus cap: camp it for at most SmileyWait seconds
    if bestToken and bestToken.Parent then
        local frontDecal = bestToken:FindFirstChild("FrontDecal")
        local linkTexture = if frontDecal and frontDecal:IsA("Decal") then frontDecal.Texture else ""
        if linkTexture == TOKEN_LINK_TEXTURE then
            local nowFocus = os.clock()
            local cap = tonumber(State.SmileyWait) or 2
            local focus = Engine._tokenLinkFocus
            if focus and focus.part == bestToken then
                if nowFocus - focus.at >= cap then
                    Engine._tokenLinkSkipPart = bestToken
                    Engine._tokenLinkSkipUntil = nowFocus + cap
                    Engine._tokenLinkFocus = nil
                    bestToken = nil
                end
            else
                Engine._tokenLinkFocus = { part = bestToken, at = nowFocus }
            end
        else
            Engine._tokenLinkFocus = nil
        end
    end

    if bestToken and bestToken.Parent and tokenScore >= bestParticleScore then
        local isRareTarget = false
        if State.FastTweenToRares then
            local tokenLabel = tostring(bestToken:GetAttribute("TokenName") or bestToken:GetAttribute("Name") or "")
            local isSticker = bestToken:FindFirstChild("Spots") ~= nil
            if isSticker or (tokenLabel ~= "" and type(State.RaresList) == "table" and isInSelectedList(State.RaresList, tokenLabel)) then
                isRareTarget = true
            end
        end
        if isRareTarget then
            Engine._fastTweenBoost = true
            dispatchMove(CFrame.new(bestToken.Position.X, bestToken.Position.Y + 3, bestToken.Position.Z), "Tween", bestToken)
        else
            dispatchMove(CFrame.new(bestToken.Position.X, bestToken.Position.Y, bestToken.Position.Z), "Walk", bestToken)
        end
        return
    elseif bestParticlePos then
        if (hrp.Position - bestParticlePos).Magnitude > 3.5 then
            if (bestParticleKind == "StarShower" or bestParticleKind == "Meteor") and State.FastShowerTween then
                Engine._fastTweenBoost = true
                dispatchMove(CFrame.new(bestParticlePos.X, fieldCFrame.Position.Y, bestParticlePos.Z), "Tween")
            elseif bestParticleKind == "Coconut" and State.FastCoconutTween then
                Engine._fastTweenBoost = true
                dispatchMove(CFrame.new(bestParticlePos.X, fieldCFrame.Position.Y, bestParticlePos.Z), "Tween")
            else
                dispatchMove(CFrame.new(bestParticlePos.X, fieldCFrame.Position.Y, bestParticlePos.Z), "Walk", bestParticleInst)
            end
        elseif bestParticleKind == "Petal" and bestParticleInst then
            Engine._collectedTokens[bestParticleInst] = os.clock() + 2.5
        end
        return
    end

    -- 7. Pattern or Wander within field bounds when idle (always Walk on field)
    if not sproutLootMode and not activeBossLoot then
        Engine:SetActionStatus("Farming: " .. tostring(fieldName))
    end
    local now = os.clock()
    if now - Engine._lastWanderTime >= WANDER_INTERVAL then
        Engine._lastWanderTime = now
        if State.UsePattern and isInSelectedList(State.NatroAllowedFields, fieldName) then
            local patPos = getNextPatternPoint(fieldCFrame, fieldSize)
            if not isPositionNearHazard(patPos, particleScan.hazards) then
                dispatchMove(CFrame.new(patPos), "Walk")
                return
            end
        end
        local halfX = math.max((fieldSize.X * 0.5) - 6, 6)
        local halfZ = math.max((fieldSize.Z * 0.5) - 6, 6)

        for _ = 1, 6 do
            local offsetX = (math.random() * 2 - 1) * halfX
            local offsetZ = (math.random() * 2 - 1) * halfZ
            local wanderPos = Vector3.new(fieldCFrame.Position.X + offsetX, fieldCFrame.Position.Y, fieldCFrame.Position.Z + offsetZ)

            if not isPositionNearHazard(wanderPos, particleScan.hazards) then
                dispatchMove(CFrame.new(wanderPos), "Walk")
                break
            end
        end
    end
end

-- Character Death & Respawn Handler
local function bindCharacter(character: Model)
    Engine._isRespawning = false
    Engine._defaultWalkSpeed = nil

    local humanoid = character:WaitForChild("Humanoid", 10) :: Humanoid?
    if not humanoid or not Engine._running then
        return
    end

    Engine._defaultWalkSpeed = humanoid.WalkSpeed

    Cleanup:AddConnection(humanoid.Died:Connect(function()
        Engine._isRespawning = true
        Engine._converting = false
        Engine:CancelMovement()

        if Engine._running then
            local newChar = LocalPlayer.CharacterAdded:Wait()
            if Engine._running and newChar then
                newChar:WaitForChild("HumanoidRootPart", 10)
                Engine._isRespawning = false
            end
        end
    end))
end

local SPRINKLER_COUNTS: { [string]: number } = {
    ["supreme saturator"] = 1,
    ["diamond drencher"] = 4,
    ["golden gusher"] = 3,
    ["silver soaker"] = 2,
    ["basic sprinkler"] = 1,
}

local function detectPlayerSprinklerCount(): number
    local now = os.clock()
    if Engine._cachedSprinklerCount and (now - (Engine._cachedSprinklerCountAt or 0)) < 1.0 then
        return Engine._cachedSprinklerCount
    end
    if type(Engine._questStats) == "table" and type(Engine._questStats.EquippedSprinkler) == "string" then
        local lower = string.lower(Engine._questStats.EquippedSprinkler)
        for key, cnt in pairs(SPRINKLER_COUNTS) do
            if string.find(lower, key, 1, true) then
                Engine._cachedSprinklerCount = cnt
                Engine._cachedSprinklerCountAt = now
                return cnt
            end
        end
    end
    local gadgets = Workspace:FindFirstChild("Gadgets")
    if gadgets then
        for _, g in ipairs(gadgets:GetChildren()) do
            local owner = g:FindFirstChild("Owner")
            local isMine = owner and owner:IsA("ObjectValue") and owner.Value == LocalPlayer
            if isMine then
                local lower = string.lower(g.Name)
                for key, cnt in pairs(SPRINKLER_COUNTS) do
                    if string.find(lower, key, 1, true) then
                        Engine._cachedSprinklerCount = cnt
                        Engine._cachedSprinklerCountAt = now
                        return cnt
                    end
                end
            end
        end
    end
    local plrStats = LocalPlayer and LocalPlayer:FindFirstChild("PlayerStats")
    local eqSprinkler = plrStats and plrStats:FindFirstChild("Sprinkler")
    if eqSprinkler and eqSprinkler:IsA("StringValue") then
        local lower = string.lower(eqSprinkler.Value)
        for key, cnt in pairs(SPRINKLER_COUNTS) do
            if string.find(lower, key, 1, true) then
                Engine._cachedSprinklerCount = cnt
                Engine._cachedSprinklerCountAt = now
                return cnt
            end
        end
    end
    return Engine._cachedSprinklerCount or 1
end

local function stepAutoSprinkler()
    if not State.AutoSprinkler then
        Engine._lastSprinklerField = nil
        Engine._sprinklersPlaced = 0
        Engine._lastSprinklerAt = 0
        return
    end
    local hrp = getRootPart()
    local hum = getHumanoid()
    if not hrp or not hum or hum.FloorMaterial == Enum.Material.Air then
        return
    end
    local currentField = getNearestFieldName(hrp.Position)
    if not currentField then
        return
    end
    local fieldCF, fieldSize = getFieldData(currentField)
    local flatDist = Vector3.new(hrp.Position.X - fieldCF.Position.X, 0, hrp.Position.Z - fieldCF.Position.Z).Magnitude
    if flatDist <= math.max(fieldSize.X, fieldSize.Z) * 0.5 + 4 and math.abs(hrp.Position.Y - fieldCF.Position.Y) <= 20 then
        local now = os.clock()
        if Engine._lastSprinklerField ~= currentField then
            if (now - (Engine._lastSprinklerAt or 0)) >= 0.65 then
                Engine._lastSprinklerField = currentField
                Engine._sprinklersPlaced = 1
                Engine._lastSprinklerAt = now
                firePlayerActive("Sprinkler Builder")
            end
        else
            local targetCount = detectPlayerSprinklerCount()
            local placed = Engine._sprinklersPlaced or 1
            if placed < targetCount and (now - (Engine._lastSprinklerAt or 0)) >= 0.65 then
                Engine._sprinklersPlaced = placed + 1
                Engine._lastSprinklerAt = now
                firePlayerActive("Sprinkler Builder")
            end
        end
    else
        Engine._lastSprinklerField = nil
        Engine._sprinklersPlaced = 0
    end
end

local function parseTimerSeconds(txt: string): number
    local h, m, s = string.match(txt, "(%d+):(%d+):(%d+)")
    if h and m and s then
        return (tonumber(h) or 0) * 3600 + (tonumber(m) or 0) * 60 + (tonumber(s) or 0)
    end
    local m2, s2 = string.match(txt, "(%d+):(%d+)")
    if m2 and s2 then
        return (tonumber(m2) or 0) * 60 + (tonumber(s2) or 0)
    end
    local sOnly = string.match(txt, "^%s*(%d+)s%s*$")
    if sOnly then
        return tonumber(sOnly) or math.huge
    end
    return math.huge
end

local BOOSTER_STAGGER = 900 -- 15m boost duration: avoid burning all boosters at once

local TOY_COOLDOWNS: { [string]: number } = {
    ["Gummy Beacon"] = 14400,
    ["Wealth Clock"] = 3600,
    ["Honeystorm"] = 14400,
    ["Sprout Summoner"] = 57600,
    ["Mythic Meteor Shower"] = 79200,
    ["Blueberry Dispenser"] = 14400,
    ["Honey Dispenser"] = 3600,
    ["Strawberry Dispenser"] = 14400,
    ["Treat Dispenser"] = 3600,
    ["Coconut Dispenser"] = 14400,
    ["Free Ant Pass Dispenser"] = 7200,
    ["Free Robo Pass Dispenser"] = 79200,
    ["Free Royal Jelly Dispenser"] = 79200,
    ["Glue Dispenser"] = 79200,
    ["Field Booster"] = 2700,
    ["Blue Field Booster"] = 2700,
    ["Red Field Booster"] = 2700,
}

local TOY_TOGGLES = {
    { key = "AutoGummyBeacon", toy = "Gummy Beacon" },
    { key = "AutoWealthClock", toy = "Wealth Clock" },
    { key = "AutoHoneystorm", toy = "Honeystorm" },
    { key = "AutoSproutSummoner", toy = "Sprout Summoner" },
    { key = "AutoMeteorShower", toy = "Mythic Meteor Shower" },
    { key = "Toy_BlueberryDispenser", toy = "Blueberry Dispenser" },
    { key = "Toy_HoneyDispenser", toy = "Honey Dispenser" },
    { key = "Toy_StrawberryDispenser", toy = "Strawberry Dispenser" },
    { key = "Toy_TreatDispenser", toy = "Treat Dispenser" },
    { key = "Toy_CoconutDispenser", toy = "Coconut Dispenser" },
    { key = "Toy_AntPassDispenser", toy = "Free Ant Pass Dispenser" },
    { key = "Toy_RoboPassDispenser", toy = "Free Robo Pass Dispenser" },
    { key = "Toy_RoyalJellyDispenser", toy = "Free Royal Jelly Dispenser" },
    { key = "Toy_GlueDispenser", toy = "Glue Dispenser" },
}

local function isToyOnWorldCooldown(toyName: string): boolean
    local toys = Workspace:FindFirstChild("Toys")
    local toyModel = toys and toys:FindFirstChild(toyName)
    if not toyModel then
        return false
    end
    for _, desc in ipairs(toyModel:GetDescendants()) do
        if desc:IsA("TextLabel") and desc.Visible then
            local bb = desc:FindFirstAncestorWhichIsA("BillboardGui")
            local sg = desc:FindFirstAncestorWhichIsA("SurfaceGui")
            local guiOk = (not bb or bb.Enabled) and (not sg or sg.Enabled)
            if guiOk then
                local secs = parseTimerSeconds(desc.Text or "")
                if secs < math.huge and secs > 0 then
                    return true
                end
            end
        end
    end
    return false
end

local function isToyReady(toyName: string, now: number): boolean
    local lastFired = Engine._toyLastFired[toyName]
    local cooldown = TOY_COOLDOWNS[toyName] or 300
    if lastFired and (now - lastFired) < cooldown then
        return false
    end
    return not isToyOnWorldCooldown(toyName)
end

local function getEligibleBoosters(): { string }
    if State.AutoQuest then
        return { "Field Booster", "Blue Field Booster", "Red Field Booster" }
    end
    local wantBlue = false
    local wantRed = false
    local function markField(fieldName: any)
        if type(fieldName) == "string" and fieldName ~= "" and fieldName ~= "None" then
            local color = FIELD_COLORS[fieldName]
            if color == "Blue" then
                wantBlue = true
            elseif color == "Red" then
                wantRed = true
            end
        end
    end
    markField(State.SelectedField or "Sunflower Field")
    if State.FarmMultipleFields then
        markField(State.Field2)
        markField(State.Field3)
    end
    local out = {}
    if wantBlue then
        table.insert(out, "Blue Field Booster")
    end
    if wantRed then
        table.insert(out, "Red Field Booster")
    end
    table.insert(out, "Field Booster")
    return out
end

function Engine:ResetToyTimers()
    table.clear(self._toyLastFired)
    self._lastBoosterAt = nil
end

local function stepToys()
    local autoToys = State.AutoToys == true
    local autoBoosters = State.AutoBoosters == true
    if not autoToys and not autoBoosters then
        return
    end
    -- GatherInterrupt off means toys wait for a quiet moment instead of cutting the gather
    if State.ToysGatherInterrupt == false and (Engine._isMoving or Engine._converting) then
        return
    end
    local events = ReplicatedStorage:FindFirstChild("Events")
    local toyEvent = events and events:FindFirstChild("ToyEvent")
    if not toyEvent or not toyEvent:IsA("RemoteEvent") then
        return
    end
    local now = os.clock()
    if autoToys then
        for _, entry in ipairs(TOY_TOGGLES) do
            if State[entry.key] and isToyReady(entry.toy, now) then
                Engine._toyLastFired[entry.toy] = now
                pcall(function()
                    toyEvent:FireServer(entry.toy)
                end)
            end
        end
    end
    if autoBoosters and (not Engine._lastBoosterAt or (now - Engine._lastBoosterAt) >= BOOSTER_STAGGER) then
        for _, booster in ipairs(getEligibleBoosters()) do
            if isToyReady(booster, now) then
                Engine._toyLastFired[booster] = now
                Engine._lastBoosterAt = now
                pcall(function()
                    toyEvent:FireServer(booster)
                end)
                break
            end
        end
    end
end

local stepAutoPlanters: () -> ()

local MEMORY_MATCH_GAMES = {
    { key = "AutoMemoryMatch", toy = "Memory Match", gameType = "Basic" },
    { key = "AutoMegaMM", toy = "Mega Memory Match", gameType = "BadgeGuild" },
    { key = "AutoNightMM", toy = "Night Memory Match", gameType = "Night" },
    { key = "AutoExtremeMM", toy = "Extreme Memory Match", gameType = "35Zone" },
}

local function findOpenMemoryMatchBoard(): GuiObject?
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then
        return nil
    end
    for _, gui in ipairs(pg:GetChildren()) do
        if gui:IsA("ScreenGui") and gui.Enabled then
            for _, desc in ipairs(gui:GetDescendants()) do
                if desc:IsA("GuiObject") and desc.Visible then
                    local lname = string.lower(desc.Name)
                    if string.find(lname, "memory", 1, true) then
                        local btnCount = 0
                        for _, sub in ipairs(desc:GetDescendants()) do
                            if (sub:IsA("ImageButton") or sub:IsA("TextButton")) and sub.Visible then
                                local bname = string.lower(sub.Name)
                                if not string.find(bname, "close", 1, true) and not string.find(bname, "exit", 1, true) then
                                    btnCount += 1
                                end
                            end
                        end
                        if btnCount >= 4 then
                            return desc
                        end
                    end
                end
            end
        end
    end
    return nil
end

local function getMemoryCardSignature(card: GuiObject): (boolean, string)
    local parts: { string } = {}
    if card:IsA("ImageButton") and card.Image ~= "" then
        table.insert(parts, "self:" .. card.Image)
    end
    for _, desc in ipairs(card:GetDescendants()) do
        if desc:IsA("GuiObject") and desc.Visible then
            local dname = string.lower(desc.Name)
            if not string.find(dname, "back", 1, true) and not string.find(dname, "cover", 1, true) then
                if (desc:IsA("ImageLabel") or desc:IsA("ImageButton")) and desc.Image ~= "" then
                    table.insert(parts, desc.Image)
                elseif desc:IsA("TextLabel") and desc.Text ~= "" and desc.Text ~= "?" then
                    table.insert(parts, "txt:" .. desc.Text)
                end
            end
        end
    end
    if #parts == 0 then
        return false, ""
    end
    table.sort(parts)
    return true, table.concat(parts, "|")
end

local function clickMemoryCard(card: GuiObject)
    local clicked = false
    local firesig = (getgenv and getgenv().firesignal) or (rawget(_G, "firesignal"))
    if type(firesig) == "function" then
        local ok = pcall(function()
            firesig((card :: any).MouseButton1Click)
        end)
        if ok then
            clicked = true
        end
        pcall(function()
            firesig((card :: any).Activated)
        end)
    end
    if not clicked then
        local events = ReplicatedStorage:FindFirstChild("Events")
        local mmEvent = events and events:FindFirstChild("MemoryMatchEvent")
        if mmEvent and mmEvent:IsA("RemoteEvent") then
            pcall(function()
                mmEvent:FireServer(tonumber(card.Name) or card.Name)
            end)
        end
    end
end

local function stepMemoryMatch()
    local anyEnabled = State.AutoMemoryMatch or State.AutoMegaMM or State.AutoNightMM or State.AutoExtremeMM
    if not anyEnabled then
        if Engine._mmActiveBoard ~= nil then
            table.clear(Engine._mmKnownCards)
            Engine._mmActiveBoard = nil
        end
        return
    end

    local now = os.clock()
    local board = findOpenMemoryMatchBoard()
    if board then
        Engine._lastMMActiveAt = now
        Engine:SetActionStatus("Memory Match: solving")
        if Engine._mmActiveBoard ~= board then
            table.clear(Engine._mmKnownCards)
            Engine._mmActiveBoard = board
        end

        local cards: { GuiObject } = {}
        local sigCounts: { [string]: number } = {}
        local cardSigs: { [GuiObject]: string } = {}
        for _, desc in ipairs(board:GetDescendants()) do
            if (desc:IsA("ImageButton") or desc:IsA("TextButton")) and desc.Visible and desc.Active then
                local bname = string.lower(desc.Name)
                if not string.find(bname, "close", 1, true) and not string.find(bname, "exit", 1, true) then
                    table.insert(cards, desc)
                    local hasFace, sig = getMemoryCardSignature(desc)
                    if hasFace then
                        cardSigs[desc] = sig
                        sigCounts[sig] = (sigCounts[sig] or 0) + 1
                    end
                end
            end
        end

        -- Any signature shared by > 2 cards is the shared card-back graphic
        local faceUpSet: { [GuiObject]: string } = {}
        for _, card in ipairs(cards) do
            local sig = cardSigs[card]
            if sig and (sigCounts[sig] or 0) <= 2 then
                faceUpSet[card] = sig
                Engine._mmKnownCards[card] = sig
            end
        end

        if (now - (Engine._lastMMClickAt or 0)) < 0.55 then
            return
        end

        -- Group active cards by remembered face signature
        local bySig: { [string]: { GuiObject } } = {}
        for _, card in ipairs(cards) do
            local knownSig = Engine._mmKnownCards[card]
            if knownSig then
                local bucket = bySig[knownSig]
                if not bucket then
                    bucket = {}
                    bySig[knownSig] = bucket
                end
                table.insert(bucket, card)
            end
        end

        -- Prune destroyed or removed cards from memory
        local liveCards: { [GuiObject]: boolean } = {}
        for _, c in ipairs(cards) do
            liveCards[c] = true
        end
        for cachedCard in pairs(Engine._mmKnownCards) do
            if not liveCards[cachedCard :: any] then
                Engine._mmKnownCards[cachedCard] = nil
            end
        end

        -- 1. If a known pair exists, complete it (never click a 3rd card if pair is already face-up)
        for _, pair in pairs(bySig) do
            if #pair >= 2 then
                if faceUpSet[pair[1]] and faceUpSet[pair[2]] then
                    return
                end
                local targetCard = pair[1]
                if faceUpSet[pair[1]] and not faceUpSet[pair[2]] then
                    targetCard = pair[2]
                elseif faceUpSet[pair[2]] and not faceUpSet[pair[1]] then
                    targetCard = pair[1]
                end
                Engine._lastMMClickAt = now
                clickMemoryCard(targetCard)
                return
            end
        end

        -- 2. Otherwise reveal an unknown card
        for _, card in ipairs(cards) do
            if not Engine._mmKnownCards[card] and not faceUpSet[card] then
                Engine._lastMMClickAt = now
                clickMemoryCard(card)
                return
            end
        end
        return
    end

    if Engine._mmActiveBoard ~= nil then
        table.clear(Engine._mmKnownCards)
        Engine._mmActiveBoard = nil
    end

    if (now - (Engine._lastMMCheckAt or 0)) < 1.5 then
        return
    end
    Engine._lastMMCheckAt = now

    if Engine._converting or Engine._isMoving then
        return
    end

    local hrp = getRootPart()
    if not hrp then
        return
    end
    local toysFolder = Workspace:FindFirstChild("Toys")
    if not toysFolder then
        return
    end
    local events = ReplicatedStorage:FindFirstChild("Events")
    local toyEvent = events and events:FindFirstChild("ToyEvent")

    for _, entry in ipairs(MEMORY_MATCH_GAMES) do
        if State[entry.key] and isToyReady(entry.toy, now) then
            local toyModel = toysFolder:FindFirstChild(entry.toy)
            if toyModel then
                local plat = toyModel:FindFirstChild("Platform") or toyModel
                local pos = getInstancePosition(plat)
                if pos then
                    if (hrp.Position - pos).Magnitude > 14 then
                        dispatchMove(CFrame.new(pos + Vector3.new(0, 3, 0)), nil, toyModel)
                    else
                        Engine._toyLastFired[entry.toy] = now
                        -- Exact Atlas live remote protocol: MemoryMatchEvent:FireServer({ Action = "Start", GameType = ... })
                        local mmEvent = events and events:FindFirstChild("MemoryMatchEvent")
                        if mmEvent and mmEvent:IsA("RemoteEvent") and entry.gameType then
                            pcall(function()
                                mmEvent:FireServer({ Action = "Start", GameType = entry.gameType })
                            end)
                        end
                        if toyEvent and toyEvent:IsA("RemoteEvent") then
                            pcall(function()
                                toyEvent:FireServer(entry.toy)
                            end)
                        end
                        local prompt = toyModel:FindFirstChildWhichIsA("ProximityPrompt", true)
                        local firePrompt = (getgenv and getgenv().fireproximityprompt) or rawget(_G, "fireproximityprompt")
                        if prompt and type(firePrompt) == "function" then
                            pcall(firePrompt, prompt)
                        end
                    end
                    break
                end
            end
        end
    end
end

-- Engine Lifecycle
function Engine:Start()
    if self._running then
        return
    end
    self._running = true
    self._isRespawning = false
    self._converting = false
    self._safeZonesApplied = nil
    self._lastSprinklerField = nil
    self._sprinklersPlaced = 0
    self._lastSprinklerAt = 0
    self._cannonDisabled = false
    self._questRefreshGen = (self._questRefreshGen or 0) + 1
    local startGen = self._questRefreshGen
    task.spawn(function()
        local events = ReplicatedStorage:FindFirstChild("Events")
        local ret = events and events:FindFirstChild("RetrievePlayerStats")
        if ret and ret:IsA("RemoteFunction") then
            local ok, res = pcall(function() return ret:InvokeServer() end)
            if ok and type(res) == "table" and Engine._questRefreshGen == startGen then
                Engine._questStats = res
            end
        end
    end)

    local _, _, initialHoney = getCoreStats()
    self._startTime = os.clock()
    self._startHoney = initialHoney
    self._lastHoney = initialHoney > 0 and initialHoney or nil
    self._sessionHoney = 0

    if LocalPlayer.Character then
        task.spawn(bindCharacter, LocalPlayer.Character)
    end
    task.spawn(claimFreeHive)

    pcall(function()
        local VirtualUser = game:GetService("VirtualUser")
        Cleanup:AddConnection(LocalPlayer.Idled:Connect(function()
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new())
            end)
        end))
    end)

    Cleanup:AddConnection(LocalPlayer.CharacterAdded:Connect(function(newCharacter)
        if self._running then
            task.spawn(bindCharacter, newCharacter)
        end
    end))

    -- Track live planter numeric IDs & owners from PlanterModelLoad / PlanterModelUnload for exact remote harvesting
    pcall(function()
        local events = ReplicatedStorage:FindFirstChild("Events")
        local loadEv = events and events:FindFirstChild("PlanterModelLoad")
        local unloadEv = events and events:FindFirstChild("PlanterModelUnload")
        if loadEv and loadEv:IsA("RemoteEvent") then
            Cleanup:AddConnection(loadEv.OnClientEvent:Connect(function(id, owner, pos, planterName)
                if type(id) == "number" and typeof(pos) == "Vector3" then
                    Engine._planterRecords[id] = {
                        id = id,
                        owner = owner,
                        pos = pos,
                        name = tostring(planterName or "Planter"),
                        field = getNearestFieldName(pos) or "Unknown",
                    }
                end
            end))
        end
        if unloadEv and unloadEv:IsA("RemoteEvent") then
            Cleanup:AddConnection(unloadEv.OnClientEvent:Connect(function(id)
                if type(id) == "number" then
                    Engine._planterRecords[id] = nil
                end
            end))
        end
    end)

    Cleanup:AddConnection(RunService.Heartbeat:Connect(function()
        if not self._running or self._isRespawning then
            return
        end

        updateSafeZones(State.SafeZones ~= false)
        updateHoneyTracker()
        updateWalkSpeed()
        stepAntiLag()
        if State.StopEverything then
            Engine._converting = false
            return
        end
        if Engine._isMoving and not Engine._activeTween and (os.clock() - (Engine._moveStartedAt or 0)) > 15 then
            Engine:CancelMovement()
        end
        stepAutoSprinkler()
        stepAutoPlanters()
        stepAutoPlantSprout()
        stepBadges()
        stepAutoQuest()
        stepAutoMask()
        stepAutoGiftedBasic()
        stepStickers()
        stepToys()
        stepMemoryMatch()
        triggerAutoDig()
        stepAutoFarm()
    end))
end

function Engine:Stop()
    if not self._running then
        return
    end
    self._running = false
    self._isRespawning = false
    self._converting = false

    self:CancelMovement()
    destroyFlyConstraints()
    updateSafeZones(false)

    table.clear(self._trackedSpikes)
    table.clear(self._lingeringSpikes)
    table.clear(self._collectedTokens)
    table.clear(self._mmKnownCards)
    self._mmActiveBoard = nil
    self._lastMMActiveAt = 0
    self._activeCombatMob = nil
    self._pendingSpawner = nil
    self._mondoLootKilledAt = nil
    self._bossLoot = nil
    self._tokenLinkFocus = nil
    self._tokenLinkSkipUntil = 0
    self._bloomPoppedUntil = 0
    self._questRefreshGen = (self._questRefreshGen or 0) + 1
    self._questRefreshing = false
    self._questCacheAt = nil
    self._tokenLinkSkipPart = nil

    local hum = getHumanoid()
    if hum and self._defaultWalkSpeed then
        hum.WalkSpeed = self._defaultWalkSpeed
    end

    Cleanup:Destroy()
end

function Engine:GetSpawnerTimers(): { [string]: string }
    local result: { [string]: string } = {}
    local spawners = Workspace:FindFirstChild("MonsterSpawners")
    local monsters = Workspace:FindFirstChild("Monsters")

    local function isMobAlive(keyword: string): boolean
        if not monsters then
            return false
        end
        for _, mob in ipairs(monsters:GetChildren()) do
            if string.find(string.lower(mob.Name), keyword, 1, true) then
                local mobHum = mob:FindFirstChildOfClass("Humanoid")
                if not mobHum or mobHum.Health > 0 then
                    return true
                end
            end
        end
        return false
    end

    local function readSpawnerStatus(spawnerKeys: { string }, aliveKeyword: string): string
        if isMobAlive(aliveKeyword) then
            return "⚔️ Alive"
        end
        if not spawners then
            return "✅"
        end
        local bestTimer: string? = nil
        local bestSecs = math.huge
        local foundAny = false
        for _, spawner in ipairs(spawners:GetChildren()) do
            local nameLower = string.lower(spawner.Name)
            local matched = false
            for _, k in ipairs(spawnerKeys) do
                if string.find(nameLower, k, 1, true) then
                    matched = true
                    break
                end
            end
            if matched then
                foundAny = true
                local spTimer: string? = nil
                for _, desc in ipairs(spawner:GetDescendants()) do
                    if desc:IsA("TextLabel") and desc.Visible then
                        local bb = desc:FindFirstAncestorWhichIsA("BillboardGui")
                        if not bb or bb.Enabled then
                            local txt = desc.Text or ""
                            local full = string.match(txt, "%d+:%d+:%d+") or string.match(txt, "%d+:%d+") or string.match(txt, "^%s*%d+s%s*$")
                            if full then
                                spTimer = full
                                break
                            end
                        end
                    end
                end
                if not spTimer then
                    return "✅"
                else
                    local secs = parseTimerSeconds(spTimer)
                    if secs < bestSecs then
                        bestSecs = secs
                        bestTimer = spTimer
                    end
                end
            end
        end
        if not foundAny then
            return "✅"
        end
        return bestTimer or "✅"
    end

    result["Commando Chick"] = readSpawnerStatus({ "commando" }, "commando")
    result["Coconut Crab"] = readSpawnerStatus({ "coconutcrab", "coconut crab" }, "coconut crab")
    result["Tunnel Bear"] = readSpawnerStatus({ "tunnelbear", "tunnel bear" }, "tunnel bear")
    result["King Beetle"] = readSpawnerStatus({ "king beetle" }, "king beetle")
    result["Stump Snail"] = readSpawnerStatus({ "stumpsnail", "stump snail" }, "stump snail")
    result["Werewolf"] = readSpawnerStatus({ "werewolf" }, "werewolf")
    result["Spider"] = readSpawnerStatus({ "spider" }, "spider")
    result["Mantis"] = readSpawnerStatus({ "mantis" }, "mantis")
    result["Scorpion"] = readSpawnerStatus({ "rosebush", "scorpion" }, "scorpion")
    result["Ladybug"] = readSpawnerStatus({ "ladybug", "mushroombush" }, "ladybug")
    result["Rhino Beetle"] = readSpawnerStatus({ "rhino", "pineapplebeetle" }, "rhino")

    if isMobAlive("mondo") then
        result["Mondo Chick"] = "⚔️ Alive"
    else
        local okTime, srvTime = pcall(function()
            return Workspace:GetServerTimeNow()
        end)
        local unixNow = if okTime and type(srvTime) == "number" and srvTime > 0 then math.floor(srvTime) else os.time()
        local secUntil = (3600 - (unixNow % 3600)) % 3600
        local mins = math.floor(secUntil / 60)
        local secs = secUntil % 60
        result["Mondo Chick"] = string.format("%02d:%02d", mins, secs)
    end

    return result
end

local NECTAR_BEST_FIELDS: { [string]: { string } } = {
    Comforting = { "Pine Tree Forest", "Bamboo Field", "Dandelion Field" },
    Motivating = { "Stump Field", "Rose Field", "Spider Field", "Mushroom Field" },
    Satisfying = { "Pumpkin Patch", "Pineapple Patch", "Sunflower Field" },
    Refreshing = { "Coconut Field", "Strawberry Field", "Blue Flower Field" },
    Invigorating = { "Pepper Patch", "Mountain Top Field", "Cactus Field", "Clover Field" },
}

local NECTAR_NAMES = { "Comforting", "Motivating", "Satisfying", "Refreshing", "Invigorating" }

local NECTAR_PLANTER_ORDER: { [string]: { string } } = {
    Blue = {
        "Hydroponic Planter",
        "Blue Clay Planter",
        "The Planter Of Plenty",
        "Petal Planter",
        "Pesticide Planter",
        "Candy Planter",
        "Tacky Planter",
        "Plastic Planter",
    },
    Red = {
        "Heat-Treated Planter",
        "Red Clay Planter",
        "The Planter Of Plenty",
        "Petal Planter",
        "Pesticide Planter",
        "Candy Planter",
        "Tacky Planter",
        "Plastic Planter",
    },
    White = {
        "The Planter Of Plenty",
        "Petal Planter",
        "Pesticide Planter",
        "Candy Planter",
        "Tacky Planter",
        "Plastic Planter",
    },
}

local function normalizePlanterName(name: string): string
    local cleaned = string.lower(string.gsub(name, "%s+", ""))
    cleaned = string.gsub(cleaned, "planter$", "")
    return cleaned
end

local function getCurrentNectarHours(necName: string): number?
    local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local sg = pg and pg:FindFirstChild("ScreenGui")
    if not sg then
        return nil
    end
    for _, desc in ipairs(sg:GetDescendants()) do
        if desc:IsA("TextLabel") and desc.Visible and type(desc.Text) == "string" then
            if string.find(desc.Text, necName, 1, true) then
                local secs = parseTimerSeconds(desc.Text)
                if secs < math.huge then
                    return secs / 3600
                end
            end
        end
    end
    return nil
end

local function pickBestNectarPlanter(fieldName: string, activePlanters: { [string]: boolean }): string?
    local allowedRaw = State.NectarAllowedPlanters
    local allowedList: { string } = {}
    local allowedSet: { [string]: boolean } = {}
    if type(allowedRaw) == "table" then
        for k, v in pairs(allowedRaw) do
            if type(k) == "number" and type(v) == "string" and v ~= "" and v ~= "None" then
                if not allowedSet[v] then
                    allowedSet[v] = true
                    table.insert(allowedList, v)
                end
            elseif type(k) == "string" and v == true and k ~= "" and k ~= "None" then
                if not allowedSet[k] then
                    allowedSet[k] = true
                    table.insert(allowedList, k)
                end
            end
        end
    end

    if #allowedList == 0 then
        local color = FIELD_COLORS[fieldName] or "White"
        local order = NECTAR_PLANTER_ORDER[color] or NECTAR_PLANTER_ORDER.White
        for _, candidate in ipairs(order) do
            if not activePlanters[normalizePlanterName(candidate)] then
                return candidate
            end
        end
        return nil
    end

    local color = FIELD_COLORS[fieldName] or "White"
    local order = NECTAR_PLANTER_ORDER[color] or NECTAR_PLANTER_ORDER.White
    for _, candidate in ipairs(order) do
        if allowedSet[candidate] and not activePlanters[normalizePlanterName(candidate)] then
            return candidate
        end
    end
    for _, candidate in ipairs(allowedList) do
        if not activePlanters[normalizePlanterName(candidate)] then
            return candidate
        end
    end
    return nil
end

local function getActivePlanterBulbs(): { { bulb: BasePart, pct: number, field: string, name: string, smoking: boolean } }
    local out = {}
    local plantersFolder = Workspace:FindFirstChild("Planters")
    if not plantersFolder then
        return out
    end
    local models: { { name: string, pos: Vector3 } } = {}
    for _, ch in ipairs(plantersFolder:GetChildren()) do
        if ch.Name ~= "PlanterBulb" then
            local pos = getInstancePosition(ch)
            if pos then
                table.insert(models, { name = ch.Name, pos = pos })
            end
        end
    end
    for _, ch in ipairs(plantersFolder:GetChildren()) do
        if ch.Name == "PlanterBulb" and ch:IsA("BasePart") then
            local gp = ch:FindFirstChild("GrowthPercent")
            local pct = 0
            if gp and (gp:IsA("NumberValue") or gp:IsA("IntValue")) then
                pct = if gp.Value <= 1.05 then gp.Value * 100 else gp.Value
            end
            local spores = ch:FindFirstChild("PuffshroomSpores")
            local smoke = ch:FindFirstChild("Smoke")
            local smoking = (spores ~= nil and spores:IsA("ParticleEmitter") and spores.Enabled)
                or (smoke ~= nil and smoke:IsA("ParticleEmitter") and smoke.Enabled)
            local field = getNearestFieldName(ch.Position) or "Unknown"
            local pName = "Planter"
            local bestDist = 18
            for _, m in ipairs(models) do
                local d = (m.pos - ch.Position).Magnitude
                if d < bestDist then
                    bestDist = d
                    pName = m.name
                end
            end
            table.insert(out, { bulb = ch, pct = pct, field = field, name = pName, smoking = smoking })
        end
    end
    return out
end

function Engine:GetPlanterTimers(): { string }
    local bulbs = getActivePlanterBulbs()
    if #bulbs == 0 then
        return { "No active planters" }
    end
    local lines = {}
    for _, b in ipairs(bulbs) do
        table.insert(lines, string.format("%s: %.1f%% (%s)", b.name, math.clamp(b.pct, 0, 100), b.field))
    end
    return lines
end

stepAutoPlanters = function()
    if not State.AutoPlanters or Engine._converting then
        return
    end
    local now = os.clock()
    if Engine._lastPlanterStepAt and (now - Engine._lastPlanterStepAt) < 2.5 then
        return
    end
    Engine._lastPlanterStepAt = now

    local hrp = getRootPart()
    if not hrp then
        return
    end

    local bulbs = getActivePlanterBulbs()
    local method = tostring(State.PlanterMethod or "Manual")
    local harvPct = 100
    local noSmoke = false
    if method == "Nectar" then
        harvPct = tonumber(State.NectarHarvVal) or 100
        noSmoke = State.NectarNoSmoke == true
    elseif method == "Cycles" then
        harvPct = tonumber(State.CycleHarvVal) or 100
        noSmoke = State.CycleNoSmoke == true
    end

    -- 1. Harvest ready planters (cancels active field token walk so it actually goes to harvest)
    for idx, b in ipairs(bulbs) do
        local slotHarvEnabled = if method == "Manual" then State["PlanterHarvest" .. math.min(idx, 3)] == true else true
        local slotHarvPct = if method == "Manual" then (tonumber(State["PlanterHarvVal" .. math.min(idx, 3)]) or 100) else harvPct
        local slotNoSmoke = if method == "Manual" then State["PlanterNoSmoke" .. math.min(idx, 3)] == true else noSmoke
        if slotHarvEnabled and b.pct >= slotHarvPct and not (slotNoSmoke and b.smoking) then
            Engine._planterHarvestCooldown = Engine._planterHarvestCooldown or {}
            if Engine._planterHarvestCooldown[b.bulb] and now < Engine._planterHarvestCooldown[b.bulb] then
                continue
            end
            local targetPos = b.bulb.Position
            if (hrp.Position - targetPos).Magnitude > 12 then
                if Engine._isMoving then
                    Engine:CancelMovement()
                end
                Engine:SetActionStatus("Planter: moving to harvest " .. tostring(b.name))
                dispatchMove(CFrame.new(targetPos + Vector3.new(0, 3, 0)))
                return
            end
            Engine._planterHarvestCooldown[b.bulb] = now + 15
            local firePrompt = (getgenv and getgenv().fireproximityprompt) or rawget(_G, "fireproximityprompt")
            local plantersFolder = Workspace:FindFirstChild("Planters")
            if plantersFolder and type(firePrompt) == "function" then
                for _, desc in ipairs(plantersFolder:GetDescendants()) do
                    if desc:IsA("ProximityPrompt") then
                        local pPos = desc.Parent and getInstancePosition(desc.Parent)
                        if not pPos or (pPos - targetPos).Magnitude <= 22 then
                            pcall(firePrompt, desc)
                        end
                    end
                end
            end
            local events = ReplicatedStorage:FindFirstChild("Events")
            local collectEv = events and events:FindFirstChild("PlanterModelCollect")
            if collectEv and collectEv:IsA("RemoteEvent") then
                -- Match exact numeric planter ID from PlanterModelLoad (preferring our own planter)
                local matchedId: number? = nil
                local bestIdDist = 20
                for pid, rec in pairs(Engine._planterRecords or {}) do
                    if rec.owner == nil or rec.owner == LocalPlayer then
                        local d = (rec.pos - targetPos).Magnitude
                        if d < bestIdDist then
                            bestIdDist = d
                            matchedId = pid
                        end
                    end
                end
                if matchedId ~= nil then
                    pcall(function() collectEv:FireServer(matchedId) end)
                else
                    local shortName = string.gsub(tostring(b.name), "%s*Planter$", "")
                    pcall(function() collectEv:FireServer(b.name) end)
                    if shortName ~= "" and shortName ~= b.name then
                        pcall(function() collectEv:FireServer(shortName) end)
                    end
                end
            end
            -- Only confirm harvest, degrade field, and enter loot mode if the bulb actually disappears
            local bulbRef, fieldRef, nameRef = b.bulb, b.field, b.name
            task.delay(0.9, function()
                if not bulbRef or not bulbRef.Parent then
                    Engine:SetActionStatus("Planter: harvested " .. tostring(nameRef) .. " (" .. tostring(fieldRef) .. ")")
                    if fieldRef and fieldRef ~= "Unknown" then
                        Engine._degradedFields[fieldRef] = os.clock() + 3600
                    end
                    Engine._bossLoot = {
                        pos = targetPos,
                        radius = 45,
                        killedAt = os.clock(),
                        untilAt = os.clock() + 12,
                        prioTokenLink = false,
                        noTokenLink = false,
                        ignoreTreats = true,
                    }
                else
                    -- Still exists (likely not yours or server rejected): back off so we don't stall here
                    if Engine._planterHarvestCooldown then
                        Engine._planterHarvestCooldown[bulbRef] = os.clock() + 45
                    end
                end
            end)
            return
        end
    end

    if Engine._isMoving then
        return
    end
    if Engine._bossLoot and now < (Engine._bossLoot.untilAt or 0) then
        return
    end

    -- 2. Plant if slots available (< 3)
    if #bulbs >= 3 then
        return
    end
    local occupiedFields: { [string]: boolean } = {}
    local activePlanters: { [string]: boolean } = {}
    for _, b in ipairs(bulbs) do
        occupiedFields[b.field] = true
        local norm = normalizePlanterName(b.name)
        if norm ~= "" then
            activePlanters[norm] = true
        end
    end

    local desiredPlanter: string? = nil
    local desiredField: string? = nil

    if method == "Manual" then
        for i = 1, 3 do
            if State["PlanterPlant" .. i] then
                local p = tostring(State["PlanterName" .. i] or "None")
                local f = tostring(State["PlanterField" .. i] or "Dandelion Field")
                if p ~= "None" and not occupiedFields[f] and not activePlanters[normalizePlanterName(p)] and isFieldUnlocked(f) then
                    desiredPlanter = p
                    desiredField = f
                    break
                end
            end
        end
    elseif method == "Cycles" then
        for i = 1, 3 do
            local p = tostring(State["CyclePlanter" .. i] or "None")
            local f = tostring(State["CycleField" .. i] or "Dandelion Field")
            if p ~= "None" and not occupiedFields[f] and not activePlanters[normalizePlanterName(p)] and isFieldUnlocked(f) then
                desiredPlanter = p
                desiredField = f
                break
            end
        end
    elseif method == "Nectar" then
        local nectarCandidates: { { name: string, idx: number, prio: number, needsMore: boolean } } = {}
        for idx, nec in ipairs(NECTAR_NAMES) do
            if State["FarmNectar_" .. nec] ~= false then
                local prio = tonumber(State["NectarPriority_" .. nec]) or idx
                local minHours = tonumber(State["NectarMinHours_" .. nec]) or 16
                local curHours = getCurrentNectarHours(nec) or 0
                table.insert(nectarCandidates, {
                    name = nec,
                    idx = idx,
                    prio = prio,
                    needsMore = curHours < minHours,
                })
            end
        end
        table.sort(nectarCandidates, function(a, b)
            if a.needsMore ~= b.needsMore then
                return a.needsMore
            end
            if a.prio ~= b.prio then
                return a.prio < b.prio
            end
            return a.idx < b.idx
        end)
        for _, entry in ipairs(nectarCandidates) do
            for _, f in ipairs(NECTAR_BEST_FIELDS[entry.name]) do
                local isDegraded = (not State.NectarIgnoreDeg) and Engine._degradedFields[f] and now < Engine._degradedFields[f]
                if not occupiedFields[f] and not isDegraded and isFieldUnlocked(f) and isInSelectedList(State.NectarAllowedFields, f) then
                    local pName = pickBestNectarPlanter(f, activePlanters)
                    if pName then
                        desiredPlanter = pName
                        desiredField = f
                        break
                    end
                end
            end
            if desiredField then break end
        end
    end

    if desiredPlanter and desiredField then
        local normP = normalizePlanterName(desiredPlanter)
        if activePlanters[normP] then
            return
        end
        Engine._planterTryAt = Engine._planterTryAt or {}
        if Engine._planterTryAt[normP] and (now - Engine._planterTryAt[normP]) < 20 then
            return
        end
        local fCF = getFieldData(desiredField)
        if (hrp.Position - fCF.Position).Magnitude > 14 then
            Engine:SetActionStatus("Planter: moving to " .. tostring(desiredField) .. " for " .. tostring(desiredPlanter))
            dispatchMove(fCF)
            return
        end
        Engine._planterTryAt[normP] = now
        Engine:SetActionStatus("Planter: placing " .. tostring(desiredPlanter) .. " on " .. tostring(desiredField))
        firePlayerActive(desiredPlanter)
    end
end

return Engine
end)()

-- ============================================================================
-- UI Wiring (Never V0.3 — 1-to-1 Atlas v1.0 layout)
-- ============================================================================

if type(getgenv) == "function" then
    local env = getgenv()
    if type(env._NeverDestroy) == "function" then
        pcall(env._NeverDestroy)
    end
end

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local State = NeverEngine.State

local Window = NeverUI:CreateWindow({
    Title = "Never",
    Version = NEVER_VERSION,
})

local FeatureToggles = {}
local BoundControls = {}
local function registerBound(key, ctrl, onApply, toUI)
    if key and ctrl then
        table.insert(BoundControls, { key = key, ctrl = ctrl, onApply = onApply, toUI = toUI })
    end
    return ctrl
end

local function addToggle(section, title, default, callback, isFeature, info)
    local toggle = section:AddToggle({
        Title = title,
        Default = default,
        Callback = callback,
        Info = info,
    })
    if isFeature then
        table.insert(FeatureToggles, toggle)
    end
    return toggle
end

-- 1. Home
local HomeTab = Window:AddTab("Home", "⌂")
local HomeSec = HomeTab:AddSection("Home", "full", true)
local UptimeLabel = HomeSec:AddLabel("Uptime: 00:00:00")
local ServerUptimeLabel = HomeSec:AddLabel("Server Uptime: 00:00:00")
HomeSec:AddSpacer(20)
local HoneyLabel = HomeSec:AddLabel("Session Honey: 0")
local HphLabel = HomeSec:AddLabel("Honey per Hour: 0")

local setShowConsole
local showConsoleToggle
local stopToggle
stopToggle = registerBound("StopEverything", addToggle(HomeSec, "Stop Everything", false, function(val)
    State.StopEverything = val == true
    if val then
        NeverEngine:CancelMovement()
        NeverEngine._converting = false
        NeverEngine:SetActionStatus("Paused (Stop Everything)")
    else
        NeverEngine:SetActionStatus("Resumed")
    end
end, false))

HomeSec:AddButton({
    Title = "Open Console",
    Callback = function()
        if setShowConsole then
            setShowConsole(true)
        end
        if showConsoleToggle then
            pcall(function()
                showConsoleToggle:Set(true, true)
            end)
        end
    end,
})

HomeSec:AddButton({
    Title = "Serverhop (Small Server)",
    Callback = function()
        task.spawn(function()
            local httpService = game:GetService("HttpService")
            local teleportService = game:GetService("TeleportService")
            local url = string.format(
                "https://games.roblox.com/v1/games/%s/servers/Public?sortOrder=Asc&limit=100",
                tostring(game.PlaceId)
            )
            local okFetch, raw = pcall(function()
                return game:HttpGet(url)
            end)
            if not okFetch or type(raw) ~= "string" then
                local reqFn = (type(request) == "function" and request)
                    or (type(http_request) == "function" and http_request)
                    or (syn and type(syn.request) == "function" and syn.request)
                if reqFn then
                    local okReq, res = pcall(reqFn, { Url = url, Method = "GET" })
                    if okReq and type(res) == "table" then
                        raw = res.Body or res.body
                        okFetch = type(raw) == "string"
                    end
                end
            end
            if not okFetch or type(raw) ~= "string" then
                Window:Notify("Serverhop", "Failed to fetch server list.", 3)
                return
            end
            local okDecode, data = pcall(httpService.JSONDecode, httpService, raw)
            if not okDecode or type(data) ~= "table" or type(data.data) ~= "table" then
                Window:Notify("Serverhop", "Failed to parse server list.", 3)
                return
            end
            local targetId = nil
            for _, srv in ipairs(data.data) do
                if type(srv) == "table" and type(srv.id) == "string" and srv.id ~= game.JobId then
                    local playing = tonumber(srv.playing) or 0
                    local maxPlayers = tonumber(srv.maxPlayers) or math.huge
                    if playing < maxPlayers then
                        targetId = srv.id
                        break
                    end
                end
            end
            if not targetId then
                Window:Notify("Serverhop", "No available small server found.", 3)
                return
            end
            Window:Notify("Serverhop", "Joining small server...", 3)
            local okTp = pcall(function()
                teleportService:TeleportToPlaceInstance(game.PlaceId, targetId, LocalPlayer)
            end)
            if not okTp then
                Window:Notify("Serverhop", "Teleport failed.", 3)
            end
        end)
    end,
})

-- 2. Farming
local FarmingTab = Window:AddTab("Farming", "⌂")

-- Defaults below reproduce atlas_ui_dump_farming.json (Atlas' saved default config).
State.SelectedField = "Dandelion Field"
State.FarmPrecise = true
State.FarmCoconuts = true
State.FarmShowers = true
State.AutoConvert = true
State.StandInPrecise = true

local ATLAS_FIELDS = {
    "Bamboo Field",
    "Blue Flower Field",
    "Cactus Field",
    "Clover Field",
    "Coconut Field",
    "Dandelion Field",
    "Mountain Top Field",
    "Mushroom Field",
    "Pepper Patch",
    "Pine Tree Forest",
    "Pineapple Patch",
    "Pumpkin Patch",
    "Rose Field",
    "Spider Field",
    "Strawberry Field",
    "Stump Field",
    "Sunflower Field",
}

local FIELD_OPTIONS = {
    "None",
    "Bamboo Field",
    "Blue Flower Field",
    "Cactus Field",
    "Clover Field",
    "Coconut Field",
    "Dandelion Field",
    "Mountain Top Field",
    "Mushroom Field",
    "Pepper Patch",
    "Pine Tree Forest",
    "Pineapple Patch",
    "Pumpkin Patch",
    "Rose Field",
    "Spider Field",
    "Strawberry Field",
    "Stump Field",
    "Sunflower Field",
}

local STOP_ON_STOP_EVERYTHING = {
    AutoFarm = true,
    AutoDig = true,
    AutoSprinkler = true,
    FarmSprouts = true,
    AutoPlantSprouts = true,
    FarmPuffshrooms = true,
    AutoGuidingStar = true,
    CollectHiddenStickers = true,
    KillVicious = true,
    KillWindy = true,
    KillCommando = true,
    KillCrab = true,
    KillTunnelBear = true,
    KillKingBeetle = true,
    KillMondo = true,
    CollectMondoLoot = true,
    PrepareMondo = true,
    KillAphid = true,
    RunWithoutAutofarm = true,
    AutoClaimBadges = true,
    UsePattern = true,
    FarmBadges = true,
    WalkSpeedEnabled = true,
    DynamicWalkSpeed = true,
    UseRedCannon = true,
    UseJumpShortcuts = true,
    UsePortals = true,
    AutoPlanters = true,
    AutoQuest = true,
    AutoToys = true,
    AutoBoosters = true,
    AutoMemoryMatch = true,
    AutoMegaMM = true,
    AutoNightMM = true,
    AutoExtremeMM = true,
    AutoConvert = true,
    ConvertBalloons = true,
    AutoHoneyMask = true,
    AutoDiamondMask = true,
    AutoDemonMask = true,
    AutoGiftedBasic = true,
    AutoStickerStacker = true,
    AutoDeleteStickers = true,
}

local function flagToggle(section, title, key, default, info)
    local initial = State[key]
    if initial == nil then
        initial = default == true
        State[key] = initial
    end
    local isStoppable = STOP_ON_STOP_EVERYTHING[key] == true
    local toggle = addToggle(section, title, initial, function(val)
        State[key] = val
        if key == "AutoFarm" and not val then
            NeverEngine:CancelMovement()
        end
    end, isStoppable, info)
    return registerBound(key, toggle)
end

local FarmSec = FarmingTab:AddSection("Farming", "left", true)
registerBound("SelectedField", FarmSec:AddDropdown({
    Title = "Field",
    Options = ATLAS_FIELDS,
    Default = State.SelectedField,
    Callback = function(val)
        State.SelectedField = val
        NeverEngine:CancelMovement()
    end,
}))
local Field2Dropdown = registerBound("Field2", FarmSec:AddDropdown({
    Title = "Field 2",
    Options = FIELD_OPTIONS,
    Default = "None",
    Callback = function(val)
        State.Field2 = val
    end,
}))
local Field3Dropdown = registerBound("Field3", FarmSec:AddDropdown({
    Title = "Field 3",
    Options = FIELD_OPTIONS,
    Default = "None",
    Callback = function(val)
        State.Field3 = val
    end,
}))
local FieldIntervalSlider = registerBound("FieldInterval", FarmSec:AddSlider({
    Title = "Field Interval (minutes)",
    Min = 0,
    Max = 60,
    Default = 10,
    Callback = function(val)
        State.FieldInterval = val
    end,
}))
local function updateMultiFieldVisibility(enabled)
    local vis = enabled == true
    Field2Dropdown:SetVisible(vis)
    Field3Dropdown:SetVisible(vis)
    FieldIntervalSlider:SetVisible(vis)
end
updateMultiFieldVisibility(State.FarmMultipleFields == true)
flagToggle(FarmSec, "Autofarm", "AutoFarm", false)
flagToggle(FarmSec, "Auto Sprinkler", "AutoSprinkler", false)
flagToggle(FarmSec, "Auto Dig", "AutoDig", false)

local FarmSettings = FarmingTab:AddSection("Farm Settings", "left", true)
flagToggle(FarmSettings, "Auto Pop Star", "AutoPopStar", true)
flagToggle(FarmSettings, "Auto Scorching Star", "AutoScorchingStar", true)
registerBound("MaxScorchingScore", FarmSettings:AddSlider({
    Title = "Maximum Scorching Score",
    Min = 0,
    Max = 100,
    Default = 0,
    Callback = function(val)
        State.MaxScorchingScore = val
    end,
}))
flagToggle(FarmSettings, "Auto Line Up X-Flame", "AutoLineUpXFlame", false)
flagToggle(FarmSettings, "Auto Gummy Star", "AutoGummyStar", true)
flagToggle(FarmSettings, "Farm Blooms", "FarmBlooms", false)
flagToggle(FarmSettings, "Farm Petals", "FarmPetals", true)
flagToggle(FarmSettings, "Farm Bubbles", "FarmBubbles", false)
flagToggle(FarmSettings, "Farm Leaves", "FarmLeaves", false)
flagToggle(FarmSettings, "Farm Coconuts", "FarmCoconuts", true)
flagToggle(FarmSettings, "Farm Combo Coconuts", "FarmComboCoconuts", true, "Prioritizes combo coconuts when active.")
registerBound("MaxComboAmount", FarmSettings:AddSlider({
    Title = "Maximum Combo Amount",
    Min = 0,
    Max = 100,
    Default = 0,
    Callback = function(val)
        State.MaxComboAmount = val
    end,
}))
flagToggle(FarmSettings, "Change Field During Combo (Alt)", "ChangeFieldDuringCombo", false)
flagToggle(FarmSettings, "Farm Duped Tokens", "FarmDupedTokens", true)
registerBound("SmileyWait", FarmSettings:AddSlider({
    Title = "Smiley Token Wait Duration (secs)",
    Min = 0,
    Max = 8,
    Default = 4,
    Callback = function(val)
        State.SmileyWait = val
    end,
}))
flagToggle(FarmSettings, "Farm Fires", "FarmFires", false)
flagToggle(FarmSettings, "Farm Fireflies", "FarmFireflies", false)
flagToggle(FarmSettings, "Farm Fuzz Bombs", "FarmFuzzBombs", false)
flagToggle(FarmSettings, "Farm Marks", "FarmMarks", false)
flagToggle(FarmSettings, "Farm Meteor Showers", "FarmMeteorShowers", false)
flagToggle(FarmSettings, "Farm Precise", "FarmPrecise", true)
flagToggle(FarmSettings, "Farm Precise Mark", "FarmPreciseMark", true)
flagToggle(FarmSettings, "Track Precise", "TrackPrecise", false, "Tracks Precise Bee targets across the field.")
registerBound("PreciseMin", FarmSettings:AddSlider({
    Title = "Minimum Time Left To Farm Precise (secs)",
    Min = 0,
    Max = 60,
    Default = 30,
    Callback = function(val)
        State.PreciseMin = val
    end,
}))
flagToggle(FarmSettings, "Farm Puppy Ball", "FarmPuppyBall", true)
flagToggle(FarmSettings, "Farm Showers", "FarmShowers", true)
flagToggle(FarmSettings, "Farm Triangulate", "FarmTriangulate", false)
flagToggle(FarmSettings, "Farm Under Clouds", "FarmUnderClouds", true)
flagToggle(FarmSettings, "Farm Under Balloons", "FarmUnderBalloons", false)
flagToggle(FarmSettings, "Ignore Honey Tokens", "IgnoreHoneyTokens", false)
flagToggle(FarmSettings, "Ignore Treats", "IgnoreTreats", false)
flagToggle(FarmSettings, "Prioritize Token Links", "PrioritizeTokenLinks", true)
flagToggle(FarmSettings, "Farm Near Position", "FarmNearPosition", false)
registerBound("FieldPosition", FarmSettings:AddDropdown({
    Title = "Field Position",
    Options = { "Left", "Right", "Center" },
    Default = "Left",
    Width = 200,
    Callback = function(val)
        State.FieldPosition = val
    end,
}))
registerBound("PriorityTokens", FarmSettings:AddDropdown({
    Title = "Priority Tokens",
    Options = {
        "Baby Love", "Bitterberry", "Blue Boost", "Blueberry", "Coconut", "Festive Gift",
        "Flame Fuel", "Focus", "Fuzz Bombs", "Gingerbread Bear", "Haste", "Honey",
        "Honey Mark", "Inferno", "Inflate Balloon", "Mark Surge", "Melody", "Neonberry",
        "Pineapple", "Pollen Haze", "Pollen Mark", "Red Boost", "Snowflake", "Strawberry",
        "Summon Frog", "Sunflower Seed", "Surprise Party", "Target Practice", "Tornado", "Triangulate",
    },
    Width = 200,
    Multi = true,
    Icons = false,
    Callback = function(list)
        State.PriorityTokens = list
    end,
}))
registerBound("AllowedDupedTokens", FarmSettings:AddDropdown({
    Title = "Allowed Duped Tokens",
    Options = {
        "Baby Love", "Blue Boost", "Festive Gift", "Flame Fuel", "Focus", "Fuzz Bombs",
        "Haste", "Honey Mark", "Inferno", "Inflate Balloon", "Mark Surge", "Melody",
        "Pollen Haze", "Pollen Mark", "Red Boost", "Summon Frog", "Surprise Party",
        "Target Practice", "Tornado", "Triangulate",
    },
    Width = 200,
    Multi = true,
    Icons = false,
    Callback = function(list)
        State.AllowedDupedTokens = list
    end,
}))

local ConvertSettings = FarmingTab:AddSection("Convert Settings", "left", true)
flagToggle(ConvertSettings, "Convert Honey", "AutoConvert", true)
registerBound("ConvertHoneyAt", ConvertSettings:AddSlider({
    Title = "Convert Honey At",
    Min = 0,
    Max = 100,
    Default = 100,
    Callback = function(val)
        State.ConvertHoneyAt = val
    end,
}))
flagToggle(ConvertSettings, "Convert Hive Balloon", "ConvertBalloons", false)
registerBound("ConvertBalloonAt", ConvertSettings:AddSlider({
    Title = "Convert Balloon At (blessing minutes)",
    Min = 0,
    Max = 60,
    Default = 30,
    Callback = function(val)
        State.ConvertBalloonAt = val
    end,
}))
flagToggle(ConvertSettings, "Wait Before Converting", "WaitBeforeConverting", false)
registerBound("ConvertWaitTime", ConvertSettings:AddSlider({
    Title = "Time To Wait (seconds)",
    Min = 0,
    Max = 64,
    Default = 15,
    Callback = function(val)
        State.ConvertWaitTime = val
    end,
}))
flagToggle(ConvertSettings, "Stand In Precise Crosshair", "StandInPrecise", true)
registerBound("StandInPreciseAt", ConvertSettings:AddSlider({
    Title = "Stand In Precise Crosshair At",
    Min = 0,
    Max = 100,
    Default = 75,
    Callback = function(val)
        State.StandInPreciseAt = val
    end,
}))
flagToggle(ConvertSettings, "Use Coconut To Convert", "UseCoconutConvert", false)
registerBound("CoconutAt", ConvertSettings:AddSlider({
    Title = "Use Coconut At Percentage",
    Min = 0,
    Max = 100,
    Default = 85,
    Callback = function(val)
        State.CoconutAt = val
    end,
}))
flagToggle(ConvertSettings, "Instant Convert", "InstantConvert", false)
registerBound("InstantConvertType", ConvertSettings:AddDropdown({
    Title = "Instant Convert Type",
    Options = { "Micro Converter", "Ticket Converters", "Whirligig" },
    Default = "Micro Converter",
    Width = 250,
    Icons = false,
    Callback = function(val)
        State.InstantConvertType = val
    end,
}))
flagToggle(ConvertSettings, "Auto Honey Mask For Balloon", "AutoHoneyMask", false)
registerBound("DefaultMask", ConvertSettings:AddDropdown({
    Title = "Default Mask",
    Options = { "Demon Mask", "Diamond Mask", "Gummy Mask", "Bubble Mask", "Fire Mask" },
    Default = "Diamond Mask",
    Width = 250,
    Icons = false,
    Callback = function(val)
        State.DefaultMask = val
    end,
}))
flagToggle(ConvertSettings, "Collect Festive Blessing", "CollectFestiveBlessing", false)
flagToggle(ConvertSettings, "Convert Only When In Field", "ConvertOnlyInField", false)
flagToggle(ConvertSettings, "Convert Balloon When Bag Full", "ConvertBalloonBagFull", false)
flagToggle(ConvertSettings, "Convert Balloon When Bag Full + 6x Bubble Bloat", "ConvertBalloonBubbleBloat", false)
flagToggle(ConvertSettings, "Use Enzymes For Converting Balloon", "UseEnzymesBalloon", false)
flagToggle(ConvertSettings, "Reset When Converting", "ResetWhenConverting", false)

local GuidingStar = FarmingTab:AddSection("Guiding Star Settings", "left", true)
flagToggle(GuidingStar, "Auto Guiding Star", "AutoGuidingStar", false)
registerBound("GuidingAllowedFields", GuidingStar:AddDropdown({
    Title = "Allowed Fields",
    Options = ATLAS_FIELDS,
    Width = 200,
    Multi = true,
    SelectAll = true,
    Callback = function(list)
        State.GuidingAllowedFields = list
    end,
}))

local Natro = FarmingTab:AddSection("Natro Patterns", "left", false)
flagToggle(Natro, "Use Pattern", "UsePattern", false)
registerBound("NatroPattern", Natro:AddDropdown({
    Title = "Pattern",
    Options = { "CornerXSnake", "Tideshift", "Diamond", "Square", "E_lol" },
    Default = "CornerXSnake",
    Width = 200,
    Icons = false,
    Callback = function(val)
        State.NatroPattern = val
    end,
}))
registerBound("NatroPatternStart", Natro:AddDropdown({
    Title = "Pattern Start",
    Options = { "Top Left", "Top Right", "Center", "Bottom Left", "Bottom Right" },
    Default = "Center",
    Width = 200,
    Icons = false,
    Callback = function(val)
        State.NatroPatternStart = val
    end,
}))
registerBound("NatroSprinklerPos", Natro:AddDropdown({
    Title = "Sprinkler Position",
    Options = { "Top", "Center", "Bottom" },
    Default = "Center",
    Width = 200,
    Icons = false,
    Callback = function(val)
        State.NatroSprinklerPos = val
    end,
}))
registerBound("NatroAllowedFields", Natro:AddDropdown({
    Title = "Allowed Fields",
    Options = ATLAS_FIELDS,
    Width = 200,
    Multi = true,
    SelectAll = true,
    Callback = function(list)
        State.NatroAllowedFields = list
    end,
}))
registerBound("PatternLength", Natro:AddTextBox({
    Title = "Pattern Length",
    Width = 200,
    Default = "6",
    Callback = function(val)
        State.PatternLength = tonumber(val) or 6
    end,
}))
registerBound("PatternWidth", Natro:AddTextBox({
    Title = "Pattern Width",
    Width = 200,
    Default = "4",
    Callback = function(val)
        State.PatternWidth = tonumber(val) or 4
    end,
}))
Natro:AddButton({
    Title = "Export Pattern",
    Callback = function()
        Window:Notify("Never", "Pattern export is not available in V0.3.", 3)
    end,
})

local FaceSettings = FarmingTab:AddSection("Face Settings", "left", true)
flagToggle(FaceSettings, "Face Balloons During Tidal Surge", "FaceBalloons", false)
flagToggle(FaceSettings, "Face Golden Balloons During Tidal Surge", "FaceGoldenBalloons", false)
flagToggle(FaceSettings, "Face Bubbles", "FaceBubbles", false)
flagToggle(FaceSettings, "Face Golden Bubbles", "FaceGoldenBubbles", false)
flagToggle(FaceSettings, "Face Blooms", "FaceBlooms", false)
flagToggle(FaceSettings, "Face Center", "FaceCenter", false)
flagToggle(FaceSettings, "Face Fires", "FaceFires", false)
flagToggle(FaceSettings, "Refresh Flames", "RefreshFlames", false)
flagToggle(FaceSettings, "Farm With Shift Lock", "FarmShiftLock", false)
registerBound("FaceMethod", FaceSettings:AddDropdown({
    Title = "Face Method",
    Options = { "Shift Lock", "BodyGyro" },
    Default = "BodyGyro",
    Width = 200,
    Icons = false,
    Callback = function(val)
        State.FaceMethod = val
    end,
}))
registerBound("ShiftLockDirection", FaceSettings:AddDropdown({
    Title = "Shift Lock Direction",
    Options = { "North", "East", "South", "West" },
    Default = "South",
    Width = 200,
    Icons = false,
    Callback = function(val)
        State.ShiftLockDirection = val
    end,
}))

local SproutSettings = FarmingTab:AddSection("Sprout Settings", "right", true)
flagToggle(SproutSettings, "Farm Sprouts", "FarmSprouts", false)
registerBound("SproutAllowedFields", SproutSettings:AddDropdown({
    Title = "Allowed Fields",
    Options = ATLAS_FIELDS,
    Width = 200,
    Multi = true,
    SelectAll = true,
    Callback = function(list)
        State.SproutAllowedFields = list
    end,
}))
registerBound("SproutRarity", SproutSettings:AddDropdown({
    Title = "Sprout Rarity",
    Options = { "Basic", "Rare", "Moon", "Gummy", "Epic+" },
    Width = 200,
    Multi = true,
    SelectAll = true,
    Icons = false,
    Callback = function(list)
        State.SproutRarity = list
    end,
}))
flagToggle(SproutSettings, "Auto Plant Sprouts", "AutoPlantSprouts", false)
flagToggle(SproutSettings, "Collect Tokens", "CollectTokens", true)
flagToggle(SproutSettings, "Plant During Day Only", "PlantDayOnly", false)
flagToggle(SproutSettings, "Plant During Night Only", "PlantNightOnly", false)
registerBound("PlantAmount", SproutSettings:AddTextBox({
    Title = "Amount To Plant",
    Full = true,
    Default = "",
    Callback = function(val)
        State.PlantAmount = tonumber(val) or 0
    end,
}))
local AmountLeftLabel = SproutSettings:AddLabel("Amount Left: ?")

local Puffshrooms = FarmingTab:AddSection("Puffshrooms", "right", true)
flagToggle(Puffshrooms, "Farm Puffshrooms", "FarmPuffshrooms", false)
flagToggle(Puffshrooms, "High Level Priority", "PuffHighLevelPriority", false)
flagToggle(Puffshrooms, "Maintain 100x Blessing", "PuffMaintainBlessing", false)
registerBound("PuffMinLevel", Puffshrooms:AddSlider({
    Title = "Minimum Level",
    Min = 1,
    Max = 30,
    Default = 1,
    Callback = function(val)
        State.PuffMinLevel = val
    end,
}))
registerBound("PuffMaxLevel", Puffshrooms:AddSlider({
    Title = "Maximum Level",
    Min = 1,
    Max = 30,
    Default = 15,
    Callback = function(val)
        State.PuffMaxLevel = val
    end,
}))
registerBound("PuffMinTime", Puffshrooms:AddSlider({
    Title = "Minimum Time (seconds)",
    Min = 1,
    Max = 60,
    Default = 30,
    Callback = function(val)
        State.PuffMinTime = val
    end,
}))
registerBound("PuffMinRarity", Puffshrooms:AddDropdown({
    Title = "Minimum Rarity",
    Options = { "Common", "Rare", "Epic" },
    Default = "Common",
    Width = 200,
    Icons = false,
    Callback = function(val)
        State.PuffMinRarity = val
    end,
}))
registerBound("PuffAllowedFields", Puffshrooms:AddDropdown({
    Title = "Allowed Fields",
    Options = ATLAS_FIELDS,
    Width = 200,
    Multi = true,
    SelectAll = true,
    Callback = function(list)
        State.PuffAllowedFields = list
    end,
}))
registerBound("PuffPriorityFields", Puffshrooms:AddDropdown({
    Title = "Priority Fields",
    Options = ATLAS_FIELDS,
    Width = 200,
    Multi = true,
    ShowValue = false,
    Callback = function(val)
        State.PuffPriorityFields = val
    end,
}))

local FollowPlayer = FarmingTab:AddSection("Follow Player", "right", true)
FollowPlayer:AddLabel("This will not work if hide other players is enabled")
local function getPlayerOptions()
    local list = {}
    local ok, playersList = pcall(function()
        return Players:GetPlayers()
    end)
    if ok and type(playersList) == "table" then
        for _, plr in ipairs(playersList) do
            if plr ~= LocalPlayer then
                table.insert(list, plr.Name)
            end
        end
    end
    table.sort(list)
    table.insert(list, 1, "None")
    return list
end
local FollowDropdown = registerBound("FollowPlayerName", FollowPlayer:AddDropdown({
    Title = "Follow Player",
    Options = getPlayerOptions(),
    Default = State.FollowPlayerName or "None",
    Width = 200,
    Icons = false,
    Callback = function(val)
        State.FollowPlayerName = val
    end,
}))
local cleanupConns = {}
pcall(function()
    cleanupConns.playerAdded = Players.PlayerAdded:Connect(function()
        FollowDropdown:Refresh(getPlayerOptions(), State.FollowPlayerName or "None")
    end)
    cleanupConns.playerRemoving = Players.PlayerRemoving:Connect(function()
        task.defer(function()
            FollowDropdown:Refresh(getPlayerOptions(), State.FollowPlayerName or "None")
        end)
    end)
end)
registerBound("FollowAllowedFields", FollowPlayer:AddDropdown({
    Title = "Allowed Fields",
    Options = ATLAS_FIELDS,
    Width = 200,
    Multi = true,
    SelectAll = true,
    Callback = function(list)
        State.FollowAllowedFields = list
    end,
}))

local Badges = FarmingTab:AddSection("Badges", "right", true)
flagToggle(Badges, "Farm Badges", "FarmBadges", false)
flagToggle(Badges, "Auto Claim Badges", "AutoClaimBadges", false)
local BSS_BADGES = {
    "Ability", "Bamboo", "Battle", "Blue Flower", "Cactus", "Clover", "Coconut",
    "Dandelion", "Goo", "Honey", "Mushroom", "Pepper", "Pine Tree", "Pineapple",
    "Playtime", "Pumpkin", "Quest", "Rose", "Spider", "Strawberry", "Stump", "Sunflower",
}
if State.AllowedBadges == nil then
    local allBadges = {}
    for i, badge in ipairs(BSS_BADGES) do
        allBadges[i] = badge
    end
    State.AllowedBadges = allBadges
end
registerBound("AllowedBadges", Badges:AddDropdown({
    Title = "Allowed Badges",
    Options = BSS_BADGES,
    Width = 200,
    Multi = true,
    SelectAll = true,
    Callback = function(list)
        State.AllowedBadges = list
    end,
}))
registerBound("BadgePriority", Badges:AddDropdown({
    Title = "Priority",
    Options = { "Highest Level", "Lowest Level", "Lowest Pollen Needed" },
    Default = "Lowest Pollen Needed",
    Width = 200,
    Icons = false,
    Callback = function(val)
        State.BadgePriority = val
    end,
}))

-- 3. Combat (1:1 from atlas_dump_combat_real.json)
local CombatTab = Window:AddTab("Combat", "⚔")
local CombatSec = CombatTab:AddSection("Combat", "left", true)
flagToggle(CombatSec, "Auto Demon Mask", "AutoDemonMask", false)
flagToggle(CombatSec, "Auto Diamond Mask", "AutoDiamondMask", false)
CombatSec:AddDropdown({ Title = "Demon Mask Whitelist", Options = { "Ant Challenge", "Coconut Crab", "Commando Chick", "King Beetle", "Mondo Chick", "Robo Party", "Snowbear", "Stick Bug", "Tunnel Bear", "Vicious Bee" }, Width = 200, Multi = true, Icons = false })
flagToggle(CombatSec, "Auto Stingers", "AutoStingers", false)
CombatSec:AddDropdown({ Title = "Stingers Whitelist", Options = { "Ant Challenge", "Coconut Crab", "Commando Chick", "Mondo Chick", "Robo Party", "Snowbear", "Stick Bug", "Tunnel Bear" }, Width = 200, Multi = true, Icons = false })
flagToggle(CombatSec, "Auto Star Saw", "AutoStarSaw", false, "This is only when 2nd SSA ability is active")
CombatSec:AddDropdown({ Title = "Star Saw Whitelist", Options = { "Ant Challenge", "Coconut Crab", "Commando Chick", "Mondo Chick", "Robo Party", "Snowbear", "Stick Bug", "Tunnel Bear" }, Width = 200, Multi = true, Icons = false })
local BossesSec = CombatTab:AddSection("Bosses", "left", true)
flagToggle(BossesSec, "Wait For Baby Love", "WaitForBabyLove", false)
flagToggle(BossesSec, "Auto Kill Tunnel Bear", "KillTunnelBear", false)
flagToggle(BossesSec, "Auto Kill King Beetle", "KillKingBeetle", false)
flagToggle(BossesSec, "Auto King Beetle Amulet", "AutoKingBeetleAmulet", false)
flagToggle(BossesSec, "Auto Keep Old", "KeepOldKingBeetle", false)
BossesSec:AddButton({ Title = "Configure Amulet", Callback = function() Window:Notify("Never", "Amulet config coming soon.", 2) end })
local MonstersSec = CombatTab:AddSection("Monsters", "left", true)
flagToggle(MonstersSec, "Auto Avoid Mobs", "AvoidViciousSpikes", true)
flagToggle(MonstersSec, "Loot Only If Dropped", "LootOnlyIfDropped", true)
flagToggle(MonstersSec, "Auto Kill Aphid", "KillAphid", true)
flagToggle(MonstersSec, "Auto Kill Ladybug", "KillLadybug", false)
flagToggle(MonstersSec, "Auto Kill Rhino Beetle", "KillRhino", false)
flagToggle(MonstersSec, "Auto Kill Spider", "KillSpider", false)
flagToggle(MonstersSec, "Auto Kill Mantis", "KillMantis", false)
flagToggle(MonstersSec, "Auto Kill Scorpion", "KillScorpion", false)
flagToggle(MonstersSec, "Auto Kill Werewolf", "KillWerewolf", false)
local ViciousSec = CombatTab:AddSection("Vicious Bee", "left", true)
flagToggle(ViciousSec, "Auto Kill Vicious Bee", "KillVicious", false)
flagToggle(ViciousSec, "Gifted Vicious Only", "GiftedViciousOnly", false)
registerBound("ViciousMinLevel", ViciousSec:AddSlider({ Title = "Min Level", Min = 1, Max = 12, Default = 1, Callback = function(v) State.ViciousMinLevel = v end }))
registerBound("ViciousMaxLevel", ViciousSec:AddSlider({ Title = "Max Level", Min = 1, Max = 12, Default = 12, Callback = function(v) State.ViciousMaxLevel = v end }))
local CrabSec = CombatTab:AddSection("Coconut Crab", "left", true)
flagToggle(CrabSec, "Auto Kill Coconut Crab", "KillCrab", false)
registerBound("CrabKillMethod", CrabSec:AddDropdown({ Title = "Kill Method", Options = { "Walk", "Tween" }, Default = "Walk", Width = 200, Icons = false, Callback = function(v) State.CrabKillMethod = v end }))
flagToggle(CrabSec, "Auto Oil", "AutoOilCrab", false)
local MondoSec = CombatTab:AddSection("Mondo Chick", "left", true)
flagToggle(MondoSec, "Auto Kill Mondo Chick", "KillMondo", false)
flagToggle(MondoSec, "Collect Mondo Chick Loot", "CollectMondoLoot", false)
registerBound("MondoKillAtMinutes", MondoSec:AddSlider({ Title = "Time To Kill Mondo Chick At (minutes)", Min = 1, Max = 60, Default = 15, Callback = function(v) State.MondoKillAtMinutes = v end }))
flagToggle(MondoSec, "Prepare To Kill Mondo Chick", "PrepareMondo", false)
registerBound("MondoPrepareSeconds", MondoSec:AddSlider({ Title = "Time Before Spawning (seconds)", Min = 1, Max = 60, Default = 20, Callback = function(v) State.MondoPrepareSeconds = v end }))
local BossTimersSec = CombatTab:AddSection("Boss Timers", "right", true)
local BossTimerLabels = {
    { key = "Commando Chick", label = BossTimersSec:AddLabel("Commando Chick: ✅") },
    { key = "Coconut Crab", label = BossTimersSec:AddLabel("Coconut Crab: ✅") },
    { key = "Tunnel Bear", label = BossTimersSec:AddLabel("Tunnel Bear: ✅") },
    { key = "King Beetle", label = BossTimersSec:AddLabel("King Beetle: ✅") },
    { key = "Stump Snail", label = BossTimersSec:AddLabel("Stump Snail: ✅") },
    { key = "Mondo Chick", label = BossTimersSec:AddLabel("Mondo Chick: --:--") },
}
local MobTimersSec = CombatTab:AddSection("Mob Timers", "right", true)
local MobTimerLabels = {
    { key = "Werewolf", label = MobTimersSec:AddLabel("Werewolf: ✅") },
    { key = "Spider", label = MobTimersSec:AddLabel("Spider: ✅") },
    { key = "Mantis", label = MobTimersSec:AddLabel("Mantis: ✅") },
    { key = "Scorpion", label = MobTimersSec:AddLabel("Scorpion: ✅") },
    { key = "Ladybug", label = MobTimersSec:AddLabel("Ladybug: ✅") },
    { key = "Rhino Beetle", label = MobTimersSec:AddLabel("Rhino Beetle: ✅") },
}
local WindySec = CombatTab:AddSection("Windy Bee", "right", true)
flagToggle(WindySec, "Auto Kill Windy Bee", "KillWindy", false)
flagToggle(WindySec, "Auto Donate Cloud Vials", "AutoDonateCloudVials", false)
registerBound("WindyMinLevel", WindySec:AddSlider({ Title = "Min Level", Min = 1, Max = 25, Default = 1, Callback = function(v) State.WindyMinLevel = v end }))
registerBound("WindyMaxLevel", WindySec:AddSlider({ Title = "Max Level", Min = 1, Max = 25, Default = 25, Callback = function(v) State.WindyMaxLevel = v end }))
local AntSec = CombatTab:AddSection("Ant Challenge", "right", true)
AntSec:AddLabel("Fire cannot be dodged if hide flowers is enabled")
flagToggle(AntSec, "Auto Ant Challenge", "AutoAntChallenge", false)
flagToggle(AntSec, "Auto Buy Ant Pass", "AutoBuyAntPass", false)
flagToggle(AntSec, "Auto Ant Amulet", "AutoAntAmulet", false)
flagToggle(AntSec, "Auto Keep Old", "KeepOldAnt", false)
AntSec:AddButton({ Title = "Configure Amulet", Callback = function() Window:Notify("Never", "Amulet config coming soon.", 2) end })
local StumpSec = CombatTab:AddSection("Stump Snail", "right", true)
flagToggle(StumpSec, "Train Stump Snail", "TrainStumpSnail", false)
flagToggle(StumpSec, "Auto Shell Amulet", "AutoShellAmulet", false)
flagToggle(StumpSec, "Auto Keep Old", "KeepOldShell", false)
StumpSec:AddButton({ Title = "Configure Amulet", Callback = function() Window:Notify("Never", "Amulet config coming soon.", 2) end })
local CommandoSec = CombatTab:AddSection("Commando Chick", "right", true)
flagToggle(CommandoSec, "Auto Kill Commando Chick", "KillCommando", false)
registerBound("CommandoKillMethod", CommandoSec:AddDropdown({ Title = "Kill Method", Options = { "Walk", "Tween" }, Default = "Walk", Width = 200, Icons = false, Callback = function(v) State.CommandoKillMethod = v end }))
flagToggle(CommandoSec, "Respawn When Shell", "RespawnWhenShell", true)
flagToggle(CommandoSec, "Help Alt", "HelpAltCommando", false)
local StickSec = CombatTab:AddSection("Stick Bug Challenge", "right", true)
flagToggle(StickSec, "Auto Stick Bug", "AutoStickBug", false)
flagToggle(StickSec, "Tween In Circle", "StickTweenCircle", true)
flagToggle(StickSec, "Destroy Totems", "StickDestroyTotems", true)
flagToggle(StickSec, "Collect Loot", "StickCollectLoot", false)
flagToggle(StickSec, "Auto Spawn", "StickAutoSpawn", false)
flagToggle(StickSec, "Use Tickets", "StickUseTickets", false)
flagToggle(StickSec, "Maintain Nymph Blessing", "StickNymphBlessing", false)
flagToggle(StickSec, "Auto Stick Bug Amulet", "AutoStickAmulet", false)
flagToggle(StickSec, "Auto Keep Old", "KeepOldStick", false)
StickSec:AddButton({ Title = "Configure Amulet", Callback = function() Window:Notify("Never", "Amulet config coming soon.", 2) end })
-- 4. Quests (1:1 from atlas_dump_quests_real.json)
local QuestsTab = Window:AddTab("Quests", "☰")
local QuestsMain = QuestsTab:AddSection("Quests", "left", true)
flagToggle(QuestsMain, "Auto Quest", "AutoQuest", false)
QuestsMain:AddDropdown({ Title = "Auto Claim Quests", Options = { "Black Bear", "Brown Bear", "Bucko Bee", "Dapper Bear", "Honey Bee", "Mother Bear", "Onett", "Panda Bear", "Polar Bear", "Riley Bee", "Science Bear", "Spirit Bear" }, Width = 200, Multi = true, Icons = false })
local MainQuestToggles = QuestsTab:AddSection("Main Quest Toggles", "left", true)
for _, b in ipairs({ "Black Bear", "Mother Bear", "Panda Bear", "Science Bear", "Dapper Bear", "Onett", "Spirit Bear" }) do
    flagToggle(MainQuestToggles, "Auto " .. b, "QuestMain_" .. b:gsub(" ", ""), false)
end
local RepQuestToggles = QuestsTab:AddSection("Repeatable Quest Toggles", "left", true)
for _, b in ipairs({ "Black Bear", "Brown Bear", "Bucko Bee", "Riley Bee", "Honey Bee", "Polar Bear" }) do
    flagToggle(RepQuestToggles, "Auto " .. b, "QuestRep_" .. b:gsub(" ", ""), false)
end
local QuestSettingsSec = QuestsTab:AddSection("Quest Settings", "right", true)
QuestSettingsSec:AddDropdown({ Title = "Best Blue Field", Options = { "Bamboo Field", "Blue Flower Field", "Pine Tree Forest", "Stump Field" }, Default = "Pine Tree Forest", Width = 200 })
QuestSettingsSec:AddDropdown({ Title = "Best Red Field", Options = { "Mushroom Field", "Pepper Patch", "Rose Field", "Strawberry Field" }, Default = "Pepper Patch", Width = 200 })
QuestSettingsSec:AddDropdown({ Title = "Best White Field", Options = { "Coconut Field", "Dandelion Field", "Pineapple Patch", "Pumpkin Patch", "Spider Field", "Sunflower Field" }, Default = "Coconut Field", Width = 200 })
QuestSettingsSec:AddDropdown({ Title = "Goo Method", Options = { "Passive", "Gumdrops" }, Default = "Gumdrops", Width = 200, Icons = false })
flagToggle(QuestSettingsSec, "Farm Pollen", "QuestFarmPollen", true)
flagToggle(QuestSettingsSec, "Farm Goo", "QuestFarmGoo", true)
flagToggle(QuestSettingsSec, "Farm Mobs", "QuestFarmMobs", true)
flagToggle(QuestSettingsSec, "Farm Ants", "QuestFarmAnts", false)
flagToggle(QuestSettingsSec, "Farm Rage Tokens", "QuestFarmRage", true)
flagToggle(QuestSettingsSec, "Farm Puffshrooms", "QuestFarmPuff", true)
flagToggle(QuestSettingsSec, "Farm Blooms", "QuestFarmBlooms", false)
flagToggle(QuestSettingsSec, "Do Duped Tokens", "QuestDupedTokens", false)
flagToggle(QuestSettingsSec, "Do Wind Shrine", "QuestWindShrine", false)
flagToggle(QuestSettingsSec, "Do Memory Match", "QuestMemoryMatch", true)
flagToggle(QuestSettingsSec, "Share Jelly Beans", "QuestJellyBeans", false)
flagToggle(QuestSettingsSec, "Craft Items", "QuestCraftItems", false)
flagToggle(QuestSettingsSec, "Use Toys", "QuestUseToys", false)
flagToggle(QuestSettingsSec, "Use Tools", "QuestUseTools", false)
flagToggle(QuestSettingsSec, "Plant Planters", "QuestPlantPlanters", false)
QuestSettingsSec:AddDropdown({ Title = "Allowed Planters", Options = { "Paper Planter", "Plastic Planter", "Candy Planter", "Red Clay Planter", "Blue Clay Planter", "Tacky Planter", "Pesticide Planter", "Petal Planter", "Heat-Treated Planter", "Hydroponic Planter", "The Planter Of Plenty" }, Width = 200, Multi = true, Icons = false })
local FeedSec = QuestsTab:AddSection("Feed Settings", "right", true)
flagToggle(FeedSec, "Feed Bees", "FeedBees", false)
flagToggle(FeedSec, "Level Up Bees", "LevelUpBees", false)
flagToggle(FeedSec, "Purchase Treats To Level Up", "PurchaseTreats", false)
flagToggle(FeedSec, "Use Royal Jelly", "UseRoyalJelly", false)
-- 5. Planters (1:1 from atlas_dump_planters_real.json)
local PlantersTab = Window:AddTab("Planters", "✿")
local PLANTER_TYPES = { "Paper Planter", "Ticket Planter", "Sticker Planter", "Festive Planter", "Plastic Planter", "Candy Planter", "Red Clay Planter", "Blue Clay Planter", "Tacky Planter", "Pesticide Planter", "Petal Planter", "Heat-Treated Planter", "Hydroponic Planter", "The Planter Of Plenty" }
local PLANTER_ICONS = {
    ["None"] = "rbxassetid://10747384394",
    ["Paper Planter"] = "rbxassetid://8310368347",
    ["Ticket Planter"] = "rbxassetid://8346910600",
    ["Sticker Planter"] = "rbxassetid://15742519363",
    ["Festive Planter"] = "rbxassetid://8310370747",
    ["Plastic Planter"] = "rbxassetid://8284642158",
    ["Candy Planter"] = "rbxassetid://8284643507",
    ["Red Clay Planter"] = "rbxassetid://8284644329",
    ["Blue Clay Planter"] = "rbxassetid://8284645953",
    ["Tacky Planter"] = "rbxassetid://8284648621",
    ["Pesticide Planter"] = "rbxassetid://8284650236",
    ["Petal Planter"] = "rbxassetid://8284657454",
    ["Heat-Treated Planter"] = "rbxassetid://8284652694",
    ["Hydroponic Planter"] = "rbxassetid://8284655951",
    ["The Planter Of Plenty"] = "rbxassetid://8310373847",
}
local PlantersMain = PlantersTab:AddSection("Planters", "left", true)
flagToggle(PlantersMain, "Auto Planters", "AutoPlanters", false)
local ManualPlanterSecs = {}
local NectarSec, CyclesSec
local function updatePlanterMethodVisibility(m)
    local mode = tostring(m or State.PlanterMethod or "Manual")
    for _, sec in ipairs(ManualPlanterSecs) do
        sec:SetVisible(mode == "Manual")
    end
    if NectarSec then NectarSec:SetVisible(mode == "Nectar") end
    if CyclesSec then CyclesSec:SetVisible(mode == "Cycles") end
end
registerBound("PlanterMethod", PlantersMain:AddDropdown({
    Title = "Method",
    Options = { "Manual", "Nectar", "Cycles" },
    Default = "Manual",
    Width = 200,
    Icons = false,
    Callback = function(val)
        State.PlanterMethod = val
        updatePlanterMethodVisibility(val)
    end,
}), updatePlanterMethodVisibility)
for idx = 1, 3 do
    local pSec = PlantersTab:AddSection("Planter " .. idx, "left", true)
    table.insert(ManualPlanterSecs, pSec)
    flagToggle(pSec, "Auto Harvest", "PlanterHarvest" .. idx, false)
    flagToggle(pSec, "Auto Plant", "PlanterPlant" .. idx, false)
    if idx == 1 then flagToggle(pSec, "Farm In Field", "PlanterFarm" .. idx, false) end
    flagToggle(pSec, "Don\x27t Harvest Smoking", "PlanterNoSmoke" .. idx, false)
    registerBound("PlanterName" .. idx, pSec:AddDropdown({ Title = "Planter", Options = PLANTER_TYPES, Default = "Plastic Planter", Width = 200, Icons = PLANTER_ICONS, Callback = function(v) State["PlanterName" .. idx] = v end }))
    registerBound("PlanterField" .. idx, pSec:AddDropdown({ Title = "Field 1", Options = ATLAS_FIELDS, Default = "Dandelion Field", Width = 200, Callback = function(v) State["PlanterField" .. idx] = v end }))
    pSec:AddDropdown({ Title = "Field 2", Options = FIELD_OPTIONS, Default = "None", Width = 200 })
    pSec:AddDropdown({ Title = "Field 3", Options = FIELD_OPTIONS, Default = "None", Width = 200 })
    pSec:AddDropdown({ Title = "Field 4", Options = FIELD_OPTIONS, Default = "None", Width = 200 })
    flagToggle(pSec, "Harvest At Percentage", "PlanterHarvPct" .. idx, true)
    registerBound("PlanterHarvVal" .. idx, pSec:AddSlider({ Title = "Harvest At", Min = 0, Max = 100, Default = 100, Callback = function(v) State["PlanterHarvVal" .. idx] = v end }))
    flagToggle(pSec, "Harvest After Time", "PlanterHarvTime" .. idx, false)
    pSec:AddSlider({ Title = "Time To Harvest (hours)", Min = 1, Max = 24, Default = 4 })
end
NectarSec = PlantersTab:AddSection("Nectar", "left", true)
flagToggle(NectarSec, "Farm In Field", "NectarFarmInField", false)
flagToggle(NectarSec, "Don\x27t Harvest Smoking", "NectarNoSmoke", false)
flagToggle(NectarSec, "Ignore Field Degradation", "NectarIgnoreDeg", true)
registerBound("NectarAllowedPlanters", NectarSec:AddDropdown({ Title = "Allowed Planters", Options = PLANTER_TYPES, Width = 200, Multi = true, Icons = PLANTER_ICONS, Callback = function(v) State.NectarAllowedPlanters = v end }))
registerBound("NectarAllowedFields", NectarSec:AddDropdown({ Title = "Allowed Fields", Options = ATLAS_FIELDS, Width = 200, Multi = true, SelectAll = true, Callback = function(v) State.NectarAllowedFields = v end }))
flagToggle(NectarSec, "Harvest At Percentage", "NectarHarvPct", true)
registerBound("NectarHarvVal", NectarSec:AddSlider({ Title = "Harvest At", Min = 1, Max = 100, Default = 100, Callback = function(v) State.NectarHarvVal = v end }))
flagToggle(NectarSec, "Harvest After Time", "NectarHarvTime", false)
NectarSec:AddSlider({ Title = "Time To Harvest (hours)", Min = 1, Max = 24, Default = 2 })
for idx, necName in ipairs({ "Comforting", "Motivating", "Satisfying", "Refreshing", "Invigorating" }) do
    flagToggle(NectarSec, "Farm " .. necName .. " Nectar", "FarmNectar_" .. necName, true)
    local priKey = "NectarPriority_" .. necName
    if State[priKey] == nil then
        State[priKey] = idx
    end
    registerBound(priKey, NectarSec:AddSlider({ Title = "Priority", Min = 1, Max = 5, Default = State[priKey], Callback = function(v) State[priKey] = v end }))
    local minKey = "NectarMinHours_" .. necName
    if State[minKey] == nil then
        State[minKey] = 16
    end
    registerBound(minKey, NectarSec:AddSlider({ Title = "Minimum (hours)", Min = 1, Max = 24, Default = State[minKey], Callback = function(v) State[minKey] = v end }))
end
CyclesSec = PlantersTab:AddSection("Cycle 1", "left", true)
flagToggle(CyclesSec, "Harvest At Percentage", "CycleHarvPct", true)
registerBound("CycleHarvVal", CyclesSec:AddSlider({ Title = "Harvest At", Min = 1, Max = 100, Default = 100, Callback = function(v) State.CycleHarvVal = v end }))
flagToggle(CyclesSec, "Harvest After Time", "CycleHarvTime", false)
CyclesSec:AddSlider({ Title = "Time To Harvest (hours)", Min = 1, Max = 24, Default = 2 })
flagToggle(CyclesSec, "Don\x27t Harvest Smoking", "CycleNoSmoke", false)
for cIdx = 1, 3 do
    CyclesSec:AddLabel("Planter " .. cIdx)
    registerBound("CyclePlanter" .. cIdx, CyclesSec:AddDropdown({ Title = "Planter", Options = { "None", table.unpack(PLANTER_TYPES) }, Default = "None", Width = 200, Icons = PLANTER_ICONS, Callback = function(v) State["CyclePlanter" .. cIdx] = v end }))
    registerBound("CycleField" .. cIdx, CyclesSec:AddDropdown({ Title = "Field", Options = ATLAS_FIELDS, Default = "Dandelion Field", Width = 200, Callback = function(v) State["CycleField" .. cIdx] = v end }))
end
updatePlanterMethodVisibility(State.PlanterMethod)

local PlanterTimersSec = PlantersTab:AddSection("Planter Timers", "right", true)
local PlanterTimerLabels = {
    PlanterTimersSec:AddLabel("No active planters"),
    PlanterTimersSec:AddLabel(""),
    PlanterTimersSec:AddLabel(""),
}
local MonthlySec = PlantersTab:AddSection("Monthly Rewards", "right", true)
MonthlySec:AddLabel("Warning: Deleting atlasplanters.json will reset all timers.")
flagToggle(MonthlySec, "Auto Monthly Rewards", "AutoMonthlyRewards", false)
flagToggle(MonthlySec, "Farm Super Smoothie", "FarmSuperSmoothie", false)
flagToggle(MonthlySec, "Farm Swirled Wax", "FarmSwirledWax", false)
flagToggle(MonthlySec, "Farm Caustic Wax", "FarmCausticWax", false)
MonthlySec:AddButton({ Title = "Print Timers", Callback = function() Window:Notify("Planters", "Timers printed to console.", 2) end })
-- 6. Toys (1:1 from atlas_dump_toys_real.json + ToyEvent wiring)
local ToysTab = Window:AddTab("Toys", "◈")
local ToysSec = ToysTab:AddSection("Toys", "left", true)
flagToggle(ToysSec, "Auto Toys", "AutoToys", false)
flagToggle(ToysSec, "Allow Gather Interrupt", "ToysGatherInterrupt", true)
ToysSec:AddSlider({ Title = "Amount Of Conversions", Min = 1, Max = 20, Default = 2 })
ToysSec:AddDropdown({ Title = "Gather Interrupt Whitelist", Options = { "Combat", "Planters", "Toys" }, Width = 200, Multi = true, Icons = false })
ToysSec:AddButton({ Title = "Reset Timers", Callback = function() Window:Notify("Toys", "Toy timers reset.", 2) end })
local BoostersSec = ToysTab:AddSection("Boosters", "left", true)
flagToggle(BoostersSec, "Auto Boosters", "AutoBoosters", false)
flagToggle(BoostersSec, "Require Field Booster", "RequireFieldBooster", false)
BoostersSec:AddDropdown({ Title = "Allowed Fields", Options = ATLAS_FIELDS, Width = 200, Multi = true, SelectAll = true })
BoostersSec:AddDropdown({ Title = "Allowed Boosters", Options = { "Field Booster", "Blue Field Booster", "Red Field Booster", "Loaded Dice", "Field Dice", "Glitter" }, Width = 200, Multi = true, Icons = false })
local DispensersSec = ToysTab:AddSection("Dispensers", "left", true)
for _, d in ipairs({ "Blueberry Dispenser", "Honey Dispenser", "Strawberry Dispenser", "Treat Dispenser", "Coconut Dispenser", "Ant Pass Dispenser", "Robo Pass Dispenser", "Royal Jelly Dispenser", "Glue Dispenser" }) do
    flagToggle(DispensersSec, "Auto " .. d, "Toy_" .. d:gsub(" ", ""), false)
end
local MemorySec = ToysTab:AddSection("Memory Match", "left", true)
flagToggle(MemorySec, "Auto Memory Match", "AutoMemoryMatch", false)
flagToggle(MemorySec, "Auto Mega Memory Match", "AutoMegaMM", false)
flagToggle(MemorySec, "Auto Night Memory Match", "AutoNightMM", false)
flagToggle(MemorySec, "Auto Extreme Memory Match", "AutoExtremeMM", false)
local WindShrineSec = ToysTab:AddSection("Wind Shrine", "left", true)
flagToggle(WindShrineSec, "Auto Wind Shrine", "AutoWindShrine", false)
flagToggle(WindShrineSec, "Farm Winds", "FarmWinds", false)
WindShrineSec:AddButton({
    Title = "Check Wind Shrine Favour",
    Callback = function()
        task.spawn(function()
            local favour = nil
            if type(NeverEngine.GetWindShrineFavour) == "function" then
                local ok, res = pcall(NeverEngine.GetWindShrineFavour, NeverEngine)
                if ok and res ~= nil then
                    favour = res
                end
            elseif type(NeverEngine.GetWindShrineFavor) == "function" then
                local ok, res = pcall(NeverEngine.GetWindShrineFavor, NeverEngine)
                if ok and res ~= nil then
                    favour = res
                end
            end
            if favour == nil and type(NeverEngine.GetStats) == "function" then
                local ok, st = pcall(NeverEngine.GetStats, NeverEngine)
                if ok and type(st) == "table" then
                    favour = st.windShrineFavour or st.windShrineFavor
                end
            end
            if favour == nil then
                local okRs, rs = pcall(function()
                    return game:GetService("ReplicatedStorage")
                end)
                if okRs and rs then
                    local okStat, val = pcall(function()
                        local events = rs:FindFirstChild("Events")
                        local retrieve = events and events:FindFirstChild("RetrievePlayerStats")
                        if retrieve and retrieve:IsA("RemoteFunction") then
                            local stats = retrieve:InvokeServer()
                            if type(stats) == "table" then
                                if type(stats.WindShrine) == "table" then
                                    return stats.WindShrine.WindyFavor or stats.WindShrine.Favor or stats.WindShrine.Favour
                                end
                                return stats.WindShrineFavor or stats.WindShrineFavour
                            end
                        end
                        return nil
                    end)
                    if okStat and val ~= nil then
                        favour = val
                    end
                end
            end
            if favour ~= nil then
                Window:Notify("Wind Shrine", "Wind Shrine Favour: " .. tostring(favour), 5)
            else
                Window:Notify("Wind Shrine", "Could not read Wind Shrine favour.", 4)
            end
        end)
    end,
})
local MiscToysSec = ToysTab:AddSection("Miscellaneous", "right", true)
flagToggle(MiscToysSec, "Auto Honeystorm", "AutoHoneystorm", false)
flagToggle(MiscToysSec, "Auto Wealth Clock", "AutoWealthClock", false)
flagToggle(MiscToysSec, "Auto Sprout Summoner", "AutoSproutSummoner", false)
flagToggle(MiscToysSec, "Auto Meteor Shower", "AutoMeteorShower", false)
flagToggle(MiscToysSec, "Auto Sticker Stacker", "AutoStickerStacker", false)
flagToggle(MiscToysSec, "Auto Delete Stickers", "AutoDeleteStickers", false)
flagToggle(MiscToysSec, "Auto Gummy Beacon", "AutoGummyBeacon", false)
local DapperSec = ToysTab:AddSection("Dapper Bear Shop", "right", true)
flagToggle(DapperSec, "Auto Buy Beequips", "AutoBuyBeequips", false)
flagToggle(DapperSec, "Auto Delete Beequips", "AutoDeleteBeequips", false)
flagToggle(DapperSec, "Show Real Potential", "ShowRealPotential", false)
local CondenserSec = ToysTab:AddSection("Nectar Condenser", "right", true)
flagToggle(CondenserSec, "Auto Nectar Condenser", "AutoNectarCondenser", false)
local MoonSec = ToysTab:AddSection("Auto Moon Amulet", "right", true)
flagToggle(MoonSec, "Auto Moon Amulet", "AutoMoonAmulet", false)
local StarSec = ToysTab:AddSection("Auto Star Amulet", "right", true)
flagToggle(StarSec, "Auto Star Amulet", "AutoStarAmulet", false)
flagToggle(StarSec, "Roll Double Passive", "RollDoublePassive", false)
local HiveSec = ToysTab:AddSection("Hive", "right", true)
flagToggle(HiveSec, "Auto Royal Jelly", "AutoRoyalJelly", false)
flagToggle(HiveSec, "Stop On Any Gifted", "StopOnGifted", false)
flagToggle(HiveSec, "Auto Gifted Basic Bee", "AutoGiftedBasic", false)
flagToggle(HiveSec, "Auto Mutations", "AutoMutations", false)
-- 7. RBC (1:1 from atlas_dump_rbc_real.json)
local RBCTab = Window:AddTab("RBC", "◉")
local RBCSec = RBCTab:AddSection("Robo Bear Challenge", "left", true)
flagToggle(RBCSec, "Auto RBC", "AutoRBC", false)
RBCSec:AddDropdown({ Title = "Preset", Options = { "Blue", "Red", "White" }, Default = "Blue", Width = 200, Icons = false })
RBCSec:AddDropdown({ Title = "Drives To Buy", Options = { "Blue", "Red", "White", "Glitched" }, Width = 200, Multi = true, SelectAll = true, Icons = false })
RBCSec:AddDropdown({ Title = "Drives To Use", Options = { "Blue", "Red", "White", "Glitched" }, Width = 200, Multi = true, SelectAll = true, Icons = false })
flagToggle(RBCSec, "Quit After Round", "RBCQuitAfterRound", false)
flagToggle(RBCSec, "Disable RBC After Round", "RBCDisableAfterRound", false)
RBCSec:AddSlider({ Title = "Maximum Round", Min = 1, Max = 25, Default = 15 })
flagToggle(RBCSec, "Auto Buy Robo Pass", "RBCBuyPass", false)
flagToggle(RBCSec, "Maintain 10x Precision", "RBCMaintainPrecision", false)
flagToggle(RBCSec, "Reroll Bees For Digital", "RBCRerollDigital", false)
flagToggle(RBCSec, "Kill Gold Cogmowers", "RBCKillCogmowers", true)
flagToggle(RBCSec, "Track Mobs", "RBCTrackMobs", false)
flagToggle(RBCSec, "Auto Use Materials", "RBCUseMaterials", false)
local RBCQuestSec = RBCTab:AddSection("Quest Settings", "right", true)
RBCQuestSec:AddDropdown({ Title = "Best Blue Field", Options = { "Bamboo Field", "Blue Flower Field", "Pine Tree Forest", "Stump Field" }, Default = "Pine Tree Forest", Width = 200 })
RBCQuestSec:AddDropdown({ Title = "Best Red Field", Options = { "Mushroom Field", "Pepper Patch", "Rose Field", "Strawberry Field" }, Default = "Pepper Patch", Width = 200 })
RBCQuestSec:AddDropdown({ Title = "Best White Field", Options = { "Coconut Field", "Dandelion Field", "Pineapple Patch", "Pumpkin Patch", "Spider Field", "Sunflower Field" }, Default = "Coconut Field", Width = 200 })
local RBCUpgradeSec = RBCTab:AddSection("Upgrade Settings", "right", true)
flagToggle(RBCUpgradeSec, "Buy Cog Upgrades", "RBCBuyUpgrades", true)
flagToggle(RBCUpgradeSec, "Auto Buy Upgrades", "RBCAutoBuyUpgrades", false)
flagToggle(RBCUpgradeSec, "Reroll After Buying", "RBCRerollAfterBuying", false)
local RBCEquipSec = RBCTab:AddSection("Equipment Settings", "right", true)
flagToggle(RBCEquipSec, "Auto Equip Mask", "RBCAutoMask", false)
flagToggle(RBCEquipSec, "Auto Equip Tool", "RBCAutoTool", false)
local RBCAmuletSec = RBCTab:AddSection("Amulet Settings", "right", true)
flagToggle(RBCAmuletSec, "Auto Cog Amulet", "RBCAutoAmulet", false)
flagToggle(RBCAmuletSec, "Auto Keep Old", "RBCKeepOldAmulet", false)

local WebhookTab = Window:AddTab("Webhook", "⚑")
local WebhookSec = WebhookTab:AddSection("Webhook Settings", "left", true)
local WebhookGraphSec = WebhookTab:AddSection("Hourly Graph (Natro Style)", "right", true)

local ITEM_CATEGORIES = {
    Eggs = { "RoyalJelly", "BasicEgg", "SilverEgg", "GoldEgg", "DiamondEgg", "MythicEgg", "StarEgg", "GiftedSilverEgg", "GiftedGoldEgg", "GiftedDiamondEgg", "GiftedMythicEgg" },
    Treats = { "Treat", "SunflowerSeed", "Strawberry", "Blueberry", "Pineapple", "Bitterberry", "Neonberry", "MoonCharm", "GingerbreadBear", "AgedGingerbreadBear" },
    Waxes = { "SoftWax", "HardWax", "SwirledWax", "CausticWax", "Turpentine" },
    Rares = { "RedExtract", "BlueExtract", "Glitter", "Glue", "Oil", "Enzymes", "TropicalDrink", "PurplePotion", "SuperSmoothie", "MagicBean", "FestiveBean", "LoadedDice", "SmoothDice", "StarJelly", "Box-o-Frogs", "NightBell" },
    Others = { "Ticket", "Gumdrops", "FieldDice", "Honeysuckle", "Whirligig", "Micro-Converter", "Stinger", "Coconut", "CloudVial", "AntPass", "RoboPass" },
}
local ITEM_DISPLAY_NAMES = {
    RoyalJelly = "Royal Jelly", BasicEgg = "Basic Egg", SilverEgg = "Silver Egg", GoldEgg = "Gold Egg",
    DiamondEgg = "Diamond Egg", MythicEgg = "Mythic Egg", StarEgg = "Star Egg",
    SunflowerSeed = "Sunflower Seed", MoonCharm = "Moon Charm", GingerbreadBear = "Gingerbread Bear",
    SoftWax = "Soft Wax", HardWax = "Hard Wax", SwirledWax = "Swirled Wax", CausticWax = "Caustic Wax",
    RedExtract = "Red Extract", BlueExtract = "Blue Extract", TropicalDrink = "Tropical Drink",
    PurplePotion = "Purple Potion", SuperSmoothie = "Super Smoothie", MagicBean = "Magic Bean",
    FestiveBean = "Festive Bean", LoadedDice = "Loaded Dice", SmoothDice = "Smooth Dice",
    StarJelly = "Star Jelly", FieldDice = "Field Dice", CloudVial = "Cloud Vial",
    AntPass = "Ant Pass", RoboPass = "Robo Pass", NightBell = "Night Bell",
}
local sessionStartEggs = nil

local function getCurrentEggsSnapshot()
    local events = game:GetService("ReplicatedStorage"):FindFirstChild("Events")
    local retrieve = events and events:FindFirstChild("RetrievePlayerStats")
    if not retrieve or not retrieve:IsA("RemoteFunction") then
        return nil
    end
    local ok, stats = pcall(function()
        return retrieve:InvokeServer()
    end)
    if not ok or type(stats) ~= "table" or type(stats.Eggs) ~= "table" then
        return nil
    end
    local copy = {}
    for k, v in pairs(stats.Eggs) do
        if type(v) == "number" then
            copy[k] = v
        end
    end
    return copy
end

task.spawn(function()
    sessionStartEggs = getCurrentEggsSnapshot()
end)

local function buildItemsDiffBlock()
    local current = getCurrentEggsSnapshot()
    if not current then
        return "```\nNo item data yet\n```"
    end
    if not sessionStartEggs then
        sessionStartEggs = current
    end
    local sections = {}
    for _, catName in ipairs({ "Eggs", "Treats", "Waxes", "Rares", "Others" }) do
        local lines = {}
        for _, key in ipairs(ITEM_CATEGORIES[catName]) do
            local diff = (current[key] or 0) - (sessionStartEggs[key] or 0)
            if diff ~= 0 then
                table.insert(lines, (ITEM_DISPLAY_NAMES[key] or key) .. ": " .. tostring(diff))
            end
        end
        if #lines > 0 then
            table.sort(lines)
            table.insert(sections, catName .. ":\n" .. table.concat(lines, "\n"))
        end
    end
    if #sections == 0 then
        return "```\nNo item changes yet\n```"
    end
    return "```\n" .. table.concat(sections, "\n\n") .. "\n```"
end

local function getBalloonInfoText()
    local blessing = 0
    local balloonPollen = 0
    local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local sg = pg and pg:FindFirstChild("ScreenGui")
    if sg then
        for _, desc in ipairs(sg:GetDescendants()) do
            if desc:IsA("TextLabel") and desc.Visible and type(desc.Text) == "string" then
                local b = string.match(desc.Text, "Balloon Blessing:%s*x?(%d+)")
                if b then
                    blessing = tonumber(b) or blessing
                end
            end
        end
    end
    local balloons = game:GetService("Workspace"):FindFirstChild("Balloons")
    local hiveBalloons = balloons and balloons:FindFirstChild("HiveBalloons")
    if hiveBalloons and LocalPlayer then
        for _, b in ipairs(hiveBalloons:GetChildren()) do
            local owner = b:FindFirstChild("Owner")
            if owner and owner:IsA("ObjectValue") and owner.Value == LocalPlayer then
                local pVal = b:FindFirstChild("Pollen") or b:FindFirstChild("Value")
                if pVal and (pVal:IsA("NumberValue") or pVal:IsA("IntValue")) then
                    balloonPollen = pVal.Value
                end
            end
        end
    end
    return "Pollen: " .. tostring(math.floor(balloonPollen)) .. "\nBlessing: x" .. tostring(blessing)
end

local function getNectarsText()
    local lines = {}
    local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local sg = pg and pg:FindFirstChild("ScreenGui")
    local nectars = { "Comforting", "Refreshing", "Satisfying", "Motivating", "Invigorating" }
    if sg then
        for _, desc in ipairs(sg:GetDescendants()) do
            if desc:IsA("TextLabel") and desc.Visible and type(desc.Text) == "string" then
                for _, nec in ipairs(nectars) do
                    if string.find(desc.Text, nec, 1, true) then
                        local t = string.match(desc.Text, "(%d+:%d+:%d+)") or string.match(desc.Text, "(%d+:%d+)")
                        if t then
                            table.insert(lines, nec .. ": " .. t)
                        end
                    end
                end
            end
        end
    end
    if #lines == 0 then
        return "None"
    end
    return table.concat(lines, "\n")
end

local function sendDiscordWebhook(isTest)
    local url = tostring(State.WebhookUrl or "")
    if url == "" or not string.find(url, "https://", 1, true) then
        if isTest then
            Window:Notify("Webhook", "Enter a valid Discord Webhook URL first.", 3)
        end
        return
    end
    local reqFn = (type(request) == "function" and request)
        or (type(http_request) == "function" and http_request)
        or (syn and type(syn.request) == "function" and syn.request)
    if not reqFn then
        if isTest then
            Window:Notify("Webhook", "Executor HTTP request() not available.", 3)
        end
        return
    end
    local st = NeverEngine:GetStats()
    local who = State.AnonymousMode and "Anonymous" or (LocalPlayer and LocalPlayer.Name or "Player")
    local function fmtEmbedHoney(n)
        local v = math.max(0, tonumber(n) or 0)
        if v >= 1e12 then
            return string.format("%.2fT", v / 1e12)
        elseif v >= 1e9 then
            return string.format("%.2fB", v / 1e9)
        elseif v >= 1e6 then
            return string.format("%.2fM", v / 1e6)
        end
        return tostring(math.floor(v))
    end
    local function fmtClock(sec)
        local s = math.max(0, math.floor(tonumber(sec) or 0))
        return string.format("%02d:%02d:%02d", math.floor(s / 3600), math.floor((s % 3600) / 60), s % 60)
    end
    local cs = LocalPlayer and LocalPlayer:FindFirstChild("CoreStats")
    local curHoney = cs and cs:FindFirstChild("Honey") and cs.Honey.Value or 0
    local curPollen = cs and cs:FindFirstChild("Pollen") and cs.Pollen.Value or 0
    local curCap = cs and cs:FindFirstChild("Capacity") and cs.Capacity.Value or 0
    local titleWho = who
    if not State.AnonymousMode and type(identifyexecutor) == "function" then
        local okExec, execName = pcall(identifyexecutor)
        if okExec and type(execName) == "string" and execName ~= "" then
            titleWho = execName
        end
    end

    local embed = {
        title = "Honey Update - " .. tostring(titleWho),
        color = 2706042,
        fields = {
            { name = "Honey Per Hour:", value = fmtEmbedHoney(st.honeyPerHour), inline = true },
            { name = "Session Honey:", value = fmtEmbedHoney(st.sessionHoney), inline = true },
            { name = "Uptime:", value = fmtClock(st.uptimeSeconds), inline = true },
            { name = "Nectars:", value = getNectarsText(), inline = true },
            { name = "Field:", value = tostring(State.SelectedField or "None"), inline = true },
            { name = "Balloon:", value = getBalloonInfoText(), inline = true },
            { name = "Items:", value = buildItemsDiffBlock(), inline = false },
        },
        footer = {
            text = "Honey: " .. fmtEmbedHoney(curHoney) .. " | Pollen: " .. fmtEmbedHoney(curPollen) .. "/" .. fmtEmbedHoney(curCap),
        },
    }
    if State.WebhookHourlyGraph == true then
        local labels = {}
        local values = {}
        local buckets = st.hourlyBuckets or {}
        local count = math.max(1, #buckets)
        for i = 1, count do
            table.insert(labels, "H" .. tostring(i))
            table.insert(values, math.floor((buckets[i] or 0) / 1000))
        end
        local chartCfg = {
            type = "bar",
            data = {
                labels = labels,
                datasets = { { label = "Honey (K/hr)", data = values, backgroundColor = "rgba(41, 74, 122, 0.9)" } },
            },
        }
        local okChart, chartJson = pcall(function()
            return game:GetService("HttpService"):JSONEncode(chartCfg)
        end)
        if okChart and type(chartJson) == "string" then
            local encoded = game:GetService("HttpService"):UrlEncode(chartJson)
            embed.image = { url = "https://quickchart.io/chart?w=600&h=260&bkg=rgb(21,22,23)&c=" .. encoded }
        end
    end
    local okBody, body = pcall(function()
        return game:GetService("HttpService"):JSONEncode({ embeds = { embed } })
    end)
    if okBody and type(body) == "string" then
        task.spawn(function()
            local okReq, res = pcall(reqFn, {
                Url = url,
                Method = "POST",
                Headers = { ["Content-Type"] = "application/json" },
                Body = body,
            })
            local delivered = false
            if okReq and type(res) == "table" then
                local status = tonumber(res.StatusCode)
                if status ~= nil then
                    delivered = (res.Success ~= false) and status >= 200 and status <= 299
                else
                    delivered = res.Success == true
                end
            elseif okReq and res == true then
                delivered = true
            end
            if isTest then
                Window:Notify("Webhook", delivered and "Test webhook sent!" or "Webhook request failed.", 3)
            end
        end)
    elseif isTest then
        Window:Notify("Webhook", "Webhook request failed.", 3)
    end
end

registerBound("WebhookUrl", WebhookSec:AddTextBox({
    Title = "Discord Webhook URL",
    Default = "",
    Full = true,
    Callback = function(val)
        State.WebhookUrl = tostring(val or "")
    end,
}))
registerBound("WebhookEnabled", addToggle(WebhookSec, "Enable Webhook", false, function(val)
    State.WebhookEnabled = val
end, false))
registerBound("WebhookInterval", WebhookSec:AddSlider({
    Title = "Report Interval (minutes)",
    Min = 1,
    Max = 60,
    Default = 60,
    Callback = function(val)
        State.WebhookInterval = val
    end,
}))
registerBound("WebhookHourlyGraph", addToggle(WebhookSec, "Include Hourly Graph", true, function(val)
    State.WebhookHourlyGraph = val
end, false))
if State.WebhookHourlyGraph == nil then
    State.WebhookHourlyGraph = true
end
WebhookSec:AddButton({
    Title = "Test Webhook",
    Callback = function()
        sendDiscordWebhook(true)
    end,
})

local HourlyGraphLabels = {
    WebhookGraphSec:AddLabel("Hourly Honey (K) — Natro Style:"),
    WebhookGraphSec:AddLabel("H1: 0"),
    WebhookGraphSec:AddLabel("H2: 0"),
    WebhookGraphSec:AddLabel("H3: 0"),
    WebhookGraphSec:AddLabel("H4: 0"),
}

-- 5. Config (Atlas v1.0 layout: Movement left, Settings right)
local ConfigTab = Window:AddTab("Config", "⚙")

local Movement = ConfigTab:AddSection("Movement", "left", true)
local MultiplierSlider, TweenSlider
local RedCannonToggle, JumpShortcutsToggle, PortalsToggle
local function updateMovementModeVisibility(mode)
    local isTween = (mode == "Tween")
    if TweenSlider and TweenSlider.SetVisible then
        pcall(function() TweenSlider:SetVisible(isTween) end)
    end
    if RedCannonToggle and RedCannonToggle.SetVisible then
        pcall(function() RedCannonToggle:SetVisible(not isTween) end)
    end
    if JumpShortcutsToggle and JumpShortcutsToggle.SetVisible then
        pcall(function() JumpShortcutsToggle:SetVisible(not isTween) end)
    end
    if PortalsToggle and PortalsToggle.SetVisible then
        pcall(function() PortalsToggle:SetVisible(not isTween) end)
    end
end
registerBound("MovementMode", Movement:AddDropdown({
    Title = "Movement",
    Options = { "Tween", "Walk" },
    Width = 250,
    Default = State.MovementMode,
    Callback = function(val)
        State.MovementMode = val
        updateMovementModeVisibility(val)
        NeverEngine:CancelMovement()
    end,
}))
RedCannonToggle = registerBound("UseRedCannon", addToggle(Movement, "Use Red Cannon", false, function(val)
    State.UseRedCannon = val
end, true))
JumpShortcutsToggle = registerBound("UseJumpShortcuts", addToggle(Movement, "Use Jump Shortcuts", false, function(val)
    State.UseJumpShortcuts = val
end, true))
PortalsToggle = registerBound("UsePortals", addToggle(Movement, "Use Portals", false, function(val)
    State.UsePortals = val
end, true))
registerBound("WalkSpeedEnabled", addToggle(Movement, "Enable Walk Speed", State.WalkSpeedEnabled, function(val)
    State.WalkSpeedEnabled = val
end, true))
registerBound("DynamicWalkSpeed", addToggle(Movement, "Dynamic Walk Speed", false, function(val)
    State.DynamicWalkSpeed = val
    if MultiplierSlider then
        MultiplierSlider:SetVisible(val)
    end
end, true))
registerBound("WalkSpeed", Movement:AddSlider({
    Title = "Walk Speed",
    Min = 16,
    Max = 120,
    Default = State.WalkSpeed,
    Callback = function(val)
        State.WalkSpeed = val
    end,
}))
local MultiplierSlider_unused = registerBound("WalkSpeedMultiplier", Movement:AddSlider({
    Title = "Walk Speed Multiplier",
    Min = 1,
    Max = 3,
    Step = 0.1,
    Default = 1.5,
    Callback = function(val)
        State.WalkSpeedMultiplier = val
    end,
}))
MultiplierSlider = MultiplierSlider_unused
MultiplierSlider:SetVisible(false)
local TweenSlider_unused = registerBound("TweenSpeed", Movement:AddSlider({
    Title = "Tween Speed",
    Min = 1,
    Max = 15,
    Step = 0.5,
    Default = 6,
    Callback = function(val)
        State.TweenSpeed = val * 10
    end,
}), nil, function(v)
    return (tonumber(v) or 60) / 10
end)
TweenSlider = TweenSlider_unused
updateMovementModeVisibility(State.MovementMode)
Movement:AddLabel("Speeds above 70 and 8 are not recommended")
Movement:AddLabel("If your character is sliding or stuck on ledges change it")
Movement:AddButton({
    Title = "Copy Discord",
    Callback = function()
        if type(setclipboard) == "function" then
            pcall(setclipboard, "https://github.com/Ichigi763/atlasbss-clean")
        end
        Window:Notify("Never", "Link copied to clipboard.", 3)
    end,
})

local Settings = ConfigTab:AddSection("Settings", "right", true)

local HttpService = game:GetService("HttpService")
local LEGACY_CONFIG_FILE = "Never_configs.json"
local accountKey = (LocalPlayer and type(LocalPlayer.Name) == "string" and LocalPlayer.Name ~= "")
    and LocalPlayer.Name:gsub("[^%w_%-]", "_")
    or "default"
local CONFIG_FILE = "Never_configs_" .. accountKey .. ".json"
local configs = {}
local configMeta = {}

local function readConfigFile(path)
    if type(readfile) ~= "function" then
        return nil
    end
    local ok, raw = pcall(readfile, path)
    if not ok or type(raw) ~= "string" or raw == "" then
        return nil
    end
    local okDecode, data = pcall(HttpService.JSONDecode, HttpService, raw)
    if not okDecode or type(data) ~= "table" then
        return nil
    end
    return data
end

local function saveConfigStore()
    if type(writefile) ~= "function" then
        return
    end
    local okEncode, raw = pcall(HttpService.JSONEncode, HttpService, { configs = configs, meta = configMeta })
    if okEncode and type(raw) == "string" then
        pcall(writefile, CONFIG_FILE, raw)
    end
end

local function normalizeConfigName(name)
    if type(name) ~= "string" then
        return ""
    end
    local cleaned = string.gsub(name, "^%s+", "")
    cleaned = string.gsub(cleaned, "%s+$", "")
    cleaned = cleaned:match("([^/\\]+)$") or cleaned:gsub("^.*[/\\]", "")
    cleaned = string.gsub(cleaned, "^%s+", "")
    cleaned = string.gsub(cleaned, "%s+$", "")
    return cleaned
end

local function loadConfigStore()
    local data = readConfigFile(CONFIG_FILE)
    local migrated = false
    if not data then
        data = readConfigFile(LEGACY_CONFIG_FILE)
        migrated = data ~= nil
    end
    if not data then
        return
    end
    local rawConfigs = type(data.configs) == "table" and data.configs or {}
    configs = {}
    for rawName, cfg in pairs(rawConfigs) do
        local cleanName = normalizeConfigName(rawName)
        if cleanName ~= "" and type(cfg) == "table" then
            if cleanName ~= rawName then
                migrated = true
            end
            if rawName == cleanName or configs[cleanName] == nil then
                configs[cleanName] = cfg
            end
        else
            migrated = true
        end
    end
    configMeta = type(data.meta) == "table" and data.meta or {}
    if type(configMeta.selected) == "string" then
        local cleanSelected = normalizeConfigName(configMeta.selected)
        if cleanSelected ~= configMeta.selected then
            configMeta.selected = cleanSelected ~= "" and cleanSelected or nil
            migrated = true
        end
    end
    if migrated then
        saveConfigStore()
    end
end

local function snapshotState()
    local snap = {}
    for key, value in pairs(State) do
        if key == "StopEverything" then
            continue
        end
        local kind = type(value)
        if kind == "number" or kind == "string" or kind == "boolean" then
            snap[key] = value
        elseif kind == "table" then
            local arr = {}
            local valid = true
            for k, v in pairs(value) do
                if type(k) == "number" and type(v) == "string" then
                    table.insert(arr, v)
                else
                    valid = false
                    break
                end
            end
            if valid then
                snap[key] = arr
            end
        end
    end
    return snap
end

local function configNameList()
    local seen = {}
    local names = {}
    for rawName in pairs(configs) do
        local name = normalizeConfigName(rawName)
        if name ~= "" and not seen[name] then
            seen[name] = true
            table.insert(names, name)
        end
    end
    table.sort(names)
    if #names == 0 then
        names = { "Preset 1" }
    end
    return names
end

loadConfigStore()
if next(configs) == nil then
    configs["Preset 1"] = snapshotState()
    configMeta.selected = "Preset 1"
    saveConfigStore()
end

local selectedConfig = normalizeConfigName(configMeta.selected)
if selectedConfig == "" or (configs[selectedConfig] == nil and selectedConfig ~= "Preset 1") then
    selectedConfig = configNameList()[1]
end
configMeta.selected = selectedConfig
local activeConfigName = selectedConfig
local lastSavedSnapshot = nil

local function snapshotsEqual(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then
        return false
    end
    for k, v in pairs(a) do
        local bv = b[k]
        if type(v) == "table" then
            if type(bv) ~= "table" or #v ~= #bv then
                return false
            end
            for i = 1, #v do
                if v[i] ~= bv[i] then
                    return false
                end
            end
            for tk, tv in pairs(v) do
                if bv[tk] ~= tv then
                    return false
                end
            end
        elseif bv ~= v then
            return false
        end
    end
    for k in pairs(b) do
        if a[k] == nil then
            return false
        end
    end
    return true
end

local ConfigPicker = Settings:AddDropdown({
    Title = "Selected Config",
    Options = configNameList(),
    Default = selectedConfig,
    Icons = false,
    Callback = function(name)
        local cleanName = normalizeConfigName(name)
        if cleanName == "" then
            return
        end
        selectedConfig = cleanName
        configMeta.selected = cleanName
        saveConfigStore()
    end,
})

Settings:AddTextBox({
    Title = "Autoload For Username",
    Default = configMeta.autoload or "",
    Callback = function(value)
        configMeta.autoload = value
        saveConfigStore()
    end,
})

Settings:AddTextBox({
    Title = "Rename Config",
    Default = "",
    Callback = function(value)
        local newName = normalizeConfigName(value)
        if newName == "" or configs[selectedConfig] == nil then
            return
        end
        local oldName = selectedConfig
        configs[newName] = configs[oldName]
        if newName ~= oldName then
            configs[oldName] = nil
        end
        selectedConfig = newName
        if activeConfigName == oldName then
            activeConfigName = newName
            lastSavedSnapshot = snapshotState()
        end
        configMeta.selected = newName
        ConfigPicker:Refresh(configNameList(), selectedConfig)
        saveConfigStore()
    end,
})

Settings:AddButton({
    Title = "Export Config To Clipboard",
    Callback = function()
        local data = configs[selectedConfig] or snapshotState()
        if type(setclipboard) == "function" then
            local okEncode, raw = pcall(HttpService.JSONEncode, HttpService, data)
            if okEncode and type(raw) == "string" then
                pcall(setclipboard, raw)
            end
        end
        Window:Notify("Never", "Config exported to clipboard.", 3)
    end,
})

Settings:AddButton({
    Title = "Delete Config",
    Callback = function()
        if configs[selectedConfig] == nil then
            return
        end
        local deletedName = selectedConfig
        configs[deletedName] = nil
        if next(configs) == nil then
            configs["Preset 1"] = snapshotState()
        end
        selectedConfig = configNameList()[1]
        if activeConfigName == deletedName then
            activeConfigName = selectedConfig
            lastSavedSnapshot = snapshotState()
        end
        configMeta.selected = selectedConfig
        ConfigPicker:Refresh(configNameList(), selectedConfig)
        saveConfigStore()
        Window:Notify("Never", "Config deleted.", 3)
    end,
})

local function applyConfig(name)
    local data = configs[name]
    if type(data) ~= "table" then
        return
    end
    activeConfigName = name
    for key, value in pairs(data) do
        local kind = type(value)
        if kind == "number" or kind == "string" or kind == "boolean" or kind == "table" then
            State[key] = value
        end
    end
    if MultiplierSlider then
        MultiplierSlider:SetVisible(State.DynamicWalkSpeed == true)
    end
    updateMovementModeVisibility(State.MovementMode)
    for _, entry in ipairs(BoundControls) do
        local val = State[entry.key]
        if val ~= nil then
            local uiVal = entry.toUI and entry.toUI(val) or val
            pcall(function()
                entry.ctrl:Set(uiVal, true)
            end)
            if entry.onApply then
                pcall(entry.onApply, val)
            end
        end
    end
    pcall(function()
        NeverEngine:CancelMovement()
    end)
    lastSavedSnapshot = snapshotState()
end

Settings:AddButton({
    Title = "Load Config",
    Callback = function()
        applyConfig(selectedConfig)
        Window:Notify("Never", "Loaded config: " .. tostring(selectedConfig), 3)
    end,
})

Settings:AddSpacer(10)

local newConfigName = ""
Settings:AddDropdown({
    Title = "Create Config",
    Options = { "Default", "Blue", "Red" },
    Default = "Default",
    Icons = false,
    Callback = function(template)
        local name = normalizeConfigName(newConfigName)
        if name == "" then
            name = normalizeConfigName(template)
        end
        if name == "" then
            name = "Default"
        end
        configs[name] = snapshotState()
        selectedConfig = name
        activeConfigName = name
        configMeta.selected = name
        lastSavedSnapshot = snapshotState()
        ConfigPicker:Refresh(configNameList(), selectedConfig)
        saveConfigStore()
        Window:Notify("Never", "Created config: " .. tostring(name), 3)
    end,
})

Settings:AddTextBox({
    Title = "Config Name",
    Default = "",
    Callback = function(value)
        newConfigName = tostring(value or "")
    end,
})

local blackOverlayGui = nil
local function setDisable3DRender(enabled)
    pcall(function()
        game:GetService("RunService"):Set3dRenderingEnabled(not enabled)
    end)
    if enabled then
        if not blackOverlayGui then
            local sg = Instance.new("ScreenGui")
            sg.Name = "Never3DRenderOff"
            sg.ResetOnSpawn = false
            sg.IgnoreGuiInset = true
            sg.DisplayOrder = -1
            local f = Instance.new("Frame")
            f.Size = UDim2.new(1, 0, 1, 0)
            f.BackgroundColor3 = Color3.new(0, 0, 0)
            f.BorderSizePixel = 0
            f.ZIndex = 0
            f.Parent = sg
            local ok = pcall(function() sg.Parent = CoreGui end)
            if not ok and LocalPlayer then
                local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
                if pg then sg.Parent = pg end
            end
            blackOverlayGui = sg
        end
        blackOverlayGui.Enabled = true
    elseif blackOverlayGui then
        blackOverlayGui.Enabled = false
    end
end

-- 6. Debug (rebuilt 1:1 from atlas_ui_dump_latest.json)
local hidePlayerConns = {}

local function setPlayerHidden(plr, enabled)
    local char = plr.Character
    if not char then
        return
    end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            pcall(function()
                part.LocalTransparencyModifier = enabled and 1 or 0
            end)
        end
    end
end

local function setHideOtherPlayers(enabled)
    for _, conn in ipairs(hidePlayerConns) do
        conn:Disconnect()
    end
    hidePlayerConns = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            setPlayerHidden(plr, enabled)
            if enabled then
                table.insert(hidePlayerConns, plr.CharacterAdded:Connect(function()
                    task.defer(setPlayerHidden, plr, true)
                end))
            end
        end
    end
end

local function setHideBSSUI(val)
    if LocalPlayer then
        local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        local sg = pg and pg:FindFirstChild("ScreenGui")
        if sg and sg:IsA("ScreenGui") then
            sg.Enabled = not val
        end
    end
end

local mobileToggleGui = nil
local mobileUiVisible = true
local function setMobileToggle(enabled)
    State.MobileToggleButton = enabled
    if enabled then
        if not mobileToggleGui then
            local sg = Instance.new("ScreenGui")
            sg.Name = "NeverMobileToggle"
            sg.ResetOnSpawn = false
            sg.DisplayOrder = 9999
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.fromOffset(42, 42)
            btn.Position = UDim2.new(0, 14, 0, 62)
            btn.BackgroundColor3 = Color3.fromRGB(16, 12, 20)
            btn.BackgroundTransparency = 0.22
            btn.BorderSizePixel = 0
            btn.Text = ""
            btn.AutoButtonColor = false
            btn.Active = true
            btn.Draggable = true
            btn.Parent = sg

            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(0, 11)
            corner.Parent = btn

            local stroke = Instance.new("UIStroke")
            stroke.Color = Color3.fromRGB(255, 75, 210)
            stroke.Transparency = 0.45
            stroke.Thickness = 1.4
            stroke.Parent = btn

            -- Native Never bold italic "N" logo (matches never_avatar.svg without external asset deps)
            local logo = Instance.new("Frame")
            logo.Size = UDim2.fromOffset(26, 26)
            logo.AnchorPoint = Vector2.new(0.5, 0.5)
            logo.Position = UDim2.fromScale(0.5, 0.5)
            logo.BackgroundTransparency = 1
            logo.Parent = btn

            local function makeBar(size, pos, rot, c1, c2, z)
                local bar = Instance.new("Frame")
                bar.Size = size
                bar.AnchorPoint = Vector2.new(0.5, 0.5)
                bar.Position = pos
                bar.Rotation = rot
                bar.BorderSizePixel = 0
                bar.BackgroundColor3 = Color3.new(1, 1, 1)
                bar.ZIndex = z
                bar.Parent = logo
                local bc = Instance.new("UICorner")
                bc.CornerRadius = UDim.new(0, 2)
                bc.Parent = bar
                local grad = Instance.new("UIGradient")
                grad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, c1),
                    ColorSequenceKeypoint.new(1, c2),
                })
                grad.Rotation = 90
                grad.Parent = bar
                return bar
            end

            local pink = Color3.fromRGB(255, 95, 215)
            local violet = Color3.fromRGB(145, 65, 255)
            local brightPink = Color3.fromRGB(255, 195, 245)
            makeBar(UDim2.fromOffset(6, 22), UDim2.fromScale(0.24, 0.5), 14, pink, violet, 2)
            makeBar(UDim2.fromOffset(6, 22), UDim2.fromScale(0.76, 0.5), 14, pink, violet, 2)
            makeBar(UDim2.fromOffset(6, 25), UDim2.fromScale(0.5, 0.5), -24, brightPink, pink, 3)

            btn.MouseButton1Click:Connect(function()
                mobileUiVisible = not mobileUiVisible
                Window:SetVisible(mobileUiVisible)
                stroke.Transparency = mobileUiVisible and 0.35 or 0.65
            end)
            local ok = pcall(function() sg.Parent = CoreGui end)
            if not ok and LocalPlayer then
                local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
                if pg then sg.Parent = pg end
            end
            mobileToggleGui = sg
        end
        mobileToggleGui.Enabled = true
    elseif mobileToggleGui then
        mobileToggleGui.Enabled = false
    end
end

local isRejoining = false
local function queueScriptReload()
    local qot = (getgenv and getgenv().queue_on_teleport)
        or rawget(_G, "queue_on_teleport")
        or (type(syn) == "table" and syn.queue_on_teleport)
    if type(qot) == "function" then
        pcall(qot, 'loadstring(game:HttpGet("https://raw.githubusercontent.com/Ichigi763/atlasbss-clean/main/never.luau?v=" .. tostring(os.time())))()')
    end
end

local function triggerSameServerRejoin(reason: string)
    if not State.AutoRejoin or isRejoining then
        return
    end
    isRejoining = true
    local TeleportService = game:GetService("TeleportService")
    local placeId = game.PlaceId
    local jobId = game.JobId
    queueScriptReload()
    if appendConsoleLog then
        pcall(appendConsoleLog, "AutoRejoin: " .. tostring(reason) .. " (rejoining same server)")
    end
    task.spawn(function()
        task.wait(2)
        for attempt = 1, 3 do
            local ok = pcall(function()
                if type(jobId) == "string" and jobId ~= "" then
                    TeleportService:TeleportToPlaceInstance(placeId, jobId, LocalPlayer)
                else
                    TeleportService:Teleport(placeId, LocalPlayer)
                end
            end)
            if ok then
                return
            end
            task.wait(3)
        end
        pcall(function()
            TeleportService:Teleport(placeId, LocalPlayer)
        end)
        task.wait(5)
        isRejoining = false
    end)
end

pcall(function()
    local GuiService = game:GetService("GuiService")
    cleanupConns.errorMessage = GuiService.ErrorMessageChanged:Connect(function(msg)
        if type(msg) == "string" and msg ~= "" then
            triggerSameServerRejoin(msg)
        end
    end)
    local promptGui = CoreGui:FindFirstChild("RobloxPromptGui")
    local overlay = promptGui and promptGui:FindFirstChild("promptOverlay")
    if overlay then
        cleanupConns.errorPrompt = overlay.ChildAdded:Connect(function(child)
            if child.Name == "ErrorPrompt" then
                triggerSameServerRejoin("ErrorPrompt")
            end
        end)
    end
end)

local consoleGui = nil
local consoleScroll = nil
local consoleLogs = {}
local function appendConsoleLog(msg)
    local line = string.format("[%s] %s", os.date("%H:%M:%S"), tostring(msg))
    table.insert(consoleLogs, line)
    if #consoleLogs > 60 then
        table.remove(consoleLogs, 1)
    end
    if consoleScroll then
        pcall(function()
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, -8, 0, 16)
            lbl.BackgroundTransparency = 1
            lbl.Font = Enum.Font.Code
            lbl.TextSize = 12
            lbl.TextColor3 = Color3.fromRGB(220, 224, 232)
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.Text = line
            lbl.Parent = consoleScroll
            consoleScroll.CanvasSize = UDim2.new(0, 0, 0, #consoleLogs * 18)
            consoleScroll.CanvasPosition = Vector2.new(0, math.max(0, #consoleLogs * 18 - consoleScroll.AbsoluteSize.Y))
        end)
    end
end
NeverEngine._onStatusLog = appendConsoleLog
appendConsoleLog("Never " .. NEVER_VERSION .. " initialized")

setShowConsole = function(val)
    State.ShowConsole = val
    if val then
        if not consoleGui then
            local sg = Instance.new("ScreenGui")
            sg.Name = "NeverConsoleGui"
            sg.ResetOnSpawn = false
            sg.DisplayOrder = 100
            local win = Instance.new("Frame")
            win.Size = UDim2.fromOffset(380, 190)
            win.Position = UDim2.new(0, 20, 1, -210)
            win.BackgroundColor3 = Color3.fromRGB(22, 23, 25)
            win.BorderSizePixel = 0
            win.ClipsDescendants = true
            win.Active = true
            win.Draggable = true
            win.Parent = sg
            local c = Instance.new("UICorner")
            c.CornerRadius = UDim.new(0, 4)
            c.Parent = win
            local winStroke = Instance.new("UIStroke")
            winStroke.Color = Color3.fromRGB(52, 54, 60)
            winStroke.Thickness = 1
            winStroke.Parent = win

            local hdr = Instance.new("Frame")
            hdr.Size = UDim2.new(1, 0, 0, 24)
            hdr.BackgroundColor3 = Color3.fromRGB(34, 58, 96)
            hdr.BorderSizePixel = 0
            hdr.Parent = win
            local title = Instance.new("TextLabel")
            title.Position = UDim2.fromOffset(8, 0)
            title.Size = UDim2.new(1, -56, 1, 0)
            title.BackgroundTransparency = 1
            title.Font = Enum.Font.GothamBold
            title.TextSize = 12
            title.TextColor3 = Color3.new(1, 1, 1)
            title.TextXAlignment = Enum.TextXAlignment.Left
            title.Text = "Never Console"
            title.Parent = hdr

            local collapseBtn = Instance.new("TextButton")
            collapseBtn.Position = UDim2.new(1, -46, 0, 2)
            collapseBtn.Size = UDim2.fromOffset(20, 20)
            collapseBtn.BackgroundTransparency = 1
            collapseBtn.Font = Enum.Font.GothamBold
            collapseBtn.TextSize = 12
            collapseBtn.TextColor3 = Color3.new(1, 1, 1)
            collapseBtn.Text = "▼"
            collapseBtn.Parent = hdr

            local closeBtn = Instance.new("TextButton")
            closeBtn.Position = UDim2.new(1, -24, 0, 2)
            closeBtn.Size = UDim2.fromOffset(20, 20)
            closeBtn.BackgroundTransparency = 1
            closeBtn.Font = Enum.Font.GothamBold
            closeBtn.TextSize = 12
            closeBtn.TextColor3 = Color3.fromRGB(220, 224, 232)
            closeBtn.Text = "×"
            closeBtn.Parent = hdr

            local scr = Instance.new("ScrollingFrame")
            scr.Position = UDim2.fromOffset(6, 28)
            scr.Size = UDim2.new(1, -12, 1, -34)
            scr.BackgroundColor3 = Color3.fromRGB(16, 17, 19)
            scr.BorderSizePixel = 0
            scr.ScrollBarThickness = 3
            scr.Parent = win
            local scrCorner = Instance.new("UICorner")
            scrCorner.CornerRadius = UDim.new(0, 3)
            scrCorner.Parent = scr
            local list = Instance.new("UIListLayout")
            list.SortOrder = Enum.SortOrder.LayoutOrder
            list.Padding = UDim.new(0, 2)
            list.Parent = scr

            local isCollapsed = false
            collapseBtn.MouseButton1Click:Connect(function()
                isCollapsed = not isCollapsed
                scr.Visible = not isCollapsed
                win.Size = isCollapsed and UDim2.fromOffset(380, 24) or UDim2.fromOffset(380, 190)
                collapseBtn.Text = isCollapsed and "▲" or "▼"
            end)

            closeBtn.MouseButton1Click:Connect(function()
                setShowConsole(false)
                if showConsoleToggle then
                    pcall(function()
                        showConsoleToggle:Set(false, true)
                    end)
                end
            end)
            consoleScroll = scr
            for _, oldLine in ipairs(consoleLogs) do
                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, -8, 0, 16)
                lbl.BackgroundTransparency = 1
                lbl.Font = Enum.Font.Code
                lbl.TextSize = 12
                lbl.TextColor3 = Color3.fromRGB(220, 224, 232)
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.Text = oldLine
                lbl.Parent = scr
            end
            local ok = pcall(function() sg.Parent = CoreGui end)
            if not ok and LocalPlayer then
                local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
                if pg then sg.Parent = pg end
            end
            consoleGui = sg
        end
        consoleGui.Enabled = true
    elseif consoleGui then
        consoleGui.Enabled = false
    end
end

local DebugTab = Window:AddTab("Debug", "⚑")

local DebugSec = DebugTab:AddSection("Debug", "left", true)
local function setAnonymousMode(val)
    State.AnonymousMode = val
    pcall(function()
        local char = LocalPlayer and LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.DisplayDistanceType = val and Enum.HumanoidDisplayDistanceType.None or Enum.HumanoidDisplayDistanceType.Viewer
        end
    end)
end
registerBound("AnonymousMode", addToggle(DebugSec, "Anonymous Mode", false, setAnonymousMode, false, "Hides your username in Never UI, nametag, and webhooks."), setAnonymousMode)
registerBound("FarmMultipleFields", addToggle(DebugSec, "Farm Multiple Fields", false, function(val)
    State.FarmMultipleFields = val
    updateMultiFieldVisibility(val)
end, false), updateMultiFieldVisibility)
registerBound("MobileToggleButton", addToggle(DebugSec, "Mobile Toggle Button", true, function(val)
    setMobileToggle(val)
end, false), setMobileToggle)
showConsoleToggle = registerBound("ShowConsole", addToggle(DebugSec, "Show Atlas Console", false, setShowConsole, false), setShowConsole)
flagToggle(DebugSec, "Auto Rejoin", "AutoRejoin", true, "Automatically rejoins the same server if disconnected or an error prompt appears.")

local Detected = DebugTab:AddSection("Detected Features", "left", true)
Detected:AddLabel("Use this at your own risk")
flagToggle(Detected, "Run without autofarm", "RunWithoutAutofarm", false)
flagToggle(Detected, "Fast Shower Tween", "FastShowerTween", false)
flagToggle(Detected, "Fast Coconut Tween", "FastCoconutTween", false)
flagToggle(Detected, "Fast Tween To Rares", "FastTweenToRares", false)
local RARE_ITEM_ICONS = {
    ["Blue Extract"] = "rbxassetid://2495936060",
    ["Red Extract"] = "rbxassetid://2495935291",
    ["Caustic Wax"] = "rbxassetid://8277780065",
    ["Swirled Wax"] = "rbxassetid://8277781688",
    ["Cloud Vial"] = "rbxassetid://3036899811",
    ["Diamond Egg"] = "rbxassetid://1471850677",
    ["Gifted Diamond Egg"] = "rbxassetid://1471850677",
    ["Gold Egg"] = "rbxassetid://1471849394",
    ["Gifted Gold Egg"] = "rbxassetid://1471849394",
    ["Mythic Egg"] = "rbxassetid://4520739302",
    ["Gifted Mythic Egg"] = "rbxassetid://4520739302",
    ["Star Egg"] = "rbxassetid://2007771339",
    ["Star Jelly"] = "rbxassetid://2319943273",
    ["Star Treat"] = "rbxassetid://2028574353",
    ["Glitter"] = "rbxassetid://2542899798",
    ["Glue"] = "rbxassetid://2504978518",
    ["Oil"] = "rbxassetid://2545746569",
    ["Enzymes"] = "rbxassetid://2584584968",
    ["Tropical Drink"] = "rbxassetid://3835877932",
    ["Purple Potion"] = "rbxassetid://4935580111",
    ["Super Smoothie"] = "rbxassetid://5144657109",
    ["Magic Bean"] = "rbxassetid://2529092020",
    ["Loaded Dice"] = "rbxassetid://8055428094",
    ["Neonberry"] = "rbxassetid://4483236276",
    ["Gingerbread Bear"] = "rbxassetid://6077173317",
    ["Marshmallow Bee"] = "rbxassetid://3030569073",
    ["Turpentine"] = "rbxassetid://8277901755",
    ["Sticker"] = "rbxassetid://1629547638",
}
registerBound("RaresList", Detected:AddDropdown({
    Title = "Rares List",
    Options = {
        "Blue Extract", "Caustic Wax", "Cloud Vial", "Diamond Egg", "Enzymes",
        "Gifted Diamond Egg", "Gifted Gold Egg", "Gifted Mythic Egg", "Gingerbread Bear",
        "Glitter", "Glue", "Gold Egg", "Loaded Dice", "Magic Bean", "Marshmallow Bee",
        "Mythic Egg", "Neonberry", "Oil", "Purple Potion", "Red Extract", "Star Egg",
        "Star Jelly", "Star Treat", "Sticker", "Super Smoothie", "Swirled Wax",
        "Tropical Drink", "Turpentine",
    },
    Width = 200,
    Multi = true,
    Icons = RARE_ITEM_ICONS,
    Callback = function(list)
        State.RaresList = list
    end,
}))

local AntiLag = DebugTab:AddSection("Anti Lag", "right", true)
flagToggle(AntiLag, "Hide Tokens", "HideTokens", false)
flagToggle(AntiLag, "Hide Particles", "HideParticles", false)
flagToggle(AntiLag, "Hide Precise Targets", "HidePreciseTargets", false)
flagToggle(AntiLag, "Hide Duped Tokens", "HideDupedTokens", false)
flagToggle(AntiLag, "Hide Marks", "HideMarks", false)
flagToggle(AntiLag, "Hide Bees", "HideBees", false)
flagToggle(AntiLag, "Hide Flowers", "HideFlowers", false)
flagToggle(AntiLag, "Destroy Balloons", "DestroyBalloons", false)
flagToggle(AntiLag, "Destroy Textures", "DestroyTextures", false)
flagToggle(AntiLag, "Destroy Decorations", "DestroyDecorations", false)
registerBound("Disable3DRender", addToggle(AntiLag, "Disable 3D Rendering", false, function(val)
    State.Disable3DRender = val
    setDisable3DRender(val)
end, false), setDisable3DRender)
registerBound("HideOtherPlayers", addToggle(AntiLag, "Hide Other Players", false, function(val)
    State.HideOtherPlayers = val
    setHideOtherPlayers(val)
end, false), setHideOtherPlayers)
registerBound("HideBSSUI", addToggle(AntiLag, "Hide BSS UI", false, function(val)
    State.HideBSSUI = val
    setHideBSSUI(val)
end, false), setHideBSSUI)
registerBound("AntiLag", addToggle(AntiLag, "Anti Lag", false, function(val)
    State.AntiLag = val
    pcall(function()
        game:GetService("Lighting").GlobalShadows = not val
    end)
end, false))

local statsRunning = true
local function formatNum(n)
    local s = tostring(math.floor((tonumber(n) or 0) + 0.5))
    local k
    while true do
        s, k = string.gsub(s, "^(-?%d+)(%d%d%d)", "%1,%2")
        if k == 0 then break end
    end
    return s
end

local function formatHoney(n)
    local num = tonumber(n) or 0
    if num >= 1e12 then
        return string.format("%.1fT", num / 1e12)
    elseif num >= 1e9 then
        return string.format("%.1fB", num / 1e9)
    elseif num >= 1e6 then
        return string.format("%.1fM", num / 1e6)
    end
    return formatNum(num)
end

local function formatClock(seconds)
    local sec = math.max(0, math.floor(tonumber(seconds) or 0))
    return string.format("%02d:%02d:%02d", math.floor(sec / 3600), math.floor((sec % 3600) / 60), sec % 60)
end

if type(configMeta.autoload) == "string" and configMeta.autoload ~= "" then
    if configs[configMeta.autoload] then
        selectedConfig = configMeta.autoload
        applyConfig(configMeta.autoload)
        ConfigPicker:Refresh(configNameList(), selectedConfig)
    elseif LocalPlayer and configMeta.autoload == LocalPlayer.Name and configs[selectedConfig] then
        applyConfig(selectedConfig)
    end
elseif configs[selectedConfig] then
    applyConfig(selectedConfig)
end
if lastSavedSnapshot == nil then
    lastSavedSnapshot = snapshotState()
end

local lastWebhookSentAt = os.clock()
task.spawn(function()
    while statsRunning do
        local st = NeverEngine:GetStats()
        UptimeLabel:Set("Uptime: " .. formatClock(st.uptimeSeconds))
        local okServerTime, serverTime = pcall(function()
            return workspace.DistributedGameTime
        end)
        ServerUptimeLabel:Set("Server Uptime: " .. formatClock(okServerTime and serverTime or 0))
        HoneyLabel:Set("Session Honey: " .. formatHoney(math.max(0, tonumber(st.sessionHoney) or 0)))
        HphLabel:Set("Honey per Hour: " .. formatHoney(math.max(0, tonumber(st.honeyPerHour) or 0)))
        AmountLeftLabel:Set("Amount Left: " .. tostring(tonumber(State.PlantAmount) or 0))

        local buckets = st.hourlyBuckets or {}
        local maxBucket = 1
        for i = 1, 4 do
            local v = buckets[i] or 0
            if v > maxBucket then maxBucket = v end
        end
        for i = 1, 4 do
            local v = buckets[i] or 0
            local bars = math.floor((v / maxBucket) * 12 + 0.5)
            local barStr = string.rep("#", bars)
            HourlyGraphLabels[i + 1]:Set(string.format("H%d: %s (%s)", i, barStr ~= "" and barStr or ".", formatNum(v)))
        end

        if type(NeverEngine.GetSpawnerTimers) == "function" then
            local okTimers, timers = pcall(function()
                return NeverEngine:GetSpawnerTimers()
            end)
            if okTimers and type(timers) == "table" then
                for _, item in ipairs(BossTimerLabels) do
                    local val = timers[item.key]
                    if val then
                        pcall(function()
                            item.label:Set(item.key .. ": " .. tostring(val))
                        end)
                    end
                end
                for _, item in ipairs(MobTimerLabels) do
                    local val = timers[item.key]
                    if val then
                        pcall(function()
                            item.label:Set(item.key .. ": " .. tostring(val))
                        end)
                    end
                end
            end
        end

        if type(NeverEngine.GetPlanterTimers) == "function" then
            local okP, pLines = pcall(function()
                return NeverEngine:GetPlanterTimers()
            end)
            if okP and type(pLines) == "table" then
                for i = 1, 3 do
                    pcall(function()
                        PlanterTimerLabels[i]:Set(pLines[i] or "")
                    end)
                end
            end
        end

        if State.WebhookEnabled then
            local intervalSec = math.max(1, tonumber(State.WebhookInterval) or 60) * 60
            if os.clock() - lastWebhookSentAt >= intervalSec then
                lastWebhookSentAt = os.clock()
                pcall(sendDiscordWebhook, false)
            end
        end

        if activeConfigName and activeConfigName ~= "" and configs[activeConfigName] ~= nil then
            local curSnap = snapshotState()
            if not snapshotsEqual(curSnap, lastSavedSnapshot) then
                lastSavedSnapshot = curSnap
                configs[activeConfigName] = curSnap
                saveConfigStore()
            end
        end

        task.wait(1)
    end
end)

if type(getgenv) == "function" then
    getgenv()._NeverDestroy = function()
        statsRunning = false
        for k, conn in pairs(cleanupConns) do
            pcall(function() conn:Disconnect() end)
            cleanupConns[k] = nil
        end
        pcall(setDisable3DRender, false)
        pcall(setHideOtherPlayers, false)
        pcall(setHideBSSUI, false)
        pcall(function() NeverEngine:Stop() end)
        pcall(function() Window:Destroy() end)
        if mobileToggleGui then pcall(function() mobileToggleGui:Destroy() end) end
        if consoleGui then pcall(function() consoleGui:Destroy() end) end
        if blackOverlayGui then pcall(function() blackOverlayGui:Destroy() end) end
    end
end

NeverEngine:Start()
Window:Notify("Never " .. NEVER_VERSION, "Atlas v1.0 style UI loaded.", 4)
