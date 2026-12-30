--[[
    SableUI v2.2 — Apple / iOS Frosted Dark Glass UI Library for Roblox (Luau)
    Audited, zero-compromise drop-in library for Bee Swarm Simulator & general Roblox scripts.

    Supported API:
      Window  : CreateWindow(cfg), AddCategory(name), AddTab(cfg | name, icon), SelectTab(tabOrName),
                SetVisible(bool), ToggleSidebar(), SetScale(float), SetTheme(name),
                SetToggleKey(keyCode), SetMobileButton(bool), Notify(cfg),
                CreateStatusWidget(cfg), AddModal(cfg), AddBeeModal(cfg),
                AddAmuletModal(cfg), Unload() / Cleanup() / Destroy()
      Tab     : AddHeroBanner(), AddDashboardCard(cfg), AddExitCard(cfg),
                AddSection(cfg | title), AddFolder(cfg | title, defaultOpen)
      Section : AddSwitch / AddToggle (with SubMenu container), AddButton, AddSlider,
                AddDropdown (single + multi + search + auto-flip + :Refresh()),
                AddTextBox / AddInput, AddLabel (:SetText(), :SetColor()),
                AddHorizontalAlignment / AddRow (Button, TextBox, Label, Switch, Dropdown, Slider),
                AddKeybind, AddFolder / AddSection (nested), AddDivider, :SetOpen(bool), :GetOpen()
      Modal   : :Open(), :Close(), :SetTitle(), :GetText(), :SetText(), plus full widget builders
      Icons   : Accepts "rbxassetid://...", numeric asset ID, or Unicode glyph everywhere.
]]

local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local CoreGui          = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- ============================================================================
-- THEME PRESETS
-- ============================================================================
local Themes = {
    Dark = {
        ShellTop        = Color3.fromRGB(70, 75, 78),
        ShellBottom     = Color3.fromRGB(50, 56, 57),
        ShellBorder     = Color3.fromRGB(140, 146, 149),
        CanvasBg        = Color3.fromRGB(13, 14, 16),
        CanvasBorder    = Color3.fromRGB(38, 41, 44),
        CanvasTop       = Color3.fromRGB(21, 23, 25),
        CanvasBottom    = Color3.fromRGB(8, 9, 11),
        GlowA           = Color3.fromRGB(122, 138, 152),
        GlowB           = Color3.fromRGB(150, 92, 132),
        GlowTransparency = 0.72,
        DotColor        = Color3.fromRGB(228, 236, 240),
        DotTransparency = 0.60,
        CardBg          = Color3.fromRGB(23, 24, 26),
        CardBgElevated  = Color3.fromRGB(31, 32, 34),
        CardBorder      = Color3.fromRGB(40, 41, 43),
        InputBg         = Color3.fromRGB(40, 45, 48),
        InputBorder     = Color3.fromRGB(70, 76, 79),
        PillBg          = Color3.fromRGB(46, 47, 49),
        PillHover       = Color3.fromRGB(56, 59, 61),
        PillBorder      = Color3.fromRGB(68, 70, 73),
        TabActiveTop    = Color3.fromRGB(92, 96, 96),
        TabActiveBottom = Color3.fromRGB(84, 88, 88),
        TabActiveBorder = Color3.fromRGB(150, 156, 156),
        ToggleOff       = Color3.fromRGB(47, 48, 50),
        ToggleOn        = Color3.fromRGB(230, 232, 234),
        ToggleKnobOff   = Color3.fromRGB(180, 180, 178),
        ToggleKnobOn    = Color3.fromRGB(22, 23, 25),
        SliderTrack     = Color3.fromRGB(46, 47, 49),
        SliderFill      = Color3.fromRGB(214, 212, 200),
        SliderKnob      = Color3.fromRGB(222, 219, 211),
        PrimaryBtnBg    = Color3.fromRGB(214, 213, 207),
        PrimaryBtnText  = Color3.fromRGB(22, 23, 22),
        DangerBg        = Color3.fromRGB(190, 56, 68),
        Accent          = Color3.fromRGB(196, 62, 154),
        TextPrimary     = Color3.fromRGB(248, 250, 250),
        TextSecondary   = Color3.fromRGB(222, 226, 226),
        TextMuted       = Color3.fromRGB(166, 171, 172),
        SidebarMuted    = Color3.fromRGB(198, 203, 203),
        Divider         = Color3.fromRGB(42, 44, 46),
    },
    White = {
        ShellTop        = Color3.fromRGB(248, 250, 252),
        ShellBottom     = Color3.fromRGB(222, 228, 235),
        ShellBorder     = Color3.fromRGB(190, 198, 210),
        CanvasBg        = Color3.fromRGB(245, 248, 251),
        CanvasBorder    = Color3.fromRGB(198, 206, 217),
        CanvasTop       = Color3.fromRGB(251, 252, 254),
        CanvasBottom    = Color3.fromRGB(224, 230, 240),
        GlowA           = Color3.fromRGB(118, 146, 204),
        GlowB           = Color3.fromRGB(174, 156, 224),
        GlowTransparency = 0.74,
        DotColor        = Color3.fromRGB(105, 122, 148),
        DotTransparency = 0.66,
        CardBg          = Color3.fromRGB(255, 255, 255),
        CardBgElevated  = Color3.fromRGB(246, 248, 252),
        CardBorder      = Color3.fromRGB(205, 212, 223),
        InputBg         = Color3.fromRGB(235, 239, 245),
        InputBorder     = Color3.fromRGB(190, 199, 212),
        PillBg          = Color3.fromRGB(231, 236, 243),
        PillHover       = Color3.fromRGB(216, 223, 234),
        PillBorder      = Color3.fromRGB(185, 195, 209),
        TabActiveTop    = Color3.fromRGB(208, 217, 229),
        TabActiveBottom = Color3.fromRGB(185, 197, 213),
        TabActiveBorder = Color3.fromRGB(151, 166, 186),
        ToggleOff       = Color3.fromRGB(207, 214, 224),
        ToggleOn        = Color3.fromRGB(48, 56, 68),
        ToggleKnobOff   = Color3.fromRGB(255, 255, 255),
        ToggleKnobOn    = Color3.fromRGB(255, 255, 255),
        SliderTrack     = Color3.fromRGB(212, 219, 229),
        SliderFill      = Color3.fromRGB(48, 56, 68),
        SliderKnob      = Color3.fromRGB(255, 255, 255),
        PrimaryBtnBg    = Color3.fromRGB(46, 54, 66),
        PrimaryBtnText  = Color3.fromRGB(250, 252, 255),
        DangerBg        = Color3.fromRGB(202, 62, 74),
        Accent          = Color3.fromRGB(72, 112, 196),
        TextPrimary     = Color3.fromRGB(27, 32, 39),
        TextSecondary   = Color3.fromRGB(78, 87, 101),
        TextMuted       = Color3.fromRGB(128, 140, 158),
        SidebarMuted    = Color3.fromRGB(87, 98, 115),
        Divider         = Color3.fromRGB(220, 226, 234),
    },
    Midnight = {
        ShellTop        = Color3.fromRGB(25, 26, 62),
        ShellBottom     = Color3.fromRGB(11, 12, 30),
        ShellBorder     = Color3.fromRGB(56, 60, 114),
        CanvasBg        = Color3.fromRGB(6, 6, 21),
        CanvasBorder    = Color3.fromRGB(30, 31, 64),
        CanvasTop       = Color3.fromRGB(11, 10, 34),
        CanvasBottom    = Color3.fromRGB(5, 5, 17),
        GlowA           = Color3.fromRGB(72, 80, 240),
        GlowB           = Color3.fromRGB(154, 84, 255),
        GlowTransparency = 0.68,
        DotColor        = Color3.fromRGB(190, 198, 255),
        DotTransparency = 0.58,
        CardBg          = Color3.fromRGB(19, 18, 46),
        CardBgElevated  = Color3.fromRGB(23, 22, 58),
        CardBorder      = Color3.fromRGB(35, 34, 78),
        InputBg         = Color3.fromRGB(23, 22, 58),
        InputBorder     = Color3.fromRGB(42, 40, 94),
        PillBg          = Color3.fromRGB(30, 29, 72),
        PillHover       = Color3.fromRGB(42, 40, 94),
        PillBorder      = Color3.fromRGB(56, 54, 122),
        TabActiveTop    = Color3.fromRGB(58, 62, 136),
        TabActiveBottom = Color3.fromRGB(42, 45, 108),
        TabActiveBorder = Color3.fromRGB(124, 132, 255),
        ToggleOff       = Color3.fromRGB(36, 35, 61),
        ToggleOn        = Color3.fromRGB(72, 80, 240),
        ToggleKnobOff   = Color3.fromRGB(154, 152, 198),
        ToggleKnobOn    = Color3.fromRGB(253, 243, 228),
        SliderTrack     = Color3.fromRGB(42, 40, 94),
        SliderFill      = Color3.fromRGB(72, 80, 240),
        SliderKnob      = Color3.fromRGB(253, 243, 228),
        PrimaryBtnBg    = Color3.fromRGB(72, 80, 240),
        PrimaryBtnText  = Color3.fromRGB(253, 243, 228),
        DangerBg        = Color3.fromRGB(210, 66, 90),
        Accent          = Color3.fromRGB(72, 80, 240),
        TextPrimary     = Color3.fromRGB(253, 243, 228),
        TextSecondary   = Color3.fromRGB(216, 212, 236),
        TextMuted       = Color3.fromRGB(144, 140, 184),
        SidebarMuted    = Color3.fromRGB(196, 192, 224),
        Divider         = Color3.fromRGB(31, 29, 70),
    },
    Sand = {
        ShellTop        = Color3.fromRGB(249, 241, 226),
        ShellBottom     = Color3.fromRGB(231, 213, 188),
        ShellBorder     = Color3.fromRGB(208, 181, 146),
        CanvasBg        = Color3.fromRGB(243, 233, 215),
        CanvasBorder    = Color3.fromRGB(209, 186, 154),
        CanvasTop       = Color3.fromRGB(251, 244, 232),
        CanvasBottom    = Color3.fromRGB(232, 215, 186),
        GlowA           = Color3.fromRGB(226, 160, 94),
        GlowB           = Color3.fromRGB(194, 146, 206),
        GlowTransparency = 0.72,
        DotColor        = Color3.fromRGB(145, 104, 66),
        DotTransparency = 0.66,
        CardBg          = Color3.fromRGB(255, 249, 239),
        CardBgElevated  = Color3.fromRGB(246, 236, 220),
        CardBorder      = Color3.fromRGB(222, 202, 174),
        InputBg         = Color3.fromRGB(241, 229, 211),
        InputBorder     = Color3.fromRGB(205, 176, 140),
        PillBg          = Color3.fromRGB(239, 226, 208),
        PillHover       = Color3.fromRGB(224, 203, 176),
        PillBorder      = Color3.fromRGB(196, 166, 130),
        TabActiveTop    = Color3.fromRGB(216, 186, 147),
        TabActiveBottom = Color3.fromRGB(190, 154, 112),
        TabActiveBorder = Color3.fromRGB(164, 128, 88),
        ToggleOff       = Color3.fromRGB(214, 196, 172),
        ToggleOn        = Color3.fromRGB(156, 94, 48),
        ToggleKnobOff   = Color3.fromRGB(255, 250, 241),
        ToggleKnobOn    = Color3.fromRGB(255, 246, 232),
        SliderTrack     = Color3.fromRGB(219, 200, 174),
        SliderFill      = Color3.fromRGB(156, 94, 48),
        SliderKnob      = Color3.fromRGB(255, 248, 238),
        PrimaryBtnBg    = Color3.fromRGB(150, 88, 44),
        PrimaryBtnText  = Color3.fromRGB(255, 248, 236),
        DangerBg        = Color3.fromRGB(196, 74, 62),
        Accent          = Color3.fromRGB(176, 104, 54),
        TextPrimary     = Color3.fromRGB(63, 44, 29),
        TextSecondary   = Color3.fromRGB(108, 80, 57),
        TextMuted       = Color3.fromRGB(151, 121, 94),
        SidebarMuted    = Color3.fromRGB(109, 82, 59),
        Divider         = Color3.fromRGB(226, 207, 181),
    },
    Pine = {
        ShellTop        = Color3.fromRGB(38, 66, 52),
        ShellBottom     = Color3.fromRGB(22, 43, 33),
        ShellBorder     = Color3.fromRGB(84, 126, 104),
        CanvasBg        = Color3.fromRGB(17, 32, 25),
        CanvasBorder    = Color3.fromRGB(38, 62, 49),
        CanvasTop       = Color3.fromRGB(32, 55, 43),
        CanvasBottom    = Color3.fromRGB(12, 24, 19),
        GlowA           = Color3.fromRGB(108, 196, 158),
        GlowB           = Color3.fromRGB(82, 150, 168),
        GlowTransparency = 0.70,
        DotColor        = Color3.fromRGB(190, 240, 212),
        DotTransparency = 0.62,
        CardBg          = Color3.fromRGB(27, 48, 38),
        CardBgElevated  = Color3.fromRGB(34, 60, 47),
        CardBorder      = Color3.fromRGB(50, 84, 66),
        InputBg         = Color3.fromRGB(30, 54, 43),
        InputBorder     = Color3.fromRGB(62, 100, 80),
        PillBg          = Color3.fromRGB(40, 70, 56),
        PillHover       = Color3.fromRGB(52, 88, 71),
        PillBorder      = Color3.fromRGB(72, 112, 91),
        TabActiveTop    = Color3.fromRGB(70, 124, 98),
        TabActiveBottom = Color3.fromRGB(48, 92, 72),
        TabActiveBorder = Color3.fromRGB(126, 182, 152),
        ToggleOff       = Color3.fromRGB(45, 76, 61),
        ToggleOn        = Color3.fromRGB(190, 242, 218),
        ToggleKnobOff   = Color3.fromRGB(163, 207, 185),
        ToggleKnobOn    = Color3.fromRGB(21, 45, 35),
        SliderTrack     = Color3.fromRGB(45, 76, 61),
        SliderFill      = Color3.fromRGB(190, 242, 218),
        SliderKnob      = Color3.fromRGB(224, 252, 238),
        PrimaryBtnBg    = Color3.fromRGB(190, 242, 218),
        PrimaryBtnText  = Color3.fromRGB(19, 42, 32),
        DangerBg        = Color3.fromRGB(198, 74, 84),
        Accent          = Color3.fromRGB(142, 224, 190),
        TextPrimary     = Color3.fromRGB(232, 250, 240),
        TextSecondary   = Color3.fromRGB(186, 218, 203),
        TextMuted       = Color3.fromRGB(128, 166, 148),
        SidebarMuted    = Color3.fromRGB(178, 210, 194),
        Divider         = Color3.fromRGB(41, 71, 57),
    },
}

-- ============================================================================
-- UTILITIES & UNIVERSAL ICON RESOLVER
-- ============================================================================
local _lightFontOk, _lightFont = pcall(function()
    return Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Light, Enum.FontStyle.Normal)
end)
local Fonts = {
    Light    = (_lightFontOk and _lightFont) or Font.fromEnum(Enum.Font.Gotham),
    Regular  = Font.fromEnum(Enum.Font.Gotham),
    Medium   = Font.fromEnum(Enum.Font.GothamMedium),
    SemiBold = Font.fromEnum(Enum.Font.GothamBold),
    Bold     = Font.fromEnum(Enum.Font.GothamBlack),
}

local function BoolOpt(val, defaultVal)
    if val == nil then
        return defaultVal == true
    end
    return val == true
end

local function Create(className, props, children)
    local inst = Instance.new(className)
    for k, v in pairs(props or {}) do
        inst[k] = v
    end
    if children then
        for _, child in ipairs(children) do
            child.Parent = inst
        end
    end
    return inst
end

local function Corner(radius)
    return Create("UICorner", { CornerRadius = UDim.new(0, radius or 10) })
end

local function PillCorner()
    return Create("UICorner", { CornerRadius = UDim.new(1, 0) })
end

local function Stroke(color, thickness, transparency)
    return Create("UIStroke", {
        Color = color,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })
end

local function Padding(top, right, bottom, left)
    return Create("UIPadding", {
        PaddingTop    = UDim.new(0, top or 0),
        PaddingRight  = UDim.new(0, right or top or 0),
        PaddingBottom = UDim.new(0, bottom or top or 0),
        PaddingLeft   = UDim.new(0, left or right or top or 0),
    })
end

local function Tween(obj, duration, props, style, dir)
    local info = TweenInfo.new(
        duration or 0.22,
        style or Enum.EasingStyle.Quint,
        dir or Enum.EasingDirection.Out
    )
    local t = TweenService:Create(obj, info, props)
    t:Play()
    return t
end

