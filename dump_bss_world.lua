-- Never / AtlasBSS World, Remotes, Items, Mobs & Particles Dumper
-- Run in Bee Swarm Simulator; writes bss_world_dump.json to executor workspace.
-- loadstring(game:HttpGet("https://raw.githubusercontent.com/Ichigi763/atlasbss-clean/main/dump_bss_world.lua"))()

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer

local function safeCall(fn, ...)
    local ok, res = pcall(fn, ...)
    if ok then
        return res
    end
    return nil
end

local function vec3ToTable(v)
    if typeof and typeof(v) == "Vector3" then
        return { x = math.floor(v.X * 100 + 0.5) / 100, y = math.floor(v.Y * 100 + 0.5) / 100, z = math.floor(v.Z * 100 + 0.5) / 100 }
    elseif type(v) == "table" and v.X ~= nil then
        return { x = v.X, y = v.Y, z = v.Z }
    end
    return nil
end

local function colorToTable(c)
    if typeof and typeof(c) == "Color3" then
        return { r = math.floor(c.R * 255 + 0.5), g = math.floor(c.G * 255 + 0.5), b = math.floor(c.B * 255 + 0.5) }
    end
    return nil
end

local function getPosAndSize(inst)
    local pos, size = nil, nil
    safeCall(function()
        if inst:IsA("BasePart") then
            pos = inst.Position
            size = inst.Size
        elseif inst:IsA("Model") then
            local cf, sz = inst:GetBoundingBox()
            pos = cf.Position
            size = sz
        elseif inst:IsA("Attachment") then
            pos = inst.WorldPosition
        end
    end)
    return vec3ToTable(pos), vec3ToTable(size)
end

local function getAttributesSafe(inst)
    local out = nil
    safeCall(function()
        if type(inst.GetAttributes) == "function" then
            local attrs = inst:GetAttributes()
            if type(attrs) == "table" and next(attrs) ~= nil then
                out = {}
                for k, v in pairs(attrs) do
                    local t = type(v)
                    if t == "string" or t == "number" or t == "boolean" then
                        out[tostring(k)] = v
                    else
                        out[tostring(k)] = tostring(v)
                    end
                end
            end
        end
    end)
    return out
end

