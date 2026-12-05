--[=[
    Never — Bee Swarm Simulator Script
    Version: V0.1
    Versioning: +0.0.1 for minor updates, +0.1 for major updates
]=]

local NEVER_VERSION = "V0.1"

local NeverUI = (function()
	local Players = game:GetService("Players")
	local CoreGui = game:GetService("CoreGui")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")

	local NeverUI = {}
	NeverUI.__index = NeverUI

	local THEME = {
		Background = Color3.fromRGB(18, 18, 22),
		TopBar = Color3.fromRGB(22, 22, 27),
		Panel = Color3.fromRGB(26, 26, 32),
		Surface = Color3.fromRGB(34, 34, 42),
		Stroke = Color3.fromRGB(48, 48, 58),
		Accent = Color3.fromRGB(110, 165, 255),
		Text = Color3.fromRGB(238, 240, 246),
		SubText = Color3.fromRGB(152, 156, 170),
		White = Color3.fromRGB(255, 255, 255),
		DarkText = Color3.fromRGB(16, 18, 24),
		CornerRadius = UDim.new(0, 6),
		HoverIdle = 0.96,
		HoverOver = 0.93,
		HoverActive = 0.85,
	}

	local TWEEN_HOVER = TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.In)
	local TWEEN_SECTION = TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.In)
	local TWEEN_NOTIFY = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	local CHECKMARK = utf8.char(10003)

	local function createInstance(className, props, parent)
		local inst = Instance.new(className)
		if props then
			for k, v in pairs(props) do
				inst[k] = v
			end
		end
		if parent then
			inst.Parent = parent
		end
		return inst
	end

	local function addCorner(parent, radius)
		return createInstance("UICorner", {
			CornerRadius = radius or THEME.CornerRadius,
		}, parent)
	end

	local function addStroke(parent, color, thickness, transparency)
		return createInstance("UIStroke", {
			Color = color or THEME.Stroke,
			Thickness = thickness or 1,
			Transparency = transparency or 0,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}, parent)
	end

	local function addPadding(parent, top, bottom, left, right)
		return createInstance("UIPadding", {
			PaddingTop = UDim.new(0, top or 0),
			PaddingBottom = UDim.new(0, bottom or 0),
			PaddingLeft = UDim.new(0, left or 0),
			PaddingRight = UDim.new(0, right or 0),
		}, parent)
	end

	local function tweenProp(inst, info, props)
		local tween = TweenService:Create(inst, info, props)
		tween:Play()
		return tween
	end

	local function mountScreenGui(screenGui)
		local ok = pcall(function()
			screenGui.Parent = CoreGui
		end)
		if ok and screenGui.Parent == CoreGui then
			return
		end
		local localPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
		local playerGui = localPlayer:WaitForChild("PlayerGui")
		screenGui.Parent = playerGui
	end

	local function safeCall(fn, ...)
		if type(fn) ~= "function" then
			return
		end
		local ok, err = pcall(fn, ...)
		if not ok then
			warn("[NeverUI] Callback error:", err)
		end
	end

	function NeverUI:CreateWindow(options)
		options = options or {}
		local titleText = tostring(options.Title or "Never")
		local versionText = tostring(options.Version or "V0.1")
		local toggleKey = options.ToggleKey or Enum.KeyCode.RightShift
		local windowSize = options.Size or UDim2.fromOffset(560, 380)

		local Window = {}
		Window._connections = {}
		Window._tabs = {}
		Window._activeTab = nil
		Window._destroyed = false
		Window._visible = true
		Window._minimized = false
		Window._expandedSize = windowSize

		local function track(connection)
			table.insert(Window._connections, connection)
			return connection
		end

		local function makeDraggable(dragHandle, targetFrame, onClickCallback)
			local dragging = false
			local moved = false
			local dragInput = nil
			local dragStart = nil
			local startPos = nil

			track(dragHandle.InputBegan:Connect(function(input)
				if Window._destroyed then
					return
				end
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragging = true
					moved = false
					dragInput = input
					dragStart = input.Position
					startPos = targetFrame.Position
				end
			end))

			track(UserInputService.InputChanged:Connect(function(input)
				if Window._destroyed or not dragging then
					return
				end
				if input.UserInputType == Enum.UserInputType.MouseMovement or input == dragInput then
					local delta = input.Position - dragStart
					if delta.Magnitude > 4 then
						moved = true
					end
					targetFrame.Position = UDim2.new(
						startPos.X.Scale,
						startPos.X.Offset + delta.X,
						startPos.Y.Scale,
						startPos.Y.Offset + delta.Y
					)
				end
			end))

			track(UserInputService.InputEnded:Connect(function(input)
				if not dragging then
					return
				end
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input == dragInput then
					dragging = false
					dragInput = nil
					if not moved and onClickCallback then
						onClickCallback()
					end
				end
			end))
		end

		local screenGui = createInstance("ScreenGui", {
			Name = "NeverUI_" .. titleText,
			ResetOnSpawn = false,
			IgnoreGuiInset = true,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		})
		mountScreenGui(screenGui)
		Window.ScreenGui = screenGui

		local mainFrame = createInstance("Frame", {
			Name = "MainWindow",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = windowSize,
			BackgroundColor3 = THEME.Background,
			BorderSizePixel = 0,
			ClipsDescendants = true,
		}, screenGui)
		addCorner(mainFrame, THEME.CornerRadius)
		addStroke(mainFrame, THEME.Stroke, 1, 0)
		Window.MainFrame = mainFrame

		local topBar = createInstance("Frame", {
			Name = "TopBar",
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundColor3 = THEME.TopBar,
			BorderSizePixel = 0,
		}, mainFrame)

		createInstance("Frame", {
			Name = "Divider",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = THEME.Stroke,
			BorderSizePixel = 0,
		}, topBar)

		local titleHolder = createInstance("Frame", {
			Name = "TitleHolder",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(12, 0),
			Size = UDim2.new(1, -90, 1, 0),
		}, topBar)

		createInstance("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
		}, titleHolder)

		createInstance("Frame", {
			Name = "AccentDot",
			Size = UDim2.fromOffset(8, 8),
			BackgroundColor3 = THEME.Accent,
			BorderSizePixel = 0,
			LayoutOrder = 1,
		}, titleHolder)
		addCorner(titleHolder.AccentDot, UDim.new(1, 0))

		createInstance("TextLabel", {
			Name = "Title",
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 1, 0),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			Text = titleText,
			TextColor3 = THEME.Text,
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = 2,
		}, titleHolder)

		local versionBadge = createInstance("TextLabel", {
			Name = "Version",
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 18),
			BackgroundColor3 = THEME.Accent,
			BackgroundTransparency = 0.85,
			Font = Enum.Font.GothamMedium,
			Text = versionText,
			TextColor3 = THEME.Accent,
			TextSize = 11,
			LayoutOrder = 3,
		}, titleHolder)
		addCorner(versionBadge, UDim.new(0, 4))
		addPadding(versionBadge, 0, 0, 6, 6)

		local controlsHolder = createInstance("Frame", {
			Name = "Controls",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.fromOffset(58, 24),
			BackgroundTransparency = 1,
		}, topBar)

		createInstance("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
		}, controlsHolder)

		local function createTopButton(text, order, onClick)
			local btn = createInstance("TextButton", {
				Size = UDim2.fromOffset(24, 24),
				BackgroundColor3 = THEME.White,
				BackgroundTransparency = THEME.HoverIdle,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Font = Enum.Font.GothamBold,
				Text = text,
				TextColor3 = THEME.SubText,
				TextSize = 13,
				LayoutOrder = order,
			}, controlsHolder)
			addCorner(btn, THEME.CornerRadius)

			track(btn.MouseEnter:Connect(function()
				tweenProp(btn, TWEEN_HOVER, {
					BackgroundTransparency = THEME.HoverOver,
					TextColor3 = THEME.Text,
				})
			end))
			track(btn.MouseLeave:Connect(function()
				tweenProp(btn, TWEEN_HOVER, {
					BackgroundTransparency = THEME.HoverIdle,
					TextColor3 = THEME.SubText,
				})
			end))
			track(btn.MouseButton1Down:Connect(function()
				tweenProp(btn, TWEEN_HOVER, { BackgroundTransparency = THEME.HoverActive })
			end))
			track(btn.MouseButton1Up:Connect(function()
				tweenProp(btn, TWEEN_HOVER, { BackgroundTransparency = THEME.HoverOver })
			end))
			track(btn.Activated:Connect(onClick))
			return btn
		end

		local bodyFrame = createInstance("Frame", {
			Name = "Body",
			Position = UDim2.fromOffset(0, 36),
			Size = UDim2.new(1, 0, 1, -36),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
		}, mainFrame)

		local minimizeBtn
		minimizeBtn = createTopButton("-", 1, function()
			Window._minimized = not Window._minimized
			if Window._minimized then
				minimizeBtn.Text = "+"
				bodyFrame.Visible = false
				tweenProp(mainFrame, TWEEN_HOVER, {
					Size = UDim2.new(Window._expandedSize.X.Scale, Window._expandedSize.X.Offset, 0, 36),
				})
			else
				minimizeBtn.Text = "-"
				bodyFrame.Visible = true
				tweenProp(mainFrame, TWEEN_HOVER, {
					Size = Window._expandedSize,
				})
			end
		end)

		createTopButton("x", 2, function()
			Window:SetVisible(false)
		end)

		makeDraggable(topBar, mainFrame)

		local sidebar = createInstance("ScrollingFrame", {
			Name = "Sidebar",
			Size = UDim2.new(0, 134, 1, 0),
			BackgroundColor3 = THEME.TopBar,
			BorderSizePixel = 0,
			ScrollBarThickness = 2,
			ScrollBarImageColor3 = THEME.Accent,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			ClipsDescendants = true,
		}, bodyFrame)
		addPadding(sidebar, 8, 8, 8, 8)

		createInstance("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 4),
		}, sidebar)

		createInstance("Frame", {
			Name = "SidebarDivider",
			Position = UDim2.fromOffset(134, 0),
			Size = UDim2.new(0, 1, 1, 0),
			BackgroundColor3 = THEME.Stroke,
			BorderSizePixel = 0,
		}, bodyFrame)

		local contentArea = createInstance("Frame", {
			Name = "ContentArea",
			Position = UDim2.fromOffset(135, 0),
			Size = UDim2.new(1, -135, 1, 0),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
		}, bodyFrame)

		local mobileToggle = createInstance("TextButton", {
			Name = "MobileToggle",
			Position = UDim2.new(0, 16, 0, 72),
			Size = UDim2.fromOffset(78, 30),
			BackgroundColor3 = THEME.Background,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Font = Enum.Font.GothamBold,
			Text = titleText,
			TextColor3 = THEME.Accent,
			TextSize = 12,
			ZIndex = 20,
		}, screenGui)
		addCorner(mobileToggle, THEME.CornerRadius)
		addStroke(mobileToggle, THEME.Accent, 1, 0.35)

		local mobileOverlay = createInstance("Frame", {
			Name = "HoverOverlay",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = THEME.White,
			BackgroundTransparency = THEME.HoverIdle,
			BorderSizePixel = 0,
			ZIndex = 19,
		}, mobileToggle)
		addCorner(mobileOverlay, THEME.CornerRadius)

		track(mobileToggle.MouseEnter:Connect(function()
			tweenProp(mobileOverlay, TWEEN_HOVER, { BackgroundTransparency = THEME.HoverOver })
		end))
		track(mobileToggle.MouseLeave:Connect(function()
			tweenProp(mobileOverlay, TWEEN_HOVER, { BackgroundTransparency = THEME.HoverIdle })
		end))

		makeDraggable(mobileToggle, mobileToggle, function()
			Window:SetVisible(not Window._visible)
		end)

		local notifyContainer = createInstance("Frame", {
			Name = "Notifications",
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -16, 1, -16),
			Size = UDim2.new(0, 290, 1, -32),
			BackgroundTransparency = 1,
			ZIndex = 30,
		}, screenGui)

		createInstance("UIListLayout", {
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 8),
		}, notifyContainer)

		function Window:SetVisible(state)
			if self._destroyed then
				return
			end
			self._visible = state and true or false
			mainFrame.Visible = self._visible
		end

		track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if Window._destroyed or gameProcessed then
				return
			end
			if input.KeyCode == toggleKey then
				Window:SetVisible(not Window._visible)
			end
		end))

		function Window:Notify(notifyTitle, notifyText, duration)
			if self._destroyed then
				return
			end
			local life = tonumber(duration) or 4
			local card = createInstance("Frame", {
				Name = "Toast",
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = THEME.Panel,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				ZIndex = 31,
			}, notifyContainer)
			addCorner(card, THEME.CornerRadius)
			local cardStroke = addStroke(card, THEME.Stroke, 1, 1)

			local accentBar = createInstance("Frame", {
				Name = "AccentBar",
				Size = UDim2.new(0, 3, 1, 0),
				BackgroundColor3 = THEME.Accent,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 32,
			}, card)

			local inner = createInstance("Frame", {
				Name = "Inner",
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				ZIndex = 32,
			}, card)
			addPadding(inner, 8, 12, 12, 10)

			createInstance("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 3),
			}, inner)

			local titleLabel = createInstance("TextLabel", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = tostring(notifyTitle or titleText),
				TextColor3 = THEME.Text,
				TextTransparency = 1,
				TextSize = 13,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				LayoutOrder = 1,
				ZIndex = 33,
			}, inner)

			local bodyLabel = createInstance("TextLabel", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Font = Enum.Font.Gotham,
				Text = tostring(notifyText or ""),
				TextColor3 = THEME.SubText,
				TextTransparency = 1,
				TextSize = 12,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				LayoutOrder = 2,
				ZIndex = 33,
			}, inner)

			local progressBg = createInstance("Frame", {
				Name = "ProgressBg",
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 0, 1, 0),
				Size = UDim2.new(1, 0, 0, 2),
				BackgroundColor3 = THEME.Surface,
				BorderSizePixel = 0,
				ZIndex = 32,
			}, card)

			local progressFill = createInstance("Frame", {
				Name = "ProgressFill",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = THEME.Accent,
				BorderSizePixel = 0,
				ZIndex = 33,
			}, progressBg)

			tweenProp(card, TWEEN_NOTIFY, { BackgroundTransparency = 0.04 })
			tweenProp(cardStroke, TWEEN_NOTIFY, { Transparency = 0 })
			tweenProp(accentBar, TWEEN_NOTIFY, { BackgroundTransparency = 0 })
			tweenProp(titleLabel, TWEEN_NOTIFY, { TextTransparency = 0 })
			tweenProp(bodyLabel, TWEEN_NOTIFY, { TextTransparency = 0 })
			tweenProp(progressFill, TweenInfo.new(life, Enum.EasingStyle.Linear, Enum.EasingDirection.In), {
				Size = UDim2.fromScale(0, 1),
			})

			task.delay(life, function()
				if Window._destroyed or not card.Parent then
					return
				end
				tweenProp(card, TWEEN_NOTIFY, { BackgroundTransparency = 1 })
				tweenProp(cardStroke, TWEEN_NOTIFY, { Transparency = 1 })
				tweenProp(accentBar, TWEEN_NOTIFY, { BackgroundTransparency = 1 })
				tweenProp(titleLabel, TWEEN_NOTIFY, { TextTransparency = 1 })
				tweenProp(bodyLabel, TWEEN_NOTIFY, { TextTransparency = 1 })
				task.delay(0.22, function()
					if card and card.Parent then
						card:Destroy()
					end
				end)
			end)
		end

		function Window:AddTab(name)
			local tabName = type(name) == "table" and tostring(name.Title or name.Name or "Tab") or tostring(name or "Tab")
			local tabOrder = #self._tabs + 1

			local Tab = {}
			Tab._name = tabName
			Tab._hovered = false
			Tab._selected = false

			local tabButton = createInstance("TextButton", {
				Name = "Tab_" .. tabName,
				Size = UDim2.new(1, 0, 0, 30),
				BackgroundColor3 = THEME.White,
				BackgroundTransparency = THEME.HoverIdle,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Text = "",
				LayoutOrder = tabOrder,
			}, sidebar)
			addCorner(tabButton, THEME.CornerRadius)

			local tabIndicator = createInstance("Frame", {
				Name = "Indicator",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 4, 0.5, 0),
				Size = UDim2.fromOffset(3, 14),
				BackgroundColor3 = THEME.Accent,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			}, tabButton)
			addCorner(tabIndicator, UDim.new(1, 0))

			local tabLabel = createInstance("TextLabel", {
				Name = "Label",
				Position = UDim2.fromOffset(14, 0),
				Size = UDim2.new(1, -20, 1, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamMedium,
				Text = tabName,
				TextColor3 = THEME.SubText,
				TextSize = 12,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
			}, tabButton)

			local page = createInstance("ScrollingFrame", {
				Name = "Page_" .. tabName,
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ScrollBarThickness = 3,
				ScrollBarImageColor3 = THEME.Accent,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.new(0, 0, 0, 0),
				Visible = false,
			}, contentArea)
			addPadding(page, 10, 10, 10, 10)

			createInstance("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 8),
			}, page)

			local function updateTabVisual()
				if Tab._selected then
					tweenProp(tabButton, TWEEN_HOVER, {
						BackgroundColor3 = THEME.Accent,
						BackgroundTransparency = THEME.HoverActive,
					})
					tweenProp(tabIndicator, TWEEN_HOVER, { BackgroundTransparency = 0 })
					tweenProp(tabLabel, TWEEN_HOVER, { TextColor3 = THEME.Text })
				elseif Tab._hovered then
					tweenProp(tabButton, TWEEN_HOVER, {
						BackgroundColor3 = THEME.White,
						BackgroundTransparency = THEME.HoverOver,
					})
					tweenProp(tabIndicator, TWEEN_HOVER, { BackgroundTransparency = 1 })
					tweenProp(tabLabel, TWEEN_HOVER, { TextColor3 = THEME.Text })
				else
					tweenProp(tabButton, TWEEN_HOVER, {
						BackgroundColor3 = THEME.White,
						BackgroundTransparency = THEME.HoverIdle,
					})
					tweenProp(tabIndicator, TWEEN_HOVER, { BackgroundTransparency = 1 })
					tweenProp(tabLabel, TWEEN_HOVER, { TextColor3 = THEME.SubText })
				end
			end

			function Tab:Select()
				if Window._activeTab == Tab then
					return
				end
				if Window._activeTab then
					Window._activeTab._selected = false
					Window._activeTab._page.Visible = false
					Window._activeTab._updateVisual()
				end
				Window._activeTab = Tab
				Tab._selected = true
				page.Visible = true
				updateTabVisual()
			end

			Tab._page = page
			Tab._updateVisual = updateTabVisual

			track(tabButton.MouseEnter:Connect(function()
				Tab._hovered = true
				updateTabVisual()
			end))
			track(tabButton.MouseLeave:Connect(function()
				Tab._hovered = false
				updateTabVisual()
			end))
			track(tabButton.Activated:Connect(function()
				Tab:Select()
			end))

			table.insert(self._tabs, Tab)
			if #self._tabs == 1 then
				Tab:Select()
			end

			local sectionCount = 0

			function Tab:AddSection(sectionName)
				local secTitle = type(sectionName) == "table" and tostring(sectionName.Title or sectionName.Name or "Section") or tostring(sectionName or "Section")
				sectionCount += 1

				local Section = {}
				Section._expanded = true
				local itemCount = 0

				local sectionFrame = createInstance("Frame", {
					Name = "Section_" .. secTitle,
					Size = UDim2.new(1, 0, 0, 25),
					BackgroundColor3 = THEME.Panel,
					BorderSizePixel = 0,
					ClipsDescendants = true,
					LayoutOrder = sectionCount,
				}, page)
				addCorner(sectionFrame, THEME.CornerRadius)
				addStroke(sectionFrame, THEME.Stroke, 1, 0.25)

				local headerBtn = createInstance("TextButton", {
					Name = "Header",
					Size = UDim2.new(1, 0, 0, 25),
					BackgroundColor3 = THEME.White,
					BackgroundTransparency = THEME.HoverIdle,
					BorderSizePixel = 0,
					AutoButtonColor = false,
					Text = "",
				}, sectionFrame)
				addCorner(headerBtn, THEME.CornerRadius)

				createInstance("TextLabel", {
					Name = "Title",
					Position = UDim2.fromOffset(10, 0),
					Size = UDim2.new(1, -34, 1, 0),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = secTitle,
					TextColor3 = THEME.Text,
					TextSize = 12,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
				}, headerBtn)

				local arrowLabel = createInstance("TextLabel", {
					Name = "Arrow",
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -8, 0.5, 0),
					Size = UDim2.fromOffset(16, 16),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = "^",
					TextColor3 = THEME.SubText,
					TextSize = 13,
					Rotation = 180,
				}, headerBtn)

				local contentHolder = createInstance("Frame", {
					Name = "Content",
					Position = UDim2.fromOffset(0, 25),
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
				}, sectionFrame)
				addPadding(contentHolder, 6, 8, 8, 8)

				local contentLayout = createInstance("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 6),
				}, contentHolder)

				local function refreshHeight(instant)
					local targetHeight = 25
					if Section._expanded then
						local innerHeight = contentLayout.AbsoluteContentSize.Y
						if innerHeight > 0 then
							targetHeight = 25 + innerHeight + 14
						end
					end
					if instant then
						sectionFrame.Size = UDim2.new(1, 0, 0, targetHeight)
					else
						tweenProp(sectionFrame, TWEEN_SECTION, {
							Size = UDim2.new(1, 0, 0, targetHeight),
						})
					end
				end

				track(contentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
					if Section._expanded then
						refreshHeight(true)
					end
				end))

				track(headerBtn.MouseEnter:Connect(function()
					tweenProp(headerBtn, TWEEN_HOVER, { BackgroundTransparency = THEME.HoverOver })
				end))
				track(headerBtn.MouseLeave:Connect(function()
					tweenProp(headerBtn, TWEEN_HOVER, { BackgroundTransparency = THEME.HoverIdle })
				end))
				track(headerBtn.MouseButton1Down:Connect(function()
					tweenProp(headerBtn, TWEEN_HOVER, { BackgroundTransparency = THEME.HoverActive })
				end))
				track(headerBtn.MouseButton1Up:Connect(function()
					tweenProp(headerBtn, TWEEN_HOVER, { BackgroundTransparency = THEME.HoverOver })
				end))

				track(headerBtn.Activated:Connect(function()
					Section._expanded = not Section._expanded
					tweenProp(arrowLabel, TWEEN_SECTION, {
						Rotation = Section._expanded and 180 or 90,
					})
					refreshHeight(false)
				end))

				function Section:AddLabel(text)
					itemCount += 1
					local labelText = tostring(text or "")

					local labelFrame = createInstance("Frame", {
						Name = "Label",
						Size = UDim2.new(1, 0, 0, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
						BackgroundTransparency = 1,
						LayoutOrder = itemCount,
					}, contentHolder)

					local textLabel = createInstance("TextLabel", {
						Size = UDim2.new(1, 0, 0, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
						BackgroundTransparency = 1,
						Font = Enum.Font.Gotham,
						Text = labelText,
						TextColor3 = THEME.SubText,
						TextSize = 12,
						TextWrapped = true,
						TextXAlignment = Enum.TextXAlignment.Left,
					}, labelFrame)
					addPadding(textLabel, 2, 2, 4, 4)

					local LabelObj = {}
					function LabelObj:Set(newText)
						labelText = tostring(newText or "")
						textLabel.Text = labelText
					end
					function LabelObj:Get()
						return labelText
					end
					return LabelObj
				end

				function Section:AddButton(cfg)
					cfg = cfg or {}
					itemCount += 1
					local btnTitle = tostring(cfg.Title or "Button")
					local callback = cfg.Callback

					local btn = createInstance("TextButton", {
						Name = "Button_" .. btnTitle,
						Size = UDim2.new(1, 0, 0, 28),
						BackgroundColor3 = THEME.White,
						BackgroundTransparency = THEME.HoverIdle,
						BorderSizePixel = 0,
						AutoButtonColor = false,
						Font = Enum.Font.GothamMedium,
						Text = btnTitle,
						TextColor3 = THEME.Text,
						TextSize = 12,
						LayoutOrder = itemCount,
					}, contentHolder)
					addCorner(btn, THEME.CornerRadius)
					addStroke(btn, THEME.Stroke, 1, 0.45)

					track(btn.MouseEnter:Connect(function()
						tweenProp(btn, TWEEN_HOVER, { BackgroundTransparency = THEME.HoverOver })
					end))
					track(btn.MouseLeave:Connect(function()
						tweenProp(btn, TWEEN_HOVER, { BackgroundTransparency = THEME.HoverIdle })
					end))
					track(btn.MouseButton1Down:Connect(function()
						tweenProp(btn, TWEEN_HOVER, { BackgroundTransparency = THEME.HoverActive })
					end))
					track(btn.MouseButton1Up:Connect(function()
						tweenProp(btn, TWEEN_HOVER, { BackgroundTransparency = THEME.HoverOver })
					end))
					track(btn.Activated:Connect(function()
						safeCall(callback)
					end))

					local ButtonObj = {}
					function ButtonObj:SetTitle(newTitle)
						btnTitle = tostring(newTitle or "")
						btn.Text = btnTitle
					end
					function ButtonObj:Fire()
						safeCall(callback)
					end
					return ButtonObj
				end

				function Section:AddToggle(cfg)
					cfg = cfg or {}
					itemCount += 1
					local toggleTitle = tostring(cfg.Title or "Toggle")
					local state = cfg.Default == true
					local callback = cfg.Callback

					local row = createInstance("TextButton", {
						Name = "Toggle_" .. toggleTitle,
						Size = UDim2.new(1, 0, 0, 28),
						BackgroundColor3 = THEME.White,
						BackgroundTransparency = THEME.HoverIdle,
						BorderSizePixel = 0,
						AutoButtonColor = false,
						Text = "",
						LayoutOrder = itemCount,
					}, contentHolder)
					addCorner(row, THEME.CornerRadius)

					createInstance("TextLabel", {
						Name = "Title",
						Position = UDim2.fromOffset(10, 0),
						Size = UDim2.new(1, -40, 1, 0),
						BackgroundTransparency = 1,
						Font = Enum.Font.Gotham,
						Text = toggleTitle,
						TextColor3 = THEME.Text,
						TextSize = 12,
						TextTruncate = Enum.TextTruncate.AtEnd,
						TextXAlignment = Enum.TextXAlignment.Left,
					}, row)

					local box = createInstance("Frame", {
						Name = "CheckBox",
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, -8, 0.5, 0),
						Size = UDim2.fromOffset(18, 18),
						BackgroundColor3 = state and THEME.Accent or THEME.Surface,
						BorderSizePixel = 0,
					}, row)
					addCorner(box, UDim.new(0, 4))
					local boxStroke = addStroke(box, state and THEME.Accent or THEME.Stroke, 1, 0)

					local checkLabel = createInstance("TextLabel", {
						Name = "Checkmark",
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						Font = Enum.Font.GothamBold,
						Text = CHECKMARK,
						TextColor3 = THEME.DarkText,
						TextSize = 12,
						TextTransparency = state and 0 or 1,
					}, box)

					local function renderToggle(val)
						tweenProp(box, TWEEN_HOVER, {
							BackgroundColor3 = val and THEME.Accent or THEME.Surface,
						})
						tweenProp(boxStroke, TWEEN_HOVER, {
							Color = val and THEME.Accent or THEME.Stroke,
						})
						tweenProp(checkLabel, TWEEN_HOVER, {
							TextTransparency = val and 0 or 1,
						})
					end

					track(row.MouseEnter:Connect(function()
						tweenProp(row, TWEEN_HOVER, { BackgroundTransparency = THEME.HoverOver })
					end))
					track(row.MouseLeave:Connect(function()
						tweenProp(row, TWEEN_HOVER, { BackgroundTransparency = THEME.HoverIdle })
					end))
					track(row.MouseButton1Down:Connect(function()
						tweenProp(row, TWEEN_HOVER, { BackgroundTransparency = THEME.HoverActive })
					end))
					track(row.MouseButton1Up:Connect(function()
						tweenProp(row, TWEEN_HOVER, { BackgroundTransparency = THEME.HoverOver })
					end))

					local ToggleObj = {}
					function ToggleObj:Set(newState, silent)
						local nextState = newState == true
						if state == nextState then
							return
						end
						state = nextState
						renderToggle(state)
						if not silent then
							safeCall(callback, state)
						end
					end
					function ToggleObj:Get()
						return state
					end

					track(row.Activated:Connect(function()
						ToggleObj:Set(not state, false)
					end))

					return ToggleObj
				end

				function Section:AddSlider(cfg)
					cfg = cfg or {}
					itemCount += 1
					local sliderTitle = tostring(cfg.Title or "Slider")
					local minVal = tonumber(cfg.Min) or 0
					local maxVal = tonumber(cfg.Max) or 100
					if maxVal <= minVal then
						maxVal = minVal + 1
					end
					local step = tonumber(cfg.Step) or 1
					local currentVal = math.clamp(tonumber(cfg.Default) or minVal, minVal, maxVal)
					local callback = cfg.Callback

					local function snapValue(raw)
						local snapped = minVal + math.floor(((raw - minVal) / step) + 0.5) * step
						snapped = math.clamp(snapped, minVal, maxVal)
						if step < 1 then
							snapped = math.floor(snapped * 100 + 0.5) / 100
						end
						return snapped
					end

					currentVal = snapValue(currentVal)

					local container = createInstance("Frame", {
						Name = "Slider_" .. sliderTitle,
						Size = UDim2.new(1, 0, 0, 44),
						BackgroundColor3 = THEME.White,
						BackgroundTransparency = THEME.HoverIdle,
						BorderSizePixel = 0,
						LayoutOrder = itemCount,
					}, contentHolder)
					addCorner(container, THEME.CornerRadius)

					createInstance("TextLabel", {
						Name = "Title",
						Position = UDim2.fromOffset(10, 4),
						Size = UDim2.new(1, -72, 0, 18),
						BackgroundTransparency = 1,
						Font = Enum.Font.Gotham,
						Text = sliderTitle,
						TextColor3 = THEME.Text,
						TextSize = 12,
						TextTruncate = Enum.TextTruncate.AtEnd,
						TextXAlignment = Enum.TextXAlignment.Left,
					}, container)

					local valueLabel = createInstance("TextLabel", {
						Name = "Value",
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.new(1, -10, 0, 4),
						Size = UDim2.fromOffset(56, 18),
						BackgroundTransparency = 1,
						Font = Enum.Font.GothamMedium,
						Text = tostring(currentVal),
						TextColor3 = THEME.Accent,
						TextSize = 12,
						TextXAlignment = Enum.TextXAlignment.Right,
					}, container)

					local trackHit = createInstance("TextButton", {
						Name = "TrackHit",
						Position = UDim2.new(0, 10, 0, 24),
						Size = UDim2.new(1, -20, 0, 16),
						BackgroundTransparency = 1,
						Text = "",
						AutoButtonColor = false,
					}, container)

					local barBg = createInstance("Frame", {
						Name = "BarBg",
						AnchorPoint = Vector2.new(0, 0.5),
						Position = UDim2.fromScale(0, 0.5),
						Size = UDim2.new(1, 0, 0, 5),
						BackgroundColor3 = THEME.Surface,
						BorderSizePixel = 0,
					}, trackHit)
					addCorner(barBg, UDim.new(1, 0))

					local initialAlpha = (currentVal - minVal) / (maxVal - minVal)

					local barFill = createInstance("Frame", {
						Name = "BarFill",
						Size = UDim2.fromScale(initialAlpha, 1),
						BackgroundColor3 = THEME.Accent,
						BorderSizePixel = 0,
					}, barBg)
					addCorner(barFill, UDim.new(1, 0))

					local knob = createInstance("Frame", {
						Name = "Knob",
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(initialAlpha, 0.5),
						Size = UDim2.fromOffset(12, 12),
						BackgroundColor3 = THEME.Text,
						BorderSizePixel = 0,
					}, barBg)
					addCorner(knob, UDim.new(1, 0))
					addStroke(knob, THEME.Accent, 1.5, 0)

					local SliderObj = {}

					function SliderObj:Set(val, silent)
						local nextVal = snapValue(tonumber(val) or minVal)
						local alpha = (nextVal - minVal) / (maxVal - minVal)
						barFill.Size = UDim2.fromScale(alpha, 1)
						knob.Position = UDim2.fromScale(alpha, 0.5)
						valueLabel.Text = tostring(nextVal)
						if nextVal ~= currentVal then
							currentVal = nextVal
							if not silent then
								safeCall(callback, currentVal)
							end
						end
					end

					function SliderObj:Get()
						return currentVal
					end

					local sliding = false
					local slideInput = nil

					local function updateFromPosition(posX)
						local absPos = barBg.AbsolutePosition.X
						local absSize = barBg.AbsoluteSize.X
						if absSize <= 0 then
							return
						end
						local alpha = math.clamp((posX - absPos) / absSize, 0, 1)
						local raw = minVal + (maxVal - minVal) * alpha
						SliderObj:Set(raw, false)
					end

					track(container.MouseEnter:Connect(function()
						tweenProp(container, TWEEN_HOVER, { BackgroundTransparency = THEME.HoverOver })
					end))
					track(container.MouseLeave:Connect(function()
						if not sliding then
							tweenProp(container, TWEEN_HOVER, { BackgroundTransparency = THEME.HoverIdle })
						end
					end))

					track(trackHit.InputBegan:Connect(function(input)
						if Window._destroyed then
							return
						end
						if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
							sliding = true
							slideInput = input
							tweenProp(container, TWEEN_HOVER, { BackgroundTransparency = THEME.HoverActive })
							updateFromPosition(input.Position.X)
						end
					end))

					track(UserInputService.InputChanged:Connect(function(input)
						if Window._destroyed or not sliding then
							return
						end
						if input.UserInputType == Enum.UserInputType.MouseMovement or input == slideInput then
							updateFromPosition(input.Position.X)
						end
					end))

					track(UserInputService.InputEnded:Connect(function(input)
						if not sliding then
							return
						end
						if input.UserInputType == Enum.UserInputType.MouseButton1 or input == slideInput then
							sliding = false
							slideInput = nil
							tweenProp(container, TWEEN_HOVER, { BackgroundTransparency = THEME.HoverIdle })
						end
					end))

					return SliderObj
				end

				function Section:AddDropdown(cfg)
					cfg = cfg or {}
					itemCount += 1
					local dropTitle = tostring(cfg.Title or "Dropdown")
					local optionsList = type(cfg.Options) == "table" and cfg.Options or {}
					local selected = cfg.Default
					if selected == nil and #optionsList > 0 then
						selected = optionsList[1]
					end
					local callback = cfg.Callback
					local isOpen = false

					local container = createInstance("Frame", {
						Name = "Dropdown_" .. dropTitle,
						Size = UDim2.new(1, 0, 0, 28),
						BackgroundColor3 = THEME.White,
						BackgroundTransparency = THEME.HoverIdle,
						BorderSizePixel = 0,
						ClipsDescendants = true,
						LayoutOrder = itemCount,
					}, contentHolder)
					addCorner(container, THEME.CornerRadius)
					addStroke(container, THEME.Stroke, 1, 0.55)

					local dropHeader = createInstance("TextButton", {
						Name = "Header",
						Size = UDim2.new(1, 0, 0, 28),
						BackgroundColor3 = THEME.White,
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						AutoButtonColor = false,
						Text = "",
					}, container)

					createInstance("TextLabel", {
						Name = "Title",
						Position = UDim2.fromOffset(10, 0),
						Size = UDim2.new(0.5, -10, 1, 0),
						BackgroundTransparency = 1,
						Font = Enum.Font.Gotham,
						Text = dropTitle,
						TextColor3 = THEME.Text,
						TextSize = 12,
						TextTruncate = Enum.TextTruncate.AtEnd,
						TextXAlignment = Enum.TextXAlignment.Left,
					}, dropHeader)

					local selectedLabel = createInstance("TextLabel", {
						Name = "Selected",
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.new(1, -24, 0, 0),
						Size = UDim2.new(0.5, -24, 1, 0),
						BackgroundTransparency = 1,
						Font = Enum.Font.GothamMedium,
						Text = selected ~= nil and tostring(selected) or "None",
						TextColor3 = THEME.Accent,
						TextSize = 12,
						TextTruncate = Enum.TextTruncate.AtEnd,
						TextXAlignment = Enum.TextXAlignment.Right,
					}, dropHeader)

					local dropArrow = createInstance("TextLabel", {
						Name = "Arrow",
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, -7, 0.5, 0),
						Size = UDim2.fromOffset(14, 14),
						BackgroundTransparency = 1,
						Font = Enum.Font.GothamBold,
						Text = "^",
						TextColor3 = THEME.SubText,
						TextSize = 12,
						Rotation = 90,
					}, dropHeader)

					local listScroll = createInstance("ScrollingFrame", {
						Name = "Options",
						Position = UDim2.fromOffset(0, 28),
						Size = UDim2.new(1, 0, 0, 0),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						ScrollBarThickness = 2,
						ScrollBarImageColor3 = THEME.Accent,
						AutomaticCanvasSize = Enum.AutomaticSize.Y,
						CanvasSize = UDim2.new(0, 0, 0, 0),
					}, container)
					addPadding(listScroll, 4, 6, 6, 6)

					createInstance("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 3),
					}, listScroll)

					local optionButtons = {}

					local function getListHeight()
						local count = #optionsList
						if count == 0 then
							return 0
						end
						local rawHeight = count * 24 + math.max(0, count - 1) * 3 + 10
						return math.min(rawHeight, 136)
					end

					local function updateDropdownSize(instant)
						local listH = isOpen and getListHeight() or 0
						local totalH = 28 + listH
						listScroll.Size = UDim2.new(1, 0, 0, listH)
						if instant then
							container.Size = UDim2.new(1, 0, 0, totalH)
						else
							tweenProp(container, TWEEN_SECTION, {
								Size = UDim2.new(1, 0, 0, totalH),
							})
						end
					end

					local DropdownObj = {}

					local function refreshOptionHighlights()
						for _, entry in ipairs(optionButtons) do
							local active = entry.value == selected
							entry.button.BackgroundColor3 = active and THEME.Accent or THEME.White
							entry.button.BackgroundTransparency = active and THEME.HoverActive or THEME.HoverIdle
							entry.button.TextColor3 = active and THEME.Text or THEME.SubText
						end
					end

					function DropdownObj:Set(val, silent)
						selected = val
						selectedLabel.Text = selected ~= nil and tostring(selected) or "None"
						refreshOptionHighlights()
						if not silent then
							safeCall(callback, selected)
						end
					end

					function DropdownObj:Get()
						return selected
					end

					local function rebuildOptions(newOptions)
						for _, entry in ipairs(optionButtons) do
							if entry.button and entry.button.Parent then
								entry.button:Destroy()
							end
						end
						table.clear(optionButtons)
						optionsList = type(newOptions) == "table" and newOptions or {}

						for idx, opt in ipairs(optionsList) do
							local optText = tostring(opt)
							local optBtn = createInstance("TextButton", {
								Name = "Opt_" .. optText,
								Size = UDim2.new(1, 0, 0, 24),
								BackgroundColor3 = opt == selected and THEME.Accent or THEME.White,
								BackgroundTransparency = opt == selected and THEME.HoverActive or THEME.HoverIdle,
								BorderSizePixel = 0,
								AutoButtonColor = false,
								Font = Enum.Font.Gotham,
								Text = optText,
								TextColor3 = opt == selected and THEME.Text or THEME.SubText,
								TextSize = 12,
								TextXAlignment = Enum.TextXAlignment.Left,
								LayoutOrder = idx,
							}, listScroll)
							addCorner(optBtn, UDim.new(0, 4))
							addPadding(optBtn, 0, 0, 8, 8)

							track(optBtn.MouseEnter:Connect(function()
								if opt ~= selected then
									tweenProp(optBtn, TWEEN_HOVER, {
										BackgroundTransparency = THEME.HoverOver,
										TextColor3 = THEME.Text,
									})
								end
							end))
							track(optBtn.MouseLeave:Connect(function()
								if opt ~= selected then
									tweenProp(optBtn, TWEEN_HOVER, {
										BackgroundTransparency = THEME.HoverIdle,
										TextColor3 = THEME.SubText,
									})
								end
							end))
							track(optBtn.Activated:Connect(function()
								DropdownObj:Set(opt, false)
								isOpen = false
								tweenProp(dropArrow, TWEEN_SECTION, { Rotation = 90 })
								updateDropdownSize(false)
							end))

							table.insert(optionButtons, { value = opt, button = optBtn })
						end

						updateDropdownSize(true)
					end

					function DropdownObj:Refresh(newOptions, newDefault)
						rebuildOptions(newOptions)
						if newDefault ~= nil then
							DropdownObj:Set(newDefault, true)
						elseif #optionsList > 0 then
							DropdownObj:Set(optionsList[1], true)
						else
							DropdownObj:Set(nil, true)
						end
					end

					track(dropHeader.MouseEnter:Connect(function()
						tweenProp(container, TWEEN_HOVER, { BackgroundTransparency = THEME.HoverOver })
					end))
					track(dropHeader.MouseLeave:Connect(function()
						tweenProp(container, TWEEN_HOVER, { BackgroundTransparency = THEME.HoverIdle })
					end))
					track(dropHeader.Activated:Connect(function()
						isOpen = not isOpen
						tweenProp(dropArrow, TWEEN_SECTION, { Rotation = isOpen and 180 or 90 })
						updateDropdownSize(false)
					end))

					rebuildOptions(optionsList)
					return DropdownObj
				end

				refreshHeight(true)
				return Section
			end

			return Tab
		end

		function Window:Destroy()
			if self._destroyed then
				return
			end
			self._destroyed = true
			for _, conn in ipairs(self._connections) do
				if conn and conn.Connected then
					conn:Disconnect()
				end
			end
			table.clear(self._connections)
			if self.ScreenGui and self.ScreenGui.Parent then
				self.ScreenGui:Destroy()
			end
		end

		return Window
	end

	return NeverUI