-- Smooth height-animated expand / collapse (section cards, folders, inline dropdowns)
local function SetupCollapsible(bodyWrap, body, chev, initialOpen)
    local state = initialOpen and "open" or "closed"
    local tween = nil
    local chevTween = nil
    local function CancelBodyTween()
        if tween then pcall(function() tween:Cancel() end) tween = nil end
    end
    local function SyncChev(animated)
        if not chev then return end
        local target = (state == "open") and 90 or 0
        if chevTween then pcall(function() chevTween:Cancel() end) chevTween = nil end
        if animated then
            chevTween = Tween(chev, 0.26, { Rotation = target }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        else
            chev.Rotation = target
        end
    end
    if initialOpen then
        state = "open"
        bodyWrap.Visible = true
        bodyWrap.AutomaticSize = Enum.AutomaticSize.Y
        bodyWrap.Size = UDim2.new(1, 0, 0, 0)
    else
        state = "closed"
        bodyWrap.Visible = false
        bodyWrap.AutomaticSize = Enum.AutomaticSize.None
        bodyWrap.Size = UDim2.new(1, 0, 0, 0)
    end
    SyncChev(false)

    local api = {}
    function api.IsOpen() return state == "open" end
    function api.SetOpen(open, animated)
        open = open == true
        if animated == nil then animated = true end
        if open then
            if state == "open" then return end
            CancelBodyTween()
            state = "open"
            SyncChev(animated)
            bodyWrap.Visible = true
            local targetH = body.AbsoluteSize.Y
            if (not animated) or targetH <= 1 then
                bodyWrap.AutomaticSize = Enum.AutomaticSize.Y
                bodyWrap.Size = UDim2.new(1, 0, 0, 0)
                return
            end
            bodyWrap.AutomaticSize = Enum.AutomaticSize.None
            bodyWrap.Size = UDim2.new(1, 0, 0, 0)
            local tw = Tween(bodyWrap, 0.34, { Size = UDim2.new(1, 0, 0, targetH) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            tween = tw
            tw.Completed:Once(function()
                if tween == tw and state == "open" then
                    tween = nil
                    bodyWrap.AutomaticSize = Enum.AutomaticSize.Y
                    bodyWrap.Size = UDim2.new(1, 0, 0, 0)
                end
            end)
        else
            if state == "closed" then return end
            state = "closed"
            SyncChev(animated)
            CancelBodyTween()
            if not animated then
                bodyWrap.Visible = false
                bodyWrap.AutomaticSize = Enum.AutomaticSize.None
                bodyWrap.Size = UDim2.new(1, 0, 0, 0)
                return
            end
            local startH = bodyWrap.AbsoluteSize.Y
            bodyWrap.AutomaticSize = Enum.AutomaticSize.None
            bodyWrap.Size = UDim2.new(1, 0, 0, startH)
            local tw = Tween(bodyWrap, 0.26, { Size = UDim2.new(1, 0, 0, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut)
            tween = tw
            tw.Completed:Once(function()
                if tween == tw and state == "closed" then
                    tween = nil
                    bodyWrap.Visible = false
                end
            end)
        end
    end
    function api.Toggle(animated)
        api.SetOpen(state ~= "open", animated)
        return state == "open"
    end
    return api
end

-- Pointer-tracking drag loop (RenderStepped) shared by every slider for silky dragging
local function MakeSliderDraggable(Window, hitArea, track, knob, baseSize, onDrag, onRelease)
    local sliding = false
    local dragConn = nil
    local dragX, dragW = 0, 1
    local hovered = false
    local growTween = nil
    local function Grow(size, dur)
        if growTween then pcall(function() growTween:Cancel() end) end
        growTween = Tween(knob, dur or 0.14, { Size = size }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    end
    local function StartDrag()
        sliding = true
        dragX = track.AbsolutePosition.X
        dragW = math.max(track.AbsoluteSize.X, 1)
        Grow(baseSize + Vector2.new(4, 4), 0.14)
        if dragConn then dragConn:Disconnect() dragConn = nil end
        local last = os.clock()
        local function frame()
            local now = os.clock()
            local dt = math.clamp(now - last, 0, 0.05)
            last = now
            local mouse = UserInputService:GetMouseLocation()
            local rel = math.clamp((mouse.X - dragX) / dragW, 0, 1)
            onDrag(rel, dt)
        end
        local mouse0 = UserInputService:GetMouseLocation()
        onDrag(math.clamp((mouse0.X - dragX) / dragW, 0, 1), 0)
        dragConn = RunService.RenderStepped:Connect(frame)
        Window._Track(dragConn)
    end
    local function EndDrag()
        if not sliding then return end
        sliding = false
        if dragConn then dragConn:Disconnect() dragConn = nil end
        Grow(hovered and (baseSize + Vector2.new(2, 2)) or baseSize, 0.18)
        if onRelease then onRelease() end
    end
    Window._Track(hitArea.InputBegan:Connect(function(input)
        local ut = input.UserInputType
        if ut == Enum.UserInputType.MouseButton1 or ut == Enum.UserInputType.Touch then
            StartDrag()
        end
    end))
    Window._Track(UserInputService.InputEnded:Connect(function(input)
        local ut = input.UserInputType
        if sliding and (ut == Enum.UserInputType.MouseButton1 or ut == Enum.UserInputType.Touch) then
            EndDrag()
        end
    end))
    Window._Track(hitArea.MouseEnter:Connect(function()
        hovered = true
        if not sliding then Grow(baseSize + Vector2.new(2, 2), 0.14) end
    end))
    Window._Track(hitArea.MouseLeave:Connect(function()
        hovered = false
        if not sliding then Grow(baseSize, 0.14) end
    end))
end

-- ============================================================================
-- PURE-LUAU VECTOR ICON KIT (zero Unicode tofu, zero external PNGs needed)
-- ============================================================================
local VectorKit = {}

local function vCapsule(parent, len, thickness, cx, cy, rot, color, zIndex)
    local f = Create("Frame", {
        Name = "VBar",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(cx, cy),
        Size = UDim2.fromOffset(len, thickness),
        Rotation = rot or 0,
        BackgroundColor3 = color or Color3.fromRGB(245, 247, 250),
        BorderSizePixel = 0,
        ZIndex = zIndex or 4,
        Parent = parent,
    }, { PillCorner() })
    f:SetAttribute("VFill", true)
    return f
end

local function addRightTriangle(root, P, A, B, c0, c1, zIndex, recolorable)
    local u, v = A - P, B - P
    local L1, L2 = u.Magnitude, v.Magnitude
    if L1 < 0.01 or L2 < 0.01 then return end
    u, v = u / L1, v / L2
    if Vector2.new(-u.Y, u.X):Dot(v) < 0 then
        u, v = v, u
        L1, L2 = L2, L1
    end
    local centerPt = P + u * (L1 * 0.5) + v * (L2 * 0.5)
    local clip = Create("Frame", {
        Name = "TriClip",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(centerPt.X, centerPt.Y),
        Size = UDim2.fromOffset(L1, L2),
        Rotation = math.deg(math.atan2(u.Y, u.X)),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = zIndex,
        Parent = root,
    })
    local h = math.sqrt(L1 * L1 + L2 * L2)
    local d = Vector2.new(L1 / h, -L2 / h)
    local n = Vector2.new(-L2 / h, -L1 / h)
    local depth = (L1 * L2) / h + 2
    local blade = Create("Frame", {
        Name = "Blade",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(h + 4, depth),
        Rotation = math.deg(math.atan2(d.Y, d.X)),
        Position = UDim2.fromOffset(L1 * 0.5 + n.X * depth * 0.5, L2 * 0.5 + n.Y * depth * 0.5),
        BackgroundColor3 = c0,
        BorderSizePixel = 0,
        ZIndex = zIndex,
        Parent = clip,
    })
    if recolorable then
        blade:SetAttribute("VFill", true)
    else
        blade.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        Create("UIGradient", { Color = ColorSequence.new(c0, c1), Parent = blade })
    end
end

local function vArc(parent, cx, cy, radius, thickness, startDeg, endDeg, color, zIndex)
    local sweep = endDeg - startDeg
    if math.abs(sweep) < 0.01 then return end
    local n = math.max(2, math.ceil(math.abs(sweep) / 10))
    local step = sweep / n
    local stepRad = math.rad(math.abs(step))
    local chord = 2 * radius * math.sin(stepRad * 0.5)
    local len = chord * 1.65 + thickness * 0.65
    local rMid = radius * math.cos(stepRad * 0.5)
    for i = 1, n do
        local mid = startDeg + step * (i - 0.5)
        local a = math.rad(mid)
        vCapsule(parent, len, thickness, cx + rMid * math.cos(a), cy + rMid * math.sin(a), mid + 90, color, zIndex)
    end
end

local function SetVectorColor(root, color, animated)
    if not root or not root.Parent then return end
    for _, inst in ipairs(root:GetDescendants()) do
        if inst:IsA("Frame") and inst:GetAttribute("VFill") then
            if animated then Tween(inst, 0.16, { BackgroundColor3 = color }) else inst.BackgroundColor3 = color end
        elseif inst:IsA("UIStroke") and inst:GetAttribute("VStroke") then
            if animated then Tween(inst, 0.16, { Color = color }) else inst.Color = color end
        end
    end
end

-- Resolve silky-smooth ∞ ribbon asset once (uses getcustomasset when available, else nil -> WedgePart 3D fallback)
local _mobiusAssetCached = nil
local _mobiusAssetChecked = false
local function GetMobiusImageAsset(customUrlOrB64)
    if _mobiusAssetChecked then return _mobiusAssetCached end
    _mobiusAssetChecked = true
    local gca = (typeof(getcustomasset) == "function" and getcustomasset) or (typeof(getsynasset) == "function" and getsynasset)
    if not gca then return nil end
    local fname = "phoros_mobius_smooth_v3.png"
    local hasFile = (typeof(isfile) == "function") and pcall(function() return isfile(fname) end) and isfile(fname)
    if not hasFile and typeof(writefile) == "function" then
        if type(customUrlOrB64) == "string" and string.sub(customUrlOrB64, 1, 4) == "http" then
            local ok, bytes = pcall(game.HttpGet, game, customUrlOrB64)
            if ok and type(bytes) == "string" and #bytes > 1000 then
                pcall(writefile, fname, bytes)
                hasFile = true
            end
        end
    end
    if hasFile then
        local okAsset, asset = pcall(gca, fname)
        if okAsset and type(asset) == "string" and #asset > 0 then
            _mobiusAssetCached = asset
            return asset
        end
    end
    return nil
end

local function B64Decode(data)
    local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local lut = {}
    for i = 1, 64 do lut[string.byte(chars, i)] = i - 1 end
    local out, n, len = {}, 0, #data
    for i = 1, len, 4 do
        local c1, c2, c3, c4 = string.byte(data, i, i + 3)
        local a = lut[c1] or 0
        local b = lut[c2] or 0
        local c, d = lut[c3], lut[c4]
        local v = a * 262144 + b * 4096 + (c or 0) * 64 + (d or 0)
        n += 1
        if c and d then
            out[n] = string.char(math.floor(v / 65536) % 256, math.floor(v / 256) % 256, v % 256)
        elseif c then
            out[n] = string.char(math.floor(v / 65536) % 256, math.floor(v / 256) % 256)
        else
            out[n] = string.char(math.floor(v / 65536) % 256)
        end
    end
    return table.concat(out)
end

local _embeddedAssets = {}
local function GetEmbeddedAsset(fname, b64)
    if _embeddedAssets[fname] ~= nil then return _embeddedAssets[fname] or nil end
    local gca = (typeof(getcustomasset) == "function" and getcustomasset) or (typeof(getsynasset) == "function" and getsynasset)
    if not gca then _embeddedAssets[fname] = false return nil end
    local hasFile = false
    if typeof(isfile) == "function" then
        local okf, res = pcall(isfile, fname)
        hasFile = okf and res == true
    end
    if not hasFile and typeof(writefile) == "function" then
        local okw = pcall(writefile, fname, B64Decode(b64))
        hasFile = okw == true
    end
    if hasFile then
        local okA, asset = pcall(gca, fname)
        if okA and type(asset) == "string" and #asset > 0 then
            _embeddedAssets[fname] = asset
            return asset
        end
    end
    _embeddedAssets[fname] = false
    return nil
end

local DotGridB64 = "iVBORw0KGgoAAAANSUhEUgAAABQAAAAUCAYAAACNiR0NAAAAQElEQVR42mP8//8/AzUBEwOVwaiBI8FAFiItFYKy3zEwMPyj1IVCDAwMbVAsRHcvMxKR9UjyMuNoXh41cBAYCADnmw5P7XYZZgAAAABJRU5ErkJggg=="
local GlowB64 = "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAPEklEQVR42u1d2XLruA4kKJ3//+AxyXk6U7q8WLpBSnESp0olxVlkq5vYiEXGGOXz9Xu/6ucR/O6v8xd+Zgl+Pj4E+LkAC/j347cQ5PyBgEsSeO33EbDHhwBfC7oQZECJMBwieBJifAjwLOjoa6wNIA6wYyKBRYjxIcC9oEdnhAyoaNeuh0KIb0eG882BR84sETwyDIAE2lkjgQT/70MAEnj22iJDhgAW6Nb1t/Ekzm8CvBived/fRYD5Gv3+LYlwvhn4FvAC/pyVBBEwKAEG8TPLmPx1BGCBRw9ECghh+DHgo4fmPYzfRIAM6HUTETIEyADfQSJ8qUo4v3jVs6BX4Hc822GFABYRugG+LJBh/EQCROBbYFfjd2pCGjCbQeiqrwrIopChKyTxAlHjJxFAW50R4BUggiURECngxfy91W+t+Hr52fV6jgt0R5I8rhLOB8GPVn01QEde86RCCUhQAvALoN/75awB35VzUQikqYTxXQngifwI1Pk6+j1EJSBqgBH/fbq+SoHrtRhkEEUa9KdjBufD4CPAVwf4CkiHJwjQnZXfL4dMpJBJAszSwCLCbXbB+RD4nqjPHiwJdhEABb8rwM9HV+7dJ8PyVhKcD4LPgn4kiYCSALUBIrHvAX89WqCiZrCvauQ2EpwPgq8R4ACAXyGCRYIC7Pl74j8LvEUEi4S3k+C80eJHV/yhXB/BzzOSoDgPvCjgl4WV3ybxP5OhGYTUpIFFgreSAJIA/0iePSKwtkBG/HvgtwtgbSLADH4j1JJGgi1EOL8AfA9g5JohwfU6igdY/n93/P0Z/Dpdt8n1u4LP7lbeQoLzpiAPAv58rX3vkQBRB5Ed4KmAEQR75sMCv04if75mtql7YDM8SgBNf1WHCAjA1mERpSZIkFEBiNFXJ/GvgT8DX5Tvvf0BmaTAAGsZHpUAyMpfOWaJoJHBsgUiQ9AzADUStIkAbXofDdioaoVLUO0KkR+XAIzYryD4J/A6Iwk0W4AhAKL7j8nw00iQUUNWYCpSB+MJAgi4R58B/gQIcQA2QRQTQIzAyPdviui3Vn4FYxEIEcRQBykSnBt9/goGeTTwrTNCBEYKZAgQrf5DWfU1QUDPELXA7atq4Ny4tSsA4DUAP0MEzzO4iwDe6q8bQtEHYJ94/3fcQQA0o4exAWbwUTIcpFewSoDM6vfS1Va3outEgtkghL2CczHeX5PG37yyLQLsIAEKhJfvpwV9IvCF0PuDJILlGdD7BOdG0S9g1M8C/gReZ0lgGYMMATTjLwt+IYJQx3SOpIBkvILzxtDvkYgBnMFh2QVabMCSAsXxo7UQsCX+6+X65UgcNuK4SoLtXoAkjD80AGQB/SeQDlGMgDUEWQOwTkRgt6IZMhwT2PMhK1Lg3LD6tWyfA4gDnMTKR9VB5BIKGAjyDMCqqAAB7zESUmBc7jmnmleDCNtsADajNxMJPBMk8OwBxB1EbABr9R9GtA8V+4XINL7eYyjnMRGBlgLn5vCvLMQAjkV1gHgDGRVgbfjUhNhHi026oferkUKuqYLxpA0g4OrfLQk8KfD3XhIYgiUwAMcl8HMAsf7Mqp+lzWFIgToljCIVUWkbQID0biTLFzUEj8Ad/LMgBbx4vKWT+7QaG7n6S6LGoCv31e7ZFSJYHoFLhDO57+8ZgIgrWG8yClkCCBEE0sQ/Ku6j/MI+AX699khgGYJoz0PICETKuRkjEHULD5IEnhQQEDCLAC3Y32fzC73kkmMinXf0oBQujAyeG+r3I0lwkNvDB6AO/qoEVA2sEsAz/rzwLgq6ZmxWY/XPzzmyBVw1cCbFP2sLrGQAaUT4AxiCkSeAqICupHkJkGGUBd4jQzWA9yRByUqA3eKf3ShCN4i8wFBkB3hGoBb/14g0k2gQhSXd+f/MsaQGzgXxX5PbwlZO35HwFA5HElgBIUms2rmqV9t/R2MJhxFW7kBiiffMe0YNnBuTQdiCEKQWgIkVWN7ADgJUpZpHADfS2kbWriuYXVSJrihLgSC2O1cl3EOvJCybQXwaO4Q7CNAShiMCPgK8AI0xkGOwXkDGGMyUgR8LJGCigqsqoAG7eVECyQw+uuLR9jhRe9zQC8h04KyAGhCyJJy1EbRAUrQn4HkBHUzlikK6mo4/QKNPAPFfwba6ph2wIyOoJDp+VbKWIJtmHsUCLAkgU6mXJgGiqCFq3CFNsZD+Ryk7gA0Fr/T6yzaKqEA1UKRGWBVQnQqca5ZOVwI2R9K1E7LlDdMFrWQjgUiDZkn2/stsKKGeQwW3hb0V7aVrz9k6WgjXEvVCGngZEnhqYHtOoCSSR4ToApaRGEgswLMBIpLUBR1u/UySXc+yCahuIMgDfNVdRPYUkBKvleZSkQSwNnWqQ4DVz7PSHBvFS9hAEHoDCbyJQoi1SqSdsa+vEKAbBBDAf2c/t2fZR7YYNSPpLP7gBpQQjJ2QkRyVeB3pL+gRoE8TVbWewNn3JgvPpYCuqQTzEMVyAzMj1iLrMzMTYKdaEbBKt0zjdPtN92c/P/OMmWGY/33P5gSWQL8IEUVk7lduBKTcZNcU4JlFz495xkLe77FewYU0HiOWRyIzo45KIiIqwPtCjGpEd8tdINXNQO9uLZ+ZAygb3x/6v9D3Kzcuss/4+M/X1xBgdwdrrysG0kd/5/gV9H+h7/eOZ1XedV5ABBYzO2cEBNk1w4/9XwMg7kh87vLU0IiTrFmPAibRACQWiFL2jWrLEGD1PmPhcxfyGbOE/z8CjESfmbE4cZMdvLh6dEftMRO+VkmB/g7zjFOq7Cz2ZAq0JSkqKiPRnZnB541sq0ovvaokdyL5fHPZVva9jYXnUoI2MaidQu0FILrbE1WFmLU3nObMVp7dMKZz1GksCxJMGYl7Ra97nycijCVBkclmSw0ihpHyPEhjLiOee3CNFFuIkczhbVRpKWHssfp5dtk01EDKc8FNG2QxRLSqvWEMDChR+lZGArTyv32BUUIwn4+RFlEHsWUvgHWFULFmrYJOplRXpyt3CWr12azgphChKcRoyu920J7oSmJpxpagPYJzwYJkSdCJ1utR+ZQ2oEEbyDCUIUyoBBgTkNbZIklPSozhkAF1O7e3iWNFUd9EgjmtuiuduTxAjymBYyRtgL+AviYpoB0Z1YGA3xOql1YB8wACxDftQHUMM2HrCGrmBCz2PIyVna0Muh4IESyp0BZtCO1ZIzEX1Zs4gwkV6Ei1vjBXz6qUibJq0d57u0rD+gT+63IgRGiBGmHsBU89UPsY58bQaGTg7KyVQ8A8NhKgJyUAQoKICIihmA6Bn4vuX2a2TlQVi/bhLUCfv+MGCWBJgRdAjqznkAE/7QZadoAVV8+SoDquHdrjz+vGNWfwrjaIsAjQJjI0UjWgxuJK2Nncjo5UgAAW50r7Ew3sF5k0aVnwR9DVi2kR0w0AX4Fd8DKkhOc5rEYgPaOdVgFDaYFiSYEelEfvKOSQEk/50lTAji5hljfwF9R/klIAdSkjoxA1BuFIIKIG5orYEUzUZMggRBfOqK3rXQSwVvkKEXpgEwxyT6GsRAJ3qoFIz9fCVb5GbukREIBtFNkcb+BFEIExEm8V/0woWJygSgW6XzUF+AaUUpWgt6/X06dvbBWLqgGECJanwMYKPEmwJRTsqYHrjJp5D94jAdvrpgRb015X73ZDs+geGIKMOkClQV+wBcqOOADT4lwcEsi08gXUz0gXTi3OUJUQ8mq7+F1SYIcaWM2B3BII6ka/um5Mz2wl1+likKu/3zgwYkUKvAzXcSZFd4zDQdgCy1nBI9CRoqx+MaRBA3veoFM1mYkeO0fGRMZgS5AgGxtgAkFb6gI8CTCmjBwxgGdqApmefM0J/uweGmVFBncahV6YOHIFt9cFsKpAjESNXZO0uuKne82Zdo6N00jwWlAHWUOwP20DRFJgJkEzzitj1TRQDmVX8e7Bkd0BDVEHzO5hD6KCt+QEslIgQ4JV47MnJ3rtGh2bJQFCiiz4yxlBhYwMdqBnTSt+rT8zZIkF/67h0SskaKQdwBiD5Q4boBhTqa32qlZ7lVaw1ibMStQyip4cH9+AnUKEDAzw0eq/bXy8N+V6lghe14u2EHjqgd/fHiIAKgUQIjAxgL5L9O8oD58tZqQvUNsIvLf6BdhVlMT9BykFIiJ4+wIdrDFY6jtwLgBflP55miTISBYvvTy7+ivQqmVMfQGzUqADuv2V2B4eYKr47RJA8wp6wdvIsb6/Nm5l3vSpYOo4SoAB1DK0IEC0MxlkW/h3Z4eQEagD2Zhs6s3Va2T2MDvrD81z9CQBsvnTiG3gZfG/wwYQp52qJRWsDtwFGKQcDXFGt5qzUgh1CzsIMJIy7lUILbeQ2SUBEHWArLgjAP8ACGD15y2kEVicit0eGGpRCngDaw5R6/9Lm0RZRmEnVUdRSFAN8A9nkicyU0eSnkiWBMyZ9f/LO3QJy5DAkwCHktt/zfLt5IAlxABEDEG05K2BpOiJ4tFt4N/RJm4EJED64mgVvZXQ+7XgXbmZEDRb82gBjPj5USlYebJNXDZUrJEAHbJcFVWQGa3GiH9GDewgAlsuno73Py0BPBJI4dw/BnhG9wthm6C2wNhQ4RNl+pR3lgARCbzuXUgN4gr4OwnAkmAQoHcgw7e8OwGKM7HaGsVWjTBwnTyBjNi/gwCIOkCbRKE1/+OrWsXe0ch4JsLs9ml5B7MR2BPDFTM2QEk2v0JfW0rqfGcCWNa1NfJcm8w1lO6lUb1fLdxwK6YRVgk2ZTrYF2kAEb7bwX+KAJY0sObzDuN8Bb6Ts31KUgJkW+IhLV22JXV8BwJ4doFFiKF09hpT1rGX7+etfkkmvKBtb3f0+is/jQCWqI1m3stUhKqlnzPTt7IE2NXgmi7h/kkEiDaRUDKsjl1jCbBCBLYt/K8ggGUcIkQoC+DLQp4DSoLyHYB/BwJEtsEo/Eg4dugi0xYXbcIY2Q7lXcB/FwJED2IEAGdW/goBSrCakakf402e+9sQgCHCSIC+SgCGDOU7AP/fgxjj7d5TNJARPa9O3xwJIniTzt7zAb85AVAyMNa+JD2UAgD8LUD/rgQoiXGy2TGyo/Cq4duA/hMIwIIsm+MV5TuD/s5G4F3jU8eiBPgxgP9EAmQ8ifJbAP6NBCgfgMtnfPznC/v6F9onba16zqQiAAAAAElFTkSuQmCC"

local function drawTri3D(parent, a, b, c, color)
    local ab, ac, bc = b - a, c - a, c - b
    local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
    if abd > acd and abd > bcd then
        c, a = a, c
    elseif acd > bcd and acd > abd then
        a, b = b, a
    end
    ab, ac, bc = b - a, c - a, c - b
    local right = ac:Cross(ab)
    if right.Magnitude < 1e-6 then return end
    right = right.Unit
    local up = bc:Cross(right).Unit
    local back = bc.Unit
    local height = math.abs(ab:Dot(up))
    if height < 0.005 then return end

    local w1 = Create("WedgePart", {
        Anchored = true, CanCollide = false, CastShadow = false,
        Material = Enum.Material.SmoothPlastic, Color = color,
        Size = Vector3.new(0.055, math.max(0.05, height), math.max(0.05, math.abs(ab:Dot(back)))),
        CFrame = CFrame.fromMatrix((a + b) * 0.5, right, up, back),
        Parent = parent,
    })
    local w2 = Create("WedgePart", {
        Anchored = true, CanCollide = false, CastShadow = false,
        Material = Enum.Material.SmoothPlastic, Color = color,
        Size = Vector3.new(0.055, math.max(0.05, height), math.max(0.05, math.abs(ac:Dot(back)))),
        CFrame = CFrame.fromMatrix((a + c) * 0.5, -right, up, -back),
        Parent = parent,
    })
    return w1, w2
end

-- Renders our silky porcelain-white ∞ ribbon matching the exact reference silhouette:
--   1) Prefers hardware-filtered PNG via getcustomasset (ZERO polygons, ZERO dots!)
--   2) Falls back cleanly to EgoMoose WedgePart 3D ViewportFrame (for Roblox Studio / web preview)
function VectorKit.DrawMobius3D(width, height, opts)
    opts = opts or {}
    local tint = opts.Color or Color3.fromRGB(248, 249, 252)
    local zIndex = opts.ZIndex or 3

    local imgAsset = opts.ImageAsset or GetMobiusImageAsset(opts.ImageUrl or "https://raw.githubusercontent.com/Ichigi763/atlasbss-clean/sable-ui-preview/phoros_mobius.png?v=3")
    if imgAsset then
        local im = Create("ImageLabel", {
            Name = "MobiusImage",
            Size = UDim2.fromOffset(width, height),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Image = imgAsset,
            ImageColor3 = tint,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = zIndex,
        })
        if opts.Spin and opts.TrackFn then
            local t0 = os.clock()
            local conn
            conn = RunService.RenderStepped:Connect(function()
                if not im or not im.Parent then
                    if conn then conn:Disconnect() end
                    return
                end
                local dt = os.clock() - t0
                im.Rotation = math.sin(dt * 0.55) * 2.2
            end)
            opts.TrackFn(conn)
        end
        return im
    end

    local segs = math.min(opts.Segments or 64, 72)
    local ribbonHW = (opts.RibbonWidth or 0.88) * 0.5

    local vf = Create("ViewportFrame", {
        Name = "Mobius3D",
        Size = UDim2.fromOffset(width, height),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Ambient = opts.Ambient or Color3.fromRGB(176, 182, 194),
        LightColor = opts.LightColor or Color3.fromRGB(255, 255, 255),
        LightDirection = opts.LightDirection or Vector3.new(-0.25, 0.35, -0.90),
        ZIndex = zIndex,
    })

    local world = Create("WorldModel", { Name = "World", Parent = vf })
    local model = Create("Model", { Name = "MobiusModel", Parent = world })

    local function evalEdges(u)
        local c = Vector3.new(1.68 * math.sin(u), -0.58 * math.sin(2 * u), 0.52 * math.cos(u))
        local bank = 0.36 * math.sin(u)
        local wDir = Vector3.new(
            math.sin(bank) * math.sin(u) * 0.25,
            math.cos(bank),
            -math.sin(bank) * math.cos(u)
        ).Unit
        return c - wDir * ribbonHW, c + wDir * ribbonHW
    end

    local step = (2 * math.pi) / segs
    for i = 0, segs - 1 do
        local a0, a1 = evalEdges(i * step)
        local b0, b1 = evalEdges((i + 1) * step)
        local zMid = (a0.Z + a1.Z + b0.Z + b1.Z) * 0.25
        local front = math.clamp((zMid + 0.65) / 1.3, 0, 1)
        local shade = 0.64 + 0.36 * front
        local col = Color3.new(tint.R * shade, tint.G * shade, math.min(1, tint.B * (shade + 0.02)))
        drawTri3D(model, a0, b0, b1, col)
        drawTri3D(model, a0, b1, a1, col)
    end

    local cam = Create("Camera", {
        FieldOfView = opts.FOV or 33,
        CFrame = CFrame.lookAt(opts.CamPos or Vector3.new(0, 0.14, 5.2), Vector3.zero),
        Parent = vf,
    })
    vf.CurrentCamera = cam

    local baseRot = CFrame.Angles(
        math.rad(opts.PitchDeg or 10),
        math.rad(opts.YawDeg or 6),
        math.rad(opts.RollDeg or 4)
    )
    model.WorldPivot = CFrame.identity
    model:PivotTo(baseRot)

    if opts.Spin and opts.TrackFn then
        local t0 = os.clock()
        local conn
        conn = RunService.RenderStepped:Connect(function()
            if not vf or not vf.Parent then
                if conn then conn:Disconnect() end
                return
            end
            local dt = os.clock() - t0
            local swayY = math.sin(dt * 0.45) * math.rad(12)
            local swayX = math.cos(dt * 0.35) * math.rad(5)
            model:PivotTo(baseRot * CFrame.Angles(swayX, swayY, 0))
        end)
        opts.TrackFn(conn)
    end

    return vf
end

function VectorKit.DrawStar6(size, color, metallic, zIndex)
    zIndex = zIndex or 3
    local R = size * 0.5
    local r = R * 0.28
    local baseHalf = r * 0.52
    local cx, cy = R, R
    local flat = color or Color3.fromRGB(245, 247, 250)
    local lightA = metallic and Color3.fromRGB(255, 255, 255) or flat
    local lightB = metallic and Color3.fromRGB(214, 219, 228) or flat
    local darkA  = metallic and Color3.fromRGB(132, 138, 150) or flat
    local darkB  = metallic and Color3.fromRGB(72, 77, 86) or flat
    local recolor = not metallic

    local holder = Create("Frame", {
        Name = "SharpStar6",
        Size = UDim2.fromOffset(size, size),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = zIndex,
    })

    -- Solid center hexagon/disc (guarantees zero hollow center at any DPI)
    local coreSz = math.max(2, r * 1.15)
    local core = Create("Frame", {
        Name = "Core",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(cx, cy),
        Size = UDim2.fromOffset(coreSz, coreSz),
        BackgroundColor3 = metallic and Color3.fromRGB(220, 224, 232) or flat,
        BorderSizePixel = 0,
        ZIndex = zIndex,
        Parent = holder,
    }, { PillCorner() })
    if recolor then core:SetAttribute("VFill", true) end

    -- Roblox-safe tapered 3D faceted spikes (ZERO ClipsDescendants on rotated frames!)
    local slices = (size >= 60) and 14 or ((size >= 24) and 9 or 6)
    local step = R / slices
    local thick = step + 0.9

    for k = 0, 5 do
        local th = math.rad(-90 + k * 60)
        local deg = -90 + k * 60
        local cs, sn = math.cos(th), math.sin(th)
        -- perpendicular unit vector (left facet vs right facet)
        local px, py = -sn, cs

        for s = 0, slices - 1 do
            local dist = (s + 0.5) * step
            local t = dist / R
            local halfW = math.max(0.45, baseHalf * (1 - t))
            -- left facet (bright)
            local lCol = metallic and lightA:Lerp(lightB, t) or flat
            local lf = Create("Frame", {
                Name = "SL",
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromOffset(cx + cs * dist - px * (halfW * 0.5), cy + sn * dist - py * (halfW * 0.5)),
                Size = UDim2.fromOffset(thick, halfW + 0.3),
                Rotation = deg,
                BackgroundColor3 = lCol,
                BorderSizePixel = 0,
                ZIndex = zIndex + 1,
                Parent = holder,
            })
            if recolor then lf:SetAttribute("VFill", true) end
            -- right facet (shaded)
            local dCol = metallic and darkA:Lerp(darkB, t) or flat
            local rf = Create("Frame", {
                Name = "SR",
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromOffset(cx + cs * dist + px * (halfW * 0.5), cy + sn * dist + py * (halfW * 0.5)),
                Size = UDim2.fromOffset(thick, halfW + 0.3),
                Rotation = deg,
                BackgroundColor3 = dCol,
                BorderSizePixel = 0,
                ZIndex = zIndex + 1,
                Parent = holder,
            })
            if recolor then rf:SetAttribute("VFill", true) end
        end
    end
    return holder
end

function VectorKit.DrawPowerIcon(size, color, zIndex)
    zIndex = zIndex or 4
    color = color or Color3.fromRGB(245, 247, 250)
    local holder = Create("Frame", { Name = "PowerIcon", Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, ZIndex = zIndex })
    local thick = math.max(1.5, size * 0.125)
    local cx, cy = size * 0.5, size * 0.5
    local ringR = size * 0.5 - thick * 0.5 - 0.5
    local gapHalf = 36
    vArc(holder, cx, cy, ringR, thick, -90 + gapHalf, 270 - gapHalf, color, zIndex)
    local barH = ringR + thick * 0.45
    local bar = Create("Frame", {
        Name = "Bar",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.fromOffset(cx, cy - ringR - thick * 0.45),
        Size = UDim2.fromOffset(thick, barH),
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        ZIndex = zIndex,
        Parent = holder,
    }, { PillCorner() })
    bar:SetAttribute("VFill", true)
    return holder
end

function VectorKit.DrawRefreshIcon(size, color, zIndex)
    zIndex = zIndex or 4
    color = color or Color3.fromRGB(245, 247, 250)
    local holder = Create("Frame", { Name = "RefreshIcon", Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, ZIndex = zIndex })
    local thick = math.max(1.5, size * 0.12)
    local cx, cy = size * 0.5, size * 0.5
    local ringR = size * 0.5 - thick * 0.5 - 0.6
    local startDeg, endDeg = -20, 260
    vArc(holder, cx, cy, ringR, thick, startDeg, endDeg, color, zIndex)
    -- Crisp 2-capsule chevron arrowhead (zero rotated ClipsDescendants!)
    local a = math.rad(endDeg)
    local tipX = cx + ringR * math.cos(a)
    local tipY = cy + ringR * math.sin(a)
    local back = endDeg + 270
    local barbLen = size * 0.25
    for _, spread in ipairs({ -38, 38 }) do
        local dir = math.rad(back + spread)
        vCapsule(holder, barbLen, thick,
            tipX + math.cos(dir) * (barbLen * 0.45),
            tipY + math.sin(dir) * (barbLen * 0.45),
            back + spread, color, zIndex + 1)
    end
    return holder
end

function VectorKit.DrawChevron(size, color, dir, zIndex)
    dir = dir or "down"
    local holder = Create("Frame", { Name = "Chevron_" .. dir, Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, ZIndex = zIndex or 4 })
    local th = math.max(1.4, size * 0.145)
    local function bar(x1, y1, x2, y2)
        local dx, dy = (x2 - x1) * size, (y2 - y1) * size
        local len = math.sqrt(dx * dx + dy * dy)
        vCapsule(holder, len, th, ((x1 + x2) * 0.5) * size, ((y1 + y2) * 0.5) * size, math.deg(math.atan2(dy, dx)), color, zIndex or 4)
    end
    if dir == "down" then
        bar(0.20, 0.34, 0.50, 0.66) bar(0.80, 0.34, 0.50, 0.66)
    elseif dir == "up" then
        bar(0.20, 0.66, 0.50, 0.34) bar(0.80, 0.66, 0.50, 0.34)
    elseif dir == "right" then
        bar(0.35, 0.20, 0.67, 0.50) bar(0.35, 0.80, 0.67, 0.50)
    elseif dir == "left" then
        bar(0.65, 0.20, 0.33, 0.50) bar(0.65, 0.80, 0.33, 0.50)
    elseif dir == "upRight" then
        bar(0.22, 0.78, 0.78, 0.22) bar(0.78, 0.22, 0.42, 0.22) bar(0.78, 0.22, 0.78, 0.58)
    end
    return holder
end

function VectorKit.DrawCheckIcon(size, color, zIndex)
    local holder = Create("Frame", { Name = "CheckIcon", Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, ZIndex = zIndex or 4 })
    local th = math.max(1.5, size * 0.145)
    local function bar(x1, y1, x2, y2)
        local dx, dy = (x2 - x1) * size, (y2 - y1) * size
        vCapsule(holder, math.sqrt(dx * dx + dy * dy), th, ((x1 + x2) * 0.5) * size, ((y1 + y2) * 0.5) * size, math.deg(math.atan2(dy, dx)), color, zIndex or 4)
    end
    bar(0.18, 0.52, 0.42, 0.76)
    bar(0.42, 0.76, 0.84, 0.26)
    return holder
end

function VectorKit.DrawSearchIcon(size, color, zIndex)
    local holder = Create("Frame", { Name = "SearchIcon", Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, ZIndex = zIndex or 4 })
    local th = math.max(1.4, size * 0.12)
    local d = size * 0.56
    local lens = Create("Frame", {
        Position = UDim2.fromOffset(size * 0.10, size * 0.10),
        Size = UDim2.fromOffset(d, d),
        BackgroundTransparency = 1,
        ZIndex = zIndex or 4,
        Parent = holder,
    }, { PillCorner() })
    local ls = Stroke(color or Color3.fromRGB(160, 166, 176), th, 0)
    ls:SetAttribute("VStroke", true)
    ls.Parent = lens
    vCapsule(holder, size * 0.34, th, size * 0.72, size * 0.72, 45, color, zIndex or 4)
    return holder
end

function VectorKit.DrawSidebarToggleIcon(size, color, zIndex)
    local holder = Create("Frame", { Name = "SidebarToggleIcon", Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, ZIndex = zIndex or 4 })
    local th = math.max(1.3, size * 0.105)
    local w, h = size * 0.88, size * 0.72
    local box = Create("Frame", {
        Position = UDim2.fromOffset((size - w) * 0.5, (size - h) * 0.5),
        Size = UDim2.fromOffset(w, h),
        BackgroundTransparency = 1,
        ZIndex = zIndex or 4,
        Parent = holder,
    }, { Corner(3) })
    local bs = Stroke(color or Color3.fromRGB(170, 176, 186), th, 0)
    bs:SetAttribute("VStroke", true)
    bs.Parent = box
    vCapsule(holder, h * 0.90, th, (size - w) * 0.5 + w * 0.36, size * 0.5, 90, color, zIndex or 4)
    return holder
end

function VectorKit.DrawEyeSlashIcon(size, color, zIndex)
    local holder = Create("Frame", { Name = "EyeSlashIcon", Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, ZIndex = zIndex or 4 })
    local th = math.max(1.3, size * 0.105)
    local w, h = size * 0.90, size * 0.56
    local eye = Create("Frame", {
        Position = UDim2.fromOffset((size - w) * 0.5, (size - h) * 0.5),
        Size = UDim2.fromOffset(w, h),
        BackgroundTransparency = 1,
        ZIndex = zIndex or 4,
        Parent = holder,
    }, { PillCorner() })
    local es = Stroke(color or Color3.fromRGB(170, 176, 186), th, 0)
    es:SetAttribute("VStroke", true)
    es.Parent = eye
    local pd = size * 0.24
    local pupil = Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(size * 0.5, size * 0.5),
        Size = UDim2.fromOffset(pd, pd),
        BackgroundColor3 = color or Color3.fromRGB(170, 176, 186),
        BorderSizePixel = 0,
        ZIndex = zIndex or 4,
        Parent = holder,
    }, { PillCorner() })
    pupil:SetAttribute("VFill", true)
    vCapsule(holder, size * 1.02, th, size * 0.5, size * 0.5, 42, color, zIndex or 4)
    return holder
end

function VectorKit.DrawMiniChartGraphic(size, zIndex)
    local holder = Create("Frame", { Name = "MiniChartGraphic", Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, ZIndex = zIndex or 2 })
    local cw, ch = size * 0.72, size * 0.62
    local card = Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(size * 0.54, size * 0.52),
        Size = UDim2.fromOffset(cw, ch),
        Rotation = 10,
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        ZIndex = zIndex or 2,
        Parent = holder,
    }, { Corner(10) })
    local heights = { 0.24, 0.38, 0.54, 0.74 }
    local bw, gap = cw * 0.125, cw * 0.075
    local totalW = #heights * bw + (#heights - 1) * gap
    local x0 = (cw - totalW) * 0.5
    local baseY = ch * 0.84
    for i, hf in ipairs(heights) do
        local bar = Create("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.fromOffset(x0 + (i - 1) * (bw + gap), baseY),
            Size = UDim2.fromOffset(bw, ch * hf),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BorderSizePixel = 0,
            ZIndex = (zIndex or 2) + 1,
            Parent = card,
        }, { PillCorner() })
        Create("UIGradient", {
            Rotation = 90,
            Color = ColorSequence.new(Color3.fromRGB(214, 78, 178), Color3.fromRGB(124, 93, 240)),
            Parent = bar,
        })
    end
    return holder
end

