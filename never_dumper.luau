-- Never Multi-Snapshot Dumper (preserves all previous dumps in never_all_dumps.json)
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

local MASTER_FILE = "never_all_dumps.json"

local function safeRead(path)
    if type(readfile) ~= "function" then return nil end
    local ok, res = pcall(readfile, path)
    return ok and res or nil
end

local function safeWrite(path, content)
    if type(writefile) ~= "function" then return false end
    local ok = pcall(writefile, path, content)
    return ok
end

local function dumpInstanceTree(root, maxDepth, depth, out)
    depth = depth or 0
    out = out or {}
    if not root or depth > maxDepth then return out end
    for _, ch in ipairs(root:GetChildren()) do
        local entry = { name = ch.Name, class = ch.ClassName }
        if ch:IsA("TextLabel") or ch:IsA("TextButton") or ch:IsA("TextBox") then
            entry.text = ch.Text
            entry.visible = ch.Visible
            local okPos, pos = pcall(function() return ch.AbsolutePosition end)
            if okPos and pos then
                entry.pos = { x = math.floor(pos.X), y = math.floor(pos.Y) }
            end
        elseif ch:IsA("ImageLabel") or ch:IsA("ImageButton") then
            entry.image = ch.Image
            entry.visible = ch.Visible
        end
        if depth < maxDepth and #ch:GetChildren() > 0 then
            local sub = dumpInstanceTree(ch, maxDepth, depth + 1, {})
            if #sub > 0 then entry.children = sub end
        end
        table.insert(out, entry)
    end
    return out
end

local function collectUIRoots()
    local uiRoots = {}
    local candidates = { CoreGui }
    if type(gethui) == "function" then
        local ok, hui = pcall(gethui)
        if ok and hui then table.insert(candidates, hui) end
    end
    local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if pg then table.insert(candidates, pg) end

    for _, root in ipairs(candidates) do
        for _, gui in ipairs(root:GetChildren()) do
            if gui:IsA("ScreenGui") and gui.Name ~= "NeverDumperUI" then
                table.insert(uiRoots, {
                    parent = root.Name,
                    name = gui.Name,
                    enabled = gui.Enabled,
                    tree = dumpInstanceTree(gui, 7, 0, {}),
                })
            end
        end
    end
    return uiRoots
end

local function collectWorldAndEvents()
    local events = {}
    local evFolder = ReplicatedStorage:FindFirstChild("Events")
    if evFolder then
        for _, ev in ipairs(evFolder:GetChildren()) do
            table.insert(events, { name = ev.Name, class = ev.ClassName })
        end
    end

    local function childNames(inst)
        local t = {}
        if inst then
            for _, c in ipairs(inst:GetChildren()) do
                table.insert(t, { name = c.Name, class = c.ClassName })
            end
        end
        return t
    end

    local happenings = Workspace:FindFirstChild("Happenings")
    local stats = nil
    if evFolder then
        local ret = evFolder:FindFirstChild("RetrievePlayerStats")
        if ret and ret:IsA("RemoteFunction") then
            local ok, res = pcall(function() return ret:InvokeServer() end)
            if ok and type(res) == "table" then
                stats = {
                    Quests = res.Quests,
                    Badges = res.Badges,
                    Planters = res.Planters,
                    Nectars = res.Nectars,
                }
            end
        end
    end

    return {
        events = events,
        particles = childNames(Workspace:FindFirstChild("Particles")),
        planters = childNames(Workspace:FindFirstChild("Planters")),
        happenings = happenings and dumpInstanceTree(happenings, 2, 0, {}) or {},
        playerStats = stats,
    }
end

local function takeDump(tag)
    local store = { dumps = {} }
    local raw = safeRead(MASTER_FILE)
    if raw and raw ~= "" then
        local ok, parsed = pcall(function() return HttpService:JSONDecode(raw) end)
        if ok and type(parsed) == "table" and type(parsed.dumps) == "table" then
            store = parsed
        end
    end

    local idx = #store.dumps + 1
    local snapshot = {
        index = idx,
        timestamp = os.time(),
        tag = tag or ("dump_" .. tostring(idx)),
        ui = collectUIRoots(),
        world = collectWorldAndEvents(),
    }
    table.insert(store.dumps, snapshot)

    local okEnc, encoded = pcall(function() return HttpService:JSONEncode(store) end)
    if okEnc and encoded then
        safeWrite(MASTER_FILE, encoded)
    end
    local okOne, oneEnc = pcall(function() return HttpService:JSONEncode(snapshot) end)
    if okOne and oneEnc then
        safeWrite("never_dump_" .. tostring(idx) .. ".json", oneEnc)
    end
    return idx
end

-- Create small floating DUMP button so you can capture every Atlas page without overwriting
local parentGui = (type(gethui) == "function" and select(2, pcall(gethui))) or CoreGui
local old = parentGui:FindFirstChild("NeverDumperUI")
if old then old:Destroy() end

local sg = Instance.new("ScreenGui")
sg.Name = "NeverDumperUI"
sg.ResetOnSpawn = false
sg.Parent = parentGui

local btn = Instance.new("TextButton")
btn.Size = UDim2.fromOffset(160, 36)
btn.Position = UDim2.new(0, 14, 0.5, -18)
btn.BackgroundColor3 = Color3.fromRGB(30, 32, 38)
btn.TextColor3 = Color3.fromRGB(255, 255, 255)
btn.Font = Enum.Font.GothamBold
btn.TextSize = 13
btn.Text = "DUMP NOW (#1)"
btn.Active = true
btn.Draggable = true
btn.Parent = sg

local c = Instance.new("UICorner")
c.CornerRadius = UDim.new(0, 6)
c.Parent = btn

btn.MouseButton1Click:Connect(function()
    btn.Text = "DUMPING..."
    local idx = takeDump("page_" .. tostring(os.time()))
    btn.Text = "SAVED #" .. tostring(idx) .. " (NEXT)"
end)