local function collectTextsAndTextures(inst, maxItems)
    local texts = {}
    local textures = {}
    local prompts = {}
    local limit = maxItems or 20
    safeCall(function()
        for _, desc in ipairs(inst:GetDescendants()) do
            if #texts < limit and (desc:IsA("TextLabel") or desc:IsA("TextButton")) then
                local txt = tostring(desc.Text or "")
                if txt ~= "" then
                    table.insert(texts, { name = desc.Name, text = txt })
                end
            elseif #textures < limit and (desc:IsA("Decal") or desc:IsA("Texture") or desc:IsA("ImageLabel")) then
                local tex = desc:IsA("ImageLabel") and desc.Image or desc.Texture
                if tex and tex ~= "" then
                    table.insert(textures, { name = desc.Name, class = desc.ClassName, id = tostring(tex) })
                end
            elseif #textures < limit and desc:IsA("ParticleEmitter") then
                table.insert(textures, { name = desc.Name, class = "ParticleEmitter", id = tostring(desc.Texture) })
            elseif #prompts < limit and (desc:IsA("ProximityPrompt") or desc:IsA("ClickDetector")) then
                table.insert(prompts, { name = desc.Name, class = desc.ClassName, action = desc:IsA("ProximityPrompt") and desc.ActionText or nil })
            end
        end
    end)
    return (#texts > 0 and texts or nil), (#textures > 0 and textures or nil), (#prompts > 0 and prompts or nil)
end

local function dumpInstanceEntry(inst, includeDescendants)
    local pos, size = getPosAndSize(inst)
    local entry = {
        name = inst.Name,
        class = inst.ClassName,
        pos = pos,
        size = size,
        attrs = getAttributesSafe(inst),
    }
    safeCall(function()
        if inst:IsA("BasePart") then
            entry.color = colorToTable(inst.Color)
            entry.brickColor = inst.BrickColor and inst.BrickColor.Name or nil
            entry.transparency = math.floor(inst.Transparency * 100 + 0.5) / 100
            entry.canCollide = inst.CanCollide
            entry.canTouch = inst.CanTouch
        elseif inst:IsA("Humanoid") then
            entry.health = inst.Health
            entry.maxHealth = inst.MaxHealth
        elseif inst:IsA("ValueBase") then
            entry.value = tostring(inst.Value)
        end
    end)
    if includeDescendants then
        local texts, textures, prompts = collectTextsAndTextures(inst, 15)
        entry.texts = texts
        entry.textures = textures
        entry.prompts = prompts
    end
    return entry
end

local function dumpFolderChildren(parent, name, includeDescendants, maxCount)
    local out = {}
    local target = parent and parent:FindFirstChild(name)
    if not target then
        return out
    end
    local limit = maxCount or 300
    for _, child in ipairs(target:GetChildren()) do
        if #out >= limit then
            break
        end
        table.insert(out, dumpInstanceEntry(child, includeDescendants))
    end
    return out
end

local function dumpTree(root, depth, maxDepth)
    if not root or depth > maxDepth then
        return nil
    end
    local node = {
        name = root.Name,
        class = root.ClassName,
    }
    if depth < maxDepth then
        local children = {}
        for _, c in ipairs(root:GetChildren()) do
            table.insert(children, dumpTree(c, depth + 1, maxDepth))
        end
        if #children > 0 then
            node.children = children
        end
    end
    return node
end

local dump = {
    meta = {
        placeId = game.PlaceId,
        jobId = game.JobId,
        clockTime = safeCall(function() return Lighting.ClockTime end),
        timestamp = os.time(),
        playerName = LocalPlayer and LocalPlayer.Name or nil,
    },
    events = {},
    replicatedTree = {},
    flowerZones = dumpFolderChildren(Workspace, "FlowerZones", true, 100),
    toys = dumpFolderChildren(Workspace, "Toys", true, 200),
    gates = dumpFolderChildren(Workspace, "Gates", true, 100),
    npcs = dumpFolderChildren(Workspace, "NPCs", true, 100),
    monsterSpawners = dumpFolderChildren(Workspace, "MonsterSpawners", true, 150),
    monsters = dumpFolderChildren(Workspace, "Monsters", true, 150),
    particles = dumpFolderChildren(Workspace, "Particles", true, 250),
    collectibles = dumpFolderChildren(Workspace, "Collectibles", true, 250),
    sprouts = dumpFolderChildren(Workspace, "Sprouts", true, 100),
    hiddenStickers = dumpFolderChildren(Workspace, "HiddenStickers", true, 150),
    balloons = dumpFolderChildren(Workspace, "Balloons", true, 150),
    planters = dumpFolderChildren(Workspace, "Planters", true, 100),
    fieldDecos = dumpFolderChildren(Workspace, "FieldDecos", true, 150),
    happenings = {},
    honeycombs = {},
    decorations = {},
    player = {},
}

-- 1. ReplicatedStorage.Events & tree
safeCall(function()
    local events = ReplicatedStorage:FindFirstChild("Events")
    if events then
        for _, desc in ipairs(events:GetDescendants()) do
            table.insert(dump.events, {
                name = desc.Name,
                class = desc.ClassName,
                path = desc:GetFullName(),
            })
        end
    end
    for _, child in ipairs(ReplicatedStorage:GetChildren()) do
        table.insert(dump.replicatedTree, dumpTree(child, 1, 2))
    end
end)

-- 2. Happenings subfolders (Puffshrooms, Fireflies, etc.)
safeCall(function()
    local happenings = Workspace:FindFirstChild("Happenings")
    if happenings then
        for _, sub in ipairs(happenings:GetChildren()) do
            local subList = {}
            for _, item in ipairs(sub:GetChildren()) do
                table.insert(subList, dumpInstanceEntry(item, true))
            end
            dump.happenings[sub.Name] = {
                class = sub.ClassName,
                count = #subList,
                items = subList,
            }
        end
    end
end)

-- 3. Honeycombs (Hives)
safeCall(function()
    local hives = Workspace:FindFirstChild("Honeycombs")
    if hives then
        for _, hive in ipairs(hives:GetChildren()) do
            local ownerVal = hive:FindFirstChild("Owner")
            local spawnPos = hive:FindFirstChild("SpawnPos")
            local cells = hive:FindFirstChild("Cells")
            table.insert(dump.honeycombs, {
                name = hive.Name,
                owner = ownerVal and tostring(ownerVal.Value) or nil,
                spawnPos = spawnPos and getPosAndSize(spawnPos) or nil,
                cellsCount = cells and #cells:GetChildren() or 0,
            })
        end
    end
end)

-- 4. Decorations (top-level names + special safezone/portal targets)
safeCall(function()
    local decos = Workspace:FindFirstChild("Decorations")
    if decos then
        for _, child in ipairs(decos:GetChildren()) do
            local entry = { name = child.Name, class = child.ClassName }
            if child.Name == "Diamond Mask Hall" or child.Name == "30BeeZone" or string.find(string.lower(child.Name), "cannon", 1, true) then
                entry.tree = dumpTree(child, 1, 2)
            end
            table.insert(dump.decorations, entry)
        end
    end
end)

-- 5. Player stats, tools & Gui item/token clues
safeCall(function()
    if not LocalPlayer then return end
    local coreStats = LocalPlayer:FindFirstChild("CoreStats")
    if coreStats then
        dump.player.coreStats = {}
        for _, v in ipairs(coreStats:GetChildren()) do
            table.insert(dump.player.coreStats, { name = v.Name, class = v.ClassName, value = safeCall(function() return v.Value end) })
        end
    end
    local char = LocalPlayer.Character
    local tool = char and char:FindFirstChildOfClass("Tool")
    if tool then
        dump.player.equippedTool = dumpTree(tool, 1, 2)
    end
    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if pg then
        local guiNames = {}
        for _, child in ipairs(pg:GetChildren()) do
            table.insert(guiNames, { name = child.Name, class = child.ClassName })
        end
        dump.player.playerGuiTop = guiNames
    end
end)

local okEncode, jsonStr = pcall(HttpService.JSONEncode, HttpService, dump)
if okEncode and type(jsonStr) == "string" then
    if type(writefile) == "function" then
        writefile("bss_world_dump.json", jsonStr)
        print(string.format(
            "[BSSWorldDump] Saved %d bytes to bss_world_dump.json | events=%d fields=%d toys=%d monsters=%d spawners=%d particles=%d collectibles=%d",
            #jsonStr, #dump.events, #dump.flowerZones, #dump.toys, #dump.monsters, #dump.monsterSpawners, #dump.particles, #dump.collectibles
        ))
    else
        print("[BSSWorldDump] writefile unavailable; JSON length=" .. tostring(#jsonStr))
    end
else
    warn("[BSSWorldDump] JSONEncode failed: " .. tostring(jsonStr))
end