-- Universal icon creator: accepts "vector:<name>", "rbxassetid://...", numeric asset ID, or Unicode glyph
local function CreateIcon(iconInput, sizePx, color, zIndex)
    sizePx = sizePx or 16
    color = color or Color3.fromRGB(220, 224, 232)
    zIndex = zIndex or 3

    if type(iconInput) == "string" and string.sub(iconInput, 1, 7) == "vector:" then
        local vName = string.sub(iconInput, 8)
        local el
        if vName == "power" then el = VectorKit.DrawPowerIcon(sizePx, color, zIndex)
        elseif vName == "refresh" then el = VectorKit.DrawRefreshIcon(sizePx, color, zIndex)
        elseif vName == "search" then el = VectorKit.DrawSearchIcon(sizePx, color, zIndex)
        elseif vName == "sidebar" then el = VectorKit.DrawSidebarToggleIcon(sizePx, color, zIndex)
        elseif vName == "eyeslash" then el = VectorKit.DrawEyeSlashIcon(sizePx, color, zIndex)
        elseif vName == "star6" then el = VectorKit.DrawStar6(sizePx, color, false, zIndex)
        elseif vName == "star6_metal" then el = VectorKit.DrawStar6(sizePx, color, true, zIndex)
        elseif vName == "check" then el = VectorKit.DrawCheckIcon(sizePx, color, zIndex)
        elseif vName == "chevron_down" then el = VectorKit.DrawChevron(sizePx, color, "down", zIndex)
        elseif vName == "chevron_right" then el = VectorKit.DrawChevron(sizePx, color, "right", zIndex)
        elseif vName == "chevron_upright" then el = VectorKit.DrawChevron(sizePx, color, "upRight", zIndex)
        else el = VectorKit.DrawStar6(sizePx, color, false, zIndex)
        end
        el.Name = "Icon"
        el:SetAttribute("IsVectorIcon", true)
        return el, false
    end

    local isImage = false
    local assetStr = nil

    if type(iconInput) == "number" then
        isImage = true
        assetStr = "rbxassetid://" .. tostring(iconInput)
    elseif type(iconInput) == "string" then
        if string.find(iconInput, "rbxassetid://", 1, true)
            or string.find(iconInput, "http://", 1, true)
            or string.find(iconInput, "https://", 1, true)
            or string.match(iconInput, "^%d+$") then
            isImage = true
            assetStr = string.match(iconInput, "^%d+$") and ("rbxassetid://" .. iconInput) or iconInput
        end
    end

    if isImage then
        return Create("ImageLabel", {
            Name = "Icon",
            Size = UDim2.fromOffset(sizePx, sizePx),
            BackgroundTransparency = 1,
            Image = assetStr,
            ImageColor3 = color,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = zIndex,
        }), true
    end

    return Create("TextLabel", {
        Name = "Icon",
        Size = UDim2.fromOffset(sizePx, sizePx),
        BackgroundTransparency = 1,
        Text = tostring(iconInput or ""),
        FontFace = Fonts.Medium,
        TextSize = math.max(sizePx - 2, 12),
        TextColor3 = color,
        ZIndex = zIndex,
    }), false
end

local function SetIconColor(iconObj, isImage, color, animated)
    if not iconObj then return end
    if iconObj:GetAttribute("IsVectorIcon") then
        SetVectorColor(iconObj, color, animated)
        return
    end
    local prop = isImage and "ImageColor3" or "TextColor3"
    if animated then
        Tween(iconObj, 0.16, { [prop] = color })
    else
        iconObj[prop] = color
    end
end

local function CreateStarburst(size, color, transparency)
    if transparency and transparency > 0 then
        local st = VectorKit.DrawStar6(size, color, true, 2)
        return st
    end
    return VectorKit.DrawStar6(size, color, true, 4)
end

local function GetGuiParent()
    local ok, hui = pcall(function()
        return gethui and gethui()
    end)
    if ok and hui then return hui end
    local okCore = pcall(function() return CoreGui.Name end)
    if okCore then return CoreGui end
    return LocalPlayer:WaitForChild("PlayerGui")
end

-- Helper to build a pill button that supports both custom rbxassetid:// icons and text
local function PopulateButtonContent(btn, iconInput, textStr, fgColor, textSize, zIndex)
    if iconInput and iconInput ~= "" then
        btn.Text = ""
        local isAutoX = (btn.AutomaticSize == Enum.AutomaticSize.X or btn.AutomaticSize == Enum.AutomaticSize.XY)
        local inner = Create("Frame", {
            Size = isAutoX and UDim2.new(0, 0, 1, 0) or UDim2.fromScale(1, 1),
            AutomaticSize = isAutoX and Enum.AutomaticSize.X or Enum.AutomaticSize.None,
            ClipsDescendants = not isAutoX,
            BackgroundTransparency = 1,
            ZIndex = zIndex or 4,
            Parent = btn,
        }, {
            Create("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                SortOrder = Enum.SortOrder.LayoutOrder,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 6),
            }),
        })
        local ico, isImg = CreateIcon(iconInput, 14, fgColor, (zIndex or 4) + 1)
        ico.LayoutOrder = 1
        ico.Parent = inner
        local lbl = Create("TextLabel", {
            LayoutOrder = 2,
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Text = tostring(textStr or ""),
            FontFace = Fonts.SemiBold,
            TextSize = textSize or 12,
            TextColor3 = fgColor,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = (zIndex or 4) + 1,
            Parent = inner,
        })
        return lbl, ico, isImg
    else
        btn.Text = tostring(textStr or "")
        btn.FontFace = Fonts.SemiBold
        btn.TextSize = textSize or 12
        btn.TextColor3 = fgColor
        btn.TextTruncate = Enum.TextTruncate.AtEnd
        return btn, nil, false
    end
end

-- ============================================================================
-- DEFAULT BSS DATA FOR MODALS (Bees & Amulets)
-- ============================================================================
local DefaultBSSBees = {
    { Name = "Basic Bee",      Color = "Colorless", Rarity = "Common" },
    { Name = "Bomber Bee",     Color = "Colorless", Rarity = "Rare" },
    { Name = "Brave Bee",      Color = "Colorless", Rarity = "Rare" },
    { Name = "Bumble Bee",     Color = "Blue",      Rarity = "Rare" },
    { Name = "Cool Bee",       Color = "Blue",      Rarity = "Rare" },
    { Name = "Hasty Bee",      Color = "Colorless", Rarity = "Rare" },
    { Name = "Looker Bee",     Color = "Colorless", Rarity = "Rare" },
    { Name = "Rad Bee",        Color = "Red",       Rarity = "Rare" },
    { Name = "Rascal Bee",     Color = "Red",       Rarity = "Rare" },
    { Name = "Stubborn Bee",   Color = "Colorless", Rarity = "Rare" },
    { Name = "Bubble Bee",     Color = "Blue",      Rarity = "Epic" },
    { Name = "Bucko Bee",      Color = "Blue",      Rarity = "Epic" },
    { Name = "Commander Bee",  Color = "Colorless", Rarity = "Epic" },
    { Name = "Demo Bee",       Color = "Colorless", Rarity = "Epic" },
    { Name = "Exhausted Bee",  Color = "Colorless", Rarity = "Epic" },
    { Name = "Fire Bee",       Color = "Red",       Rarity = "Epic" },
    { Name = "Frosty Bee",     Color = "Blue",      Rarity = "Epic" },
    { Name = "Honey Bee",      Color = "Colorless", Rarity = "Epic" },
    { Name = "Rage Bee",       Color = "Red",       Rarity = "Epic" },
    { Name = "Riley Bee",      Color = "Red",       Rarity = "Epic" },
    { Name = "Shocked Bee",    Color = "Colorless", Rarity = "Epic" },
    { Name = "Baby Bee",       Color = "Colorless", Rarity = "Legendary" },
    { Name = "Carpenter Bee",  Color = "Colorless", Rarity = "Legendary" },
    { Name = "Demon Bee",      Color = "Red",       Rarity = "Legendary" },
    { Name = "Diamond Bee",    Color = "Blue",      Rarity = "Legendary" },
    { Name = "Lion Bee",       Color = "Colorless", Rarity = "Legendary" },
    { Name = "Music Bee",      Color = "Colorless", Rarity = "Legendary" },
    { Name = "Ninja Bee",      Color = "Blue",      Rarity = "Legendary" },
    { Name = "Shy Bee",        Color = "Red",       Rarity = "Legendary" },
    { Name = "Buoyant Bee",    Color = "Blue",      Rarity = "Mythic" },
    { Name = "Fuzzy Bee",      Color = "Colorless", Rarity = "Mythic" },
    { Name = "Precise Bee",    Color = "Red",       Rarity = "Mythic" },
    { Name = "Spicy Bee",      Color = "Red",       Rarity = "Mythic" },
    { Name = "Tadpole Bee",    Color = "Blue",      Rarity = "Mythic" },
    { Name = "Vector Bee",     Color = "Colorless", Rarity = "Mythic" },
    { Name = "Bear Bee",       Color = "Colorless", Rarity = "Event" },
    { Name = "Cobalt Bee",     Color = "Blue",      Rarity = "Event" },
    { Name = "Crimson Bee",    Color = "Red",       Rarity = "Event" },
    { Name = "Digital Bee",    Color = "Colorless", Rarity = "Event" },
    { Name = "Festive Bee",    Color = "Red",       Rarity = "Event" },
    { Name = "Gummy Bee",      Color = "Colorless", Rarity = "Event" },
    { Name = "Photon Bee",     Color = "Colorless", Rarity = "Event" },
    { Name = "Puppy Bee",      Color = "Colorless", Rarity = "Event" },
    { Name = "Tabby Bee",      Color = "Colorless", Rarity = "Event" },
    { Name = "Vicious Bee",    Color = "Blue",      Rarity = "Event" },
    { Name = "Windy Bee",      Color = "Colorless", Rarity = "Event" },
}

-- ============================================================================
-- SABLE UI CORE
-- ============================================================================
local SableUI = {}
SableUI.__index = SableUI
SableUI.Themes = Themes

