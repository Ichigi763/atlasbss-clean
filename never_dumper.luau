-- Never Complete Multi-Snapshot Dumper (safe & filtered for Atlas + BSS)
-- Saves every dump into never_dumps/dump_N_timestamp.json + never_dumps/index.json + never_all_dumps.json

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

local DUMP_DIR = "never_dumps"
local INDEX_FILE = DUMP_DIR .. "/index.json"
local MASTER_FILE = "never_all_dumps.json"

local SKIP_CORE_GUIS = {
    RobloxGui = true, TopBarApp = true, ThemeProvider = true, PurchasePrompt = true,
    RobloxPromptGui = true, PlayerList = true, CoreScriptLocalization = true,
    DevConsoleMaster = true, BubbleChat = true, Chat = true, TeleportGui = true,
    HeadsetDisconnectedDialog = true, RobloxLoadingGui = true, NeverDumperUI = true,
    NeverV03 = true, NeverMobileToggle = true, NeverConsole = true,
}

local function ensureDir()
    if type(makefolder) == "function" then
        pcall(makefolder, DUMP_DIR)
    end
end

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

local function cleanStr(s)
    if type(s) ~= "string" then return tostring(s) end
    -- strip control characters that can break JSONEncode
    return (string.gsub(s, "[%z\1-\8\11\12\14-\31]", ""))
end

local function sanitizeForJson(val, depth, seen)
    depth = depth or 0
    if depth > 6 then return "[MAX_DEPTH]" end
    local t = typeof(val)
    if t == "nil" or t == "boolean" then
        return val
    elseif t == "string" then
        return cleanStr(val)
    elseif t == "number" then
        if val ~= val or val == math.huge or val == -math.huge then
            return tostring(val)
        end
        return val
    elseif t == "Vector3" then
        return { x = math.floor(val.X * 100) / 100, y = math.floor(val.Y * 100) / 100, z = math.floor(val.Z * 100) / 100 }
    elseif t == "CFrame" then
        local p = val.Position
        return { x = math.floor(p.X * 100) / 100, y = math.floor(p.Y * 100) / 100, z = math.floor(p.Z * 100) / 100 }
    elseif t == "Color3" then
        return { r = math.floor(val.R * 255), g = math.floor(val.G * 255), b = math.floor(val.B * 255) }
    elseif t == "BrickColor" then
        return val.Name
    elseif t == "Instance" then
        return cleanStr(val:GetFullName())
    elseif type(val) == "table" then
        seen = seen or {}
        if seen[val] then return "[CYCLE]" end
        seen[val] = true
        local out = {}
        local isArray = true
        local maxN = 0
        local count = 0
        for k in pairs(val) do
            count += 1
            if type(k) ~= "number" or k < 1 or math.floor(k) ~= k then
                isArray = false
            elseif k > maxN then
                maxN = k
            end
        end
        if isArray and count == maxN and count > 0 then
            for i = 1, math.min(count, 200) do
                out[i] = sanitizeForJson(val[i], depth + 1, seen)
            end
        else
            local added = 0
            for k, v in pairs(val) do
                added += 1
                if added > 200 then break end
                out[cleanStr(tostring(k))] = sanitizeForJson(v, depth + 1, seen)
            end
        end
        seen[val] = nil
        return out
    end
    return cleanStr(tostring(val))
end

local function dumpAttributes(inst)
    local ok, attrs = pcall(function() return inst:GetAttributes() end)
    if ok and type(attrs) == "table" and next(attrs) ~= nil then
        return sanitizeForJson(attrs, 0)
    end
    return nil
end

