-- Safe Atlas UI dumper: only touches the executor's hidden GUI folder,
-- never walks CoreGui / the whole BSS PlayerGui (the old dumper crashed Roblox).
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local function isScreenGui(inst)
	local ok, res = pcall(function() return inst:IsA("ScreenGui") end)
	return ok and res
end

local function looksLikeAtlas(gui)
	if gui.Name == "NeverUI" or gui.Name == "NeverConsoleGui" or gui.Name == "NeverMobileToggle" then return nil end
	local ok, found = pcall(function() return gui:FindFirstChild("Atlas", true) end)
	if ok and found then return found end
	local ok2, found2 = pcall(function()
		for _, d in ipairs(gui:GetDescendants()) do
			if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
				local t = d.Text
				if type(t) == "string" and (t:find("Atlas v1.0") or t:find("Honey per Hour")) then
					return d
				end
			end
		end
	end)
	if ok2 then return found2 end
end

local candidates = {}
local function collect(container, label)
	if not container then return end
	local ok, kids = pcall(function() return container:GetChildren() end)
	if not ok then return end
	for _, ch in ipairs(kids) do
		if isScreenGui(ch) then
			table.insert(candidates, { gui = ch, root = label })
		end
	end
end

if gethui then pcall(function() collect(gethui(), "gethui") end) end
if #candidates == 0 then
	local lp = Players.LocalPlayer
	if lp then
		pcall(function() collect(lp:FindFirstChildOfClass("PlayerGui"), "PlayerGui") end)
	end
end

local probe = {}
local target
for _, c in ipairs(candidates) do
	local hit = looksLikeAtlas(c.gui)
	table.insert(probe, c.root .. "/" .. c.gui.Name .. (hit and " <== ATLAS" or ""))
	if hit and not target then target = c end
end
print("[NeverDump] " .. table.concat(probe, " | "))

local function serColor(c) return { math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255) } end
local function serUDim2(u) return { u.X.Scale, u.X.Offset, u.Y.Scale, u.Y.Offset } end
local function serUDim(u) return { u.Scale, u.Offset } end

local function dumpInst(inst, depth)
	if depth > 40 then return nil end
	local node = { Name = inst.Name, ClassName = inst.ClassName }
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

	local kids = {}
	local ok = pcall(function()
		for _, ch in ipairs(inst:GetChildren()) do
			local sub = dumpInst(ch, depth + 1)
			if sub then table.insert(kids, sub) end
		end
	end)
	if #kids > 0 then node.Children = kids end
	return node
end

local function writeOut(name, data)
	for _, path in ipairs({ "/storage/emulated/0/Download/" .. name, "/sdcard/Download/" .. name, name }) do
		local ok = pcall(function() writefile(path, data) end)
		print("[NeverDump] write " .. path .. " ok=" .. tostring(ok))
	end
end

if target then
	local data = dumpInst(target.gui, 0)
	local json = HttpService:JSONEncode(data)
	local stamp = tostring(os.date("%H%M%S"))
	writeOut("atlas_ui_" .. stamp .. ".json", json)
	writeOut("atlas_ui_dump.json", json)
	print("[NeverDump] DUMPED " .. tostring(#json) .. " bytes from " .. target.root .. "/" .. target.gui.Name .. " as atlas_ui_" .. stamp .. ".json")
else
	writeOut("atlas_probe.txt", table.concat(probe, "\n"))
	print("[NeverDump] Atlas window not found. Probe saved.")
end