-- Shared widget factory: attaches full widget suite to any section, nested folder,
-- switch SubMenu, or modal body without duplicating code.
local function AttachWidgets(Window, tab, containerApi, bodyFrame, parentFolders, zBase)
    zBase = zBase or 3
    parentFolders = parentFolders or {}
    containerApi._ItemOrder = containerApi._ItemOrder or 0

    local function NextOrder()
        containerApi._ItemOrder += 1
        return containerApi._ItemOrder
    end

    local function RegisterSearch(labelText, element)
        if not tab then return end
        table.insert(Window.SearchIndex, {
            Tab = tab,
            Label = tostring(labelText or ""),
            Element = element,
            Folders = parentFolders,
        })
    end

    -- Shared dropdown popup helper (used by both section:AddDropdown and rowApi:AddDropdown)
    local function BuildDropdownCore(pill, selLbl, chev, cfg, getOptions, setOptions, multi, multiSet, getSelected, setSelected, callbacks, inlineHost, selIcon)
        local menu, isOpen = nil, false
        local closingMenu = nil
        local menuConns = {}
        local rowTween, menuTween, chevTween = nil, nil, nil
        local inline = inlineHost ~= nil

        local function ClearMenuConns()
            for _, c in ipairs(menuConns) do pcall(function() c:Disconnect() end) end
            table.clear(menuConns)
        end

        local function GetOptionIconInfo(opt)
            local icons = cfg.OptionIcons
            if icons == nil then icons = Window.OptionIcons end
            if type(icons) == "function" then return icons(opt) end
            if type(icons) == "table" then return icons[opt] end
            return nil
        end

        local function ApplyIconProps(img, info)
            if type(info) == "string" then
                img.Image = info
                img.ImageRectOffset = Vector2.zero
                img.ImageRectSize = Vector2.zero
            elseif type(info) == "table" then
                local image = info.Image or info[1]
                if not image then return false end
                img.Image = image
                img.ImageRectOffset = info.Offset or Vector2.zero
                img.ImageRectSize = info.Size or Vector2.zero
            else
                return false
            end
            return true
        end

        local function SyncPillIcon()
            if not selIcon then return end
            local opt = nil
            if multi then
                local count, only = 0, nil
                for _, o in ipairs(getOptions()) do
                    if multiSet[o] then count = count + 1 only = o end
                end
                if count == 1 then opt = only end
            else
                opt = getSelected()
            end
            local info = opt and GetOptionIconInfo(opt) or nil
            if info and ApplyIconProps(selIcon, info) then
                selIcon.Visible = true
            else
                selIcon.Visible = false
            end
        end
        SyncPillIcon()

        local function CancelMotionTweens()
            if rowTween then pcall(function() rowTween:Cancel() end) rowTween = nil end
            if menuTween then pcall(function() menuTween:Cancel() end) menuTween = nil end
        end

        local function RotateChev(deg)
            if not chev then return end
            if chevTween then pcall(function() chevTween:Cancel() end) end
            chevTween = Tween(chev, 0.28, { Rotation = deg }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        end

        local function FireCallbacks()
            local opts = getOptions()
            local val
            if multi then
                val = {}
                for _, opt in ipairs(opts) do
                    if multiSet[opt] then table.insert(val, opt) end
                end
            else
                val = getSelected()
            end
            for _, cb in ipairs(callbacks) do task.spawn(cb, val, multiSet) end
        end

        local function GetDisplayText()
            if not multi then return tostring(getSelected() or "None") end
            local list = {}
            for _, opt in ipairs(getOptions()) do
                if multiSet[opt] then table.insert(list, tostring(opt)) end
            end
            if #list == 0 then return "None" end
            if #list <= 2 then return table.concat(list, ", ") end
            return tostring(#list) .. " selected"
        end

        local function CloseMenu(instant)
            ClearMenuConns()
            if not isOpen and not menu and not closingMenu then return end
            isOpen = false
            RotateChev(0)
            local old = menu
            menu = nil
            CancelMotionTweens()
            if not old then return end
            if inline then
                local scale = math.max(Window.ScaleValue or 1, 0.5)
                local startRowH = inlineHost.AbsoluteSize.Y / scale
                local startMenuH = old.AbsoluteSize.Y / scale
                if instant or startMenuH <= 1 then
                    inlineHost.Size = UDim2.new(1, 0, 0, 30)
                    old:Destroy()
                    return
                end
                local menuW = old.AbsoluteSize.X / scale
                inlineHost.Size = UDim2.new(1, 0, 0, math.max(startRowH, 30))
                old.Size = UDim2.fromOffset(menuW, startMenuH)
                closingMenu = old
                rowTween = Tween(inlineHost, 0.26, { Size = UDim2.new(1, 0, 0, 30) }, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut)
                menuTween = Tween(old, 0.26, { Size = UDim2.fromOffset(menuW, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut)
                menuTween.Completed:Once(function()
                    if closingMenu == old then
                        closingMenu = nil
                        if old.Parent then old:Destroy() end
                    elseif old.Parent then
                        old:Destroy()
                    end
                end)
            else
                closingMenu = old
                Tween(old, 0.16, { Size = UDim2.fromOffset(old.Size.X.Offset, 0), BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
                task.delay(0.18, function()
                    if closingMenu == old then closingMenu = nil end
                    if old.Parent then old:Destroy() end
                end)
            end
        end

        local function MakeOptionRow(parent, opt, idx, zBaseIdx)
            local isSel = multi and (multiSet[opt] == true) or ((not multi) and opt == getSelected())
            local z = zBaseIdx or 6
            local optBtn = Create("TextButton", {
                LayoutOrder = idx, Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = Window.Theme.PillHover,
                BackgroundTransparency = isSel and 0 or 1, Text = "", AutoButtonColor = false,
                ZIndex = z, Parent = parent,
            }, { Corner(8) })
            Window._BindTheme(optBtn, "BackgroundColor3", "PillHover")

            local iconInfo = GetOptionIconInfo(opt)
            local hasIcon = false
            if iconInfo then
                local ic = Create("ImageLabel", {
                    Name = "OptIcon", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0),
                    Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1, BorderSizePixel = 0,
                    ScaleType = Enum.ScaleType.Fit, ZIndex = z + 1, Parent = optBtn,
                })
                hasIcon = ApplyIconProps(ic, iconInfo)
                if not hasIcon then ic:Destroy() end
            end
            local textX = hasIcon and 31 or 10
            local oLbl = Create("TextLabel", {
                Position = UDim2.fromOffset(textX, 0), Size = UDim2.new(1, -textX - 26, 1, 0),
                BackgroundTransparency = 1, Text = tostring(opt),
                FontFace = isSel and Fonts.SemiBold or Fonts.Medium, TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                TextColor3 = isSel and Window.Theme.TextPrimary or Window.Theme.TextSecondary,
                ZIndex = z + 1, Parent = optBtn,
            })
            local chk = CreateIcon("rbxassetid://10709790644", 13, Window.Theme.TextPrimary, z + 2)
            chk.AnchorPoint = Vector2.new(1, 0.5)
            chk.Position = UDim2.new(1, -8, 0.5, 0)
            chk.Visible = isSel
            chk.Parent = optBtn

            local hoverTween = nil
            table.insert(menuConns, optBtn.MouseEnter:Connect(function()
                if hoverTween then pcall(function() hoverTween:Cancel() end) end
                hoverTween = Tween(optBtn, 0.12, { BackgroundTransparency = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            end))
            table.insert(menuConns, optBtn.MouseLeave:Connect(function()
                local keep = multi and (multiSet[opt] == true) or ((not multi) and opt == getSelected())
                if not keep then
                    if hoverTween then pcall(function() hoverTween:Cancel() end) end
                    hoverTween = Tween(optBtn, 0.12, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                end
            end))
            table.insert(menuConns, optBtn.MouseButton1Click:Connect(function()
                if multi then
                    multiSet[opt] = not multiSet[opt] or nil
                    local on = multiSet[opt] == true
                    optBtn.BackgroundTransparency = on and 0 or 1
                    oLbl.TextColor3 = on and Window.Theme.TextPrimary or Window.Theme.TextSecondary
                    oLbl.FontFace = on and Fonts.SemiBold or Fonts.Medium
                    chk.Visible = on
                    selLbl.Text = GetDisplayText()
                    SyncPillIcon()
                    FireCallbacks()
                else
                    setSelected(opt)
                    selLbl.Text = GetDisplayText()
                    SyncPillIcon()
                    FireCallbacks()
                    Window:CloseDropdowns()
                end
            end))
            return optBtn
        end

        local function OpenMenu()
            Window:CloseDropdowns()
            CancelMotionTweens()
            if closingMenu then
                if closingMenu.Parent then closingMenu:Destroy() end
                closingMenu = nil
            end
            if menu then
                if menu.Parent then menu:Destroy() end
                menu = nil
            end
            isOpen = true
            RotateChev(180)
            local opts = getOptions()
            local n = math.max(#opts, 1)
            local listH = n * 28 + (n - 1) * 2
            local targetH = listH + 12

            if inline then
                local scale = math.max(Window.ScaleValue or 1, 0.5)
                local rowW = inlineHost.AbsoluteSize.X / scale
                local menuW = math.clamp(pill.AbsoluteSize.X / scale, 190, 240)
                menuW = math.min(menuW, math.max(rowW, 120))
                local maxH = 262
                local fullH = targetH
                local shownH = math.min(fullH, maxH)
                local m = Create("Frame", {
                    Name = "DropdownMenu", AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, 0, 0, 36), Size = UDim2.fromOffset(menuW, 0),
                    BackgroundColor3 = Window.Theme.CardBgElevated, BorderSizePixel = 0,
                    ClipsDescendants = true, Active = true, ZIndex = zBase + 4, Parent = inlineHost,
                }, { Corner(10), Stroke(Window.Theme.PillBorder, 1, 0.30), Padding(6, 6, 6, 6) })
                Window._BindTheme(m, "BackgroundColor3", "CardBgElevated")
                local ms = m:FindFirstChildOfClass("UIStroke")
                if ms then Window._BindTheme(ms, "Color", "PillBorder") end
                menu = m
                local list = Create("ScrollingFrame", {
                    Name = "OptionList", Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 1, -12),
                    BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = zBase + 5, Parent = m,
                    CanvasSize = UDim2.new(0, 0, 0, listH), AutomaticCanvasSize = Enum.AutomaticSize.None,
                    ScrollBarThickness = 3, ScrollBarImageColor3 = Window.Theme.PillBorder,
                    ScrollingDirection = Enum.ScrollingDirection.Y, ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
                    Active = true,
                }, { Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }) })
                for idx, opt in ipairs(opts) do
                    MakeOptionRow(list, opt, idx, zBase + 6)
                end
                inlineHost.Size = UDim2.new(1, 0, 0, 30)
                rowTween = Tween(inlineHost, 0.34, { Size = UDim2.new(1, 0, 0, 30 + 6 + shownH) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
                menuTween = Tween(m, 0.34, { Size = UDim2.fromOffset(menuW, shownH) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
                table.insert(menuConns, UserInputService.InputBegan:Connect(function(input)
                    if not isOpen then return end
                    local ut = input.UserInputType
                    if ut ~= Enum.UserInputType.MouseButton1 and ut ~= Enum.UserInputType.Touch then return end
                    local mouse = UserInputService:GetMouseLocation()
                    local function inside(g)
                        if not g or not g.Parent then return false end
                        local p, s = g.AbsolutePosition, g.AbsoluteSize
                        return mouse.X >= p.X and mouse.X <= p.X + s.X and mouse.Y >= p.Y and mouse.Y <= p.Y + s.Y
                    end
                    if not (inside(m) or inside(pill)) then CloseMenu() end
                end))
                table.insert(Window.OpenDropdowns, CloseMenu)
                return
            end

            -- Floating popup fallback (used by horizontal-row dropdowns)
            Window.DropdownCatcher.Visible = true
            local shellPos = Window.Shell.AbsolutePosition
            local shellSz  = Window.Shell.AbsoluteSize
            local pillPos  = pill.AbsolutePosition
            local pillSize = pill.AbsoluteSize
            local scale    = math.max(Window.ScaleValue, 0.5)
            local shellW   = shellSz.X / scale
            local shellH   = shellSz.Y / scale
            local relX     = (pillPos.X - shellPos.X) / scale
            local relY     = (pillPos.Y - shellPos.Y) / scale
            local pW       = pillSize.X / scale
            local pH       = pillSize.Y / scale
            local menuW    = math.max(pW, 172)
            local desiredH = math.min(targetH, 320)
            local spaceBelow = shellH - (relY + pH + 6) - 8
            local spaceAbove = relY - 6 - 8
            local openUp     = (spaceBelow < desiredH) and (spaceAbove > spaceBelow)
            local targetBoxH = math.min(desiredH, math.max(openUp and spaceAbove or spaceBelow, 76))
            local menuX      = math.clamp(relX + pW - menuW, 8, math.max(8, shellW - menuW - 8))
            local menuY      = openUp and (relY - 6) or (relY + pH + 6)
            local m = Create("Frame", {
                Name = "DropdownMenu",
                AnchorPoint = Vector2.new(0, openUp and 1 or 0),
                Position = UDim2.fromOffset(menuX, menuY),
                Size = UDim2.fromOffset(menuW, 0),
                BackgroundColor3 = Window.Theme.CardBgElevated,
                ClipsDescendants = true, Active = true, ZIndex = 96, Parent = Window.OverlayLayer,
            }, { Corner(13), Stroke(Window.Theme.PillBorder, 1, 0.25), Padding(6, 6, 6, 6) })
            Window._BindTheme(m, "BackgroundColor3", "CardBgElevated")
            menu = m
            local scroll = Create("ScrollingFrame", {
                Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
                ScrollBarThickness = 2, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0, 0, 0, 0),
                ZIndex = 97, Parent = m,
            }, { Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }) })
            for idx, opt in ipairs(opts) do
                MakeOptionRow(scroll, opt, idx, 98)
            end
            Tween(m, 0.22, { Size = UDim2.fromOffset(menuW, targetBoxH) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            table.insert(Window.OpenDropdowns, CloseMenu)
        end

        Window._Track(pill.MouseButton1Click:Connect(function()
            if isOpen then CloseMenu() else OpenMenu() end
        end))

        return {
            Set = function(_, val, silent)
                if multi then
                    table.clear(multiSet)
                    for k, v in pairs(val or {}) do
                        if type(k) == "number" then multiSet[v] = true elseif v then multiSet[k] = true end
                    end
                else
                    setSelected(val)
                end
                selLbl.Text = GetDisplayText()
                SyncPillIcon()
                if not silent then FireCallbacks() end
            end,
            Get = function()
                if not multi then return getSelected() end
                local list = {}
                for _, opt in ipairs(getOptions()) do
                    if multiSet[opt] then table.insert(list, opt) end
                end
                return list
            end,
            Refresh = function(_, newOpts, keepSelection)
                setOptions(newOpts or {})
                if not keepSelection then
                    table.clear(multiSet)
                    setSelected(getOptions()[1])
                end
                selLbl.Text = GetDisplayText()
                SyncPillIcon()
                Window:CloseDropdowns()
            end,
            OnChanged = function(_, fn) table.insert(callbacks, fn) end,
        }
    end

    -- 1) SWITCH / TOGGLE (supports both table cfg and positional: Name, Default, Callback)
    function containerApi:AddSwitch(cfg, pDefault, pCallback)
        if type(cfg) == "string" then
            cfg = { Name = cfg, Default = pDefault, Callback = pCallback }
        end
        cfg = cfg or {}
        local value = cfg.Default == true
        local callbacks = {}
        if cfg.Callback then table.insert(callbacks, cfg.Callback) end

        local wrapper = Create("Frame", {
            LayoutOrder = NextOrder(), Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = zBase, Parent = bodyFrame,
        }, { Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }) })
        RegisterSearch(cfg.Name, wrapper)

        local row = Create("TextButton", {
            LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 26),
            BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = zBase, Parent = wrapper,
        })
        Window:_AttachTooltip(row, cfg.Tooltip)

        local lbl = Create("TextLabel", {
            Size = UDim2.new(1, -76, 1, 0), BackgroundTransparency = 1,
            Text = cfg.Name or "Toggle", FontFace = Fonts.Medium, TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            TextColor3 = Window.Theme.TextPrimary, ZIndex = zBase, Parent = row,
        })
        Window._BindTheme(lbl, "TextColor3", "TextPrimary")

        local track = Create("Frame", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
            Size = UDim2.fromOffset(36, 22),
            BackgroundColor3 = value and Window.Theme.ToggleOn or Window.Theme.ToggleOff,
            BorderSizePixel = 0, ZIndex = zBase, Parent = row,
        }, { PillCorner() })
        local tStroke = Stroke(Window.Theme.PillBorder, 1, 0.45)
        tStroke.Parent = track
        Window._BindTheme(tStroke, "Color", "PillBorder")

        local knob = Create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = value and UDim2.new(0, 16, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
            Size = UDim2.fromOffset(17, 17),
            BackgroundColor3 = value and Window.Theme.ToggleKnobOn or Window.Theme.ToggleKnobOff,
            BorderSizePixel = 0, ZIndex = zBase + 1, Parent = track,
        }, { PillCorner() })

        local function SyncVisual(animated)
            local t = Window.Theme
            local tBg = value and t.ToggleOn or t.ToggleOff
            local kBg = value and t.ToggleKnobOn or t.ToggleKnobOff
            local kPos = value and UDim2.new(0, 16, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
            if animated then
                Tween(track, 0.22, { BackgroundColor3 = tBg })
                Tween(knob, 0.26, { Position = kPos, BackgroundColor3 = kBg }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            else
                track.BackgroundColor3 = tBg
                knob.BackgroundColor3 = kBg
                knob.Position = kPos
            end
        end

        Window._OnThemeChanged(function() SyncVisual(false) end)

        local function SetValue(newState, silent)
            if value == newState then return end
            value = newState
            SyncVisual(true)
            if not silent then
                for _, cb in ipairs(callbacks) do task.spawn(cb, value) end
            end
        end

        Window._Track(row.MouseButton1Down:Connect(function() Tween(knob, 0.1, { Size = UDim2.fromOffset(19, 17) }) end))
        Window._Track(row.MouseButton1Up:Connect(function() Tween(knob, 0.14, { Size = UDim2.fromOffset(17, 17) }) end))
        Window._Track(row.MouseButton1Click:Connect(function() SetValue(not value, false) end))

        local subDrawer = nil
        local subMenuApi = nil
        if cfg.ShowChevron and not cfg.SubMenu then
            local chevRight = CreateIcon("rbxassetid://10709791437", 12, Window.Theme.TextMuted, zBase + 1)
            chevRight.AnchorPoint = Vector2.new(1, 0.5)
            chevRight.Position = UDim2.new(1, -52, 0.5, 0)
            chevRight.Parent = row
            Window._OnThemeChanged(function() SetIconColor(chevRight, true, Window.Theme.TextMuted, false) end)
        end
        if cfg.SubMenu then
            local subOpen = BoolOpt(cfg.SubMenuOpen, false)
            local chevBtn = Create("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -50, 0.5, 0),
                Size = UDim2.fromOffset(22, 22), BackgroundTransparency = 1,
                Text = "", AutoButtonColor = false, ZIndex = zBase + 1, Parent = row,
            })
            local chev = CreateIcon("rbxassetid://10709791437", 13, Window.Theme.TextMuted, zBase + 2)
            chev.AnchorPoint = Vector2.new(0.5, 0.5)
            chev.Position = UDim2.fromScale(0.5, 0.5)
            chev.Rotation = subOpen and 90 or 0
            chev.Parent = chevBtn
            Window._OnThemeChanged(function() SetIconColor(chev, true, Window.Theme.TextMuted, false) end)
            subDrawer = Create("Frame", {
                LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = Window.Theme.InputBg, Visible = subOpen, ZIndex = zBase, Parent = wrapper,
            }, { Corner(10), Padding(10, 12, 10, 12), Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }) })
            Window._BindTheme(subDrawer, "BackgroundColor3", "InputBg")
            local subStroke = Stroke(Window.Theme.CardBorder, 1, 0.35)
            subStroke.Parent = subDrawer
            Window._BindTheme(subStroke, "Color", "CardBorder")

            subMenuApi = {
                Frame = subDrawer,
                SetOpen = function(_, st)
                    subOpen = st == true
                    subDrawer.Visible = subOpen
                    Tween(chev, 0.2, { Rotation = subOpen and 90 or 0 })
                end,
                GetOpen = function() return subOpen end,
            }
            local subFolders = { table.unpack(parentFolders) }
            table.insert(subFolders, {
                Card = wrapper,
                SetOpen = function(_, st) subMenuApi:SetOpen(st) end,
                GetOpen = function() return subOpen end,
                Title = cfg.Name or "",
            })
            AttachWidgets(Window, tab, subMenuApi, subDrawer, subFolders, zBase)

            Window._Track(chevBtn.MouseButton1Click:Connect(function()
                subMenuApi:SetOpen(not subOpen)
            end))
        end

        return {
            Set = function(_, v, silent) SetValue(v == true, silent) end,
            Get = function() return value end,
            OnChanged = function(_, fn) table.insert(callbacks, fn) end,
            SubContainer = subDrawer,
            SubMenu = subMenuApi,
        }
    end
    containerApi.AddToggle = containerApi.AddSwitch

    -- 2) SLIDER (supports table cfg or positional: Name, Min, Max, Default, Callback)
    function containerApi:AddSlider(cfg, pMin, pMax, pDefault, pCallback)
        if type(cfg) == "string" then
            cfg = { Name = cfg, Min = pMin, Max = pMax, Default = pDefault, Callback = pCallback }
        end
        cfg = cfg or {}
        local minVal = cfg.Min or 0
        local maxVal = cfg.Max or 100
        local step   = cfg.Step or 1
        local suffix = cfg.Suffix or ""
        local value  = math.clamp(cfg.Default or minVal, minVal, maxVal)
        local callbacks = {}
        if cfg.Callback then table.insert(callbacks, cfg.Callback) end

        local container = Create("Frame", {
            LayoutOrder = NextOrder(), Size = UDim2.new(1, 0, 0, 42),
            BackgroundTransparency = 1, ZIndex = zBase, Parent = bodyFrame,
        })
        RegisterSearch(cfg.Name, container)
        Window:_AttachTooltip(container, cfg.Tooltip)

        local lbl = Create("TextLabel", {
            Position = UDim2.fromOffset(0, 4),
            Size = UDim2.new(0.7, 0, 0, 20), BackgroundTransparency = 1,
            Text = cfg.Name or "Slider", FontFace = Fonts.Medium, TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            TextColor3 = Window.Theme.TextPrimary, ZIndex = zBase, Parent = container,
        })
        Window._BindTheme(lbl, "TextColor3", "TextPrimary")

        local function FormatVal(v)
            if step < 1 then
                return string.format("%.2f", v):gsub("0+$", ""):gsub("%.$", "") .. suffix
            end
            return tostring(math.floor(v + 0.5)) .. suffix
        end

        local valLbl = Create("TextLabel", {
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(0.7, 0, 0, 4),
            Size = UDim2.new(0.3, 0, 0, 20), BackgroundTransparency = 1,
            Text = FormatVal(value), FontFace = Fonts.Medium, TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = Window.Theme.TextMuted,
            ZIndex = zBase, Parent = container,
        })
        Window._BindTheme(valLbl, "TextColor3", "TextMuted")

        local hitArea = Create("TextButton", {
            Position = UDim2.fromOffset(0, 24), Size = UDim2.new(1, 0, 0, 24),
            BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = zBase, Parent = container,
        })
        local track = Create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5),
            Size = UDim2.new(1, 0, 0, 4), BackgroundColor3 = Window.Theme.SliderTrack,
            BorderSizePixel = 0, ZIndex = zBase, Parent = hitArea,
        }, { PillCorner() })
        Window._BindTheme(track, "BackgroundColor3", "SliderTrack")

        local pct = (value - minVal) / math.max(maxVal - minVal, 0.0001)
        local fill = Create("Frame", {
            Size = UDim2.new(pct, 0, 1, 0), BackgroundColor3 = Window.Theme.SliderFill,
            BorderSizePixel = 0, ZIndex = zBase + 1, Parent = track,
        }, { PillCorner() })
        Window._BindTheme(fill, "BackgroundColor3", "SliderFill")

        local knob = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(pct, 0, 0.5, 0),
            Size = UDim2.fromOffset(14, 14), BackgroundColor3 = Window.Theme.SliderKnob,
            BorderSizePixel = 0, ZIndex = zBase + 2, Parent = track,
        }, { PillCorner() })
        Window._BindTheme(knob, "BackgroundColor3", "SliderKnob")

        local visualPct = pct
        local fillTween, knobTween = nil, nil
        local function StopPosTweens()
            if fillTween then pcall(function() fillTween:Cancel() end) fillTween = nil end
            if knobTween then pcall(function() knobTween:Cancel() end) knobTween = nil end
        end
        local function SnapVal(newVal)
            local snapped = math.floor((newVal - minVal) / step + 0.5) * step + minVal
            return math.clamp(snapped, minVal, maxVal)
        end
        local function PctOf(v)
            return (v - minVal) / math.max(maxVal - minVal, 0.0001)
        end
        local function ApplyVisual(p)
            visualPct = p
            fill.Size = UDim2.new(p, 0, 1, 0)
            knob.Position = UDim2.new(p, 0, 0.5, 0)
        end
        local function FireChange()
            for _, cb in ipairs(callbacks) do task.spawn(cb, value) end
        end
        local function SetValue(newVal, silent, animated)
            StopPosTweens()
            value = SnapVal(newVal)
            local p = PctOf(value)
            valLbl.Text = FormatVal(value)
            if animated then
                visualPct = p
                fillTween = Tween(fill, 0.16, { Size = UDim2.new(p, 0, 1, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
                knobTween = Tween(knob, 0.16, { Position = UDim2.new(p, 0, 0.5, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            else
                ApplyVisual(p)
            end
            if not silent then FireChange() end
        end

        MakeSliderDraggable(Window, hitArea, track, knob, Vector2.new(14, 14), function(rel, dt)
            StopPosTweens()
            if dt and dt > 0 then
                visualPct = visualPct + (rel - visualPct) * (1 - math.exp(-dt * 42))
            else
                visualPct = rel
            end
            visualPct = math.clamp(visualPct, 0, 1)
            ApplyVisual(visualPct)
            local newVal = SnapVal(minVal + (maxVal - minVal) * visualPct)
            if newVal ~= value then
                value = newVal
                valLbl.Text = FormatVal(value)
                FireChange()
            end
        end, function()
            local p = PctOf(value)
            visualPct = p
            fillTween = Tween(fill, 0.12, { Size = UDim2.new(p, 0, 1, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            knobTween = Tween(knob, 0.12, { Position = UDim2.new(p, 0, 0.5, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        end)

        return {
            Set = function(_, v, silent) SetValue(v, silent, true) end,
            Get = function() return value end,
            SetMinMax = function(_, mn, mx) minVal = mn maxVal = mx SetValue(value, true, false) end,
            OnChanged = function(_, fn) table.insert(callbacks, fn) end,
        }
    end

    -- 3) DROPDOWN (supports table cfg or positional: Name, Options, Default, Callback)
    function containerApi:AddDropdown(cfg, pOptions, pDefault, pCallback)
        if type(cfg) == "string" then
            cfg = { Name = cfg, Options = pOptions, Default = pDefault, Callback = pCallback }
        end
        cfg = cfg or {}
        local options   = cfg.Options or {}
        local multi     = cfg.Multi == true
        local callbacks = {}
        if cfg.Callback then table.insert(callbacks, cfg.Callback) end

        local selected = nil
        local multiSet = {}
        if multi then
            for k, v in pairs(cfg.Default or {}) do
                if type(k) == "number" then multiSet[v] = true elseif v then multiSet[k] = true end
            end
        else
            selected = cfg.Default or options[1]
        end

        local row = Create("Frame", {
            LayoutOrder = NextOrder(), Size = UDim2.new(1, 0, 0, 30),
            BackgroundTransparency = 1, ZIndex = zBase, Parent = bodyFrame,
        })
        RegisterSearch(cfg.Name, row)
        Window:_AttachTooltip(row, cfg.Tooltip)

        local rowHead = Create("Frame", {
            Name = "Head", Size = UDim2.new(1, 0, 0, 30),
            BackgroundTransparency = 1, ZIndex = zBase, Parent = row,
        })

        local lbl = Create("TextLabel", {
            Size = UDim2.new(0.46, 0, 1, 0), BackgroundTransparency = 1,
            Text = cfg.Name or "Dropdown", FontFace = Fonts.Medium, TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            TextColor3 = Window.Theme.TextPrimary, ZIndex = zBase, Parent = rowHead,
        })
        Window._BindTheme(lbl, "TextColor3", "TextPrimary")

        local pill = Create("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
            Size = UDim2.new(0, 0, 0, 28), AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = Window.Theme.PillBg, Text = "", AutoButtonColor = false,
            ClipsDescendants = true, ZIndex = zBase, Parent = rowHead,
        }, {
            PillCorner(), Padding(0, 11, 0, 13),
            Create("UISizeConstraint", { MaxSize = Vector2.new(210, 28) }),
            Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 6) }),
        })
        Window._BindTheme(pill, "BackgroundColor3", "PillBg")
        local pStroke = Stroke(Window.Theme.PillBorder, 1, 0.35)
        pStroke.Parent = pill
        Window._BindTheme(pStroke, "Color", "PillBorder")

        local function InitDisplay()
            if not multi then return tostring(selected or "None") end
            local list = {}
            for _, opt in ipairs(options) do
                if multiSet[opt] then table.insert(list, tostring(opt)) end
            end
            if #list == 0 then return "None" end
            if #list <= 2 then return table.concat(list, ", ") end
            return tostring(#list) .. " selected"
        end

        local selIcon = Create("ImageLabel", {
            LayoutOrder = 0, Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1,
            BorderSizePixel = 0, ScaleType = Enum.ScaleType.Fit, Visible = false,
            ZIndex = zBase + 1, Parent = pill,
        })

        local selLbl = Create("TextLabel", {
            LayoutOrder = 1,
            Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1, Text = InitDisplay(),
            TextTruncate = Enum.TextTruncate.AtEnd,
            FontFace = Fonts.Medium, TextSize = 12, TextColor3 = Window.Theme.TextPrimary,
            ZIndex = zBase + 1, Parent = pill,
        }, { Create("UISizeConstraint", { MaxSize = Vector2.new(164, 28) }) })
        Window._BindTheme(selLbl, "TextColor3", "TextPrimary")

        local chev = CreateIcon("rbxassetid://10709790948", 12, Window.Theme.TextMuted, zBase + 1)
        chev.LayoutOrder = 2
        chev.Parent = pill
        Window._OnThemeChanged(function() SetIconColor(chev, true, Window.Theme.TextMuted, false) end)

        return BuildDropdownCore(
            pill, selLbl, chev, cfg,
            function() return options end,
            function(o) options = o end,
            multi, multiSet,
            function() return selected end,
            function(s) selected = s end,
            callbacks,
            row, selIcon
        )
    end

    -- 4) BUTTON (supports table cfg or positional: Name, Callback)
    function containerApi:AddButton(cfg, pCallback)
        if type(cfg) == "string" then
            cfg = { Name = cfg, Callback = pCallback }
        end
        cfg = cfg or {}
        local style = cfg.Style or "Secondary"
        local bgKey = "PillBg"
        local fgKey = "TextPrimary"
        if style == "Primary" then bgKey = "PrimaryBtnBg" fgKey = "PrimaryBtnText"
        elseif style == "Danger" then bgKey = "DangerBg" end

        local bg = Window.Theme[bgKey]
        local fg = (style == "Danger") and Color3.fromRGB(255, 255, 255) or Window.Theme[fgKey]

        local btn = Create("TextButton", {
            LayoutOrder = NextOrder(),
            Size = UDim2.new(1, 0, 0, style == "Compact" and 28 or 33),
            BackgroundColor3 = bg, Text = "", AutoButtonColor = false, ZIndex = zBase, Parent = bodyFrame,
        }, { PillCorner() })
        RegisterSearch(cfg.Name or cfg.Text, btn)
        Window:_AttachTooltip(btn, cfg.Tooltip)

        local lbl, ico, isImg = PopulateButtonContent(btn, cfg.Icon, cfg.Name or cfg.Text or "Button", fg, 12, zBase + 1)
        Window._BindTheme(btn, "BackgroundColor3", bgKey)
        if style ~= "Danger" then
            Window._BindTheme(lbl, "TextColor3", fgKey)
            if ico then Window._OnThemeChanged(function() SetIconColor(ico, isImg, Window.Theme[fgKey], false) end) end
        end
        if style == "Secondary" or style == "Compact" then
            local st = Stroke(Window.Theme.PillBorder, 1, 0.35)
            st.Parent = btn
            Window._BindTheme(st, "Color", "PillBorder")
        end

        Window._Track(btn.MouseButton1Click:Connect(function()
            if cfg.Callback then task.spawn(cfg.Callback) end
        end))

        return {
            Button = btn,
            SetText = function(_, txt) lbl.Text = tostring(txt) end,
            Fire = function() if cfg.Callback then task.spawn(cfg.Callback) end end,
        }
    end

    -- 5) TEXTBOX / INPUT (with ClipsDescendants = true for long Webhook URLs)
    function containerApi:AddTextBox(cfg, pDefault, pCallback)
        if type(cfg) == "string" then
            cfg = { Name = cfg, Default = pDefault, Callback = pCallback }
        end
        cfg = cfg or {}
        local callbacks = {}
        if cfg.Callback then table.insert(callbacks, cfg.Callback) end

        local row = Create("Frame", {
            LayoutOrder = NextOrder(), Size = UDim2.new(1, 0, 0, 30),
            BackgroundTransparency = 1, ZIndex = zBase, Parent = bodyFrame,
        })
        RegisterSearch(cfg.Name, row)
        Window:_AttachTooltip(row, cfg.Tooltip)

        local lbl = Create("TextLabel", {
            Size = UDim2.new(0.46, 0, 1, 0), BackgroundTransparency = 1,
            Text = cfg.Name or "Input", FontFace = Fonts.Medium, TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            TextColor3 = Window.Theme.TextPrimary, ZIndex = zBase, Parent = row,
        })
        Window._BindTheme(lbl, "TextColor3", "TextPrimary")

        local boxWrap = Create("Frame", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
            Size = UDim2.new(0.52, 0, 0, 28), BackgroundColor3 = Window.Theme.InputBg,
            ClipsDescendants = true, ZIndex = zBase, Parent = row,
        }, { PillCorner() })
        Window._BindTheme(boxWrap, "BackgroundColor3", "InputBg")
        local bStroke = Stroke(Window.Theme.InputBorder, 1, 0.35)
        bStroke.Parent = boxWrap
        Window._BindTheme(bStroke, "Color", "InputBorder")

        local box = Create("TextBox", {
            Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0),
            BackgroundTransparency = 1, Text = tostring(cfg.Default or ""),
            PlaceholderText = cfg.Placeholder or "Enter...",
            PlaceholderColor3 = Window.Theme.TextMuted, TextColor3 = Window.Theme.TextPrimary,
            FontFace = Fonts.Regular, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
            ClipsDescendants = true, ClearTextOnFocus = cfg.ClearOnFocus == true,
            ZIndex = zBase + 1, Parent = boxWrap,
        })
        Window._BindTheme(box, "TextColor3", "TextPrimary")
        Window._BindTheme(box, "PlaceholderColor3", "TextMuted")

        Window._Track(box.FocusLost:Connect(function(enterPressed)
            local txt = box.Text
            if cfg.Numeric then
                txt = txt:gsub("[^%d%.%-]", "")
                box.Text = txt
            end
            for _, cb in ipairs(callbacks) do task.spawn(cb, txt, enterPressed) end
        end))

        return {
            Get = function() return box.Text end,
            Set = function(_, txt, silent)
                box.Text = tostring(txt)
                if not silent then
                    for _, cb in ipairs(callbacks) do task.spawn(cb, box.Text, false) end
                end
            end,
            OnChanged = function(_, fn) table.insert(callbacks, fn) end,
        }
    end
    containerApi.AddInput = containerApi.AddTextBox

    -- 6) LABEL (Live :SetText(), :SetColor(), :ResetColor())
    function containerApi:AddLabel(cfg)
        if type(cfg) == "string" then cfg = { Text = cfg } end
        cfg = cfg or {}
        local customColor = cfg.Color
        local lbl = Create("TextLabel", {
            LayoutOrder = NextOrder(),
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1, Text = tostring(cfg.Text or ""),
            TextWrapped = true, FontFace = Fonts.Medium, TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = customColor or Window.Theme.TextSecondary,
            ZIndex = zBase, Parent = bodyFrame,
        })
        Window._OnThemeChanged(function(t)
            if not customColor and lbl and lbl.Parent then
                lbl.TextColor3 = t.TextSecondary
            end
        end)
        RegisterSearch(cfg.Text, lbl)
        Window:_AttachTooltip(lbl, cfg.Tooltip)
        return {
            Label = lbl,
            SetText = function(_, txt) lbl.Text = tostring(txt) end,
            Set = function(_, txt) lbl.Text = tostring(txt) end,
            Get = function() return lbl.Text end,
            SetColor = function(_, c3)
                customColor = c3
                lbl.TextColor3 = c3
            end,
            ResetColor = function()
                customColor = nil
                lbl.TextColor3 = Window.Theme.TextSecondary
            end,
        }
    end

    -- 7) HORIZONTAL ALIGNMENT / ROW (Button, TextBox, Label, Switch, Dropdown, Slider — all themed & searchable)
    function containerApi:AddHorizontalAlignment()
        local rowH = 32
        local rowFrame = Create("Frame", {
            LayoutOrder = NextOrder(), Size = UDim2.new(1, 0, 0, rowH),
            BackgroundTransparency = 1, ZIndex = zBase, Parent = bodyFrame,
        })
        local layout = Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 8),
            Parent = rowFrame,
        })

        local items = {}
        local function Reflow()
            local n = math.max(#items, 1)
            local gap = 8 * (n - 1)
            rowFrame.Size = UDim2.new(1, 0, 0, rowH)
            for _, entry in ipairs(items) do
                entry.Obj.Size = UDim2.new(1 / n, -gap / n, 0, entry.Height or 30)
            end
        end

        local rowApi = { Frame = rowFrame, Layout = layout }

        function rowApi:AddButton(bCfg, pCallback)
            if type(bCfg) == "string" then bCfg = { Name = bCfg, Callback = pCallback } end
            bCfg = bCfg or {}
            local style = bCfg.Style or "Secondary"
            local bgKey = style == "Primary" and "PrimaryBtnBg" or (style == "Danger" and "DangerBg" or "PillBg")
            local fgKey = style == "Primary" and "PrimaryBtnText" or "TextPrimary"
            local bg = Window.Theme[bgKey]
            local fg = (style == "Danger") and Color3.fromRGB(255, 255, 255) or Window.Theme[fgKey]

            local b = Create("TextButton", {
                Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = bg,
                Text = "", AutoButtonColor = false, ZIndex = zBase, Parent = rowFrame,
            }, { PillCorner() })
            local lbl, ico, isImg = PopulateButtonContent(b, bCfg.Icon, bCfg.Name or bCfg.Text or "Button", fg, 12, zBase + 1)
            Window._BindTheme(b, "BackgroundColor3", bgKey)
            if style ~= "Danger" then
                Window._BindTheme(lbl, "TextColor3", fgKey)
                if ico then Window._OnThemeChanged(function() SetIconColor(ico, isImg, Window.Theme[fgKey], false) end) end
            end
            if style ~= "Primary" and style ~= "Danger" then
                local st = Stroke(Window.Theme.PillBorder, 1, 0.35)
                st.Parent = b
                Window._BindTheme(st, "Color", "PillBorder")
            end
            RegisterSearch(bCfg.Name or bCfg.Text, rowFrame)
            Window:_AttachTooltip(b, bCfg.Tooltip)
            Window._Track(b.MouseButton1Click:Connect(function()
                if bCfg.Callback then task.spawn(bCfg.Callback) end
            end))
            table.insert(items, { Obj = b, Height = 30 })
            Reflow()
            return { Button = b, SetText = function(_, t) lbl.Text = tostring(t) end }
        end

        function rowApi:AddTextBox(tCfg, pDefault, pCallback)
            if type(tCfg) == "string" then tCfg = { Placeholder = tCfg, Default = pDefault, Callback = pCallback } end
            tCfg = tCfg or {}
            local wrap = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = Window.Theme.InputBg,
                ClipsDescendants = true, ZIndex = zBase, Parent = rowFrame,
            }, { PillCorner() })
            Window._BindTheme(wrap, "BackgroundColor3", "InputBg")
            local st = Stroke(Window.Theme.InputBorder, 1, 0.35)
            st.Parent = wrap
            Window._BindTheme(st, "Color", "InputBorder")

            local box = Create("TextBox", {
                Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0),
                BackgroundTransparency = 1, Text = tostring(tCfg.Default or ""),
                PlaceholderText = tCfg.Placeholder or tCfg.Name or "Enter...",
                PlaceholderColor3 = Window.Theme.TextMuted, TextColor3 = Window.Theme.TextPrimary,
                FontFace = Fonts.Regular, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
                ClipsDescendants = true, ClearTextOnFocus = tCfg.ClearOnFocus == true,
                ZIndex = zBase + 1, Parent = wrap,
            })
            Window._BindTheme(box, "TextColor3", "TextPrimary")
            Window._BindTheme(box, "PlaceholderColor3", "TextMuted")
            RegisterSearch(tCfg.Name or tCfg.Placeholder, rowFrame)
            Window:_AttachTooltip(wrap, tCfg.Tooltip)

            Window._Track(box.FocusLost:Connect(function(ep)
                local txt = box.Text
                if tCfg.Numeric then
                    txt = txt:gsub("[^%d%.%-]", "")
                    box.Text = txt
                end
                if tCfg.Callback then task.spawn(tCfg.Callback, txt, ep) end
            end))
            table.insert(items, { Obj = wrap, Height = 30 })
            Reflow()
            return {
                Get = function() return box.Text end,
                Set = function(_, v) box.Text = tostring(v) end,
            }
        end
        rowApi.AddInput = rowApi.AddTextBox

        function rowApi:AddLabel(lCfg)
            if type(lCfg) == "string" then lCfg = { Text = lCfg } end
            lCfg = lCfg or {}
            local customColor = lCfg.Color
            local l = Create("TextLabel", {
                Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1,
                Text = tostring(lCfg.Text or ""), FontFace = Fonts.Medium, TextSize = 12,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextColor3 = customColor or Window.Theme.TextSecondary,
                ZIndex = zBase, Parent = rowFrame,
            })
            Window._OnThemeChanged(function(t)
                if not customColor and l and l.Parent then l.TextColor3 = t.TextSecondary end
            end)
            RegisterSearch(lCfg.Text, rowFrame)
            Window:_AttachTooltip(l, lCfg.Tooltip)
            table.insert(items, { Obj = l, Height = 30 })
            Reflow()
            return {
                Label = l,
                SetText = function(_, t) l.Text = tostring(t) end,
                Get = function() return l.Text end,
                SetColor = function(_, c3) customColor = c3 l.TextColor3 = c3 end,
            }
        end

        function rowApi:AddSwitch(swCfg, pDefault, pCallback)
            if type(swCfg) == "string" then swCfg = { Name = swCfg, Default = pDefault, Callback = pCallback } end
            swCfg = swCfg or {}
            local val = swCfg.Default == true
            local b = Create("TextButton", {
                Size = UDim2.new(1, 0, 0, 30),
                BackgroundColor3 = val and Window.Theme.ToggleOn or Window.Theme.PillBg,
                Text = swCfg.Name or "Switch", FontFace = Fonts.SemiBold, TextSize = 12,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextColor3 = val and Window.Theme.ToggleKnobOn or Window.Theme.TextSecondary,
                AutoButtonColor = false, ZIndex = zBase, Parent = rowFrame,
            }, { PillCorner() })
            local st = Stroke(Window.Theme.PillBorder, 1, 0.35)
            st.Parent = b
            Window._BindTheme(st, "Color", "PillBorder")

            local function SyncRowSwitch(animated)
                local bg = val and Window.Theme.ToggleOn or Window.Theme.PillBg
                local fg = val and Window.Theme.ToggleKnobOn or Window.Theme.TextSecondary
                if animated then
                    Tween(b, 0.16, { BackgroundColor3 = bg, TextColor3 = fg })
                else
                    b.BackgroundColor3 = bg
                    b.TextColor3 = fg
                end
            end
            Window._OnThemeChanged(function() SyncRowSwitch(false) end)

            local function SetV(v, silent)
                val = v == true
                SyncRowSwitch(true)
                if not silent and swCfg.Callback then task.spawn(swCfg.Callback, val) end
            end
            RegisterSearch(swCfg.Name, rowFrame)
            Window:_AttachTooltip(b, swCfg.Tooltip)
            Window._Track(b.MouseButton1Click:Connect(function() SetV(not val, false) end))
            table.insert(items, { Obj = b, Height = 30 })
            Reflow()
            return { Set = function(_, v, s) SetV(v, s) end, Get = function() return val end }
        end
        rowApi.AddToggle = rowApi.AddSwitch

        function rowApi:AddDropdown(dCfg, pOptions, pDefault, pCallback)
            if type(dCfg) == "string" then
                dCfg = { Name = dCfg, Options = pOptions, Default = pDefault, Callback = pCallback }
            end
            dCfg = dCfg or {}
            local options   = dCfg.Options or {}
            local multi     = dCfg.Multi == true
            local callbacks = {}
            if dCfg.Callback then table.insert(callbacks, dCfg.Callback) end
            local selected = nil
            local multiSet = {}
            if multi then
                for k, v in pairs(dCfg.Default or {}) do
                    if type(k) == "number" then multiSet[v] = true elseif v then multiSet[k] = true end
                end
            else
                selected = dCfg.Default or options[1]
            end

            local pill = Create("TextButton", {
                Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = Window.Theme.PillBg,
                Text = "", AutoButtonColor = false, ClipsDescendants = true, ZIndex = zBase, Parent = rowFrame,
            }, { PillCorner(), Padding(0, 10, 0, 12) })
            Window._BindTheme(pill, "BackgroundColor3", "PillBg")
            local st = Stroke(Window.Theme.PillBorder, 1, 0.35)
            st.Parent = pill
            Window._BindTheme(st, "Color", "PillBorder")

            local initTxt = multi and "None" or tostring(selected or dCfg.Name or "Select")
            if multi then
                local list = {}
                for _, o in ipairs(options) do if multiSet[o] then table.insert(list, tostring(o)) end end
                if #list == 1 or #list == 2 then initTxt = table.concat(list, ", ")
                elseif #list > 2 then initTxt = tostring(#list) .. " selected" end
            end

            local selLbl = Create("TextLabel", {
                Size = UDim2.new(1, -18, 1, 0), BackgroundTransparency = 1,
                Text = initTxt, FontFace = Fonts.Medium, TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                TextColor3 = Window.Theme.TextPrimary, ZIndex = zBase + 1, Parent = pill,
            })
            Window._BindTheme(selLbl, "TextColor3", "TextPrimary")

            local chev = CreateIcon("rbxassetid://10709790948", 12, Window.Theme.TextMuted, zBase + 1)
            chev.AnchorPoint = Vector2.new(1, 0.5)
            chev.Position = UDim2.new(1, 0, 0.5, 0)
            chev.Parent = pill
            Window._OnThemeChanged(function() SetIconColor(chev, true, Window.Theme.TextMuted, false) end)

            RegisterSearch(dCfg.Name, rowFrame)
            Window:_AttachTooltip(pill, dCfg.Tooltip)
            table.insert(items, { Obj = pill, Height = 30 })
            Reflow()

            return BuildDropdownCore(
                pill, selLbl, chev, dCfg,
                function() return options end,
                function(o) options = o end,
                multi, multiSet,
                function() return selected end,
                function(s) selected = s end,
                callbacks,
                nil, nil
            )
        end

        function rowApi:AddSlider(sCfg, pMin, pMax, pDefault, pCallback)
            if type(sCfg) == "string" then
                sCfg = { Name = sCfg, Min = pMin, Max = pMax, Default = pDefault, Callback = pCallback }
            end
            sCfg = sCfg or {}
            rowH = math.max(rowH, 42)
            local minVal = sCfg.Min or 0
            local maxVal = sCfg.Max or 100
            local step   = sCfg.Step or 1
            local suffix = sCfg.Suffix or ""
            local value  = math.clamp(sCfg.Default or minVal, minVal, maxVal)
            local callbacks = {}
            if sCfg.Callback then table.insert(callbacks, sCfg.Callback) end

            local box = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, ZIndex = zBase, Parent = rowFrame,
            })
            RegisterSearch(sCfg.Name, rowFrame)
            Window:_AttachTooltip(box, sCfg.Tooltip)

            local lbl = Create("TextLabel", {
                Size = UDim2.new(0.65, 0, 0, 16), BackgroundTransparency = 1,
                Text = sCfg.Name or "Slider", FontFace = Fonts.Medium, TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                TextColor3 = Window.Theme.TextPrimary, ZIndex = zBase, Parent = box,
            })
            Window._BindTheme(lbl, "TextColor3", "TextPrimary")

            local function FormatVal(v)
                if step < 1 then
                    return string.format("%.2f", v):gsub("0+$", ""):gsub("%.$", "") .. suffix
                end
                return tostring(math.floor(v + 0.5)) .. suffix
            end

            local valLbl = Create("TextLabel", {
                AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0),
                Size = UDim2.new(0.35, 0, 0, 16), BackgroundTransparency = 1,
                Text = FormatVal(value), FontFace = Fonts.Medium, TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = Window.Theme.TextMuted,
                ZIndex = zBase, Parent = box,
            })
            Window._BindTheme(valLbl, "TextColor3", "TextMuted")

            local hitArea = Create("TextButton", {
                Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 20),
                BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = zBase, Parent = box,
            })
            local track = Create("Frame", {
                AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(1, 0, 0, 4), BackgroundColor3 = Window.Theme.SliderTrack,
                BorderSizePixel = 0, ZIndex = zBase, Parent = hitArea,
            }, { PillCorner() })
            Window._BindTheme(track, "BackgroundColor3", "SliderTrack")

            local pct = (value - minVal) / math.max(maxVal - minVal, 0.0001)
            local fill = Create("Frame", {
                Size = UDim2.new(pct, 0, 1, 0), BackgroundColor3 = Window.Theme.SliderFill,
                BorderSizePixel = 0, ZIndex = zBase + 1, Parent = track,
            }, { PillCorner() })
            Window._BindTheme(fill, "BackgroundColor3", "SliderFill")

            local knob = Create("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(pct, 0, 0.5, 0),
                Size = UDim2.fromOffset(12, 12), BackgroundColor3 = Window.Theme.SliderKnob,
                BorderSizePixel = 0, ZIndex = zBase + 2, Parent = track,
            }, { PillCorner() })
            Window._BindTheme(knob, "BackgroundColor3", "SliderKnob")

            local visualPct = pct
            local fillTween, knobTween = nil, nil
            local function StopPosTweens()
                if fillTween then pcall(function() fillTween:Cancel() end) fillTween = nil end
                if knobTween then pcall(function() knobTween:Cancel() end) knobTween = nil end
            end
            local function SnapVal(newVal)
                local snapped = math.floor((newVal - minVal) / step + 0.5) * step + minVal
                return math.clamp(snapped, minVal, maxVal)
            end
            local function PctOf(v)
                return (v - minVal) / math.max(maxVal - minVal, 0.0001)
            end
            local function ApplyVisual(p)
                visualPct = p
                fill.Size = UDim2.new(p, 0, 1, 0)
                knob.Position = UDim2.new(p, 0, 0.5, 0)
            end
            local function FireChange()
                for _, cb in ipairs(callbacks) do task.spawn(cb, value) end
            end
            local function SetValue(newVal, silent)
                StopPosTweens()
                value = SnapVal(newVal)
                local p = PctOf(value)
                valLbl.Text = FormatVal(value)
                ApplyVisual(p)
                if not silent then FireChange() end
            end
            MakeSliderDraggable(Window, hitArea, track, knob, Vector2.new(12, 12), function(rel, dt)
                StopPosTweens()
                if dt and dt > 0 then
                    visualPct = visualPct + (rel - visualPct) * (1 - math.exp(-dt * 42))
                else
                    visualPct = rel
                end
                visualPct = math.clamp(visualPct, 0, 1)
                ApplyVisual(visualPct)
                local newVal = SnapVal(minVal + (maxVal - minVal) * visualPct)
                if newVal ~= value then
                    value = newVal
                    valLbl.Text = FormatVal(value)
                    FireChange()
                end
            end, function()
                local p = PctOf(value)
                visualPct = p
                fillTween = Tween(fill, 0.12, { Size = UDim2.new(p, 0, 1, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
                knobTween = Tween(knob, 0.12, { Position = UDim2.new(p, 0, 0.5, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            end)

            table.insert(items, { Obj = box, Height = 40 })
            Reflow()
            return {
                Set = function(_, v, silent) SetValue(v, silent) end,
                Get = function() return value end,
                SetMinMax = function(_, mn, mx) minVal = mn maxVal = mx SetValue(value, true) end,
                OnChanged = function(_, fn) table.insert(callbacks, fn) end,
            }
        end

        return rowApi
    end
    containerApi.AddRow = containerApi.AddHorizontalAlignment

    -- 8) KEYBIND PICKER (sets Window._ListeningKeybind to avoid colliding with ToggleKey)
    function containerApi:AddKeybind(cfg, pDefault, pCallback)
        if type(cfg) == "string" then
            cfg = { Name = cfg, Default = pDefault, Callback = pCallback }
        end
        cfg = cfg or {}
        local key = cfg.Default or Enum.KeyCode.RightShift
        local listening = false

        local row = Create("Frame", {
            LayoutOrder = NextOrder(), Size = UDim2.new(1, 0, 0, 28),
            BackgroundTransparency = 1, ZIndex = zBase, Parent = bodyFrame,
        })
        RegisterSearch(cfg.Name, row)
        Window:_AttachTooltip(row, cfg.Tooltip)

        local lbl = Create("TextLabel", {
            Size = UDim2.new(0.6, 0, 1, 0), BackgroundTransparency = 1,
            Text = cfg.Name or "Keybind", FontFace = Fonts.Medium, TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            TextColor3 = Window.Theme.TextPrimary, ZIndex = zBase, Parent = row,
        })
        Window._BindTheme(lbl, "TextColor3", "TextPrimary")

        local badge = Create("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
            Size = UDim2.new(0, 0, 0, 25), AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = Window.Theme.PillBg, Text = key and key.Name or "None",
            FontFace = Fonts.Medium, TextSize = 11, TextColor3 = Window.Theme.TextSecondary,
            AutoButtonColor = false, ZIndex = zBase, Parent = row,
        }, { PillCorner(), Padding(0, 11, 0, 11) })
        Window._BindTheme(badge, "BackgroundColor3", "PillBg")
        Window._BindTheme(badge, "TextColor3", "TextSecondary")
        local kbStroke = Stroke(Window.Theme.PillBorder, 1, 0.35)
        kbStroke.Parent = badge
        Window._BindTheme(kbStroke, "Color", "PillBorder")

        Window._Track(badge.MouseButton1Click:Connect(function()
            listening = true
            Window._ListeningKeybind = true
            badge.Text = "..."
        end))

        Window._Track(UserInputService.InputBegan:Connect(function(input, gp)
            if listening and input.UserInputType == Enum.UserInputType.Keyboard then
                listening = false
                if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
                    key = nil
                    badge.Text = "None"
                else
                    key = input.KeyCode
                    badge.Text = key.Name
                end
                task.defer(function() Window._ListeningKeybind = false end)
                if cfg.ChangedCallback then task.spawn(cfg.ChangedCallback, key) end
            elseif not gp and not Window._ListeningKeybind and key and input.KeyCode == key then
                if cfg.Callback then task.spawn(cfg.Callback) end
            end
        end))

        return {
            Get = function() return key end,
            Set = function(_, k) key = k badge.Text = k and k.Name or "None" end,
        }
    end

    -- 9) NESTED FOLDER / SUB-SECTION (allows AddFolder inside AddFolder / AddSection)
    function containerApi:AddFolder(subCfg, pDefaultOpen)
        if type(subCfg) == "string" then
            subCfg = { Title = subCfg, DefaultOpen = pDefaultOpen }
        end
        subCfg = subCfg or {}
        local collapsible = BoolOpt(subCfg.Collapsible, true)
        local isOpen = BoolOpt(subCfg.DefaultOpen, true)

        local subCard = Create("Frame", {
            Name = "NestedFolder_" .. (subCfg.Title or "Folder"),
            LayoutOrder = NextOrder(),
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Window.Theme.InputBg, BorderSizePixel = 0,
            ZIndex = zBase, Parent = bodyFrame,
        }, {
            Corner(12), Padding(11, 13, 11, 13),
            Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 9) }),
        })
        Window._BindTheme(subCard, "BackgroundColor3", "InputBg")
        local subStroke = Stroke(Window.Theme.CardBorder, 1, 0.25)
        subStroke.Parent = subCard
        Window._BindTheme(subStroke, "Color", "CardBorder")

        local subWrap = Create("Frame", {
            Name = "BodyWrap", LayoutOrder = 2,
            Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1,
            ClipsDescendants = true, ZIndex = zBase, Parent = subCard,
        })
        local subBody = Create("Frame", {
            Name = "Body", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1, ZIndex = zBase, Parent = subWrap,
        }, { Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 9) }) })

        local collapse = nil
        local chev = nil
        if subCfg.Title and subCfg.Title ~= "" then
            local headBtn = Create("TextButton", {
                LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 20),
                BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = zBase, Parent = subCard,
            })
            local header = Create("TextLabel", {
                Size = UDim2.new(1, -22, 1, 0), BackgroundTransparency = 1,
                Text = subCfg.Title, FontFace = Fonts.SemiBold, TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Window.Theme.TextPrimary,
                ZIndex = zBase, Parent = headBtn,
            })
            Window._BindTheme(header, "TextColor3", "TextPrimary")
            if collapsible then
                chev = CreateIcon("rbxassetid://10709791437", 13, Window.Theme.TextMuted, zBase + 1)
                chev.AnchorPoint = Vector2.new(1, 0.5)
                chev.Position = UDim2.new(1, 0, 0.5, 0)
                chev.Rotation = isOpen and 90 or 0
                chev.Parent = headBtn
                Window._OnThemeChanged(function() SetIconColor(chev, true, Window.Theme.TextMuted, false) end)
                Window._Track(headBtn.MouseButton1Click:Connect(function()
                    isOpen = collapse.Toggle(true)
                end))
            end
        end
        collapse = SetupCollapsible(subWrap, subBody, chev, isOpen)

        if tab and tab._SubTabs and subCfg.SubTab then
            if not tab._SubTabCards[subCfg.SubTab] then tab._SubTabCards[subCfg.SubTab] = {} end
            subCard.Visible = subCfg.SubTab == tab._ActiveSubTab
        end
        local subApi = {
            Window = Window, Tab = tab, Card = subCard, Body = subBody, Title = subCfg.Title or "",
            SubTab = subCfg.SubTab, _SearchMatch = true,
            SetOpen = function(_, st, instant)
                isOpen = st == true
                collapse.SetOpen(isOpen, not instant)
            end,
            GetOpen = function() return collapse.IsOpen() end,
        }
        if tab then table.insert(Window.AllSections, subApi) end
        local nextFolders = { table.unpack(parentFolders) }
        table.insert(nextFolders, subApi)
        AttachWidgets(Window, tab, subApi, subBody, nextFolders, zBase)
        return subApi
    end
    containerApi.AddSection = containerApi.AddFolder

    -- 10) DIVIDER
    function containerApi:AddDivider()
        local line = Create("Frame", {
            LayoutOrder = NextOrder(), Size = UDim2.new(1, 0, 0, 1),
            BackgroundColor3 = Window.Theme.Divider, BorderSizePixel = 0, ZIndex = zBase, Parent = bodyFrame,
        })
        Window._BindTheme(line, "BackgroundColor3", "Divider")
        return line
    end