local function dumpInstanceTree(root, maxDepth, depth, nodeBudget)
    depth = depth or 0
    nodeBudget = nodeBudget or { count = 0, limit = 2500 }
    if not root or depth > maxDepth or nodeBudget.count >= nodeBudget.limit then return nil end
    local out = {}
    for _, ch in ipairs(root:GetChildren()) do
        nodeBudget.count += 1
        if nodeBudget.count > nodeBudget.limit then break end
        local entry = { name = cleanStr(ch.Name), class = ch.ClassName }
        local attrs = dumpAttributes(ch)
        if attrs then entry.attrs = attrs end

        if ch:IsA("TextLabel") or ch:IsA("TextButton") or ch:IsA("TextBox") then
            entry.text = cleanStr(ch.Text)
            entry.visible = ch.Visible
            local okPos, pos = pcall(function() return ch.AbsolutePosition end)
            if okPos and pos and pos.X == pos.X and pos.Y == pos.Y and pos.X ~= math.huge and pos.X ~= -math.huge and pos.Y ~= math.huge and pos.Y ~= -math.huge then
                entry.pos = { x = math.floor(pos.X), y = math.floor(pos.Y) }
            end
        elseif ch:IsA("ImageLabel") or ch:IsA("ImageButton") then
            entry.image = cleanStr(ch.Image)
            entry.visible = ch.Visible
        elseif ch:IsA("BillboardGui") then
            entry.enabled = ch.Enabled
        elseif ch:IsA("GuiObject") then
            entry.visible = ch.Visible
        elseif ch:IsA("ValueBase") then
            pcall(function() entry.value = sanitizeForJson((ch :: any).Value, 0) end)
        end

        if depth < maxDepth and #ch:GetChildren() > 0 then
            local sub = dumpInstanceTree(ch, maxDepth, depth + 1, nodeBudget)
            if sub and #sub > 0 then entry.children = sub end
        end
        table.insert(out, entry)
    end
    return out
end

local function looksLikeAtlasGui(gui)
    local ok, found = pcall(function() return gui:FindFirstChild("Atlas", true) end)
    if ok and found then return true end
    local ok2, hit = pcall(function()
        for _, d in ipairs(gui:GetDescendants()) do
            if d:IsA("TextLabel") or d:IsA("TextButton") then
                local t = d.Text
                if type(t) == "string" and (string.find(t, "Atlas", 1, true) or string.find(t, "Honey per Hour", 1, true)) then
                    return true
                end
            end
        end
        return false
    end)
    return ok2 and hit == true
end

local function dumpUiLite(root, maxDepth, depth, budget)
    depth = depth or 0
    budget = budget or { count = 0, limit = 4000 }
    if not root or depth > maxDepth or budget.count >= budget.limit then return nil end
    local out = {}
    for _, ch in ipairs(root:GetChildren()) do
        budget.count += 1
        if budget.count > budget.limit then break end
        local entry = { name = cleanStr(ch.Name), class = ch.ClassName }
        if ch:IsA("TextLabel") or ch:IsA("TextButton") or ch:IsA("TextBox") then
            entry.text = cleanStr(ch.Text)
            entry.visible = ch.Visible
        elseif ch:IsA("ImageLabel") or ch:IsA("ImageButton") then
            entry.image = cleanStr(ch.Image)
            entry.visible = ch.Visible
        elseif ch:IsA("GuiObject") then
            entry.visible = ch.Visible
        end
        if depth < maxDepth and #ch:GetChildren() > 0 then
            local sub = dumpUiLite(ch, maxDepth, depth + 1, budget)
            if sub and #sub > 0 then entry.children = sub end
        end
        table.insert(out, entry)
    end
    return out
end

local function collectAtlasAndPlayerUI()
    local uiRoots = {}
    local foundAtlas = false
    local function tryAddGui(child, labelName)
        if not looksLikeAtlasGui(child) then return end
        local obj = {
            parent = labelName,
            name = cleanStr(child.Name),
            class = child.ClassName,
            isAtlas = true,
            enabled = if child:IsA("ScreenGui") then child.Enabled elseif child:IsA("GuiObject") then child.Visible else nil,
            tree = dumpUiLite(child, 12, 0, { count = 0, limit = 4000 }),
        }
        local okEnc, err = pcall(function() return HttpService:JSONEncode(obj) end)
        if okEnc then
            foundAtlas = true
            table.insert(uiRoots, obj)
        else
            table.insert(uiRoots, { parent = labelName, name = cleanStr(child.Name), error = cleanStr(tostring(err)) })
        end
    end

    if type(gethui) == "function" then
        local ok, hui = pcall(gethui)
        if ok and hui then
            for _, child in ipairs(hui:GetChildren()) do
                if not SKIP_CORE_GUIS[child.Name] then
                    tryAddGui(child, "gethui")
                end
            end
        end
    end
    for _, child in ipairs(CoreGui:GetChildren()) do
        if not SKIP_CORE_GUIS[child.Name] then
            tryAddGui(child, "CoreGui")
        end
    end
    local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if pg then
        for _, child in ipairs(pg:GetChildren()) do
            if not SKIP_CORE_GUIS[child.Name] then
                tryAddGui(child, "PlayerGui")
            end
        end
    end

    return { executorGuis = uiRoots, foundAtlas = foundAtlas }
end