end)()

local NeverEngine = (function()
	--[[
	    Never V0.1 - Bee Swarm Simulator Core Engine
	    Pure Roblox Luau | Janitor-style Cleanup | UI-Bindable State
	]]

	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Workspace = game:GetService("Workspace")

	local LocalPlayer = Players.LocalPlayer

	-- UI-Bindable State Table (defaults applied; can be mutated directly or replaced via Engine:SetState)
	local State = {
	    AutoFarm = false,
	    AutoDig = false,
	    SelectedField = "Sunflower Field",
	    MovementMode = "Tween", -- "Tween" | "Walk"
	    TweenSpeed = 65,

	    CollectTokens = true,
	    PrioritizeTokenLinks = true,
	    CollectStickers = true,

	    WalkSpeedEnabled = false,
	    WalkSpeed = 50,

	    FlyEnabled = false,
	    FlySpeed = 70,

	    SafeZones = true,
	}

	-- Constants
	local TOKEN_LINK_TEXTURE = "rbxassetid://1629547638"
	local DEFAULT_FIELD_RADIUS = 45
	local NEARBY_TOKEN_RADIUS = 32
	local HAZARD_AVOID_RADIUS = 16
	local DIG_INTERVAL = 0.12
	local WANDER_INTERVAL = 1.6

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

	-- Janitor-style Cleanup Manager
	local Cleanup = {
	    _items = {} :: { any },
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
	    _activeTween = nil :: Tween?,
	    _moveGeneration = 0,
	    _lastDigTime = 0,
	    _lastWanderTime = 0,
	    _defaultWalkSpeed = nil :: number?,
	    _noclipParts = {} :: { [BasePart]: boolean },
	    _safeZoneCache = {} :: { [BasePart]: boolean },
	    _safeZonesApplied = nil :: boolean?,
	    _flyAttachment = nil :: Attachment?,
	    _flyVelocity = nil :: LinearVelocity?,
	    _flyOrientation = nil :: AlignOrientation?,
	}

	function Engine:SetState(newState: { [string]: any })
	    State = newState
	    self.State = newState
	end

	-- Character Helpers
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
	function Engine:MoveTo(targetCFrame: CFrame): boolean
	    local char = getCharacter()
	    local hum = getHumanoid(char)
	    local hrp = getRootPart(char)
	    if not char or not hum or not hrp then
	        return false
	    end

	    self:CancelMovement()
	    local myGen = self._moveGeneration
	    self._isMoving = true

	    local mode = State.MovementMode or "Tween"
	    local completed = false

	    if mode == "Walk" then
	        local finishedSignal = hum.MoveToFinished
	        local reached = false
	        local waitDone = false

	        local conn: RBXScriptConnection
	        conn = finishedSignal:Connect(function(didReach: boolean)
	            reached = didReach
	            waitDone = true
	        end)

	        hum:MoveTo(targetCFrame.Position)

	        local startTime = os.clock()
	        local maxDuration = math.max(2, (hrp.Position - targetCFrame.Position).Magnitude / math.max(hum.WalkSpeed, 16) + 2)

	        while self._running and not self._isRespawning and self._moveGeneration == myGen and not waitDone do
	            if not getHumanoid(char) or not getRootPart(char) then
	                break
	            end
	            if os.clock() - startTime > maxDuration then
	                break
	            end
	            if (hrp.Position - targetCFrame.Position).Magnitude <= 3 then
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
	        -- Tween Mode with Noclip & Velocity Zeroing
	        local speed = math.max(tonumber(State.TweenSpeed) or 65, 1)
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
	            local finishedConn: RBXScriptConnection
	            finishedConn = tween.Completed:Connect(function(playbackState)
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

	            if char.Parent then
	                zeroAssemblyVelocity(char)
	            end
	            setCharacterNoclip(false)
	        end
	    end

	    if self._moveGeneration == myGen then
	        self._isMoving = false
	    end

	    return completed
	end

	-- Hazard Avoidance Helper
	local function getParticlePosition(obj: Instance): Vector3?
	    if obj:IsA("BasePart") then
	        return obj.Position
	    elseif obj:IsA("Model") then
	        local primary = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
	        if primary then
	            return primary.Position
	        end
	    end
	    return nil
	end

	local function isPositionNearHazard(position: Vector3): boolean
	    local particles = Workspace:FindFirstChild("Particles")
	    if not particles then
	        return false
	    end

	    for _, item in ipairs(particles:GetChildren()) do
	        local isHazard = false

	        if item.Name == "WarningDisk" and item:IsA("BasePart") then
	            -- Vicious Bee spike warning disk
	            if math.abs(item.Size.X - 10) < 0.5 then
	                isHazard = true
	            end
	        elseif item.Name == "Spinner" or item.Name == "Gust" or item.Name == "TornadoInstance" then
	            isHazard = true
	        end

	        if isHazard then
	            local hazardPos = getParticlePosition(item)
	            if hazardPos then
	                local horizontalDist = Vector3.new(position.X - hazardPos.X, 0, position.Z - hazardPos.Z).Magnitude
	                if horizontalDist <= HAZARD_AVOID_RADIUS then
	                    return true
	                end
	            end
	        end
	    end

	    return false
	end

	-- Token Collector Scanner
	local function getBestToken(fieldCenter: Vector3, fieldSize: Vector3, playerPos: Vector3): BasePart?
	    if not State.CollectTokens then
	        return nil
	    end

	    local collectibles = Workspace:FindFirstChild("Collectibles")
	    if not collectibles then
	        return nil
	    end

	    local fieldRadius = math.max(fieldSize.X, fieldSize.Z) * 0.5 + 8
	    local bestToken: BasePart? = nil
	    local bestScore = -math.huge

	    for _, child in ipairs(collectibles:GetChildren()) do
	        if child:IsA("BasePart") and child.Transparency < 0.8 then
	            local tokenPos = child.Position
	            local distFromPlayer = (tokenPos - playerPos).Magnitude
	            local distFromField = Vector3.new(tokenPos.X - fieldCenter.X, 0, tokenPos.Z - fieldCenter.Z).Magnitude

	            local inField = distFromField <= fieldRadius and math.abs(tokenPos.Y - fieldCenter.Y) <= 24
	            local isNearby = distFromPlayer <= NEARBY_TOKEN_RADIUS

	            if inField or isNearby then
	                local isSticker = child:FindFirstChild("Spots") ~= nil
	                if isSticker and not State.CollectStickers then
	                    continue
	                end

	                if not isPositionNearHazard(tokenPos) then
	                    local frontDecal = child:FindFirstChild("FrontDecal")
	                    local texture = if frontDecal and frontDecal:IsA("Decal") then frontDecal.Texture else ""
	                    local isTokenLink = (texture == TOKEN_LINK_TEXTURE)

	                    local score = -distFromPlayer
	                    if isSticker and State.CollectStickers then
	                        score += 500
	                    end
	                    if isTokenLink and State.PrioritizeTokenLinks then
	                        score += 1000
	                    end

	                    if score > bestScore then
	                        bestScore = score
	                        bestToken = child
	                    end
	                end
	            end
	        end
	    end

	    return bestToken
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

	    local retroEvent = Workspace:FindFirstChild("RetroEvent")
	    if retroEvent then
	        local portal = retroEvent:FindFirstChild("RetroChallengePortal")
	        if portal then
	            setSafeZoneInstance(portal:FindFirstChild("Trigger"), enabled)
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

	    Engine._flyOrientation.CFrame = CFrame.lookAt(Vector3.zero, Vector3.new(forward.X, 0, forward.Z).Magnitude > 0.01 and Vector3.new(forward.X, 0, forward.Z) or hrp.CFrame.LookVector)
	end

	-- Auto-Dig Trigger
	local function triggerAutoDig()
	    if not State.AutoDig then
	        return
	    end

	    local now = os.clock()
	    if now - Engine._lastDigTime < DIG_INTERVAL then
	        return
	    end
	    Engine._lastDigTime = now

	    local events = ReplicatedStorage:FindFirstChild("Events")
	    local toolCollect = if events then events:FindFirstChild("ToolCollect") else nil

	    if toolCollect and toolCollect:IsA("RemoteEvent") then
	        local ok = pcall(function()
	            toolCollect:FireServer()
	        end)
	        if ok then
	            return
	        end
	    end

	    -- LocalCollect fallback
	    local char = getCharacter()
	    local localCollect = if events then events:FindFirstChild("LocalCollect") else nil
	    if localCollect and localCollect:IsA("BindableEvent") then
	        pcall(function()
	            localCollect:Fire()
	        end)
	    elseif char then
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
	            else
	                pcall(function()
	                    tool:Activate()
	                end)
	            end
	        end
	    end
	end

	-- Auto-Farm Step (non-blocking dispatch from Heartbeat)
	local function stepAutoFarm()
	    if not State.AutoFarm or Engine._isRespawning or Engine._isMoving then
	        return
	    end

	    local hrp = getRootPart()
	    if not hrp then
	        return
	    end

	    local fieldName = State.SelectedField or "Sunflower Field"
	    local fieldCFrame, fieldSize = getFieldData(fieldName)
	    local horizontalDistToField = Vector3.new(hrp.Position.X - fieldCFrame.Position.X, 0, hrp.Position.Z - fieldCFrame.Position.Z).Magnitude
	    local verticalDistToField = math.abs(hrp.Position.Y - fieldCFrame.Position.Y)
	    local fieldRadius = math.max(fieldSize.X, fieldSize.Z) * 0.5

	    -- 1. Move to selected field if outside field bounds
	    if horizontalDistToField > fieldRadius + 5 or verticalDistToField > 22 then
	        task.spawn(function()
	            if Engine._running and State.AutoFarm and not Engine._isMoving then
	                Engine:MoveTo(fieldCFrame)
	            end
	        end)
	        return
	    end

	    -- 2. Collect nearby / prioritized tokens
	    local targetToken = getBestToken(fieldCFrame.Position, fieldSize, hrp.Position)
	    if targetToken and targetToken.Parent then
	        local targetCF = CFrame.new(targetToken.Position.X, fieldCFrame.Position.Y, targetToken.Position.Z)
	        task.spawn(function()
	            if Engine._running and State.AutoFarm and not Engine._isMoving then
	                Engine:MoveTo(targetCF)
	            end
	        end)
	        return
	    end

	    -- 3. Wander within field bounds when idle
	    local now = os.clock()
	    if now - Engine._lastWanderTime >= WANDER_INTERVAL then
	        Engine._lastWanderTime = now
	        local halfX = math.max((fieldSize.X * 0.5) - 6, 6)
	        local halfZ = math.max((fieldSize.Z * 0.5) - 6, 6)

	        for _ = 1, 5 do
	            local offsetX = (math.random() * 2 - 1) * halfX
	            local offsetZ = (math.random() * 2 - 1) * halfZ
	            local wanderPos = Vector3.new(fieldCFrame.Position.X + offsetX, fieldCFrame.Position.Y, fieldCFrame.Position.Z + offsetZ)

	            if not isPositionNearHazard(wanderPos) then
	                local wanderCF = CFrame.new(wanderPos)
	                task.spawn(function()
	                    if Engine._running and State.AutoFarm and not Engine._isMoving then
	                        Engine:MoveTo(wanderCF)
	                    end
	                end)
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
	        Engine:CancelMovement()
	        destroyFlyConstraints()

	        if Engine._running then
	            local newChar = LocalPlayer.CharacterAdded:Wait()
	            if Engine._running and newChar then
	                newChar:WaitForChild("HumanoidRootPart", 10)
	                Engine._isRespawning = false
	            end
	        end
	    end))
	end

	-- Engine Lifecycle
	function Engine:Start()
	    if self._running then
	        return
	    end
	    self._running = true
	    self._isRespawning = false
	    self._safeZonesApplied = nil

	    if LocalPlayer.Character then
	        task.spawn(bindCharacter, LocalPlayer.Character)
	    end

	    Cleanup:AddConnection(LocalPlayer.CharacterAdded:Connect(function(newCharacter)
	        if self._running then
	            task.spawn(bindCharacter, newCharacter)
	        end
	    end))

	    Cleanup:AddConnection(RunService.Heartbeat:Connect(function()
	        if not self._running or self._isRespawning then
	            return
	        end

	        updateSafeZones(State.SafeZones ~= false)
	        updateWalkSpeed()
	        updateFly()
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

	    self:CancelMovement()
	    destroyFlyConstraints()
	    updateSafeZones(false)

	    local hum = getHumanoid()
	    if hum and self._defaultWalkSpeed then
	        hum.WalkSpeed = self._defaultWalkSpeed
	    end

	    Cleanup:Destroy()
	end

	Engine.State = State
	return Engine
end)()

-- ============================================================================
-- UI Wiring (Never V0.1)
-- ============================================================================

local State = NeverEngine.State

local Window = NeverUI:CreateWindow({
    Title = "Never",
    Version = NEVER_VERSION,
})

-- 1. Farm Tab
local FarmTab = Window:AddTab("Farm")

local AutoFarmSec = FarmTab:AddSection("Auto-Farm")
AutoFarmSec:AddToggle({
    Title = "Auto-Farm",
    Default = State.AutoFarm,
    Callback = function(val)
        State.AutoFarm = val
        if not val then
            NeverEngine:CancelMovement()
        end
    end,
})
AutoFarmSec:AddToggle({
    Title = "Auto-Dig",
    Default = State.AutoDig,
    Callback = function(val)
        State.AutoDig = val
    end,
})
AutoFarmSec:AddDropdown({
    Title = "Field",
    Options = {
        "Sunflower Field",
        "Dandelion Field",
        "Mushroom Field",
        "Blue Flower Field",
        "Clover Field",
        "Spider Field",
        "Strawberry Field",
        "Bamboo Field",
        "Pineapple Patch",
        "Stump Field",
        "Cactus Field",
        "Pumpkin Patch",
        "Pine Tree Forest",
        "Rose Field",
        "Mountain Top Field",
        "Pepper Patch",
        "Coconut Field",
    },
    Default = State.SelectedField,
    Callback = function(val)
        State.SelectedField = val
        NeverEngine:CancelMovement()
    end,
})
AutoFarmSec:AddDropdown({
    Title = "Movement Mode",
    Options = { "Tween", "Walk" },
    Default = State.MovementMode,
    Callback = function(val)
        State.MovementMode = val
        NeverEngine:CancelMovement()
    end,
})
AutoFarmSec:AddSlider({
    Title = "Tween Speed",
    Min = 25,
    Max = 120,
    Default = State.TweenSpeed,
    Callback = function(val)
        State.TweenSpeed = val
    end,
})

local TokensSec = FarmTab:AddSection("Tokens & Collectibles")
TokensSec:AddToggle({
    Title = "Collect Tokens",
    Default = State.CollectTokens,
    Callback = function(val)
        State.CollectTokens = val
    end,
})
TokensSec:AddToggle({
    Title = "Prioritize Token Links",
    Default = State.PrioritizeTokenLinks,
    Callback = function(val)
        State.PrioritizeTokenLinks = val
    end,
})
TokensSec:AddToggle({
    Title = "Collect Stickers",
    Default = State.CollectStickers,
    Callback = function(val)
        State.CollectStickers = val
    end,
})

-- 2. Player Tab
local PlayerTab = Window:AddTab("Player")

local MovementSec = PlayerTab:AddSection("Movement")
MovementSec:AddToggle({
    Title = "Walk Speed",
    Default = State.WalkSpeedEnabled,
    Callback = function(val)
        State.WalkSpeedEnabled = val
    end,
})
MovementSec:AddSlider({
    Title = "Walk Speed",
    Min = 16,
    Max = 120,
    Default = State.WalkSpeed,
    Callback = function(val)
        State.WalkSpeed = val
    end,
})
MovementSec:AddToggle({
    Title = "Fly",
    Default = State.FlyEnabled,
    Callback = function(val)
        State.FlyEnabled = val
    end,
})
MovementSec:AddSlider({
    Title = "Fly Speed",
    Min = 20,
    Max = 150,
    Default = State.FlySpeed,
    Callback = function(val)
        State.FlySpeed = val
    end,
})

-- 3. Config Tab
local ConfigTab = Window:AddTab("Config")

local SafetySec = ConfigTab:AddSection("Safety & System")
SafetySec:AddToggle({
    Title = "Disable Portal/Pit Touch",
    Default = State.SafeZones,
    Callback = function(val)
        State.SafeZones = val
    end,
})
SafetySec:AddLabel("Version: Never " .. NEVER_VERSION)
SafetySec:AddLabel("Toggle UI: RightShift")
SafetySec:AddButton({
    Title = "Unload Never",
    Callback = function()
        NeverEngine:Stop()
        Window:Destroy()
    end,
})

NeverEngine:Start()
Window:Notify("Never " .. NEVER_VERSION, "Loaded Bee Swarm Simulator suite.", 4)