end

function SableUI.CreateWindow(config)
    config = config or {}
    local title      = config.Title or "sable"
    local version    = config.Version or "v1.1.1"
    local logoIcon   = config.Logo
    local themeName  = Themes[config.Theme] and config.Theme or "Dark"
    local toggleKey  = config.ToggleKey or Enum.KeyCode.RightShift
    local startSize  = config.Size or Vector2.new(960, 608)
    local minSize    = config.MinSize or Vector2.new(620, 410)
    local maxSize    = config.MaxSize or Vector2.new(1280, 820)
    local sidebarW   = config.SidebarWidth or 192
    local showMobile = config.MobileButton
    if showMobile == nil then
        showMobile = UserInputService.TouchEnabled
    end

    local Window = setmetatable({}, SableUI)
    Window.Title             = title
    Window.ThemeName         = themeName
    Window.Theme             = Themes[themeName]
    Window.ToggleKey         = toggleKey
    Window.Connections       = {}
    Window.ThemeBindings     = {}
    Window.ThemeCallbacks    = {}
    Window.Tabs              = {}
    Window.AllSections       = {}
    Window.SearchIndex       = {}
    Window.OptionIcons       = {}
    Window.ActiveTab         = nil
    Window.Visible           = true
    Window.SidebarCollapsed  = false
    Window.SidebarWidth      = sidebarW
    Window.ScaleValue        = 1
    Window.OpenDropdowns     = {}
    Window.StatusWidgets     = {}
    Window.Destroyed         = false
    Window._ListeningKeybind = false
    Window._SavedFolderOpen  = nil

    local function Track(conn)
        table.insert(Window.Connections, conn)
        return conn
    end

    local function BindTheme(obj, prop, key, transform)
        table.insert(Window.ThemeBindings, {
            Object = obj,
            Prop = prop,
            Key = key,
            Transform = transform,
        })
        local val = Window.Theme[key]
        if transform then
            val = transform(val, Window.Theme)
        end
        obj[prop] = val
    end

    local function OnThemeChanged(fn)
        table.insert(Window.ThemeCallbacks, fn)
    end

    Window._Track = Track
    Window._BindTheme = BindTheme
    Window._OnThemeChanged = OnThemeChanged

    local parentGui = GetGuiParent()
    local envOk, envTbl = pcall(function() return getgenv and getgenv() end)
    local activeKey = "__SableUIActive_" .. title
    if envOk and type(envTbl) == "table" then
        local oldWin = envTbl[activeKey]
        if type(oldWin) == "table" and type(oldWin.Destroy) == "function" then
            pcall(function() oldWin:Destroy() end)
        end
        envTbl[activeKey] = Window
    end
    local existing = parentGui:FindFirstChild("SableUI_" .. title)
    if existing then existing:Destroy() end

    local ScreenGui = Create("ScreenGui", {
        Name = "SableUI_" .. title,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        Parent = parentGui,
    })
    Window.ScreenGui = ScreenGui

    -- ========================================================================
    -- HOVER TOOLTIP LAYER (viewport-clamped & auto-cleared)
    -- ========================================================================
    local TooltipFrame = Create("Frame", {
        Name = "Tooltip",
        Size = UDim2.new(0, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = Window.Theme.CardBgElevated,
        BackgroundTransparency = 0.06,
        Visible = false,
        ZIndex = 120,
        Parent = ScreenGui,
    }, { Corner(9), Padding(6, 10, 6, 10) })
    Window._TooltipFrame = TooltipFrame
    BindTheme(TooltipFrame, "BackgroundColor3", "CardBgElevated")
    local ttStroke = Stroke(Window.Theme.ShellBorder, 1, 0.35)
    ttStroke.Parent = TooltipFrame
    BindTheme(ttStroke, "Color", "ShellBorder")

    local TooltipLabel = Create("TextLabel", {
        Size = UDim2.new(0, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundTransparency = 1,
        Text = "",
        TextWrapped = true,
        FontFace = Fonts.Medium,
        TextSize = 11,
        TextColor3 = Window.Theme.TextPrimary,
        ZIndex = 121,
        Parent = TooltipFrame,
    }, { Create("UISizeConstraint", { MaxSize = Vector2.new(260, 120) }) })
    BindTheme(TooltipLabel, "TextColor3", "TextPrimary")

    function Window:_HideTooltip()
        TooltipFrame.Visible = false
    end

    function Window:_AttachTooltip(guiObj, text)
        if not text or text == "" then return end
        Track(guiObj.MouseEnter:Connect(function()
            if not Window.Visible then return end
            TooltipLabel.Text = text
            TooltipFrame.Visible = true
        end))
        Track(guiObj.MouseLeave:Connect(function()
            TooltipFrame.Visible = false
        end))
    end

    -- ========================================================================
    -- ROOT WINDOW CONTAINER
    -- ========================================================================
    local Root = Create("Frame", {
        Name = "WindowRoot",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(startSize.X, startSize.Y),
        BackgroundTransparency = 1,
        Parent = ScreenGui,
    })
    Window.Root = Root

    local UIScale = Create("UIScale", { Scale = 0.94, Parent = Root })
    Window.UIScale = UIScale

    local Shell = Create("Frame", {
        Name = "Shell",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = Root,
    }, { Corner(16) })
    Window.Shell = Shell

    local ShellGrad = Create("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new(Window.Theme.ShellTop, Window.Theme.ShellBottom),
        Parent = Shell,
    })
    BindTheme(ShellGrad, "Color", "ShellTop", function(_, t)
        return ColorSequence.new(t.ShellTop, t.ShellBottom)
    end)

    local ShellStroke = Stroke(Window.Theme.ShellBorder, 1, 0.58)
    ShellStroke.Parent = Shell
    BindTheme(ShellStroke, "Color", "ShellBorder")

    -- ========================================================================
    -- LEFT FROSTED SIDEBAR
    -- ========================================================================
    local Sidebar = Create("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, sidebarW, 1, 0),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Parent = Shell,
    })
    Window.Sidebar = Sidebar

    local BrandHeader = Create("Frame", {
        Name = "BrandHeader",
        Size = UDim2.new(1, 0, 0, 52),
        BackgroundTransparency = 1,
        Parent = Sidebar,
    })

    if logoIcon then
        local customLogo, isImg = CreateIcon(logoIcon, 22, Window.Theme.TextPrimary, 3)
        customLogo.Position = UDim2.fromOffset(14, 15)
        customLogo.Parent = BrandHeader
        OnThemeChanged(function() SetIconColor(customLogo, isImg, Window.Theme.TextPrimary, false) end)
    else
        local LogoMob = VectorKit.DrawMobius3D(30, 20, {
            Segments = 40,
            RibbonWidth = 0.85,
            RibbonThickness = 0.08,
            Color = Window.Theme.TextPrimary,
            Ambient = Color3.fromRGB(175, 180, 192),
            CamPos = Vector3.new(0, 0.15, 4.6),
            FOV = 34,
            ZIndex = 4,
        })
        LogoMob.AnchorPoint = Vector2.new(0, 0.5)
        LogoMob.Position = UDim2.new(0, 12, 0.5, 0)
        LogoMob.Parent = BrandHeader
        if LogoMob:IsA("ImageLabel") then OnThemeChanged(function() LogoMob.ImageColor3 = Window.Theme.TextPrimary end) end
    end

    local BrandTitle = Create("TextLabel", {
        Name = "Title",
        Position = UDim2.fromOffset(46, 0),
        Size = UDim2.new(1, -52, 1, 0),
        BackgroundTransparency = 1,
        Text = title,
        FontFace = Fonts.SemiBold,
        TextSize = 20,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = Window.Theme.TextPrimary,
        Parent = BrandHeader,
    })
    BindTheme(BrandTitle, "TextColor3", "TextPrimary")

    -- Full-Pill Search Bar
    local SearchWrap = Create("Frame", {
        Name = "SearchWrap",
        Position = UDim2.fromOffset(8, 54),
        Size = UDim2.new(1, -16, 0, 30),
        BackgroundColor3 = Window.Theme.InputBg,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = Sidebar,
    }, { PillCorner() })
    BindTheme(SearchWrap, "BackgroundColor3", "InputBg")

    local SearchStroke = Stroke(Window.Theme.InputBorder, 1, 0.35)
    SearchStroke.Parent = SearchWrap
    BindTheme(SearchStroke, "Color", "InputBorder")

    local searchIconInput = config.SearchIcon or "rbxassetid://10734943674"
    local SearchIcon, searchIsImg = CreateIcon(searchIconInput, 13, Window.Theme.TextSecondary, 3)
    SearchIcon.AnchorPoint = Vector2.new(0, 0.5)
    SearchIcon.Position = UDim2.new(0, 12, 0.5, 0)
    SearchIcon.Parent = SearchWrap
    OnThemeChanged(function() SetIconColor(SearchIcon, searchIsImg, Window.Theme.TextSecondary, false) end)

    local SearchBox = Create("TextBox", {
        Name = "SearchBox",
        Position = UDim2.fromOffset(37, 0),
        Size = UDim2.new(1, -84, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
        PlaceholderText = "Search",
        PlaceholderColor3 = Window.Theme.TextSecondary,
        TextColor3 = Window.Theme.TextPrimary,
        FontFace = Fonts.Medium,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClipsDescendants = true,
        ClearTextOnFocus = false,
        Parent = SearchWrap,
    })
    BindTheme(SearchBox, "TextColor3", "TextPrimary")
    BindTheme(SearchBox, "PlaceholderColor3", "TextSecondary")
    Window.SearchBox = SearchBox

    local KeyBadge = Create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -5, 0.5, 0),
        Size = UDim2.fromOffset(38, 20),
        BackgroundColor3 = Window.Theme.PillHover,
        BorderSizePixel = 0,
        Parent = SearchWrap,
    }, { Corner(7) })
    BindTheme(KeyBadge, "BackgroundColor3", "PillHover")
    local KeyBadgeStroke = Stroke(Window.Theme.PillBorder, 1, 0.35)
    KeyBadgeStroke.Parent = KeyBadge
    BindTheme(KeyBadgeStroke, "Color", "PillBorder")

    local KeyBadgeText = Create("TextLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "Ctrl F",
        FontFace = Fonts.Medium,
        TextSize = 11,
        TextColor3 = Window.Theme.TextSecondary,
        Parent = KeyBadge,
    })
    BindTheme(KeyBadgeText, "TextColor3", "TextSecondary")

    Track(SearchBox.Focused:Connect(function() Tween(SearchStroke, 0.16, { Transparency = 0.05 }) end))
    Track(SearchBox.FocusLost:Connect(function() Tween(SearchStroke, 0.16, { Transparency = 0.35 }) end))

    local NavScroll = Create("ScrollingFrame", {
        Name = "NavScroll",
        Position = UDim2.fromOffset(0, 87),
        Size = UDim2.new(1, 0, 1, -131),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = Window.Theme.TextMuted,
        ScrollBarImageTransparency = 0.65,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Parent = Sidebar,
    })
    Window.NavScroll = NavScroll

    local ActivePill = Create("Frame", {
        Name = "ActivePill",
        Position = UDim2.fromOffset(8, 4),
        Size = UDim2.new(1, -16, 0, 30),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 1,
        Parent = NavScroll,
    }, { PillCorner() })
    Window.ActivePill = ActivePill

    local ActivePillGrad = Create("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new(Window.Theme.TabActiveTop, Window.Theme.TabActiveBottom),
        Parent = ActivePill,
    })
    BindTheme(ActivePillGrad, "Color", "TabActiveTop", function(_, t)
        return ColorSequence.new(t.TabActiveTop, t.TabActiveBottom)
    end)

    local ActivePillStroke = Stroke(Window.Theme.TabActiveBorder, 1, 0.56)
    ActivePillStroke.Parent = ActivePill
    BindTheme(ActivePillStroke, "Color", "TabActiveBorder")

    local NavList = Create("Frame", {
        Name = "NavList",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        ZIndex = 2,
        Parent = NavScroll,
    }, {
        Padding(4, 8, 8, 8),
        Create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 1),
        }),
    })
    Window.NavList = NavList
    Window._NavOrder = 0

    -- Smart Search: filters tabs & widgets, auto-expands matching collapsed folders,
    -- hides empty sections, and restores folder states when cleared.
    Track(SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        local q = string.lower(SearchBox.Text)
        if q == "" then
            for _, tab in ipairs(Window.Tabs) do tab.Button.Visible = true end
            for _, item in ipairs(Window.SearchIndex) do
                if item.Element and item.Element.Parent then item.Element.Visible = true end
            end
            for _, sec in ipairs(Window.AllSections) do
                sec._SearchMatch = true
                if sec.Card and sec.Card.Parent then
                    local subOk = (not sec.Tab._SubTabs) or sec.SubTab == nil or sec.SubTab == sec.Tab._ActiveSubTab
                    sec.Card.Visible = subOk
                end
                if Window._SavedFolderOpen and Window._SavedFolderOpen[sec] ~= nil then
                    sec:SetOpen(Window._SavedFolderOpen[sec], true)
                end
            end
            Window._SavedFolderOpen = nil
        else
            if not Window._SavedFolderOpen then
                Window._SavedFolderOpen = {}
                for _, sec in ipairs(Window.AllSections) do
                    Window._SavedFolderOpen[sec] = sec:GetOpen()
                end
            end

            local matchedTabs = {}
            local matchedSections = {}
            local visibleElements = {}

            for _, item in ipairs(Window.SearchIndex) do
                local hit = string.find(string.lower(item.Label), q, 1, true) ~= nil
                if hit then
                    visibleElements[item.Element] = true
                    matchedTabs[item.Tab] = true
                    for _, f in ipairs(item.Folders or {}) do
                        matchedSections[f] = true
                    end
                end
            end

            for _, sec in ipairs(Window.AllSections) do
                if sec.Title and sec.Title ~= "" and string.find(string.lower(sec.Title), q, 1, true) then
                    matchedSections[sec] = true
                    if sec.Tab then matchedTabs[sec.Tab] = true end
                end
            end

            for _, item in ipairs(Window.SearchIndex) do
                local tabHit = string.find(string.lower(item.Tab.Name), q, 1, true) ~= nil
                local show = tabHit or (visibleElements[item.Element] == true)
                if not show then
                    for _, f in ipairs(item.Folders or {}) do
                        if f.Title and f.Title ~= "" and string.find(string.lower(f.Title), q, 1, true) then
                            show = true
                            break
                        end
                    end
                end
                if item.Element and item.Element.Parent then item.Element.Visible = show end
            end

            for _, sec in ipairs(Window.AllSections) do
                local tabHit = sec.Tab and (string.find(string.lower(sec.Tab.Name), q, 1, true) ~= nil)
                local hasMatch = tabHit or (matchedSections[sec] == true)
                sec._SearchMatch = hasMatch
                if sec.Card and sec.Card.Parent then
                    local subOk = (not sec.Tab._SubTabs) or sec.SubTab == nil or sec.SubTab == sec.Tab._ActiveSubTab
                    sec.Card.Visible = hasMatch and subOk
                end
                if matchedSections[sec] and not sec:GetOpen() then
                    sec:SetOpen(true, true)
                end
            end

            for _, tab in ipairs(Window.Tabs) do
                local tabHit = string.find(string.lower(tab.Name), q, 1, true) ~= nil
                tab.Button.Visible = tabHit or (matchedTabs[tab] == true)
            end
        end

        if Window.ActivePill then
            Window.ActivePill.Visible = Window.ActiveTab ~= nil and Window.ActiveTab.Button.Visible == true
        end
        if Window.ActiveTab and Window.ActiveTab.Button.Visible then
            task.defer(function()
                Window:_MoveActivePill(Window.ActiveTab.Button, true)
            end)
        end
    end))

    -- Sidebar Footer
    local SidebarFooter = Create("Frame", {
        Name = "Footer",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 0, 1, -6),
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundTransparency = 1,
        Parent = Sidebar,
    })

    local VersionLabel = Create("TextLabel", {
        Name = "VersionLabel",
        Position = UDim2.fromOffset(20, 0),
        Size = UDim2.new(0.5, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = version,
        FontFace = Fonts.Medium,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = Window.Theme.SidebarMuted,
        Parent = SidebarFooter,
    })
    BindTheme(VersionLabel, "TextColor3", "SidebarMuted")

    local function MakeFooterIconBtn(vecName, xOffset, tooltip, onClick)
        local btn = Create("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, xOffset, 0.5, 0),
            Size = UDim2.fromOffset(26, 26),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            Parent = SidebarFooter,
        }, { Corner(7) })
        local ic, icIsImg = CreateIcon(vecName, 15, Window.Theme.SidebarMuted, 4)
        ic.AnchorPoint = Vector2.new(0.5, 0.5)
        ic.Position = UDim2.fromScale(0.5, 0.5)
        ic.Parent = btn
        OnThemeChanged(function() SetIconColor(ic, icIsImg, Window.Theme.SidebarMuted, false) end)
        Window:_AttachTooltip(btn, tooltip)

        Track(btn.MouseEnter:Connect(function()
            Tween(btn, 0.14, { BackgroundTransparency = 0.91 })
            SetIconColor(ic, icIsImg, Window.Theme.TextPrimary, true)
        end))
        Track(btn.MouseLeave:Connect(function()
            Tween(btn, 0.14, { BackgroundTransparency = 1 })
            SetIconColor(ic, icIsImg, Window.Theme.SidebarMuted, true)
        end))
        Track(btn.MouseButton1Click:Connect(onClick))
        return btn
    end

    -- ========================================================================
    -- RIGHT OLED CONTENT CANVAS & OVERLAY LAYER
    -- ========================================================================
    local Canvas = Create("Frame", {
        Name = "ContentCanvas",
        Position = UDim2.new(0, sidebarW, 0, 7),
        Size = UDim2.new(1, -(sidebarW + 7), 1, -14),
        BackgroundColor3 = Window.Theme.CanvasBg,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = Shell,
    }, { Corner(13) })
    Window.Canvas = Canvas
    BindTheme(Canvas, "BackgroundColor3", "CanvasBg")

    local CanvasStroke = Stroke(Window.Theme.CanvasBorder, 1, 0.15)
    CanvasStroke.Parent = Canvas
    BindTheme(CanvasStroke, "Color", "CanvasBorder")

    -- Layered decorative backdrop: diagonal gradient + soft corner glows + masked dot matrix (top-left fade)
    local Backdrop = Create("Frame", {
        Name = "Backdrop", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        ClipsDescendants = true, ZIndex = 0, Parent = Canvas,
    })
    Window.Backdrop = Backdrop
    local BgBase = Create("Frame", {
        Name = "Gradient", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0, ZIndex = 0, Parent = Backdrop,
    })
    local BgGrad = Create("UIGradient", {
        Rotation = 45, Color = ColorSequence.new(Window.Theme.CanvasTop, Window.Theme.CanvasBottom), Parent = BgBase,
    })
    BindTheme(BgGrad, "Color", "CanvasTop", function(_, t)
        return ColorSequence.new(t.CanvasTop, t.CanvasBottom)
    end)

    local glowAsset = GetEmbeddedAsset("phoros_bgglow_v1.png", GlowB64)
    local glowA, glowB = nil, nil
    if glowAsset then
        glowA = Create("ImageLabel", {
            Name = "GlowA", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.04, 0, -0.08, 0),
            Size = UDim2.fromOffset(560, 560), BackgroundTransparency = 1, BorderSizePixel = 0,
            Image = glowAsset, ImageColor3 = Window.Theme.GlowA, ImageTransparency = Window.Theme.GlowTransparency,
            ScaleType = Enum.ScaleType.Fit, ZIndex = 0, Parent = Backdrop,
        })
        glowB = Create("ImageLabel", {
            Name = "GlowB", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.98, 0, 1.04, 0),
            Size = UDim2.fromOffset(470, 470), BackgroundTransparency = 1, BorderSizePixel = 0,
            Image = glowAsset, ImageColor3 = Window.Theme.GlowB, ImageTransparency = Window.Theme.GlowTransparency,
            ScaleType = Enum.ScaleType.Fit, ZIndex = 0, Parent = Backdrop,
        })
        BindTheme(glowA, "ImageColor3", "GlowA")
        BindTheme(glowA, "ImageTransparency", "GlowTransparency")
        BindTheme(glowB, "ImageColor3", "GlowB")
        BindTheme(glowB, "ImageTransparency", "GlowTransparency")
        Track(RunService.RenderStepped:Connect(function()
            if not Window.Visible or not Backdrop.Parent then return end
            local t = os.clock()
            glowA.Position = UDim2.new(0.04 + math.sin(t * 0.17) * 0.012, 0, -0.08 + math.cos(t * 0.13) * 0.02, 0)
            glowB.Position = UDim2.new(0.98 + math.cos(t * 0.14) * 0.01, 0, 1.04 + math.sin(t * 0.19) * 0.018, 0)
        end))
    end

    local dotAsset = GetEmbeddedAsset("phoros_bgdot_v2.png", DotGridB64)
    if dotAsset then
        local function DotMaskSeq(base)
            return NumberSequence.new({
                NumberSequenceKeypoint.new(0, base),
                NumberSequenceKeypoint.new(0.28, math.min(1, base + 0.05)),
                NumberSequenceKeypoint.new(0.48, math.min(1, base + 0.48)),
                NumberSequenceKeypoint.new(0.64, 1),
                NumberSequenceKeypoint.new(1, 1),
            })
        end
        local dots = Create("ImageLabel", {
            Name = "Dots", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
            Image = dotAsset, ImageColor3 = Window.Theme.DotColor, ImageTransparency = 0,
            ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(20, 20),
            ResampleMode = Enum.ResamplerMode.Default, ZIndex = 1, Parent = Backdrop, Visible = false,
        })
        local dotGrad = Create("UIGradient", {
            Rotation = 45, Transparency = DotMaskSeq(Window.Theme.DotTransparency), Parent = dots,
        })
        BindTheme(dots, "ImageColor3", "DotColor")
        OnThemeChanged(function(t)
            dotGrad.Transparency = DotMaskSeq(t.DotTransparency)
        end)
        Window.BackdropDots = dots
        function Window:_SetBackdropDots(enabled)
            if self.BackdropDots then self.BackdropDots.Visible = enabled == true end
        end
    end

    local OverlayLayer = Create("Frame", {
        Name = "OverlayLayer",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        ZIndex = 60,
        Parent = Shell,
    })
    Window.OverlayLayer = OverlayLayer

    -- Click-catcher behind open dropdowns so clicking anywhere outside closes them
    local DropdownCatcher = Create("TextButton", {
        Name = "DropdownCatcher",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        Visible = false,
        ZIndex = 95,
        Parent = OverlayLayer,
    })
    Window.DropdownCatcher = DropdownCatcher
    Track(DropdownCatcher.MouseButton1Click:Connect(function()
        Window:CloseDropdowns()
    end))

    MakeFooterIconBtn("rbxassetid://10734954301", -36, "Collapse Sidebar", function() Window:ToggleSidebar() end)
    MakeFooterIconBtn("rbxassetid://10723346871", -8, "Hide Menu (" .. Window.ToggleKey.Name .. ")", function() Window:SetVisible(false) end)

    -- ========================================================================
    -- FLOATING MOBILE / QUICK REOPEN BUTTON (Draggable)
    -- ========================================================================
    local MobileBtn = Create("TextButton", {
        Name = "MobileToggle",
        Position = UDim2.new(0, 18, 0.5, -22),
        Size = UDim2.fromOffset(44, 44),
        BackgroundColor3 = Window.Theme.ShellTop,
        BackgroundTransparency = 0.08,
        Text = "",
        AutoButtonColor = false,
        Visible = showMobile,
        ZIndex = 95,
        Parent = ScreenGui,
    }, { PillCorner() })
    Window.MobileButton = MobileBtn
    BindTheme(MobileBtn, "BackgroundColor3", "ShellTop")
    local mobStroke = Stroke(Window.Theme.ShellBorder, 1, 0.35)
    mobStroke.Parent = MobileBtn
    BindTheme(mobStroke, "Color", "ShellBorder")

    if logoIcon then
        local mIco, isImg = CreateIcon(logoIcon, 22, Window.Theme.TextPrimary, 96)
        mIco.AnchorPoint = Vector2.new(0.5, 0.5)
        mIco.Position = UDim2.fromScale(0.5, 0.5)
        mIco.Parent = MobileBtn
        OnThemeChanged(function() SetIconColor(mIco, isImg, Window.Theme.TextPrimary, false) end)
    else
        local mobMob = VectorKit.DrawMobius3D(32, 22, {
            Segments = 36,
            RibbonWidth = 0.85,
            RibbonThickness = 0.08,
            Color = Window.Theme.TextPrimary,
            Ambient = Color3.fromRGB(175, 180, 192),
            CamPos = Vector3.new(0, 0.15, 4.6),
            FOV = 34,
            ZIndex = 96,
        })
        mobMob.AnchorPoint = Vector2.new(0.5, 0.5)
        mobMob.Position = UDim2.fromScale(0.5, 0.5)
        mobMob.Parent = MobileBtn
        if mobMob:IsA("ImageLabel") then OnThemeChanged(function() mobMob.ImageColor3 = Window.Theme.TextPrimary end) end
    end

    local mobDragging, mobMoved = false, false
    local mobStartMouse, mobStartPos = Vector2.zero, UDim2.new()
    Track(MobileBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            mobDragging = true
            mobMoved = false
            mobStartMouse = UserInputService:GetMouseLocation()
            mobStartPos = MobileBtn.Position
        end
    end))
    Track(UserInputService.InputChanged:Connect(function(input)
        if mobDragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = UserInputService:GetMouseLocation() - mobStartMouse
            if delta.Magnitude > 6 then
                mobMoved = true
                MobileBtn.Position = UDim2.new(
                    mobStartPos.X.Scale, mobStartPos.X.Offset + delta.X,
                    mobStartPos.Y.Scale, mobStartPos.Y.Offset + delta.Y
                )
            end
        end
    end))
    Track(UserInputService.InputEnded:Connect(function(input)
        if mobDragging and (input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch) then
            mobDragging = false
            if not mobMoved then Window:SetVisible(not Window.Visible) end
        end
    end))

    -- ========================================================================
    -- BOTTOM-RIGHT RESIZE GRIP ('//')
    -- ========================================================================
    local ResizeGrip = Create("TextButton", {
        Name = "ResizeGrip",
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -3, 1, -3),
        Size = UDim2.fromOffset(22, 22),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 45,
        Parent = Shell,
    })
    for i = 0, 1 do
        local slash = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(12 + i * 4, 12 + i * 4),
            Size = UDim2.fromOffset(10 - i * 4, 1.5),
            Rotation = -45,
            BackgroundColor3 = Window.Theme.TextMuted,
            BackgroundTransparency = 0.35,
            BorderSizePixel = 0,
            Parent = ResizeGrip,
        }, { PillCorner() })
        BindTheme(slash, "BackgroundColor3", "TextMuted")
    end

    -- ========================================================================
    -- SILKY INERTIAL DRAG, RESIZE & VIEWPORT-CLAMPED TOOLTIP TRACKING
    -- ========================================================================
    local dragging, dragOffset, targetPos = false, Vector2.zero, nil
    local resizing, resizeStartMouse, resizeStartSize, targetSize = false, Vector2.zero, startSize, startSize

    local function BeginDrag(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            Window:CloseDropdowns()
            dragging = true
            local mousePos = UserInputService:GetMouseLocation()
            local absPos = Root.AbsolutePosition + (Root.AbsoluteSize * 0.5)
            dragOffset = absPos - mousePos
            targetPos = absPos
            Root.Position = UDim2.fromOffset(absPos.X, absPos.Y)
        end
    end

    Track(BrandHeader.InputBegan:Connect(BeginDrag))
    Track(SidebarFooter.InputBegan:Connect(BeginDrag))
    Track(Shell.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            local mouse = UserInputService:GetMouseLocation()
            if mouse.Y - Shell.AbsolutePosition.Y <= 22 then BeginDrag(input) end
        end
    end))

    Track(ResizeGrip.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            Window:CloseDropdowns()
            resizing = true
            resizeStartMouse = UserInputService:GetMouseLocation()
            resizeStartSize = Vector2.new(Root.Size.X.Offset, Root.Size.Y.Offset)
            targetSize = resizeStartSize
        end
    end))

    Track(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
            resizing = false
        end
    end))

    Track(RunService.RenderStepped:Connect(function(dt)
        local alpha = 1 - math.exp(-18 * dt)
        local mouse = UserInputService:GetMouseLocation()

        if TooltipFrame.Visible then
            if not Window.Visible then
                TooltipFrame.Visible = false
            else
                local vp = ScreenGui.AbsoluteSize
                local ttSz = TooltipFrame.AbsoluteSize
                local tx = mouse.X + 14
                local ty = mouse.Y + 14
                if vp.X > 0 and tx + ttSz.X > vp.X - 8 then
                    tx = math.max(8, mouse.X - ttSz.X - 12)
                end
                if vp.Y > 0 and ty + ttSz.Y > vp.Y - 8 then
                    ty = math.max(8, mouse.Y - ttSz.Y - 12)
                end
                TooltipFrame.Position = UDim2.fromOffset(tx, ty)
            end
        end

        if dragging and targetPos then
            targetPos = mouse + dragOffset
            local curX = Root.Position.X.Offset
            local curY = Root.Position.Y.Offset
            Root.Position = UDim2.fromOffset(
                curX + (targetPos.X - curX) * alpha,
                curY + (targetPos.Y - curY) * alpha
            )
        end

        if resizing then
            local delta = mouse - resizeStartMouse
            local s = math.max(Window.ScaleValue, 0.5)
            targetSize = Vector2.new(
                math.clamp(resizeStartSize.X + delta.X / s, minSize.X, maxSize.X),
                math.clamp(resizeStartSize.Y + delta.Y / s, minSize.Y, maxSize.Y)
            )
            local curW = Root.Size.X.Offset
            local curH = Root.Size.Y.Offset
            Root.Size = UDim2.fromOffset(
                curW + (targetSize.X - curW) * alpha,
                curH + (targetSize.Y - curH) * alpha
            )
        end
    end))

    -- ========================================================================
    -- KEYBOARD SHORTCUTS (Toggle UI & Ctrl+F Search — respects Keybind capture)
    -- ========================================================================
    Track(UserInputService.InputBegan:Connect(function(input, gp)
        if gp or Window._ListeningKeybind then return end
        if Window.ToggleKey and input.KeyCode == Window.ToggleKey then
            Window:SetVisible(not Window.Visible)
        elseif input.KeyCode == Enum.KeyCode.F
            and (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
                or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
            if Window.Visible then
                if Window.SidebarCollapsed then Window:ToggleSidebar() end
                SearchBox:CaptureFocus()
            end
        end
    end))

    -- ========================================================================
    -- TOAST NOTIFICATION CONTAINER
    -- ========================================================================
    local ToastHolder = Create("Frame", {
        Name = "ToastHolder",
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -20, 1, -20),
        Size = UDim2.new(0, 300, 1, -40),
        BackgroundTransparency = 1,
        ZIndex = 100,
        Parent = ScreenGui,
    }, {
        Create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Bottom,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Padding = UDim.new(0, 8),
        }),
    })
    Window.ToastHolder = ToastHolder

    Tween(UIScale, 0.34, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    return Window
end

-- ============================================================================
-- WINDOW METHODS
-- ============================================================================
function SableUI:SetVisible(state)
    self.Visible = state
    self:CloseDropdowns()
    self:_HideTooltip()
    if self._VisTween then pcall(function() self._VisTween:Cancel() end) self._VisTween = nil end
    if state then
        self.Root.Visible = true
        self.UIScale.Scale = self.ScaleValue * 0.92
        self._VisTween = Tween(self.UIScale, 0.40, { Scale = self.ScaleValue }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    else
        local t = Tween(self.UIScale, 0.22, { Scale = self.ScaleValue * 0.90 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
        self._VisTween = t
        t.Completed:Once(function()
            if not self.Visible and self.Root then self.Root.Visible = false end
        end)
    end
end

function SableUI:SetToggleKey(keyCode) self.ToggleKey = keyCode end

function SableUI:SetMobileButton(state)
    if self.MobileButton then self.MobileButton.Visible = state == true end
end

function SableUI:ToggleSidebar()
    self.SidebarCollapsed = not self.SidebarCollapsed
    local targetW = self.SidebarCollapsed and 58 or self.SidebarWidth
    Tween(self.Sidebar, 0.28, { Size = UDim2.new(0, targetW, 1, 0) })
    Tween(self.Canvas, 0.28, {
        Position = UDim2.new(0, targetW, 0, 7),
        Size = UDim2.new(1, -(targetW + 7), 1, -14),
    })
    self.Sidebar.SearchWrap.Visible = not self.SidebarCollapsed
    self.Sidebar.BrandHeader.Title.Visible = not self.SidebarCollapsed
    self.Sidebar.Footer.VersionLabel.Visible = not self.SidebarCollapsed
    for _, tab in ipairs(self.Tabs) do tab.Label.Visible = not self.SidebarCollapsed end
    for _, child in ipairs(self.NavList:GetChildren()) do
        if child.Name == "CategoryLabel" then child.Visible = not self.SidebarCollapsed end
    end
    task.delay(0.29, function()
        if self.ActiveTab and self.ActiveTab.Button and self.ActiveTab.Button.Visible then
            self:_MoveActivePill(self.ActiveTab.Button, true)
        end
    end)
end

function SableUI:SetScale(scaleFloat)
    self.ScaleValue = math.clamp(scaleFloat, 0.5, 2.0)
    if self.Visible then
        if self._ScaleTween then pcall(function() self._ScaleTween:Cancel() end) end
        self._ScaleTween = Tween(self.UIScale, 0.22, { Scale = self.ScaleValue }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    end
end

function SableUI:SetTheme(themeName)
    local nextTheme = Themes[themeName]
    if not nextTheme then return end
    self.ThemeName = themeName
    self.Theme = nextTheme
    for _, b in ipairs(self.ThemeBindings) do
        if b.Object and b.Object.Parent then
            local val = nextTheme[b.Key]
            if b.Transform then val = b.Transform(val, nextTheme) end
            if typeof(val) == "Color3" then
                Tween(b.Object, 0.22, { [b.Prop] = val })
            else
                b.Object[b.Prop] = val
            end
        end
    end
    for _, fn in ipairs(self.ThemeCallbacks) do
        pcall(fn, nextTheme)
    end
    if self._OnThemeSet then pcall(self._OnThemeSet, themeName) end
end

function SableUI:CloseDropdowns()
    if self.DropdownCatcher then self.DropdownCatcher.Visible = false end
    local open = table.clone(self.OpenDropdowns)
    table.clear(self.OpenDropdowns)
    for _, closeFn in ipairs(open) do pcall(closeFn) end
end

function SableUI:Notify(cfg)
    cfg = cfg or {}
    local title    = cfg.Title or "Notification"
    local desc     = cfg.Description or cfg.Text or ""
    local duration = cfg.Duration or 3.2

    local toast = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = self.Theme.CardBgElevated,
        BackgroundTransparency = 0.06,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 101,
        Parent = self.ToastHolder,
    }, {
        Corner(14),
        Stroke(self.Theme.ShellBorder, 1, 0.42),
        Padding(11, 14, 11, 14),
        Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }),
    })

    Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Text = title,
        FontFace = Fonts.SemiBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = self.Theme.TextPrimary, ZIndex = 102, Parent = toast,
    })

    if desc ~= "" then
        Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1, Text = desc, TextWrapped = true,
            FontFace = Fonts.Regular, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = self.Theme.TextSecondary, ZIndex = 102, Parent = toast,
        })
    end

    local scale = Create("UIScale", { Scale = 0.9, Parent = toast })
    Tween(scale, 0.28, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

    task.delay(duration, function()
        if toast and toast.Parent then
            local t = Tween(scale, 0.2, { Scale = 0.88 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
            Tween(toast, 0.2, { BackgroundTransparency = 1 })
            t.Completed:Once(function() if toast then toast:Destroy() end end)
        end
    end)
end

-- ============================================================================
-- TOGGLEABLE IN-GAME STATUS WIDGET OVERLAY (Draggable Frosted HUD)
-- ============================================================================
function SableUI:CreateStatusWidget(cfg)
    local Window = self
    cfg = cfg or {}
    local widget = Create("Frame", {
        Name = "StatusWidget",
        Position = cfg.Position or UDim2.new(1, -236, 0, 18),
        Size = UDim2.new(0, 216, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = Window.Theme.CardBgElevated,
        BackgroundTransparency = 0.1,
        Visible = cfg.Visible == true,
        ZIndex = 85,
        Parent = Window.ScreenGui,
    }, {
        Corner(14),
        Padding(11, 14, 11, 14),
        Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }),
    })
    Window._BindTheme(widget, "BackgroundColor3", "CardBgElevated")
    local st = Stroke(Window.Theme.ShellBorder, 1, 0.4)
    st.Parent = widget
    Window._BindTheme(st, "Color", "ShellBorder")

    local headerRow = Create("Frame", {
        LayoutOrder = 0, Size = UDim2.new(1, 0, 0, 18),
        BackgroundTransparency = 1, Parent = widget,
    })
    local dot = Create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5),
        Size = UDim2.fromOffset(7, 7), BackgroundColor3 = Color3.fromRGB(74, 222, 128),
        BorderSizePixel = 0, Parent = headerRow,
    }, { PillCorner() })

    local titleLbl = Create("TextLabel", {
        Position = UDim2.fromOffset(13, 0), Size = UDim2.new(1, -13, 1, 0),
        BackgroundTransparency = 1, Text = cfg.Title or "Sable Status",
        FontFace = Fonts.SemiBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = Window.Theme.TextPrimary, Parent = headerRow,
    })
    Window._BindTheme(titleLbl, "TextColor3", "TextPrimary")

    local wDrag, wStart, wPos = false, Vector2.zero, widget.Position
    Window._Track(widget.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            wDrag = true
            wStart = UserInputService:GetMouseLocation()
            wPos = widget.Position
        end
    end))
    Window._Track(UserInputService.InputChanged:Connect(function(input)
        if wDrag and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local d = UserInputService:GetMouseLocation() - wStart
            widget.Position = UDim2.new(wPos.X.Scale, wPos.X.Offset + d.X, wPos.Y.Scale, wPos.Y.Offset + d.Y)
        end
    end))
    Window._Track(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            wDrag = false
        end
    end))

    local lines, lineOrder = {}, 0
    local api = { Frame = widget }
    function api:SetVisible(v) widget.Visible = v == true end
    function api:SetTitle(t) titleLbl.Text = tostring(t) end
    function api:SetDotColor(c) dot.BackgroundColor3 = c end
    function api:SetLine(key, label, value)
        local entry = lines[key]
        if not entry then
            lineOrder += 1
            local row = Create("Frame", {
                LayoutOrder = lineOrder, Size = UDim2.new(1, 0, 0, 16),
                BackgroundTransparency = 1, Parent = widget,
            })
            local l = Create("TextLabel", {
                Size = UDim2.new(0.55, 0, 1, 0), BackgroundTransparency = 1,
                Text = tostring(label), FontFace = Fonts.Regular, TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Window.Theme.TextMuted, Parent = row,
            })
            Window._BindTheme(l, "TextColor3", "TextMuted")
            local v = Create("TextLabel", {
                AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0),
                Size = UDim2.new(0.45, 0, 1, 0), BackgroundTransparency = 1,
                Text = tostring(value), FontFace = Fonts.SemiBold, TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = Window.Theme.TextPrimary, Parent = row,
            })
            Window._BindTheme(v, "TextColor3", "TextPrimary")
            lines[key] = { Row = row, Label = l, Value = v }
        else
            entry.Label.Text = tostring(label)
            entry.Value.Text = tostring(value)
        end
    end

    table.insert(Window.StatusWidgets, widget)
    return api