local function collectRemotes()
    local remotes = {}
    for _, desc in ipairs(ReplicatedStorage:GetDescendants()) do
        if desc:IsA("RemoteEvent") or desc:IsA("RemoteFunction") or desc:IsA("BindableEvent") or desc:IsA("BindableFunction") then
            table.insert(remotes, {
                name = cleanStr(desc.Name),
                class = desc.ClassName,
                path = cleanStr(desc:GetFullName()),
            })
        end
    end
    return remotes
end

local function collectPlayerStats()
    local evFolder = ReplicatedStorage:FindFirstChild("Events")
    local ret = evFolder and evFolder:FindFirstChild("RetrievePlayerStats")
    if not ret or not ret:IsA("RemoteFunction") then
        return { error = "RetrievePlayerStats not found" }
    end
    local ok, res = pcall(function() return ret:InvokeServer() end)
    if not ok or type(res) ~= "table" then
        return { error = cleanStr(tostring(res)) }
    end
    return sanitizeForJson(res, 0)
end

local function collectWorldData()
    local function sampleFolder(inst, maxChildren, maxDepth)
        if not inst then return nil end
        local list = {}
        for i, ch in ipairs(inst:GetChildren()) do
            if i > maxChildren then break end
            local item = { name = cleanStr(ch.Name), class = ch.ClassName }
            local attrs = dumpAttributes(ch)
            if attrs then item.attrs = attrs end
            if ch:IsA("BasePart") then
                item.pos = sanitizeForJson(ch.Position, 0)
                item.size = sanitizeForJson(ch.Size, 0)
                item.brickColor = ch.BrickColor.Name
            end
            if maxDepth > 0 and #ch:GetChildren() > 0 then
                item.children = dumpInstanceTree(ch, maxDepth, 1, { count = 0, limit = 150 })
            end
            table.insert(list, item)
        end
        return list
    end

    local myHive = nil
    local honeycombs = Workspace:FindFirstChild("Honeycombs")
    if honeycombs and LocalPlayer then
        for _, hive in ipairs(honeycombs:GetChildren()) do
            local owner = hive:FindFirstChild("Owner")
            if owner and owner:IsA("ObjectValue") and owner.Value == LocalPlayer then
                myHive = dumpInstanceTree(hive, 3, 0, { count = 0, limit = 400 })
                break
            end
        end
    end

    return {
        planters = sampleFolder(Workspace:FindFirstChild("Planters"), 30, 3),
        toys = sampleFolder(Workspace:FindFirstChild("Toys"), 60, 2),
        monsterSpawners = sampleFolder(Workspace:FindFirstChild("MonsterSpawners"), 60, 3),
        monsters = sampleFolder(Workspace:FindFirstChild("Monsters"), 30, 2),
        sprouts = sampleFolder(Workspace:FindFirstChild("Sprouts"), 30, 2),
        happenings = sampleFolder(Workspace:FindFirstChild("Happenings"), 30, 2),
        particles = sampleFolder(Workspace:FindFirstChild("Particles"), 60, 1),
        collectibles = sampleFolder(Workspace:FindFirstChild("Collectibles"), 60, 1),
        gadgets = sampleFolder(Workspace:FindFirstChild("Gadgets"), 40, 2),
        flowerZones = sampleFolder(Workspace:FindFirstChild("FlowerZones"), 30, 0),
        myHive = myHive,
    }
end

local function safeEncodePart(name, fn)
    local okRun, data = pcall(fn)
    if not okRun then
        return { error = "collect_" .. name .. ": " .. cleanStr(tostring(data)) }
    end
    local okEnc, err = pcall(function() return HttpService:JSONEncode(data) end)
    if not okEnc then
        return { error = "encode_" .. name .. "_failed: " .. cleanStr(tostring(err)) }
    end
    return data
end

