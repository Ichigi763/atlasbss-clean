--[=[
    Never — Bee Swarm Simulator Script
    Version: V0.2
    Versioning: +0.0.1 for minor updates, +0.1 for major updates
]=]

local NEVER_VERSION = "V0.2"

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
	    Never V0.2 - Bee Swarm Simulator Core Engine
	    Pure Roblox Luau | Janitor-style Cleanup | UI-Bindable State
	]]

	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Workspace = game:GetService("Workspace")

	local LocalPlayer = Players.LocalPlayer

	-- UI-Bindable State Table (defaults applied; mutate directly or bind via Engine:SetState)
	local State = {
	    -- Core Farming & Movement
	    AutoFarm = false,
	    AutoDig = false,
	    SelectedField = "Sunflower Field",
	    MovementMode = "Tween", -- "Tween" | "Walk"
	    TweenSpeed = 65,

	    -- Token Collection
	    CollectTokens = true,
	    PrioritizeTokenLinks = true,
	    CollectStickers = true,

	    -- Particle Farming
	    FarmBubbles = false,
	    FarmMarks = false,
	    FarmPrecise = false,
	    FarmFuzzBombs = false,
	    FarmCoconuts = false,
	    FarmShowers = false,
	    FarmMeteorShowers = false,

	    -- Hive & Conversion
	    AutoConvert = false,
	    ConvertBalloons = false,
	    StandInPrecise = false,

	    -- Hazard Avoidance
	    AvoidViciousSpikes = true,
	    AvoidWindSpinners = true,

	    -- Combat
	    KillVicious = false,
	    KillWindy = false,
	    KillCommando = false,
	    KillCrab = false,

	    -- World Objectives
	    FarmSprouts = false,
	    CollectHiddenStickers = false,

	    -- Player Utilities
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
	local VICIOUS_SPIKE_RADIUS = 8
	local VICIOUS_SPIKE_LINGER = 2.0
	local SPINNER_AVOID_RADIUS = 20
	local WIND_AVOID_RADIUS = 22
	local DIG_INTERVAL = 0.12
	local WANDER_INTERVAL = 1.5
	local HIVE_TOGGLE_COOLDOWN = 2.5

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
	}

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

	local function getCoreStats(): (number, number, number)
	    local coreStats = LocalPlayer and LocalPlayer:FindFirstChild("CoreStats")
	    if not coreStats then
	        return 0, 0, 0
	    end

	    local pollenVal = coreStats:FindFirstChild("Pollen")
	    local capacityVal = coreStats:FindFirstChild("Capacity")
	    local honeyVal = coreStats:FindFirstChild("Honey")

	    local pollen = if pollenVal and (pollenVal:IsA("NumberValue") or pollenVal:IsA("IntValue")) then pollenVal.Value else 0
	    local capacity = if capacityVal and (capacityVal:IsA("NumberValue") or capacityVal:IsA("IntValue")) then capacityVal.Value else 0
	    local honey = if honeyVal and (honeyVal:IsA("NumberValue") or honeyVal:IsA("IntValue")) then honeyVal.Value else 0

	    return pollen, capacity, honey
	end

	-- Live Stats Helper
	function Engine:GetStats(): { uptimeSeconds: number, sessionHoney: number, honeyPerHour: number }
	    local uptimeSeconds = if self._running and self._startTime > 0 then math.max(0, os.clock() - self._startTime) else 0
	    local _, _, currentHoney = getCoreStats()
	    local sessionHoney = if self._startTime > 0 then math.max(0, currentHoney - self._startHoney) else 0
	    local honeyPerHour = if uptimeSeconds > 0 then (sessionHoney / uptimeSeconds) * 3600 else 0

	    return {
	        uptimeSeconds = uptimeSeconds,
	        sessionHoney = sessionHoney,
	        honeyPerHour = honeyPerHour,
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
	        local reached = false
	        local waitDone = false

	        local conn = hum.MoveToFinished:Connect(function(didReach: boolean)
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
	}

	local function updateAndClassifyParticles(center: Vector3, fieldSize: Vector3): ParticleScanResult
	    local result: ParticleScanResult = {
	        hazards = {},
	        targets = {},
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

	                if math.abs(sizeX - 10) < 0.5 then
	                    -- Vicious spike hazard (track for 2s linger on removal)
	                    seenSpikes[item] = true
	                    Engine._trackedSpikes[item] = pos
	                    if State.AvoidViciousSpikes then
	                        table.insert(result.hazards, { pos = pos, radius = VICIOUS_SPIKE_RADIUS })
	                    end
	                elseif brickColorName == "Royal purple" then
	                    if State.FarmMeteorShowers and inFieldBounds then
	                        table.insert(result.targets, { pos = pos, priority = 850, kind = "Meteor" })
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
	                    local prio = if State.StandInPrecise then 950 else 720
	                    table.insert(result.targets, { pos = pos, priority = prio, kind = "Precise" })
	                end
	            elseif name == "AreaRing" and inFieldBounds then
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
	local function getBestToken(
	    fieldCenter: Vector3,
	    fieldSize: Vector3,
	    playerPos: Vector3,
	    hazards: { { pos: Vector3, radius: number } }
	): (BasePart?, number)
	    if not State.CollectTokens then
	        return nil, -math.huge
	    end

	    local collectibles = Workspace:FindFirstChild("Collectibles")
	    if not collectibles then
	        return nil, -math.huge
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

	                if not isPositionNearHazard(tokenPos, hazards) then
	                    local frontDecal = child:FindFirstChild("FrontDecal")
	                    local texture = if frontDecal and frontDecal:IsA("Decal") then frontDecal.Texture else ""
	                    local isTokenLink = (texture == TOKEN_LINK_TEXTURE)

	                    local score = 400 - distFromPlayer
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

	    return bestToken, bestScore
	end

	-- World Objectives: Sprouts, Hidden Stickers, Monsters
	local function getActiveSproutPosition(): Vector3?
	    if not State.FarmSprouts then
	        return nil
	    end
	    local sprouts = Workspace:FindFirstChild("Sprouts")
	    if not sprouts then
	        return nil
	    end

	    for _, sprout in ipairs(sprouts:GetChildren()) do
	        local pos = getInstancePosition(sprout)
	        if pos then
	            return pos
	        end
	    end
	    return nil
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

	local function getTargetMonsterOffset(): CFrame?
	    local monsters = Workspace:FindFirstChild("Monsters")
	    if not monsters then
	        return nil
	    end

	    local checks: { { enabled: boolean, keyword: string, offset: Vector3 } } = {
	        { enabled = State.KillVicious, keyword = "vicious", offset = Vector3.new(0, 14, 10) },
	        { enabled = State.KillWindy, keyword = "windy", offset = Vector3.new(0, 12, 12) },
	        { enabled = State.KillCommando, keyword = "commando", offset = Vector3.new(0, 10, 12) },
	        { enabled = State.KillCrab, keyword = "coconut crab", offset = Vector3.new(0, 18, 16) },
	    }

	    for _, cfg in ipairs(checks) do
	        if cfg.enabled then
	            for _, mob in ipairs(monsters:GetChildren()) do
	                if string.find(string.lower(mob.Name), cfg.keyword, 1, true) then
	                    local mobHum = mob:FindFirstChildOfClass("Humanoid")
	                    if not mobHum or mobHum.Health > 0 then
	                        local mobPos = getInstancePosition(mob)
	                        if mobPos then
	                            return CFrame.new(mobPos + cfg.offset)
	                        end
	                    end
	                end
	            end
	        end
	    end

	    return nil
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

	    local flatLook = Vector3.new(forward.X, 0, forward.Z)
	    local lookDir = if flatLook.Magnitude > 0.01 then flatLook else hrp.CFrame.LookVector
	    Engine._flyOrientation.CFrame = CFrame.lookAt(Vector3.zero, lookDir)
	end

	-- Auto-Dig Trigger
	local function triggerAutoDig()
	    if not State.AutoDig or Engine._converting then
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

	-- Non-blocking Move Dispatch
	local function dispatchMove(targetCFrame: CFrame)
	    task.spawn(function()
	        if Engine._running and not Engine._isRespawning and not Engine._isMoving then
	            Engine:MoveTo(targetCFrame)
	        end
	    end)
	end

	-- Auto-Convert Flow
	local function stepAutoConvert(hrp: BasePart): boolean
	    if not State.AutoConvert then
	        Engine._converting = false
	        return false
	    end

	    local pollen, capacity = getCoreStats()
	    local isFull = capacity > 0 and pollen >= (capacity * 0.99)

	    if not Engine._converting then
	        if isFull then
	            Engine._converting = true
	            Engine._lastPollenSample = pollen
	            Engine._lastPollenTime = os.clock()
	            Engine._lastHiveToggle = 0
	            Engine:CancelMovement()
	        else
	            return false
	        end
	    end

	    local _, _, spawnPos = findPlayerHive()
	    if not spawnPos then
	        Engine._converting = false
	        return false
	    end

	    local balloonPending = State.ConvertBalloons and hasActiveHiveBalloon(spawnPos.Position)
	    if pollen <= 0 and not balloonPending then
	        Engine._converting = false
	        return false
	    end

	    local hiveTarget = spawnPos * CFrame.new(0, 4, 0)
	    local distToHive = (hrp.Position - hiveTarget.Position).Magnitude

	    if distToHive > 6 then
	        if not Engine._isMoving then
	            dispatchMove(hiveTarget)
	        end
	        return true
	    end

	    local now = os.clock()
	    if pollen < Engine._lastPollenSample then
	        Engine._lastPollenSample = pollen
	        Engine._lastPollenTime = now
	    elseif (now - Engine._lastPollenTime >= HIVE_TOGGLE_COOLDOWN) and (now - Engine._lastHiveToggle >= HIVE_TOGGLE_COOLDOWN) then
	        Engine._lastHiveToggle = now
	        Engine._lastPollenTime = now
	        fireToggleHoneyMaking()
	    end

	    return true
	end

	-- Auto-Farm Step (non-blocking dispatch from Heartbeat)
	local function stepAutoFarm()
	    if not State.AutoFarm or Engine._isRespawning then
	        Engine._converting = false
	        return
	    end

	    local hrp = getRootPart()
	    if not hrp then
	        return
	    end

	    -- 1. Auto-Convert Priority
	    if stepAutoConvert(hrp) then
	        return
	    end

	    if Engine._isMoving then
	        return
	    end

	    -- Determine active farming center & bounds (Sprout override or SelectedField)
	    local fieldName = State.SelectedField or "Sunflower Field"
	    local fieldCFrame, fieldSize = getFieldData(fieldName)
	    local sproutPos = getActiveSproutPosition()
	    if sproutPos then
	        fieldCFrame = CFrame.new(sproutPos.X, sproutPos.Y + 3.5, sproutPos.Z)
	        fieldSize = Vector3.new(60, 10, 60)
	    end

	    -- Always update particles & hazard linger tracking
	    local particleScan = updateAndClassifyParticles(fieldCFrame.Position, fieldSize)

	    -- 2. Monster Combat Priority
	    local monsterTarget = getTargetMonsterOffset()
	    if monsterTarget then
	        if not isPositionNearHazard(monsterTarget.Position, particleScan.hazards) then
	            if (hrp.Position - monsterTarget.Position).Magnitude > 6 then
	                dispatchMove(monsterTarget)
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
	                dispatchMove(CFrame.new(escapePos))
	                return
	            end
	        end
	    end

	    -- 5. Move to active field / sprout if outside bounds
	    local horizontalDistToField = Vector3.new(hrp.Position.X - fieldCFrame.Position.X, 0, hrp.Position.Z - fieldCFrame.Position.Z).Magnitude
	    local verticalDistToField = math.abs(hrp.Position.Y - fieldCFrame.Position.Y)
	    local fieldRadius = math.max(fieldSize.X, fieldSize.Z) * 0.5

	    if horizontalDistToField > fieldRadius + 5 or verticalDistToField > 24 then
	        dispatchMove(fieldCFrame)
	        return
	    end

	    -- 6. Collect best Token or Particle Target inside field
	    local bestToken, tokenScore = getBestToken(fieldCFrame.Position, fieldSize, hrp.Position, particleScan.hazards)
	    local bestParticlePos: Vector3? = nil
	    local bestParticleScore = -math.huge

	    for _, pTarget in ipairs(particleScan.targets) do
	        if not isPositionNearHazard(pTarget.pos, particleScan.hazards) then
	            local dist = (pTarget.pos - hrp.Position).Magnitude
	            local score = pTarget.priority - dist
	            if score > bestParticleScore then
	                bestParticleScore = score
	                bestParticlePos = pTarget.pos
	            end
	        end
	    end

	    if bestToken and bestToken.Parent and tokenScore >= bestParticleScore then
	        dispatchMove(CFrame.new(bestToken.Position.X, fieldCFrame.Position.Y, bestToken.Position.Z))
	        return
	    elseif bestParticlePos then
	        if (hrp.Position - bestParticlePos).Magnitude > 3.5 then
	            dispatchMove(CFrame.new(bestParticlePos.X, fieldCFrame.Position.Y, bestParticlePos.Z))
	        end
	        return
	    end

	    -- 7. Wander within field bounds when idle
	    local now = os.clock()
	    if now - Engine._lastWanderTime >= WANDER_INTERVAL then
	        Engine._lastWanderTime = now
	        local halfX = math.max((fieldSize.X * 0.5) - 6, 6)
	        local halfZ = math.max((fieldSize.Z * 0.5) - 6, 6)

	        for _ = 1, 6 do
	            local offsetX = (math.random() * 2 - 1) * halfX
	            local offsetZ = (math.random() * 2 - 1) * halfZ
	            local wanderPos = Vector3.new(fieldCFrame.Position.X + offsetX, fieldCFrame.Position.Y, fieldCFrame.Position.Z + offsetZ)

	            if not isPositionNearHazard(wanderPos, particleScan.hazards) then
	                dispatchMove(CFrame.new(wanderPos))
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
	    self._converting = false
	    self._safeZonesApplied = nil

	    local _, _, initialHoney = getCoreStats()
	    self._startTime = os.clock()
	    self._startHoney = initialHoney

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
	    self._converting = false

	    self:CancelMovement()
	    destroyFlyConstraints()
	    updateSafeZones(false)

	    table.clear(self._trackedSpikes)
	    table.clear(self._lingeringSpikes)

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
-- UI Wiring (Never V0.2 — Atlas BSS Style & Naming)
-- ============================================================================

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local State = NeverEngine.State

local Window = NeverUI:CreateWindow({
    Title = "Never",
    Version = NEVER_VERSION,
})

-- 1. Autofarm Tab
local AutofarmTab = Window:AddTab("Autofarm")

local AutofarmSec = AutofarmTab:AddSection("Autofarm")
AutofarmSec:AddToggle({
    Title = "Enabled",
    Default = State.AutoFarm,
    Callback = function(val)
        State.AutoFarm = val
        if not val then
            NeverEngine:CancelMovement()
        end
    end,
})
AutofarmSec:AddDropdown({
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
AutofarmSec:AddToggle({
    Title = "Auto Dig",
    Default = State.AutoDig,
    Callback = function(val)
        State.AutoDig = val
    end,
})
AutofarmSec:AddDropdown({
    Title = "Movement",
    Options = { "Tween", "Walk" },
    Default = State.MovementMode,
    Callback = function(val)
        State.MovementMode = val
        NeverEngine:CancelMovement()
    end,
})
AutofarmSec:AddSlider({
    Title = "Tween Speed (Fly)",
    Min = 25,
    Max = 120,
    Default = State.TweenSpeed,
    Callback = function(val)
        State.TweenSpeed = val
    end,
})

local TokensSec = AutofarmTab:AddSection("Tokens & Collectibles")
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
TokensSec:AddToggle({
    Title = "Farm Bubbles",
    Default = State.FarmBubbles,
    Callback = function(val)
        State.FarmBubbles = val
    end,
})
TokensSec:AddToggle({
    Title = "Farm Marks",
    Default = State.FarmMarks,
    Callback = function(val)
        State.FarmMarks = val
    end,
})
TokensSec:AddToggle({
    Title = "Farm Precise",
    Default = State.FarmPrecise,
    Callback = function(val)
        State.FarmPrecise = val
    end,
})
TokensSec:AddToggle({
    Title = "Farm Fuzz Bombs",
    Default = State.FarmFuzzBombs,
    Callback = function(val)
        State.FarmFuzzBombs = val
    end,
})
TokensSec:AddToggle({
    Title = "Farm Coconuts",
    Default = State.FarmCoconuts,
    Callback = function(val)
        State.FarmCoconuts = val
    end,
})
TokensSec:AddToggle({
    Title = "Farm Showers",
    Default = State.FarmShowers,
    Callback = function(val)
        State.FarmShowers = val
    end,
})
TokensSec:AddToggle({
    Title = "Farm Meteor Showers",
    Default = State.FarmMeteorShowers,
    Callback = function(val)
        State.FarmMeteorShowers = val
    end,
})

local ConvertSec = AutofarmTab:AddSection("Convert & Hive")
ConvertSec:AddToggle({
    Title = "Auto Convert",
    Default = State.AutoConvert,
    Callback = function(val)
        State.AutoConvert = val
    end,
})
ConvertSec:AddToggle({
    Title = "Convert Balloons",
    Default = State.ConvertBalloons,
    Callback = function(val)
        State.ConvertBalloons = val
    end,
})
ConvertSec:AddToggle({
    Title = "Stand In Precise",
    Default = State.StandInPrecise,
    Callback = function(val)
        State.StandInPrecise = val
    end,
})

-- 2. Combat Tab
local CombatTab = Window:AddTab("Combat")

local MobsSec = CombatTab:AddSection("Mobs & Avoidance")
MobsSec:AddToggle({
    Title = "Avoid Vicious Spikes",
    Default = State.AvoidViciousSpikes,
    Callback = function(val)
        State.AvoidViciousSpikes = val
    end,
})
MobsSec:AddToggle({
    Title = "Avoid Wind / Spinners",
    Default = State.AvoidWindSpinners,
    Callback = function(val)
        State.AvoidWindSpinners = val
    end,
})
MobsSec:AddToggle({
    Title = "Kill Vicious",
    Default = State.KillVicious,
    Callback = function(val)
        State.KillVicious = val
    end,
})
MobsSec:AddToggle({
    Title = "Kill Windy",
    Default = State.KillWindy,
    Callback = function(val)
        State.KillWindy = val
    end,
})
MobsSec:AddToggle({
    Title = "Kill Commando",
    Default = State.KillCommando,
    Callback = function(val)
        State.KillCommando = val
    end,
})
MobsSec:AddToggle({
    Title = "Kill Coconut Crab",
    Default = State.KillCrab,
    Callback = function(val)
        State.KillCrab = val
    end,
})

-- 3. Toys & Stats Tab
local WorldTab = Window:AddTab("World & Stats")

local StatsSec = WorldTab:AddSection("Stats")
local UptimeLabel = StatsSec:AddLabel("Uptime: 00:00:00")
local HoneyLabel = StatsSec:AddLabel("Session Honey: 0")
local HphLabel = StatsSec:AddLabel("Honey per Hour: 0")

local SproutsSec = WorldTab:AddSection("Sprouts & Collectibles")
SproutsSec:AddToggle({
    Title = "Farm Sprouts",
    Default = State.FarmSprouts,
    Callback = function(val)
        State.FarmSprouts = val
    end,
})
SproutsSec:AddToggle({
    Title = "Collect Hidden Stickers",
    Default = State.CollectHiddenStickers,
    Callback = function(val)
        State.CollectHiddenStickers = val
    end,
})

-- 4. Player Tab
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

-- 5. Config Tab
local ConfigTab = Window:AddTab("Config")

local blackOverlayGui = nil
local function setDisable3DRender(enabled)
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

local SafetySec = ConfigTab:AddSection("Safety & Performance")
SafetySec:AddToggle({
    Title = "Disable Portal/Pit Touch",
    Default = State.SafeZones,
    Callback = function(val)
        State.SafeZones = val
    end,
})
SafetySec:AddToggle({
    Title = "Disable 3D Render",
    Default = false,
    Callback = function(val)
        setDisable3DRender(val)
    end,
})
SafetySec:AddToggle({
    Title = "Hide Game ScreenGui",
    Default = false,
    Callback = function(val)
        if LocalPlayer then
            local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
            local sg = pg and pg:FindFirstChild("ScreenGui")
            if sg and sg:IsA("ScreenGui") then
                sg.Enabled = not val
            end
        end
    end,
})

local SysSec = ConfigTab:AddSection("System")
SysSec:AddLabel("Version: Never " .. NEVER_VERSION)
SysSec:AddLabel("Toggle UI: RightShift")

local statsRunning = true
local function formatNum(n)
    local rounded = math.floor(n + 0.5)
    local s = tostring(rounded)
    local k
    while true do
        s, k = string.gsub(s, "^(-?%d+)(%d%d%d)", "%1,%2")
        if k == 0 then break end
    end
    return s
end

task.spawn(function()
    while statsRunning do
        local st = NeverEngine:GetStats()
        local sec = math.floor(st.uptimeSeconds or 0)
        local h = math.floor(sec / 3600)
        local m = math.floor((sec % 3600) / 60)
        local s = sec % 60
        UptimeLabel:Set(string.format("Uptime: %02d:%02d:%02d", h, m, s))
        HoneyLabel:Set("Session Honey: " .. formatNum(st.sessionHoney or 0))
        HphLabel:Set("Honey per Hour: " .. formatNum(st.honeyPerHour or 0))
        task.wait(1)
    end
end)

SysSec:AddButton({
    Title = "Unload Never",
    Callback = function()
        statsRunning = false
        if blackOverlayGui then
            pcall(function() blackOverlayGui:Destroy() end)
            blackOverlayGui = nil
        end
        NeverEngine:Stop()
        Window:Destroy()
    end,
})

NeverEngine:Start()
Window:Notify("Never " .. NEVER_VERSION, "Loaded Atlas-style BSS suite.", 4)