end

function SableUI:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    self:CloseDropdowns()
    self:_HideTooltip()
    for _, conn in ipairs(self.Connections) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(self.Connections)
    if self.ScreenGui then
        local t = Tween(self.UIScale, 0.18, { Scale = 0.9 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
        t.Completed:Once(function()
            if self.ScreenGui then self.ScreenGui:Destroy() end
        end)
    end
end
SableUI.Unload  = SableUI.Destroy
SableUI.Cleanup = SableUI.Destroy

-- ============================================================================
-- MODALS (AddModal, AddBeeModal, AddAmuletModal — Fully Theme-Bound)
-- ============================================================================
function SableUI:ShowThemePicker()
    local Window = self
    if Window._ThemePicker then
        Window._ThemePicker:Open()
        return Window._ThemePicker
    end

    local previews = {
        Dark     = { Top = Color3.fromRGB(23, 23, 23), Bottom = Color3.fromRGB(48, 50, 49), Toggle = Color3.fromRGB(235, 237, 236), Knob = Color3.fromRGB(32, 34, 34), Art = Color3.fromRGB(244, 246, 246) },
        White    = { Top = Color3.fromRGB(238, 242, 245), Bottom = Color3.fromRGB(203, 211, 221), Toggle = Color3.fromRGB(32, 35, 38), Knob = Color3.fromRGB(255, 255, 255), Art = Color3.fromRGB(29, 34, 40) },
        Midnight = { Top = Color3.fromRGB(30, 45, 74), Bottom = Color3.fromRGB(58, 83, 124), Toggle = Color3.fromRGB(173, 201, 249), Knob = Color3.fromRGB(18, 25, 44), Art = Color3.fromRGB(188, 216, 255) },
        Sand     = { Top = Color3.fromRGB(239, 231, 210), Bottom = Color3.fromRGB(221, 197, 163), Toggle = Color3.fromRGB(154, 90, 42), Knob = Color3.fromRGB(255, 248, 236), Art = Color3.fromRGB(160, 90, 44) },
        Pine     = { Top = Color3.fromRGB(30, 50, 41), Bottom = Color3.fromRGB(60, 100, 76), Toggle = Color3.fromRGB(202, 243, 220), Knob = Color3.fromRGB(20, 50, 36), Art = Color3.fromRGB(199, 241, 221) },
    }
    local names = { "Dark", "White", "Midnight", "Sand", "Pine" }

    local backdrop = Create("TextButton", {
        Name = "ThemePickerBackdrop", Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 1,
        Text = "", AutoButtonColor = false, Visible = false, ZIndex = 94, Parent = Window.OverlayLayer,
    })
    local dialog = Create("Frame", {
        Name = "ThemePicker", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(760, 232), BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0, Active = true, ZIndex = 95, Parent = backdrop,
    }, { Corner(20), Padding(22, 24, 22, 24) })
    local dScale = Create("UIScale", { Scale = 0.93, Parent = dialog })

    Create("TextLabel", {
        Size = UDim2.new(1, -44, 0, 32), BackgroundTransparency = 1, Text = "Theme",
        FontFace = Fonts.Bold, TextSize = 24, TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = Color3.fromRGB(24, 24, 26), ZIndex = 96, Parent = dialog,
    })
    local closeBtn = Create("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0, 16),
        Size = UDim2.fromOffset(30, 30), BackgroundTransparency = 1, Text = "X",
        FontFace = Fonts.SemiBold, TextSize = 16, TextColor3 = Color3.fromRGB(88, 90, 95),
        AutoButtonColor = false, ZIndex = 96, Parent = dialog,
    })
    local row = Create("Frame", {
        Position = UDim2.fromOffset(0, 48), Size = UDim2.new(1, 0, 0, 150),
        BackgroundTransparency = 1, ZIndex = 96, Parent = dialog,
    }, {
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 12), VerticalAlignment = Enum.VerticalAlignment.Center,
        }),
    })

    local mobAsset = GetMobiusImageAsset("https://raw.githubusercontent.com/Ichigi763/atlasbss-clean/sable-ui-preview/phoros_mobius.png?v=3")
    local cards = {}
    local function refresh()
        for nm, c in pairs(cards) do
            local on = Window.ThemeName == nm
            c.Stroke.Color = on and Color3.fromRGB(22, 23, 25) or Color3.fromRGB(201, 207, 214)
            c.Stroke.Thickness = on and 2 or 1
            c.Stroke.Transparency = on and 0 or 0.15
            c.Check.Visible = on
        end
    end

    for idx, nm in ipairs(names) do
        local pv = previews[nm]
        local card = Create("TextButton", {
            Name = "ThemeCard_" .. nm, LayoutOrder = idx, Size = UDim2.fromOffset(132, 144),
            BackgroundColor3 = Color3.fromRGB(240, 244, 245), Text = "", AutoButtonColor = false,
            ClipsDescendants = true, ZIndex = 97, Parent = row,
        }, { Corner(12) })
        local cardStroke = Stroke(Color3.fromRGB(201, 207, 214), 1, 0.15)
        cardStroke.Parent = card

        local top = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 88), BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 98, Parent = card,
        })
        Create("UIGradient", {
            Rotation = 35, Color = ColorSequence.new(pv.Top, pv.Bottom), Parent = top,
        })
        Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.56, 0, 0.66, 0),
            Size = UDim2.new(0.86, 0, 0.46, 0), Rotation = -18,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255), BackgroundTransparency = 0.92,
            BorderSizePixel = 0, ZIndex = 99, Parent = top,
        }, { Corner(999) })
        local miniTrack = Create("Frame", {
            Position = UDim2.new(0, 12, 0.5, -8), Size = UDim2.fromOffset(34, 16),
            BackgroundColor3 = pv.Toggle, BorderSizePixel = 0, ZIndex = 99, Parent = top,
        }, { Corner(999) })
        Create("Frame", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -2, 0.5, 0),
            Size = UDim2.fromOffset(12, 12), BackgroundColor3 = pv.Knob, BorderSizePixel = 0,
            ZIndex = 100, Parent = miniTrack,
        }, { Corner(999) })
        if mobAsset then
            Create("ImageLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -40, 0.5, -2),
                Size = UDim2.fromOffset(78, 48), BackgroundTransparency = 1, BorderSizePixel = 0,
                Image = mobAsset, ImageColor3 = pv.Art, Rotation = -8, ScaleType = Enum.ScaleType.Fit,
                ZIndex = 99, Parent = top,
            })
        end
        Create("TextLabel", {
            Position = UDim2.new(0, 12, 1, -50), Size = UDim2.new(1, -38, 0, 42),
            BackgroundTransparency = 1, Text = nm, FontFace = Fonts.Medium, TextSize = 15,
            TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(24, 25, 27),
            ZIndex = 98, Parent = card,
        })
        local check = Create("TextLabel", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 1, -29),
            Size = UDim2.fromOffset(22, 22), BackgroundTransparency = 1, Text = "✓",
            FontFace = Fonts.Bold, TextSize = 16, TextColor3 = Color3.fromRGB(22, 23, 25),
            Visible = false, ZIndex = 98, Parent = card,
        })
        cards[nm] = { Stroke = cardStroke, Check = check }
        Window._Track(card.MouseButton1Click:Connect(function()
            Window:SetTheme(nm)
            refresh()
        end))
    end

    local picker = {}
    function picker:Open()
        Window:CloseDropdowns()
        Window:_HideTooltip()
        refresh()
        backdrop.Visible = true
        backdrop.BackgroundTransparency = 1
        dScale.Scale = 0.93
        Tween(backdrop, 0.2, { BackgroundTransparency = 0.44 })
        Tween(dScale, 0.28, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    end
    function picker:Close()
        Tween(backdrop, 0.16, { BackgroundTransparency = 1 })
        local t = Tween(dScale, 0.16, { Scale = 0.93 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
        t.Completed:Once(function() backdrop.Visible = false end)
    end
    Window._Track(backdrop.MouseButton1Click:Connect(function() picker:Close() end))
    Window._Track(closeBtn.MouseButton1Click:Connect(function() picker:Close() end))
    Window._ThemePicker = picker
    picker:Open()
    return picker
end

function SableUI:AddModal(cfg)
    local Window = self
    cfg = cfg or {}
    local backdrop = Create("TextButton", {
        Name = "ModalBackdrop",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        Visible = false,
        ZIndex = 90,
        Parent = Window.OverlayLayer,
    })

    local dialog = Create("Frame", {
        Name = "ModalDialog",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = cfg.Size or UDim2.fromOffset(420, 0),
        AutomaticSize = cfg.Size and Enum.AutomaticSize.None or Enum.AutomaticSize.Y,
        BackgroundColor3 = Window.Theme.CardBgElevated,
        BorderSizePixel = 0,
        Active = true,
        ZIndex = 91,
        Parent = backdrop,
    }, {
        Corner(16),
        Padding(18, 20, 18, 20),
        Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 12) }),
    })
    Window._BindTheme(dialog, "BackgroundColor3", "CardBgElevated")
    local dStroke = Stroke(Window.Theme.ShellBorder, 1, 0.3)
    dStroke.Parent = dialog
    Window._BindTheme(dStroke, "Color", "ShellBorder")

    local dScale = Create("UIScale", { Scale = 0.92, Parent = dialog })

    local headRow = Create("Frame", {
        LayoutOrder = 0, Size = UDim2.new(1, 0, 0, 24),
        BackgroundTransparency = 1, ZIndex = 92, Parent = dialog,
    })
    local titleLbl = Create("TextLabel", {
        Size = UDim2.new(1, -28, 1, 0), BackgroundTransparency = 1,
        Text = cfg.Title or "Modal", FontFace = Fonts.SemiBold, TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Window.Theme.TextPrimary,
        ZIndex = 92, Parent = headRow,
    })
    Window._BindTheme(titleLbl, "TextColor3", "TextPrimary")

    local closeBtn = Create("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(24, 24), BackgroundColor3 = Window.Theme.PillBg,
        Text = "✕", FontFace = Fonts.Medium, TextSize = 12,
        TextColor3 = Window.Theme.TextSecondary, AutoButtonColor = false, ZIndex = 93, Parent = headRow,
    }, { PillCorner() })
    Window._BindTheme(closeBtn, "BackgroundColor3", "PillBg")
    Window._BindTheme(closeBtn, "TextColor3", "TextSecondary")

    if cfg.Description and cfg.Description ~= "" then
        local descLbl = Create("TextLabel", {
            LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1, Text = cfg.Description, TextWrapped = true,
            FontFace = Fonts.Regular, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Window.Theme.TextSecondary, ZIndex = 92, Parent = dialog,
        })
        Window._BindTheme(descLbl, "TextColor3", "TextSecondary")
    end

    local contentFrame = Create("Frame", {
        LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, ZIndex = 92, Parent = dialog,
    }, { Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }) })

    local modalInput = nil
    if cfg.TextBox then
        local boxWrap = Create("Frame", {
            LayoutOrder = 1, Size = UDim2.new(1, 0, 0, cfg.MultiLine and 86 or 34),
            BackgroundColor3 = Window.Theme.InputBg, ClipsDescendants = true, ZIndex = 92, Parent = contentFrame,
        }, { Corner(10), Padding(6, 10, 6, 10) })
        Window._BindTheme(boxWrap, "BackgroundColor3", "InputBg")
        local mStroke = Stroke(Window.Theme.InputBorder, 1, 0.3)
        mStroke.Parent = boxWrap
        Window._BindTheme(mStroke, "Color", "InputBorder")

        modalInput = Create("TextBox", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
            Text = cfg.DefaultText or "", PlaceholderText = cfg.Placeholder or "Paste text or JSON...",
            PlaceholderColor3 = Window.Theme.TextMuted, TextColor3 = Window.Theme.TextPrimary,
            FontFace = Fonts.Regular, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = cfg.MultiLine and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
            MultiLine = cfg.MultiLine == true, TextWrapped = cfg.MultiLine == true,
            ClipsDescendants = true, ClearTextOnFocus = false, ZIndex = 93, Parent = boxWrap,
        })
        Window._BindTheme(modalInput, "TextColor3", "TextPrimary")
        Window._BindTheme(modalInput, "PlaceholderColor3", "TextMuted")
    end

    local btnRow = Create("Frame", {
        LayoutOrder = 10, Size = UDim2.new(1, 0, 0, 32),
        BackgroundTransparency = 1, ZIndex = 92, Parent = dialog,
    }, {
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 8),
        }),
    })

    local modal = { Backdrop = backdrop, Dialog = dialog, Content = contentFrame, Input = modalInput }
    -- Attach full widget builders to modal so callers can build custom modal forms easily
    AttachWidgets(Window, nil, modal, contentFrame, {}, 92)

    function modal:Open()
        Window:CloseDropdowns()
        Window:_HideTooltip()
        backdrop.Visible = true
        backdrop.BackgroundTransparency = 1
        dScale.Scale = 0.92
        Tween(backdrop, 0.2, { BackgroundTransparency = 0.42 })
        Tween(dScale, 0.26, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    end

    function modal:Close()
        Window:CloseDropdowns()
        Window:_HideTooltip()
        Tween(backdrop, 0.16, { BackgroundTransparency = 1 })
        local t = Tween(dScale, 0.16, { Scale = 0.92 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
        t.Completed:Once(function() backdrop.Visible = false end)
    end

    function modal:SetTitle(t) titleLbl.Text = tostring(t) end
    function modal:GetText() return modalInput and modalInput.Text or "" end
    function modal:SetText(t) if modalInput then modalInput.Text = tostring(t) end end

    for _, bCfg in ipairs(cfg.Buttons or {}) do
        local isPrimary = bCfg.Style == "Primary"
        local isDanger  = bCfg.Style == "Danger"
        local bgKey = isPrimary and "PrimaryBtnBg" or (isDanger and "DangerBg" or "PillBg")
        local fgKey = isPrimary and "PrimaryBtnText" or "TextPrimary"

        local b = Create("TextButton", {
            Size = UDim2.new(0, 0, 0, 30), AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = Window.Theme[bgKey],
            Text = bCfg.Text or "OK", FontFace = Fonts.SemiBold, TextSize = 12,
            TextColor3 = isDanger and Color3.fromRGB(255, 255, 255) or Window.Theme[fgKey],
            AutoButtonColor = false, ZIndex = 93, Parent = btnRow,
        }, { PillCorner(), Padding(0, 14, 0, 14) })
        Window._BindTheme(b, "BackgroundColor3", bgKey)
        if not isDanger then Window._BindTheme(b, "TextColor3", fgKey) end

        Window._Track(b.MouseButton1Click:Connect(function()
            if bCfg.Callback then task.spawn(bCfg.Callback, modal) end
            if bCfg.CloseOnClick ~= false then modal:Close() end
        end))
    end

    Window._Track(closeBtn.MouseButton1Click:Connect(function() modal:Close() end))
    Window._Track(backdrop.MouseButton1Click:Connect(function()
        if cfg.CloseOnBackdrop ~= false then modal:Close() end
    end))

    return modal
end

function SableUI:AddBeeModal(cfg)
    local Window = self
    cfg = cfg or {}
    local bees = cfg.Bees or DefaultBSSBees
    local multi = cfg.Multi ~= false
    local selected = {}
    for k, v in pairs(cfg.Default or {}) do
        if type(k) == "number" then selected[v] = true elseif v then selected[k] = true end
    end

    local activeFilter = "All"
    local modal
    modal = Window:AddModal({
        Title = cfg.Title or "Select Bees",
        Size = cfg.Size or UDim2.fromOffset(470, 456),
        Buttons = {
            { Text = "Clear", Style = "Secondary", CloseOnClick = false, Callback = function()
                table.clear(selected)
                if modal._Refresh then modal._Refresh() end
            end },
            { Text = "Apply", Style = "Primary", Callback = function()
                if cfg.Callback then
                    local list = {}
                    for k, v in pairs(selected) do
                        if v then table.insert(list, k) end
                    end
                    table.sort(list)
                    task.spawn(cfg.Callback, list, selected)
                end
            end },
        },
    })

    local searchWrap = Create("Frame", {
        LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = Window.Theme.InputBg, ClipsDescendants = true, ZIndex = 92, Parent = modal.Content,
    }, { PillCorner(), Padding(0, 12, 0, 12) })
    Window._BindTheme(searchWrap, "BackgroundColor3", "InputBg")
    local sStroke = Stroke(Window.Theme.InputBorder, 1, 0.35)
    sStroke.Parent = searchWrap
    Window._BindTheme(sStroke, "Color", "InputBorder")

    local sBox = Create("TextBox", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "",
        PlaceholderText = "Search bee name...", PlaceholderColor3 = Window.Theme.TextMuted,
        TextColor3 = Window.Theme.TextPrimary, FontFace = Fonts.Medium, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, ClipsDescendants = true,
        ClearTextOnFocus = false, ZIndex = 93, Parent = searchWrap,
    })
    Window._BindTheme(sBox, "TextColor3", "TextPrimary")
    Window._BindTheme(sBox, "PlaceholderColor3", "TextMuted")

    local filterRow = Create("Frame", {
        LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 26),
        BackgroundTransparency = 1, ZIndex = 92, Parent = modal.Content,
    }, { Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) }) })

    local filterBtns = {}
    local function SyncFilterBtns()
        for k, btn in pairs(filterBtns) do
            local isOn = (k == activeFilter)
            btn.BackgroundColor3 = isOn and Window.Theme.PrimaryBtnBg or Window.Theme.PillBg
            btn.TextColor3 = isOn and Window.Theme.PrimaryBtnText or Window.Theme.TextSecondary
        end
    end

    for _, fName in ipairs({ "All", "Blue", "Red", "Colorless", "Mythic", "Event" }) do
        local fb = Create("TextButton", {
            Size = UDim2.new(0, 0, 0, 24), AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = fName == "All" and Window.Theme.PrimaryBtnBg or Window.Theme.PillBg,
            Text = fName, FontFace = Fonts.Medium, TextSize = 11,
            TextColor3 = fName == "All" and Window.Theme.PrimaryBtnText or Window.Theme.TextSecondary,
            AutoButtonColor = false, ZIndex = 93, Parent = filterRow,
        }, { PillCorner(), Padding(0, 10, 0, 10) })
        filterBtns[fName] = fb
        Window._Track(fb.MouseButton1Click:Connect(function()
            activeFilter = fName
            SyncFilterBtns()
            modal._Refresh()
        end))
    end

    local beeScroll = Create("ScrollingFrame", {
        LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 250),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0, 0, 0, 0),
        ZIndex = 92, Parent = modal.Content,
    }, { Create("UIGridLayout", { CellSize = UDim2.new(0.5, -5, 0, 32), CellPadding = UDim2.fromOffset(8, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })

    local beeButtons = {}
    for _, bee in ipairs(bees) do
        local bName   = type(bee) == "table" and bee.Name or tostring(bee)
        local bColor  = type(bee) == "table" and bee.Color or "Colorless"
        local bRarity = type(bee) == "table" and bee.Rarity or "Common"

        local btn = Create("TextButton", {
            BackgroundColor3 = Window.Theme.PillBg, Text = "", AutoButtonColor = false, ZIndex = 93, Parent = beeScroll,
        }, { Corner(10), Padding(0, 10, 0, 10) })
        local bStroke = Stroke(Window.Theme.PillBorder, 1, 0.4)
        bStroke.Parent = btn
        Window._BindTheme(bStroke, "Color", "PillBorder")

        local lbl = Create("TextLabel", {
            Size = UDim2.new(1, -18, 1, 0), BackgroundTransparency = 1, Text = bName,
            FontFace = Fonts.Medium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextColor3 = Window.Theme.TextPrimary, ZIndex = 94, Parent = btn,
        })
        local check = Create("TextLabel", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
            Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1, Text = "✓",
            FontFace = Fonts.SemiBold, TextSize = 12, TextColor3 = Window.Theme.PrimaryBtnText,
            Visible = false, ZIndex = 94, Parent = btn,
        })

        Window._Track(btn.MouseButton1Click:Connect(function()
            if not multi then table.clear(selected) end
            selected[bName] = not selected[bName] or nil
            modal._Refresh()
        end))

        table.insert(beeButtons, { Name = bName, Color = bColor, Rarity = bRarity, Button = btn, Label = lbl, Check = check })
    end

    function modal._Refresh()
        local q = string.lower(sBox.Text)
        for _, item in ipairs(beeButtons) do
            local matchFilter = (activeFilter == "All") or (item.Color == activeFilter) or (item.Rarity == activeFilter)
            local matchSearch = (q == "") or (string.find(string.lower(item.Name), q, 1, true) ~= nil)
            item.Button.Visible = matchFilter and matchSearch
            local isSel = selected[item.Name] == true
            item.Button.BackgroundColor3 = isSel and Window.Theme.PrimaryBtnBg or Window.Theme.PillBg
            item.Label.TextColor3 = isSel and Window.Theme.PrimaryBtnText or Window.Theme.TextPrimary
            item.Check.TextColor3 = Window.Theme.PrimaryBtnText
            item.Check.Visible = isSel
        end
    end

    Window._OnThemeChanged(function()
        SyncFilterBtns()
        modal._Refresh()
    end)

    Window._Track(sBox:GetPropertyChangedSignal("Text"):Connect(function() modal._Refresh() end))

    function modal:GetSelected()
        local list = {}
        for k, v in pairs(selected) do
            if v then table.insert(list, k) end
        end
        table.sort(list)
        return list
    end

    function modal:SetSelected(tbl)
        table.clear(selected)
        for k, v in pairs(tbl or {}) do
            if type(k) == "number" then selected[v] = true elseif v then selected[k] = true end
        end
        modal._Refresh()
    end

    modal._Refresh()
    return modal
end

function SableUI:AddAmuletModal(cfg)
    local Window = self
    cfg = cfg or {}
    local slots    = cfg.Slots or { "Supreme Star", "Moon", "Ant", "Stick Bug", "King Beetle", "Shell", "Cog" }
    local passives = cfg.Passives or { "Pop Star", "Star Shower", "Scorching Star", "Gummy Star", "Guiding Star", "Star Saw" }
    local passiveSlotSet = {}
    for _, s in ipairs(cfg.PassiveSlots or { "Supreme Star", "Diamond Star" }) do
        passiveSlotSet[s] = true
    end

    local state = {
        Slot     = cfg.DefaultSlot or slots[1],
        Passive1 = cfg.Passive1 or "Pop Star",
        Passive2 = cfg.Passive2 or "Star Shower",
        Stats    = cfg.Stats or {
            "x2.5 Capacity",
            "+64% Blue Pollen",
            "+1.21x Convert Rate",
            "+7% Crit Chance",
            "+5% Bee Ability Rate",
        },
    }

    local modal = Window:AddModal({
        Title = cfg.Title or "Amulet Setup",
        Size = cfg.Size or UDim2.fromOffset(450, 410),
        Buttons = {
            { Text = "Close", Style = "Secondary" },
            { Text = "Save", Style = "Primary", Callback = function()
                if cfg.Callback then task.spawn(cfg.Callback, state) end
            end },
        },
    })

    local slotRow = Create("ScrollingFrame", {
        LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 0, AutomaticCanvasSize = Enum.AutomaticSize.X,
        CanvasSize = UDim2.new(0, 0, 0, 0), ZIndex = 92, Parent = modal.Content,
    }, { Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) }) })

    local passRow = nil
    local slotBtns = {}
    local function SyncSlots()
        for k, btn in pairs(slotBtns) do
            local on = (k == state.Slot)
            btn.BackgroundColor3 = on and Window.Theme.PrimaryBtnBg or Window.Theme.PillBg
            btn.TextColor3 = on and Window.Theme.PrimaryBtnText or Window.Theme.TextSecondary
        end
        if passRow then
            passRow.Visible = passiveSlotSet[state.Slot] == true
        end
    end

    for _, sName in ipairs(slots) do
        local b = Create("TextButton", {
            Size = UDim2.new(0, 0, 0, 26), AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = sName == state.Slot and Window.Theme.PrimaryBtnBg or Window.Theme.PillBg,
            Text = sName, FontFace = Fonts.Medium, TextSize = 11,
            TextColor3 = sName == state.Slot and Window.Theme.PrimaryBtnText or Window.Theme.TextSecondary,
            AutoButtonColor = false, ZIndex = 93, Parent = slotRow,
        }, { PillCorner(), Padding(0, 11, 0, 11) })
        slotBtns[sName] = b
        Window._Track(b.MouseButton1Click:Connect(function()
            state.Slot = sName
            SyncSlots()
            if cfg.OnSlotChanged then task.spawn(cfg.OnSlotChanged, sName, modal) end
        end))
    end

    local statsCard = Create("ScrollingFrame", {
        LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 172),
        BackgroundColor3 = Window.Theme.InputBg, BorderSizePixel = 0,
        ScrollBarThickness = 2, AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0), ZIndex = 92, Parent = modal.Content,
    }, {
        Corner(12), Padding(12, 14, 12, 14),
        Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }),
    })
    Window._BindTheme(statsCard, "BackgroundColor3", "InputBg")
    local scStroke = Stroke(Window.Theme.InputBorder, 1, 0.35)
    scStroke.Parent = statsCard
    Window._BindTheme(scStroke, "Color", "InputBorder")

    local statConns = {}
    local function RenderStats()
        for _, c in ipairs(statConns) do pcall(function() c:Disconnect() end) end
        table.clear(statConns)
        for _, ch in ipairs(statsCard:GetChildren()) do
            if ch:IsA("GuiObject") then ch:Destroy() end
        end
        for idx, entry in ipairs(state.Stats) do
            if type(entry) == "table" then
                -- Editable stat condition row: { Name = "Blue Pollen", Min = 50, Enabled = true, Suffix = "%" }
                local r = Create("Frame", {
                    LayoutOrder = idx, Size = UDim2.new(1, 0, 0, 26),
                    BackgroundTransparency = 1, ZIndex = 93, Parent = statsCard,
                })
                local chkBtn = Create("TextButton", {
                    AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5),
                    Size = UDim2.fromOffset(20, 20),
                    BackgroundColor3 = entry.Enabled and Window.Theme.ToggleOn or Window.Theme.PillBg,
                    Text = entry.Enabled and "✓" or "", FontFace = Fonts.SemiBold, TextSize = 11,
                    TextColor3 = Window.Theme.ToggleKnobOn, AutoButtonColor = false, ZIndex = 94, Parent = r,
                }, { Corner(6) })
                table.insert(statConns, chkBtn.MouseButton1Click:Connect(function()
                    entry.Enabled = not entry.Enabled
                    chkBtn.BackgroundColor3 = entry.Enabled and Window.Theme.ToggleOn or Window.Theme.PillBg
                    chkBtn.Text = entry.Enabled and "✓" or ""
                end))

                Create("TextLabel", {
                    Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -110, 1, 0),
                    BackgroundTransparency = 1, Text = tostring(entry.Name or "Stat"),
                    FontFace = Fonts.Medium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    TextColor3 = Window.Theme.TextPrimary, ZIndex = 94, Parent = r,
                })

                local minWrap = Create("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(74, 24), BackgroundColor3 = Window.Theme.CardBg,
                    ClipsDescendants = true, ZIndex = 94, Parent = r,
                }, { PillCorner(), Stroke(Window.Theme.PillBorder, 1, 0.35), Padding(0, 8, 0, 8) })
                local minBox = Create("TextBox", {
                    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
                    Text = tostring(entry.Min or 0), PlaceholderText = "Min",
                    TextColor3 = Window.Theme.TextPrimary, PlaceholderColor3 = Window.Theme.TextMuted,
                    FontFace = Fonts.Medium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Center,
                    ClearTextOnFocus = false, ClipsDescendants = true, ZIndex = 95, Parent = minWrap,
                })
                table.insert(statConns, minBox.FocusLost:Connect(function()
                    local clean = minBox.Text:gsub("[^%d%.%-]", "")
                    entry.Min = tonumber(clean) or 0
                    minBox.Text = tostring(entry.Min)
                end))
            else
                Create("TextLabel", {
                    LayoutOrder = idx, Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1,
                    Text = "•  " .. tostring(entry), FontFace = Fonts.Medium, TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Window.Theme.TextPrimary,
                    ZIndex = 93, Parent = statsCard,
                })
            end
        end
    end
    RenderStats()

    passRow = Create("Frame", {
        LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 32),
        BackgroundTransparency = 1, Visible = passiveSlotSet[state.Slot] == true,
        ZIndex = 92, Parent = modal.Content,
    }, { Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8) }) })

    local function MakePassiveCycler(key, prefix)
        local idx = table.find(passives, state[key]) or 1
        local b = Create("TextButton", {
            Size = UDim2.new(0.5, -4, 0, 30), BackgroundColor3 = Window.Theme.PillBg,
            Text = prefix .. ": " .. state[key], FontFace = Fonts.Medium, TextSize = 11,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextColor3 = Window.Theme.TextPrimary, AutoButtonColor = false, ZIndex = 93, Parent = passRow,
        }, { PillCorner() })
        Window._BindTheme(b, "BackgroundColor3", "PillBg")
        Window._BindTheme(b, "TextColor3", "TextPrimary")
        local ps = Stroke(Window.Theme.PillBorder, 1, 0.35)
        ps.Parent = b
        Window._BindTheme(ps, "Color", "PillBorder")

        Window._Track(b.MouseButton1Click:Connect(function()
            idx = (idx % #passives) + 1
            state[key] = passives[idx]
            b.Text = prefix .. ": " .. state[key]
        end))
    end
    MakePassiveCycler("Passive1", "Passive 1")
    MakePassiveCycler("Passive2", "Passive 2")

    Window._OnThemeChanged(function()
        SyncSlots()
        RenderStats()
    end)

    function modal:SetStats(newStats) state.Stats = newStats or {} RenderStats() end
    function modal:GetState() return state end
    return modal
end

-- ============================================================================
-- SIDEBAR CATEGORIES & TABS
-- ============================================================================
function SableUI:AddCategory(name)
    self._NavOrder += 1
    local lbl = Create("TextLabel", {
        Name = "CategoryLabel", LayoutOrder = self._NavOrder,
        Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, Text = name,
        FontFace = Fonts.Medium, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Bottom,
        TextColor3 = self.Theme.SidebarMuted, Parent = self.NavList,
    }, { Padding(0, 0, 3, 13) })
    self._BindTheme(lbl, "TextColor3", "SidebarMuted")
    return lbl
end

function SableUI:_MoveActivePill(btn, instant)
    if not btn then return end
    local relY = btn.AbsolutePosition.Y - self.NavScroll.AbsolutePosition.Y + self.NavScroll.CanvasPosition.Y
    self.ActivePill.Visible = true
    if instant then
        self.ActivePill.Position = UDim2.fromOffset(8, relY)
    else
        Tween(self.ActivePill, 0.26, { Position = UDim2.fromOffset(8, relY) })
    end
end

function SableUI:SelectTab(tabOrName)
    local target = tabOrName
    if type(tabOrName) == "string" then
        for _, t in ipairs(self.Tabs) do
            if t.Name == tabOrName then target = t break end
        end
    end
    if type(target) == "table" and target._Select then target._Select() end
end

function SableUI:AddTab(cfg, pIcon)
    local Window = self
    if type(cfg) == "string" then
        cfg = { Name = cfg, Icon = pIcon }
    end
    cfg = cfg or {}
    local name = cfg.Name or "Tab"
    local icon = cfg.Icon or "○"

    Window._NavOrder += 1
    local btn = Create("TextButton", {
        Name = "Tab_" .. name, LayoutOrder = Window._NavOrder,
        Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 2, Parent = Window.NavList,
    }, { PillCorner() })

    local iconObj, isImg = CreateIcon(icon, 16, Window.Theme.TextSecondary, 3)
    iconObj.AnchorPoint = Vector2.new(0, 0.5)
    iconObj.Position = UDim2.new(0, 12, 0.5, 0)
    iconObj.Parent = btn

    local nameLbl = Create("TextLabel", {
        Position = UDim2.fromOffset(37, 0), Size = UDim2.new(1, -45, 1, 0),
        BackgroundTransparency = 1, Text = name, FontFace = Fonts.Medium, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        TextColor3 = Window.Theme.TextSecondary, ZIndex = 3, Parent = btn,
    })

    local page = Create("ScrollingFrame", {
        Name = "Page_" .. name, Size = UDim2.fromScale(1, 1), ZIndex = 2,
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
        ScrollBarImageColor3 = Window.Theme.TextMuted, ScrollBarImageTransparency = 0.55,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0, 0, 0, 0),
        Visible = false, Parent = Window.Canvas,
    }, {
        Padding(13, 20, 18, 20),
        Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 11) }),
    })

    local tab = {
        Window = Window, Name = name, Button = btn, IconObj = iconObj,
        IconIsImage = isImg, Label = nameLbl, Page = page,
        _ActiveColumnsRow = nil, _LeftCol = nil, _RightCol = nil, _Order = 0,
    }

    -- Opened-section page chrome (big title, settings search, subtab pills)
    local hasSubTabs = type(cfg.SubTabs) == "table" and #cfg.SubTabs > 0
    if cfg.PageTitle or hasSubTabs then
        local header = Create("Frame", {
            Name = "PageHeader", LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 34),
            BackgroundTransparency = 1, Parent = page,
        })
        tab._Order = 1
        local titleLbl = Create("TextLabel", {
            Name = "PageTitle", Size = UDim2.new(0.5, 0, 1, 0), BackgroundTransparency = 1,
            Text = cfg.PageTitle or name, FontFace = Fonts.SemiBold, TextSize = 23,
            TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Window.Theme.TextPrimary,
            Parent = header,
        })
        Window._BindTheme(titleLbl, "TextColor3", "TextPrimary")

        local sWrap = Create("Frame", {
            Name = "SettingsSearch", AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(0, 286, 0, 34),
            BackgroundColor3 = Window.Theme.InputBg, BorderSizePixel = 0, Parent = header,
        }, { Corner(10), Stroke(Window.Theme.InputBorder, 1, 0.45) })
        Window._BindTheme(sWrap, "BackgroundColor3", "InputBg")
        local ssStroke = sWrap:FindFirstChildOfClass("UIStroke")
        if ssStroke then Window._BindTheme(ssStroke, "Color", "InputBorder") end
        local sIcon = CreateIcon("rbxassetid://10734943674", 14, Window.Theme.TextSecondary, 4)
        sIcon.AnchorPoint = Vector2.new(0, 0.5)
        sIcon.Position = UDim2.new(0, 12, 0.5, 0)
        sIcon.Parent = sWrap
        Window._OnThemeChanged(function(t) SetIconColor(sIcon, true, t.TextSecondary, false) end)
        local sBox = Create("TextBox", {
            Name = "SettingsSearchBox", Position = UDim2.fromOffset(34, 0),
            Size = UDim2.new(1, -94, 1, 0), BackgroundTransparency = 1, Text = "",
            PlaceholderText = cfg.SearchPlaceholder or "Search settings",
            PlaceholderColor3 = Window.Theme.TextMuted, TextColor3 = Window.Theme.TextPrimary,
            FontFace = Fonts.Medium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
            ClearTextOnFocus = false, Parent = sWrap,
        })
        Window._BindTheme(sBox, "TextColor3", "TextPrimary")
        Window._BindTheme(sBox, "PlaceholderColor3", "TextMuted")
        local keyPill = Create("Frame", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
            Size = UDim2.fromOffset(46, 22), BackgroundColor3 = Window.Theme.PillBg,
            BorderSizePixel = 0, Parent = sWrap,
        }, { Corner(6), Stroke(Window.Theme.PillBorder, 1, 0.5) })
        Window._BindTheme(keyPill, "BackgroundColor3", "PillBg")
        local keyStroke = keyPill:FindFirstChildOfClass("UIStroke")
        if keyStroke then Window._BindTheme(keyStroke, "Color", "PillBorder") end
        local keyLbl = Create("TextLabel", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "Ctrl F",
            FontFace = Fonts.Medium, TextSize = 11, TextColor3 = Window.Theme.TextSecondary,
            Parent = keyPill,
        })
        Window._BindTheme(keyLbl, "TextColor3", "TextSecondary")
        tab.SearchBox = sBox
        Window._Track(sBox:GetPropertyChangedSignal("Text"):Connect(function()
            local main = Window.SearchBox
            if main and main.Text ~= sBox.Text then main.Text = sBox.Text end
        end))
        Window._Track(sBox.Focused:Connect(function()
            Tween(ssStroke, 0.16, { Transparency = 0.05 })
        end))
        Window._Track(sBox.FocusLost:Connect(function()
            Tween(ssStroke, 0.16, { Transparency = 0.45 })
        end))
    end

    if hasSubTabs then
        local subbar = Create("Frame", {
            Name = "SubTabs", LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 32),
            BackgroundTransparency = 1, Parent = page,
        }, {
            Create("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder,
                VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 8),
            }),
        })
        tab._Order = 2
        tab._SubTabs = cfg.SubTabs
        tab._SubTabCards = {}
        tab._SubTabPills = {}
        tab._ActiveSubTab = cfg.DefaultSubTab or cfg.SubTabs[1]

        local function StyleSubTabPills()
            for nm, p in pairs(tab._SubTabPills) do
                local on = nm == tab._ActiveSubTab
                p.BackgroundTransparency = on and 0 or 1
                p.FontFace = on and Fonts.SemiBold or Fonts.Medium
                p.TextColor3 = on and Window.Theme.TextPrimary or Window.Theme.TextSecondary
                local st = p:FindFirstChildOfClass("UIStroke")
                if st then st.Transparency = on and 0.25 or 1 end
            end
        end

        for idx, tabName in ipairs(cfg.SubTabs) do
            tab._SubTabCards[tabName] = {}
            local p = Create("TextButton", {
                Name = "SubTab_" .. tabName, LayoutOrder = idx,
                Size = UDim2.new(0, 0, 0, 30), AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = Window.Theme.PillHover, BackgroundTransparency = 1,
                Text = tabName, FontFace = Fonts.Medium, TextSize = 13,
                TextColor3 = Window.Theme.TextSecondary, AutoButtonColor = false, Parent = subbar,
            }, {
                Corner(9), Padding(0, 14, 0, 14),
                Stroke(Window.Theme.PillBorder, 1, 1),
                Create("UISizeConstraint", { MaxSize = Vector2.new(240, 30) }),
            })
            Window._BindTheme(p, "BackgroundColor3", "PillHover")
            local pStroke = p:FindFirstChildOfClass("UIStroke")
            if pStroke then Window._BindTheme(pStroke, "Color", "PillBorder") end
            tab._SubTabPills[tabName] = p
            Window._Track(p.MouseEnter:Connect(function()
                if tab._ActiveSubTab ~= tabName then p.BackgroundTransparency = 0.92 end
            end))
            Window._Track(p.MouseLeave:Connect(function()
                if tab._ActiveSubTab ~= tabName then p.BackgroundTransparency = 1 end
            end))
            Window._Track(p.MouseButton1Click:Connect(function()
                tab:SetSubTab(tabName)
            end))
        end
        StyleSubTabPills()
        tab._StyleSubTabs = StyleSubTabPills
        Window._OnThemeChanged(function()
            if tab._StyleSubTabs then tab._StyleSubTabs() end
        end)

        function tab:SetSubTab(tabName)
            if not tab._SubTabPills[tabName] or tab._ActiveSubTab == tabName then return end
            tab._ActiveSubTab = tabName
            StyleSubTabPills()
            local q = Window.SearchBox and Window.SearchBox.Text or ""
            local searching = q ~= ""
            for _, sec in ipairs(Window.AllSections) do
                if sec.Tab == tab and sec.Card and sec.Card.Parent then
                    local subOk = sec.SubTab == nil or sec.SubTab == tabName
                    if searching then
                        sec.Card.Visible = subOk and sec._SearchMatch ~= false
                    else
                        sec.Card.Visible = subOk
                    end
                end
            end
            page.CanvasPosition = Vector2.new(page.CanvasPosition.X, 0)
            if tab._SubTabMove then pcall(function() tab._SubTabMove:Cancel() end) end
            page.Position = UDim2.fromOffset(0, 9)
            tab._SubTabMove = Tween(page, 0.24, { Position = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        end
    end

    local showDots = (cfg.Dots ~= nil and cfg.Dots == true) or (name ~= "Home" and cfg.Dots ~= false)
    local function SelectTab()
        Window:CloseDropdowns()
        Window:_HideTooltip()
        if Window.ActiveTab == tab then return end
        if Window.ActiveTab then
            local prev = Window.ActiveTab
            prev.Page.Visible = false
            Tween(prev.Label, 0.16, { TextColor3 = Window.Theme.TextSecondary })
            SetIconColor(prev.IconObj, prev.IconIsImage, Window.Theme.TextSecondary, true)
        end
        Window.ActiveTab = tab
        page.Visible = true
        page.CanvasPosition = Vector2.new(0, 0)
        Tween(nameLbl, 0.16, { TextColor3 = Window.Theme.TextPrimary })
        SetIconColor(iconObj, isImg, Window.Theme.TextPrimary, true)

        page.Position = UDim2.fromOffset(0, 11)
        Tween(page, 0.30, { Position = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        if Window._SetBackdropDots then Window:_SetBackdropDots(showDots) end
        Window:_MoveActivePill(btn, false)
    end
    tab._Select = SelectTab

    Window._OnThemeChanged(function(t)
        local c = (Window.ActiveTab == tab) and t.TextPrimary or t.TextSecondary
        nameLbl.TextColor3 = c
        SetIconColor(iconObj, isImg, c, false)
    end)

    Window._Track(btn.MouseEnter:Connect(function()
        if Window.ActiveTab ~= tab then
            Tween(btn, 0.14, { BackgroundTransparency = 0.93 })
            Tween(nameLbl, 0.14, { TextColor3 = Window.Theme.TextPrimary })
        end
    end))
    Window._Track(btn.MouseLeave:Connect(function()
        Tween(btn, 0.14, { BackgroundTransparency = 1 })
        if Window.ActiveTab ~= tab then
            Tween(nameLbl, 0.14, { TextColor3 = Window.Theme.TextSecondary })
        end
    end))
    Window._Track(btn.MouseButton1Click:Connect(SelectTab))

    table.insert(Window.Tabs, tab)

    if #Window.Tabs == 1 then
        task.defer(function()
            if Window.ActiveTab ~= nil then return end
            Window.ActiveTab = tab
            page.Visible = true
            nameLbl.TextColor3 = Window.Theme.TextPrimary
            SetIconColor(iconObj, isImg, Window.Theme.TextPrimary, false)
            if Window._SetBackdropDots then Window:_SetBackdropDots(showDots) end
            Window:_MoveActivePill(btn, true)
        end)
    end

    -- ========================================================================
    -- TWO-COLUMN LAYOUT HELPER (supports alternating Full -> Left/Right -> Full -> Left/Right)
    -- ========================================================================
    local function EnsureColumns()
        if tab._ActiveColumnsRow then return end
        tab._Order += 1
        local row = Create("Frame", {
            Name = "ColumnsRow", LayoutOrder = tab._Order,
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1, Parent = page,
        })
        tab._ActiveColumnsRow = row
        tab._LeftCol = Create("Frame", {
            Name = "LeftColumn", Size = UDim2.new(0.5, -5, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1, Parent = row,
        }, { Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10) }) })
        tab._RightCol = Create("Frame", {
            Name = "RightColumn", Position = UDim2.new(0.5, 5, 0, 0), Size = UDim2.new(0.5, -5, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = row,
        }, { Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10) }) })
    end

    local function ResolveParent(side)
        if side == "Left" then EnsureColumns() return tab._LeftCol end
        if side == "Right" then EnsureColumns() return tab._RightCol end
        tab._ActiveColumnsRow = nil
        tab._Order += 1
        return page
    end

    -- ========================================================================
    -- HERO BANNER, DASHBOARD CARD & EXIT CARD
    -- ========================================================================
    function tab:AddHeroBanner()
        tab._ActiveColumnsRow = nil
        tab._Order += 1
        local heroCard = Create("Frame", {
            Name = "HeroBanner", LayoutOrder = tab._Order,
            Size = UDim2.new(1, 0, 0, 172), BackgroundColor3 = Window.Theme.CardBgElevated,
            BorderSizePixel = 0, ClipsDescendants = true, Parent = page,
        }, { Corner(13) })
        Window._BindTheme(heroCard, "BackgroundColor3", "CardBgElevated")
        local hStroke = Stroke(Window.Theme.CardBorder, 1, 0.2)
        hStroke.Parent = heroCard
        Window._BindTheme(hStroke, "Color", "CardBorder")

        local heroTop = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 125), BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BorderSizePixel = 0, ClipsDescendants = true, Parent = heroCard,
        }, { Corner(13) })
        local topGrad = Create("UIGradient", {
            Rotation = -30,
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Window.Theme.CardBg),
                ColorSequenceKeypoint.new(0.55, Window.Theme.CardBgElevated),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(48, 52, 60)),
            }),
            Parent = heroTop,
        })
        Window._BindTheme(topGrad, "Color", "CardBg", function(_, t)
            return ColorSequence.new({
                ColorSequenceKeypoint.new(0, t.CardBg),
                ColorSequenceKeypoint.new(0.55, t.CardBgElevated),
                ColorSequenceKeypoint.new(1, t.PillHover),
            })
        end)

        -- Subtle diagonal light ribbons on right half
        local rays = Create("Frame", {
            Name = "Rays",
            Position = UDim2.fromScale(0.45, 0),
            Size = UDim2.fromScale(0.55, 1),
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            Parent = heroTop,
        })
        for i, r in ipairs({
            { 0.08, 42, 0.96 }, { 0.24, 18, 0.94 }, { 0.39, 58, 0.97 },
            { 0.56, 26, 0.94 }, { 0.72, 74, 0.97 }, { 0.88, 16, 0.95 },
        }) do
            local beam = Create("Frame", {
                Name = "Ray" .. i,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(r[1], 0.5),
                Size = UDim2.new(0, r[2], 1.7, 0),
                Rotation = 26,
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BackgroundTransparency = r[3],
                BorderSizePixel = 0,
                Parent = rays,
            })
            Create("UIGradient", {
                Rotation = 90,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(0.5, 0),
                    NumberSequenceKeypoint.new(1, 1),
                }),
                Parent = beam,
            })
        end

        -- Silky 3D white/silver ∞ ribbon centerpiece (exact reference match, zero ClipsDescendants bugs!)
        local mobiusHero = VectorKit.DrawMobius3D(214, 118, {
            Segments = 64,
            RibbonWidth = 0.88,
            Color = Color3.fromRGB(248, 249, 252),
            Ambient = Color3.fromRGB(172, 178, 190),
            LightColor = Color3.fromRGB(255, 255, 255),
            LightDirection = Vector3.new(-0.25, 0.35, -0.90),
            CamPos = Vector3.new(0, 0.14, 5.2),
            FOV = 33,
            PitchDeg = 10,
            YawDeg = 6,
            RollDeg = 4,
            Spin = true,
            TrackFn = Window._Track,
            ZIndex = 3,
        })
        mobiusHero.AnchorPoint = Vector2.new(1, 0.5)
        mobiusHero.Position = UDim2.new(1, -6, 0.5, 0)
        mobiusHero.Parent = heroTop
        if mobiusHero:IsA("ImageLabel") then Window._OnThemeChanged(function() mobiusHero.ImageColor3 = Window.Theme.TextPrimary end) end

        local statsRow = Create("Frame", {
            Size = UDim2.new(1, -210, 1, 0), BackgroundTransparency = 1, ZIndex = 4, Parent = heroTop,
        }, {
            Padding(32, 22, 14, 14),
            Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 76) }),
        })

        local div = Create("Frame", {
            Position = UDim2.fromOffset(0, 125), Size = UDim2.new(1, 0, 0, 1),
            BackgroundColor3 = Window.Theme.Divider, BorderSizePixel = 0, Parent = heroCard,
        })
        Window._BindTheme(div, "BackgroundColor3", "Divider")

        local bottomBar = Create("Frame", {
            Position = UDim2.fromOffset(0, 126), Size = UDim2.new(1, 0, 0, 46),
            BackgroundColor3 = Window.Theme.CardBg, BorderSizePixel = 0, Parent = heroCard,
        }, { Corner(13) })
        Window._BindTheme(bottomBar, "BackgroundColor3", "CardBg")

        local metaRow = Create("Frame", {
            Size = UDim2.new(0.52, 0, 1, 0), BackgroundTransparency = 1, Parent = bottomBar,
        }, {
            Padding(0, 12, 0, 14),
            Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 22) }),
        })

        local actionRow = Create("Frame", {
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0),
            Size = UDim2.new(0.48, 0, 1, 0), BackgroundTransparency = 1, Parent = bottomBar,
        }, {
            Padding(0, 12, 0, 0),
            Create("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 7),
            }),
        })

        local hero = {}
        function hero:AddStat(sCfg)
            local box = Create("Frame", {
                Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1, Parent = statsRow,
            }, { Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }) })

            local lbl = Create("TextLabel", {
                LayoutOrder = 1, Size = UDim2.new(0, 0, 0, 16), AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1, Text = sCfg.Label or "Metric", FontFace = Fonts.Medium,
                TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Window.Theme.TextMuted, Parent = box,
            })
            Window._BindTheme(lbl, "TextColor3", "TextMuted")

            local valLine = Create("Frame", {
                LayoutOrder = 2, Size = UDim2.new(0, 0, 0, 50), AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1, Parent = box,
            }, { Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 4) }) })

            local numLbl = Create("TextLabel", {
                LayoutOrder = 1,
                Size = UDim2.new(0, 0, 0, 50), AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1, Text = tostring(sCfg.Value or "0"),
                FontFace = Fonts.Regular, TextSize = 50, TextColor3 = Window.Theme.TextPrimary, Parent = valLine,
            })
            Window._BindTheme(numLbl, "TextColor3", "TextPrimary")

            local sufLbl = Create("TextLabel", {
                LayoutOrder = 2,
                Size = UDim2.new(0, 0, 0, 31), AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1, Text = tostring(sCfg.Suffix or ""),
                FontFace = Fonts.Regular, TextSize = 21, TextColor3 = Window.Theme.TextMuted, Parent = valLine,
            })
            Window._BindTheme(sufLbl, "TextColor3", "TextMuted")

            return {
                Set = function(_, value, suffix)
                    numLbl.Text = tostring(value)
                    if suffix ~= nil then sufLbl.Text = tostring(suffix) end
                end,
            }
        end

        function hero:AddMeta(mCfg)
            local holder = Create("Frame", {
                Size = UDim2.new(0, 0, 0, 20), AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1, Parent = metaRow,
            }, { Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 7) }) })

            local kLbl = Create("TextLabel", {
                Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1, Text = mCfg.Label or "Uptime",
                FontFace = Fonts.Regular, TextSize = 12, TextColor3 = Window.Theme.TextMuted, Parent = holder,
            })
            Window._BindTheme(kLbl, "TextColor3", "TextMuted")

            local vLbl = Create("TextLabel", {
                Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1, Text = tostring(mCfg.Value or "00:00:00"),
                FontFace = Fonts.SemiBold, TextSize = 12, TextColor3 = Window.Theme.TextPrimary, Parent = holder,
            })
            Window._BindTheme(vLbl, "TextColor3", "TextPrimary")

            return { Set = function(_, val) vLbl.Text = tostring(val) end }
        end

        function hero:AddAction(aCfg)
            local isPrimary = aCfg.Primary == true
            local bgKey = isPrimary and "PrimaryBtnBg" or "PillBg"
            local fgKey = isPrimary and "PrimaryBtnText" or "TextPrimary"

            local btn = Create("TextButton", {
                Size = UDim2.new(0, 0, 0, 27), AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = Window.Theme[bgKey], Text = "", AutoButtonColor = false, Parent = actionRow,
            }, { PillCorner(), Padding(0, 12, 0, 12) })

            local lbl, ico, isImg = PopulateButtonContent(btn, aCfg.Icon, aCfg.Text or "Action", Window.Theme[fgKey], 12, 4)
            Window._BindTheme(btn, "BackgroundColor3", bgKey)
            Window._BindTheme(lbl, "TextColor3", fgKey)
            if ico then Window._OnThemeChanged(function() SetIconColor(ico, isImg, Window.Theme[fgKey], false) end) end
            if not isPrimary then
                local st = Stroke(Window.Theme.PillBorder, 1, 0.35)
                st.Parent = btn
                Window._BindTheme(st, "Color", "PillBorder")
            end

            Window._Track(btn.MouseButton1Click:Connect(function()
                if aCfg.Callback then task.spawn(aCfg.Callback) end
            end))
            return { Button = btn, SetText = function(_, txt) lbl.Text = tostring(txt) end }
        end
        return hero
    end

    function tab:AddDashboardCard(dCfg)
        dCfg = dCfg or {}
        local parent = ResolveParent(dCfg.Side or "Right")
        local card = Create("Frame", {
            Name = "DashboardCard", Size = UDim2.new(1, 0, 0, 111),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0,
            ClipsDescendants = true, Parent = parent,
        }, { Corner(13), Padding(12, 14, 14, 14) })

        Create("UIGradient", {
            Rotation = 40,
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(58, 22, 64)),
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(132, 44, 106)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(214, 82, 164)),
            }),
            Parent = card,
        })
        Stroke(Color3.fromRGB(255, 200, 240), 1, 0.74).Parent = card

        local chartGfx = VectorKit.DrawMiniChartGraphic(74, 2)
        chartGfx.AnchorPoint = Vector2.new(1, 0.5)
        chartGfx.Position = UDim2.new(1, -8, 0.5, 4)
        chartGfx.Parent = card

        Create("TextLabel", {
            Size = UDim2.new(0.68, 0, 0, 20), BackgroundTransparency = 1,
            Text = dCfg.Title or "Dashboard", FontFace = Fonts.SemiBold, TextSize = 15,
            TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(255, 255, 255), ZIndex = 4, Parent = card,
        })
        Create("TextLabel", {
            Position = UDim2.fromOffset(0, 23), Size = UDim2.fromOffset(142, 36),
            BackgroundTransparency = 1, Text = dCfg.Description or "Discover configs and track your sessions.",
            TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, FontFace = Fonts.Regular, TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(248, 232, 246), ZIndex = 4, Parent = card,
        })

        local btn = Create("TextButton", {
            AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(0, 0, 0, 27), AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = Color3.fromRGB(246, 246, 248),
            Text = "", AutoButtonColor = false, ZIndex = 4, Parent = card,
        }, {
            Corner(9), Padding(0, 12, 0, 12),
            Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 6) }),
        })
        Create("TextLabel", {
            LayoutOrder = 1, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1, Text = dCfg.ButtonText or "Open Dashboard",
            FontFace = Fonts.SemiBold, TextSize = 12, TextColor3 = Color3.fromRGB(38, 22, 42), ZIndex = 5, Parent = btn,
        })
        local arr = CreateIcon("rbxassetid://10709768787", 12, Color3.fromRGB(38, 22, 42), 5)
        arr.LayoutOrder = 2
        arr.Parent = btn

        Window._Track(btn.MouseButton1Click:Connect(function()
            if dCfg.Callback then task.spawn(dCfg.Callback) end
        end))
        return card
    end

    function tab:AddDiscordCard(dCfg)
        dCfg = dCfg or {}
        local parent = ResolveParent(dCfg.Side or "Right")
        local card = Create("Frame", {
            Name = "DiscordCard", Size = UDim2.new(1, 0, 0, 111),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0,
            ClipsDescendants = true, Parent = parent,
        }, { Corner(13), Padding(12, 14, 14, 14) })

        Create("UIGradient", {
            Rotation = 40,
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(40, 40, 110)),
                ColorSequenceKeypoint.new(0.45, Color3.fromRGB(68, 62, 186)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(116, 98, 248)),
            }),
            Parent = card,
        })
        Stroke(Color3.fromRGB(205, 198, 255), 1, 0.74).Parent = card

        -- Concentric glow rings + luminous white 3D Möbius strip
        for _, ringInfo in ipairs({ { 54, 0.84 }, { 78, 0.90 }, { 102, 0.95 } }) do
            local r = Create("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(1, -48, 0.5, 0),
                Size = UDim2.fromOffset(ringInfo[1], ringInfo[1]),
                BackgroundTransparency = 1,
                ZIndex = 2,
                Parent = card,
            }, { PillCorner() })
            Stroke(Color3.fromRGB(255, 255, 255), 1, ringInfo[2]).Parent = r
        end
        local mobiusDisc = VectorKit.DrawMobius3D(104, 62, {
            Segments = 48,
            RibbonWidth = 0.88,
            Color = Color3.fromRGB(255, 255, 255),
            Ambient = Color3.fromRGB(190, 188, 238),
            LightColor = Color3.fromRGB(255, 255, 255),
            LightDirection = Vector3.new(-0.25, 0.35, -0.90),
            CamPos = Vector3.new(0, 0.14, 5.2),
            FOV = 34,
            PitchDeg = 10,
            YawDeg = 6,
            RollDeg = 4,
            Spin = true,
            TrackFn = Window._Track,
            ZIndex = 3,
        })
        mobiusDisc.AnchorPoint = Vector2.new(0.5, 0.5)
        mobiusDisc.Position = UDim2.new(1, -48, 0.5, 0)
        mobiusDisc.Parent = card

        Create("TextLabel", {
            Size = UDim2.new(0.68, 0, 0, 20), BackgroundTransparency = 1,
            Text = dCfg.Title or "Discord", FontFace = Fonts.SemiBold, TextSize = 15,
            TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(255, 255, 255), ZIndex = 4, Parent = card,
        })
        Create("TextLabel", {
            Position = UDim2.fromOffset(0, 23), Size = UDim2.fromOffset(158, 36),
            BackgroundTransparency = 1, Text = dCfg.Description or "Stay up to date, get help and share feedback.",
            TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, FontFace = Fonts.Regular, TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(230, 227, 255), ZIndex = 4, Parent = card,
        })

        local btn = Create("TextButton", {
            AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(0, 0, 0, 27), AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = Color3.fromRGB(246, 246, 248),
            Text = "", AutoButtonColor = false, ZIndex = 4, Parent = card,
        }, {
            Corner(9), Padding(0, 12, 0, 12),
            Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 6) }),
        })
        Create("TextLabel", {
            LayoutOrder = 1, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1, Text = dCfg.ButtonText or "Join Discord",
            FontFace = Fonts.SemiBold, TextSize = 12, TextColor3 = Color3.fromRGB(36, 32, 104), ZIndex = 5, Parent = btn,
        })
        local arr = CreateIcon("rbxassetid://10709768787", 12, Color3.fromRGB(36, 32, 104), 5)
        arr.LayoutOrder = 2
        arr.Parent = btn

        Window._Track(btn.MouseButton1Click:Connect(function()
            if dCfg.Callback then task.spawn(dCfg.Callback) end
        end))
        return card
    end

    function tab:AddExitCard(eCfg)
        eCfg = eCfg or {}
        local parent = ResolveParent(eCfg.Side or "Right")
        local card = Create("Frame", {
            Name = "ExitCard", Size = UDim2.new(1, 0, 0, 82),
            BackgroundColor3 = Window.Theme.CardBg, Parent = parent,
        }, { Corner(13) })
        Window._BindTheme(card, "BackgroundColor3", "CardBg")
        local st = Stroke(Window.Theme.CardBorder, 1, 0.2)
        st.Parent = card
        Window._BindTheme(st, "Color", "CardBorder")

        local pwr, pwrIsImg = CreateIcon("rbxassetid://10734930466", 22, Window.Theme.TextSecondary, 3)
        pwr.AnchorPoint = Vector2.new(0, 0.5)
        pwr.Position = UDim2.new(0, 13, 0.5, 0)
        pwr.Parent = card
        Window._OnThemeChanged(function() SetIconColor(pwr, pwrIsImg, Window.Theme.TextSecondary, false) end)

        local titleLbl = Create("TextLabel", {
            Position = UDim2.fromOffset(47, 24), Size = UDim2.new(1, -160, 0, 18),
            BackgroundTransparency = 1, Text = eCfg.Title or ("Exit " .. Window.Title),
            FontFace = Fonts.SemiBold, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextColor3 = Window.Theme.TextPrimary, Parent = card,
        })
        Window._BindTheme(titleLbl, "TextColor3", "TextPrimary")

        local descLbl = Create("TextLabel", {
            Position = UDim2.fromOffset(47, 41), Size = UDim2.new(1, -160, 0, 16),
            BackgroundTransparency = 1, Text = eCfg.Description or "Unloads the menu from the game",
            FontFace = Fonts.Regular, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextColor3 = Window.Theme.TextMuted, Parent = card,
        })
        Window._BindTheme(descLbl, "TextColor3", "TextMuted")

        local btn = Create("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
            Size = UDim2.fromOffset(50, 29), BackgroundColor3 = Window.Theme.PillBg,
            Text = eCfg.ButtonText or "Exit", FontFace = Fonts.SemiBold, TextSize = 13,
            TextColor3 = Window.Theme.TextPrimary, AutoButtonColor = false, Parent = card,
        }, { PillCorner() })
        Window._BindTheme(btn, "BackgroundColor3", "PillBg")
        Window._BindTheme(btn, "TextColor3", "TextPrimary")
        local btnStroke = Stroke(Window.Theme.PillBorder, 1, 0.35)
        btnStroke.Parent = btn
        Window._BindTheme(btnStroke, "Color", "PillBorder")

        Window._Track(btn.MouseButton1Click:Connect(function()
            if eCfg.Callback then task.spawn(eCfg.Callback) else Window:Unload() end
        end))
        return card
    end

    -- ========================================================================
    -- SECTION & COLLAPSIBLE FOLDER BUILDER
    -- ========================================================================
    local function BuildContainer(sCfg, isFolder, pDefaultOpen)
        if type(sCfg) == "string" then
            sCfg = { Title = sCfg, DefaultOpen = pDefaultOpen }
        end
        sCfg = sCfg or {}
        local side = sCfg.Side or "Full"
        local collapsible = BoolOpt(sCfg.Collapsible, isFolder)
        local isOpen = BoolOpt(sCfg.DefaultOpen, true)
        local targetParent = ResolveParent(side)

        local card = Create("Frame", {
            Name = "Section_" .. (sCfg.Title or "Section"),
            LayoutOrder = side == "Full" and tab._Order or 0,
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Window.Theme.CardBg, BorderSizePixel = 0, Parent = targetParent,
        }, {
            Corner(14), Padding(10, 14, 17, 14),
            Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 11) }),
        })
        Window._BindTheme(card, "BackgroundColor3", "CardBg")
        local cStroke = Stroke(Window.Theme.CardBorder, 1, 0)
        cStroke.Parent = card
        Window._BindTheme(cStroke, "Color", "CardBorder")

        local bodyWrap = Create("Frame", {
            Name = "BodyWrap", LayoutOrder = 2,
            Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1,
            ClipsDescendants = true, Parent = card,
        })
        local body = Create("Frame", {
            Name = "Body", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1, Parent = bodyWrap,
        }, { Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10) }) })

        local collapse = nil
        local chev = nil
        if sCfg.Title and sCfg.Title ~= "" then
            local headBtn = Create("TextButton", {
                LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 22),
                BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = card,
            })
            local header = Create("TextLabel", {
                Size = UDim2.new(1, -24, 1, 0), BackgroundTransparency = 1,
                Text = sCfg.Title, FontFace = Fonts.SemiBold, TextSize = 15,
                TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Window.Theme.TextPrimary, Parent = headBtn,
            })
            Window._BindTheme(header, "TextColor3", "TextPrimary")

            if collapsible then
                chev = CreateIcon("rbxassetid://10709791437", 13, Window.Theme.TextMuted, 4)
                chev.AnchorPoint = Vector2.new(1, 0.5)
                chev.Position = UDim2.new(1, 0, 0.5, 0)
                chev.Rotation = isOpen and 90 or 0
                chev.Parent = headBtn
                Window._OnThemeChanged(function() SetIconColor(chev, true, Window.Theme.TextMuted, false) end)
                Window._Track(headBtn.MouseButton1Click:Connect(function()
                    isOpen = collapse.Toggle(true)
                end))
            end
        end
        collapse = SetupCollapsible(bodyWrap, body, chev, isOpen)

        if tab and tab._SubTabs and sCfg.SubTab then
            if not tab._SubTabCards[sCfg.SubTab] then tab._SubTabCards[sCfg.SubTab] = {} end
            card.Visible = sCfg.SubTab == tab._ActiveSubTab
        end
        local section = {
            Window = Window, Tab = tab, Card = card, Body = body, Title = sCfg.Title or "",
            SubTab = sCfg.SubTab, _SearchMatch = true,
            SetOpen = function(_, st, instant)
                isOpen = st == true
                collapse.SetOpen(isOpen, not instant)
            end,
            GetOpen = function() return collapse.IsOpen() end,
        }
        table.insert(Window.AllSections, section)
        AttachWidgets(Window, tab, section, body, { section }, 3)
        return section
    end

    function tab:AddSection(sCfg) return BuildContainer(sCfg, false) end
    function tab:AddFolder(sCfg, pDefaultOpen) return BuildContainer(sCfg, true, pDefaultOpen) end

    return tab
