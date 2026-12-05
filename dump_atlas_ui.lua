-- Atlas Live UI Dumper for Real.exe
-- Run this AFTER Atlas BSS has loaded and its UI is visible.
-- Saves full GUI hierarchy, colors, fonts, corners, strokes, sizes, and rbxassetid icons to atlas_ui_dump.json

local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")

local function serColor(c)
    return { math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255) }
end

local function serUDim2(u)
    return { u.X.Scale, u.X.Offset, u.Y.Scale, u.Y.Offset }
end

local function serUDim(u)
    return { u.Scale, u.Offset }
end

local function dumpInst(inst, depth)
    if depth > 14 then return nil end
    local node = {
        Name = inst.Name,
        ClassName = inst.ClassName,
    }
    pcall(function()
        if inst:IsA("GuiObject") then
            node.Visible = inst.Visible
            node.Position = serUDim2(inst.Position)
            node.Size = serUDim2(inst.Size)
            node.AnchorPoint = { inst.AnchorPoint.X, inst.AnchorPoint.Y }
            node.BackgroundColor3 = serColor(inst.BackgroundColor3)
            node.BackgroundTransparency = inst.BackgroundTransparency
            node.BorderSizePixel = inst.BorderSizePixel
            node.ZIndex = inst.ZIndex
            node.LayoutOrder = inst.LayoutOrder
            node.ClipsDescendants = inst.ClipsDescendants
        end
        if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
            node.Text = inst.Text
            node.TextColor3 = serColor(inst.TextColor3)
            node.TextSize = inst.TextSize
            node.Font = tostring(inst.Font)
            node.TextXAlignment = tostring(inst.TextXAlignment)
            node.TextYAlignment = tostring(inst.TextYAlignment)
        end
        if inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
            node.Image = inst.Image
            node.ImageColor3 = serColor(inst.ImageColor3)
            node.ImageTransparency = inst.ImageTransparency
            node.ScaleType = tostring(inst.ScaleType)
        end
        if inst:IsA("ScrollingFrame") then
            node.CanvasSize = serUDim2(inst.CanvasSize)
            node.ScrollBarThickness = inst.ScrollBarThickness
        end
        if inst:IsA("UICorner") then
            node.CornerRadius = serUDim(inst.CornerRadius)
        end
        if inst:IsA("UIStroke") then
            node.Color = serColor(inst.Color)
            node.Thickness = inst.Thickness
            node.Transparency = inst.Transparency
        end
        if inst:IsA("UIListLayout") then
            node.FillDirection = tostring(inst.FillDirection)
            node.Padding = serUDim(inst.Padding)
            node.SortOrder = tostring(inst.SortOrder)
        end
        if inst:IsA("UIPadding") then
            node.PaddingTop = serUDim(inst.PaddingTop)
            node.PaddingBottom = serUDim(inst.PaddingBottom)
            node.PaddingLeft = serUDim(inst.PaddingLeft)
            node.PaddingRight = serUDim(inst.PaddingRight)
        end
    end)

    local children = {}
    for _, ch in ipairs(inst:GetChildren()) do
        local sub = dumpInst(ch, depth + 1)
        if sub then table.insert(children, sub) end
    end
    if #children > 0 then
        node.Children = children
    end
    return node
end

local roots = {}
local function scanRoot(container, label)
    if not container then return end
    for _, ch in ipairs(container:GetChildren()) do
        if ch:IsA("ScreenGui") and ch.Name ~= "CoreScriptLocalization" and ch.Name ~= "TeleportGui" then
            if label == "PlayerGui" and ch.Name == "ScreenGui" then
                continue
            end
            table.insert(roots, {
                Root = label,
                Gui = dumpInst(ch, 0),
            })
        end
    end
end

if gethui then
    pcall(function() scanRoot(gethui(), "gethui") end)
end
pcall(function() scanRoot(CoreGui, "CoreGui") end)
pcall(function()
    local rg = CoreGui:FindFirstChild("RobloxGui")
    if rg then
        for _, ch in ipairs(rg:GetChildren()) do
            if (ch:IsA("ScreenGui") or ch:IsA("Frame")) and not ch.Name:match("^(CoreScripts|TopBar|PlayerList|Health|Backpack|Emotes|Chat)") then
                table.insert(roots, {
                    Root = "CoreGui.RobloxGui",
                    Gui = dumpInst(ch, 0),
                })
            end
        end
    end
end)
if Players.LocalPlayer then
    local pg = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if pg then scanRoot(pg, "PlayerGui") end
end

local json = HttpService:JSONEncode(roots)
writefile("atlas_ui_dump.json", json)
print("[AtlasUIDump] Saved " .. tostring(#roots) .. " ScreenGuis (" .. tostring(#json) .. " bytes) to atlas_ui_dump.json")