local function takeDump(tag)
    ensureDir()
    local ts = os.time()

    local manifest = { files = {}, count = 0 }
    local rawIdx = safeRead(INDEX_FILE)
    if rawIdx and rawIdx ~= "" then
        local ok, parsed = pcall(function() return HttpService:JSONDecode(rawIdx) end)
        if ok and type(parsed) == "table" and type(parsed.files) == "table" then
            manifest = parsed
        end
    end

    local idx = #manifest.files + 1
    local fileName = string.format("%s/dump_%03d_%d.json", DUMP_DIR, idx, ts)

    local snapshot = {
        index = idx,
        timestamp = ts,
        tag = tag or ("page_" .. tostring(idx)),
        account = LocalPlayer and LocalPlayer.Name or "unknown",
        ui = safeEncodePart("ui", collectAtlasAndPlayerUI),
        remotes = safeEncodePart("remotes", collectRemotes),
        playerStats = safeEncodePart("playerStats", collectPlayerStats),
        world = safeEncodePart("world", collectWorldData),
    }

    local okOne, oneJson = pcall(function() return HttpService:JSONEncode(snapshot) end)
    local wroteOk = false
    if okOne and oneJson then
        wroteOk = safeWrite(fileName, oneJson)
    else
        safeWrite(DUMP_DIR .. "/last_error.txt", tostring(oneJson))
    end

    table.insert(manifest.files, {
        index = idx,
        file = fileName,
        timestamp = ts,
        tag = snapshot.tag,
        wrote = wroteOk,
        bytes = okOne and oneJson and #oneJson or 0,
    })
    manifest.count = #manifest.files
    local okMan, manJson = pcall(function() return HttpService:JSONEncode(manifest) end)
    if okMan and manJson then
        safeWrite(INDEX_FILE, manJson)
    end

    local master = { dumps = {} }
    local rawMaster = safeRead(MASTER_FILE)
    if rawMaster and rawMaster ~= "" then
        local okM, parsedM = pcall(function() return HttpService:JSONDecode(rawMaster) end)
        if okM and type(parsedM) == "table" and type(parsedM.dumps) == "table" then
            master = parsedM
        end
    end
    table.insert(master.dumps, snapshot)
    local okAll, allJson = pcall(function() return HttpService:JSONEncode(master) end)
    if okAll and allJson then
        safeWrite(MASTER_FILE, allJson)
    end

    local hasAtlas = type(snapshot.ui) == "table" and snapshot.ui.foundAtlas == true
    return idx, fileName, wroteOk, okOne and oneJson and #oneJson or 0, hasAtlas
end

local parentGui = (type(gethui) == "function" and select(2, pcall(gethui))) or CoreGui
local old = parentGui:FindFirstChild("NeverDumperUI")
if old then old:Destroy() end

local sg = Instance.new("ScreenGui")
sg.Name = "NeverDumperUI"
sg.ResetOnSpawn = false
sg.Parent = parentGui

local box = Instance.new("Frame")
box.Size = UDim2.fromOffset(195, 74)
box.Position = UDim2.new(0, 14, 0.5, -37)
box.BackgroundColor3 = Color3.fromRGB(24, 26, 32)
box.BorderSizePixel = 0
box.Active = true
box.Draggable = true
box.Parent = sg

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = box

local tagBox = Instance.new("TextBox")
tagBox.Size = UDim2.new(1, -12, 0, 24)
tagBox.Position = UDim2.fromOffset(6, 6)
tagBox.BackgroundColor3 = Color3.fromRGB(38, 40, 48)
tagBox.TextColor3 = Color3.fromRGB(235, 235, 235)
tagBox.PlaceholderText = "Tag (e.g. planters_nectar)"
tagBox.Text = ""
tagBox.Font = Enum.Font.Gotham
tagBox.TextSize = 11
tagBox.ClearTextOnFocus = false
tagBox.Parent = box
local c1 = Instance.new("UICorner"); c1.CornerRadius = UDim.new(0, 5); c1.Parent = tagBox

local btn = Instance.new("TextButton")
btn.Size = UDim2.new(1, -12, 0, 32)
btn.Position = UDim2.fromOffset(6, 36)
btn.BackgroundColor3 = Color3.fromRGB(41, 74, 122)
btn.TextColor3 = Color3.fromRGB(255, 255, 255)
btn.Font = Enum.Font.GothamBold
btn.TextSize = 11
btn.Text = "DUMP ALL NOW"
btn.Parent = box
local c2 = Instance.new("UICorner"); c2.CornerRadius = UDim.new(0, 6); c2.Parent = btn

btn.MouseButton1Click:Connect(function()
    btn.Text = "DUMPING..."
    local tag = tagBox.Text ~= "" and tagBox.Text or nil
    local idx, _, wroteOk, bytes, hasAtlas = takeDump(tag)
    btn.Text = (wroteOk and ("OK #" .. tostring(idx) .. " (" .. (hasAtlas and "atlas:YES" or "atlas:NO") .. ", " .. math.floor(bytes / 1024) .. "KB)") or "ERR #" .. tostring(idx))
    task.delay(2.5, function()
        if btn and btn.Parent then
            btn.Text = "DUMP ALL NOW (#" .. tostring(idx + 1) .. ")"
        end
    end)
end)