end

-- ============================================================================
-- OPTIONAL QUICK DEMO RUNNER (call SableUI._RunDemo() to preview standalone)
-- ============================================================================
function SableUI._RunDemo()
    local Window = SableUI.CreateWindow({
        Title = "sable",
        Version = "v1.1.1",
        Theme = "Dark",
        ToggleKey = Enum.KeyCode.RightShift,
        MobileButton = true,
    })

    local StatusHUD = Window:CreateStatusWidget({ Title = "Sable Active", Visible = false })
    StatusHUD:SetLine("honey", "Hourly", "5.30T/hr")
    StatusHUD:SetLine("field", "Field", "Pine Tree")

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
            { Name = "Blue Pollen",     Min = 60, Enabled = true,  Suffix = "%" },
            { Name = "Convert Rate",    Min = 1.2, Enabled = true, Suffix = "x" },
            { Name = "Crit Chance",     Min = 6,  Enabled = true,  Suffix = "%" },
            { Name = "Bee Ability Rate",Min = 5,  Enabled = false, Suffix = "%" },
        },
        Callback = function(st)
            Window:Notify({ Title = "Amulet Saved", Description = st.Slot .. " (" .. st.Passive1 .. ")" })
        end,
    })

    local Home = Window:AddTab({ Name = "Home", Icon = "⌂" })
    Window:AddCategory("Activities")
    local Farming = Window:AddTab({ Name = "Farming", Icon = "⌘" })
    Window:AddTab({ Name = "Combat",   Icon = "⚔" })
    Window:AddTab({ Name = "Quests",   Icon = "☑" })
    Window:AddTab({ Name = "Planters", Icon = "⚱" })
    Window:AddTab({ Name = "Toys",     Icon = "▣" })
    Window:AddTab({ Name = "RBC",      Icon = "❖" })
    Window:AddCategory("Tools")
    Window:AddTab({ Name = "Webhook",  Icon = "✉" })
    local Config = Window:AddTab({ Name = "Config", Icon = "⚙" })
    Window:AddTab({ Name = "Debug",    Icon = "▥" })

    local Hero = Home:AddHeroBanner()
    local s1 = Hero:AddStat({ Label = "Session honey", Value = "9.15", Suffix = "T" })
    local s2 = Hero:AddStat({ Label = "Honey per hour", Value = "5.30", Suffix = "T" })
    Hero:AddMeta({ Label = "Uptime", Value = "01:43:32" })
    Hero:AddMeta({ Label = "Server uptime", Value = "06:20:16" })
    Hero:AddAction({ Text = "Stop all", Icon = "rbxassetid://10734930466", Primary = true, Callback = function()
        Window:Notify({ Title = "Stopped", Description = "All routines paused." })
    end })
    Hero:AddAction({ Text = "Reset session stats", Icon = "rbxassetid://10734940376", Callback = function()
        s1:Set("0.00", "T") s2:Set("0.00", "T")
    end })

    local Controls = Home:AddSection({ Title = "Session controls", Side = "Left" })
    Controls:AddSwitch({ Name = "Status widget", Callback = function(v) StatusHUD:SetVisible(v) end })
    Controls:AddSlider({ Name = "Menu Scale", Min = 70, Max = 125, Default = 100, Step = 5, Suffix = "%", Callback = function(v)
        Window:SetScale(v / 100)
    end })
    Controls:AddDropdown({ Name = "Theme", Options = { "Dark", "OLED", "Midnight", "Frosted" }, Default = "Dark", Callback = function(v)
        Window:SetTheme(v)
    end })

    Home:AddDashboardCard({ Side = "Right", Callback = function()
        Window:Notify({ Title = "Dashboard", Description = "Bind your dashboard view here." })
    end })
    Home:AddExitCard({ Side = "Right" })

    local FarmFolder = Farming:AddFolder({ Title = "Field & Tokens", Side = "Full", DefaultOpen = true })
    FarmFolder:AddDropdown({
        Name = "Field",
        Options = { "Pine Tree Forest", "Blue Flower Field", "Bamboo Field", "Stump Field", "Pepper Patch", "Coconut Field" },
        Default = "Pine Tree Forest",
        Searchable = true,
        Callback = function(v) StatusHUD:SetLine("field", "Field", v) end,
    })
    FarmFolder:AddDropdown({
        Name = "Priority Tokens",
        Options = { "Blue Boost", "Balloons", "Bubbles", "Inspire", "Melody", "Focus", "Baby Love", "Fuzz Bombs" },
        Default = { "Blue Boost", "Melody", "Baby Love" },
        Multi = true,
        Searchable = true,
    })
    local Row = FarmFolder:AddHorizontalAlignment()
    Row:AddButton({ Name = "Pick Bees", Style = "Secondary", Callback = function() BeeModal:Open() end })
    Row:AddButton({ Name = "Amulet Setup", Style = "Secondary", Callback = function() AmuletModal:Open() end })

    local CfgSec = Config:AddSection({ Title = "Profiles", Side = "Full" })
    CfgSec:AddTextBox({ Name = "Profile Name", Placeholder = "blue_hive_v2" })
    local CfgRow = CfgSec:AddHorizontalAlignment()
    CfgRow:AddButton({ Name = "Save", Style = "Primary", Callback = function() Window:Notify({ Title = "Saved", Description = "Profile saved." }) end })
    CfgRow:AddButton({ Name = "Load", Style = "Secondary" })
    CfgRow:AddButton({ Name = "Delete", Style = "Danger" })

    return Window
end

return SableUI
