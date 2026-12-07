-- 🎄 GINGERSCOPE SPAWNER v3
-- Правильный: ищет Gun, не меняет Mesh, ищет TextureId

local player = game.Players.LocalPlayer
local ws = game:GetService("Workspace")
local rs = game:GetService("ReplicatedStorage")

-- GUI
local old = game.CoreGui:FindFirstChild("FinderGUI")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "FinderGUI"
gui.Parent = game.CoreGui

local frame = Instance.new("Frame")
frame.Parent = gui
frame.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
frame.Position = UDim2.new(0.05, 0, 0.05, 0)
frame.Size = UDim2.new(0, 450, 0, 600)
frame.Active = true
frame.Draggable = true
frame.BorderSizePixel = 0

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Parent = frame
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(255, 200, 0)
title.TextSize = 14
title.Font = Enum.Font.GothamBold
title.Text = "🎄 Gingerscope v3 (Gun fix)"

local scroll = Instance.new("ScrollingFrame")
scroll.Parent = frame
scroll.Position = UDim2.new(0.03, 0, 0, 32)
scroll.Size = UDim2.new(0.94, 0, 1, -38)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.ScrollBarThickness = 4

local layout = Instance.new("UIListLayout")
layout.Parent = scroll
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 2)

local count = 0
local function log(text, color)
    local label = Instance.new("TextLabel")
    label.Parent = scroll
    label.Size = UDim2.new(1, 0, 0, 16)
    label.BackgroundTransparency = 1
    label.TextColor3 = color or Color3.new(1,1,1)
    label.TextSize = 10
    label.Font = Enum.Font.Code
    label.Text = text
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.LayoutOrder = count
    count = count + 1
end

local Y = Color3.fromRGB(255, 200, 0)
local C = Color3.fromRGB(0, 200, 255)
local O = Color3.fromRGB(255, 180, 50)
local R = Color3.fromRGB(255, 80, 80)
local G = Color3.fromRGB(100, 255, 100)

-- ========== ШАГ 1: Читаем Sync.Item.Gingerscope ==========
log("=== STEP 1: Sync.Item.Gingerscope ===", Y)

local gingerscopeData = nil

local ok1, err1 = pcall(function()
    local sync = require(rs.Database.Sync)
    local item = sync.Item["Gingerscope"]
    if not item then
        log("❌ Gingerscope NOT in Sync.Item!", R)
        return
    end
    gingerscopeData = item
    
    log("ALL fields:", C)
    for k, v in pairs(item) do
        local valStr = tostring(v)
        if #valStr > 80 then valStr = valStr:sub(1,80).."..." end
        if type(v) == "table" then
            log("  " .. k .. " [table]:", O)
            for k2, v2 in pairs(v) do
                local v2Str = tostring(v2)
                if #v2Str > 70 then v2Str = v2Str:sub(1,70).."..." end
                log("    " .. k2 .. " = " .. v2Str, C)
            end
        else
            log("  " .. k .. " = " .. valStr, C)
        end
    end
end)
if not ok1 then log("ERR: " .. tostring(err1), R) end

-- ========== ШАГ 2: Читаем Sync.Item.DefaultGun ==========
log("", nil)
log("=== STEP 2: Sync.Item.DefaultGun ===", Y)

local defaultGunData = nil

local ok2, err2 = pcall(function()
    local sync = require(rs.Database.Sync)
    local item = sync.Item["DefaultGun"]
    if not item then
        log("DefaultGun not found, listing gun items...", O)
        local gunCount = 0
        for name, data in pairs(sync.Item) do
            if type(data) == "table" and data.ItemType == "Gun" then
                if gunCount < 5 then
                    log("  Gun: " .. name, C)
                    gunCount = gunCount + 1
                end
            end
        end
        return
    end
    defaultGunData = item
    
    log("DefaultGun fields:", C)
    for k, v in pairs(item) do
        local valStr = tostring(v)
        if #valStr > 80 then valStr = valStr:sub(1,80).."..." end
        if type(v) == "table" then
            log("  " .. k .. " [table]:", O)
            for k2, v2 in pairs(v) do
                local v2Str = tostring(v2)
                if #v2Str > 70 then v2Str = v2Str:sub(1,70).."..." end
                log("    " .. k2 .. " = " .. v2Str, C)
            end
        else
            log("  " .. k .. " = " .. valStr, C)
        end
    end
end)
if not ok2 then log("ERR: " .. tostring(err2), R) end

-- ========== ШАГ 3: Ищем Gun Tool ==========
log("", nil)
log("=== STEP 3: Finding GUN tool ===", Y)

local gunTool = nil

-- Ищем в Workspace
for _, d in ws:GetDescendants() do
    if d:IsA("Tool") then
        local attrs = d:GetAttributes()
        if attrs.IsGun or attrs.ItemType == "Gun" then
            gunTool = d
            log("Gun in workspace: " .. d.Name, G)
            break
        end
    end
end

-- Ищем в Backpack
if not gunTool then
    local bp = player:FindFirstChild("Backpack")
    if bp then
        for _, d in bp:GetChildren() do
            if d:IsA("Tool") then
                local attrs = d:GetAttributes()
                if attrs.IsGun or attrs.ItemType == "Gun" then
                    gunTool = d
                    log("Gun in backpack: " .. d.Name, G)
                    break
                end
            end
        end
    end
end

-- Если нет Gun - ищем любой Tool с ItemType=Gun по атрибутам
if not gunTool then
    log("No Gun found by attr, listing all Tools...", O)
    for _, d in ws:GetDescendants() do
        if d:IsA("Tool") then
                    local attrs = d:GetAttributes()
        local itemName = tostring(attrs.ItemName or attrs.DisplayName or d.Name)
        local itemType = tostring(attrs.ItemType or "?")
        log("  Tool: " .. d.Name .. " | Type: " .. itemType, C)
        if itemType == "Gun" then
            gunTool = d
            log("  ^ THIS IS A GUN!", G)
        end
    end
end

-- Если всё ещё нет - берём любой Tool из Backpack
if not gunTool then
    local bp = player:FindFirstChild("Backpack")
    if bp then
        for _, d in bp:GetChildren() do
            if d:IsA("Tool") then
                gunTool = d
                log("Fallback - using: " .. d.Name, O)
                break
            end
        end
    end
end

-- И в Character
if not gunTool and player.Character then
    for _, d in player.Character:GetChildren() do
        if d:IsA("Tool") then
            gunTool = d
            log("Fallback - equipped: " .. d.Name, O)
            break
        end
    end
end

if not gunTool then
    log("❌ NO TOOL FOUND ANYWHERE!", R)
    return
end

log("Using base: " .. gunTool.Name, G)
log("Parent: " .. gunTool.Parent.Name, C)

-- ========== ШАГ 4: Читаем текущий Handle Gun Tool ==========
log("", nil)
log("=== STEP 4: Inspect base tool Handle ===", Y)

local handle = gunTool:FindFirstChild("Handle")
if handle then
    log("Handle: " .. handle.ClassName, C)
    if handle:IsA("Part") then
        local mesh = handle:FindFirstChildOfClass("SpecialMesh")
        if mesh then
            log("MeshType: " .. tostring(mesh.MeshType), C)
            log("MeshId: " .. tostring(mesh.MeshId), O)
            log("TextureId: " .. tostring(mesh.TextureId), O)
            log("Scale: " .. tostring(mesh.Scale), C)
            log("Offset: " .. tostring(mesh.Offset), C)
        else
            log("No SpecialMesh!", R)
        end
    elseif handle:IsA("MeshPart") then
        log("MeshId: " .. tostring(handle.MeshId), O)
        log("TextureID: " .. tostring(handle.TextureID), O)
    end
else
    log("No Handle!", R)
end

-- Список всех детей Tool
log("Tool children:", C)
for _, child in gunTool:GetChildren() do
    log("  " .. child.Name .. " [" .. child.ClassName .. "]", C)
end

-- ========== ШАГ 5: Читаем GunClient LocalScript ==========
log("", nil)
log("=== STEP 5: GunClient source ===", Y)

local ok5, err5 = pcall(function()
    local gunClient = gunTool:FindFirstChild("GunClient")
    if gunClient and gunClient:IsA("LocalScript") then
        local src = gunClient.Source
        if src then
            -- Ищем строки с texture/mesh/skin
            local lines = {}
            for line in src:gmatch("[^\r\n]+") do
                local lower = line:lower()
                if string.find(lower, "texture") or 
                   string.find(lower, "mesh") or 
                   string.find(lower, "skin") or
                   string.find(lower, "asset") or
                   string.find(lower, "itemdata") or
                   string.find(lower, "visual") or
                   string.find(lower, "rbxasset") then
                    table.insert(lines, line)
                end
            end
            log("Found " .. #lines .. " relevant lines:", G)
            for i, line in lines do
                if #line > 90 then line = line:sub(1, 90) .. "..." end
                log("  L" .. i .. ": " .. line, C)
            end
        else
            log("GunClient.Source = nil (not accessible)", R)
        end
    else
        log("No GunClient LocalScript", O)
        -- Пробуем KnifeVisuals
        local kv = gunTool:FindFirstChild("KnifeVisuals")
        if kv and kv:IsA("LocalScript") then
            local src = kv.Source
            if src then
                local lines = {}
                for line in src:gmatch("[^\r\n]+") do
                    local lower = line:lower()
                    if string.find(lower, "texture") or 
                       string.find(lower, "mesh") or 
                       string.find(lower, "skin") or
                       string.find(lower, "asset") then
                        table.insert(lines, line)
                    end
                end
                log("KnifeVisuals relevant lines:", G)
                for i, line in lines do
                    if #line > 90 then line = line:sub(1, 90) .. "..." end
                    log("  L" .. i .. ": " .. line, C)
                end
            else
                log("KnifeVisuals.Source = nil", R)
            end
        end
    end
end)
if not ok5 then log("ERR: " .. tostring(err5), R) end

-- ========== ШАГ 6: Ищем ItemData module ==========
log("", nil)
log("=== STEP 6: ItemData module ===", Y)

local ok6, err6 = pcall(function()
    local itemData = gunTool:FindFirstChild("ItemData")
    if itemData and itemData:IsA("ModuleScript") then
        log("ItemData found on tool!", G)
        local data = require(itemData)
        for k, v in pairs(data) do
            local valStr = tostring(v)
            if #valStr > 80 then valStr = valStr:sub(1,80).."..." end
            if type(v) == "table" then
                log("  " .. k .. " [table]:", O)
                for k2, v2 in pairs(v) do
                    local v2Str = tostring(v2)
                    if #v2Str > 70 then v2Str = v2Str:sub(1,70).."..." end
                    log("    " .. k2 .. " = " .. v2Str, C)
                end
            else
                log("  " .. k .. " = " .. valStr, C)
            end
        end
    else
        log("No ItemData on tool", O)
        -- Ищем в ReplicatedStorage
        for _, d in rs:GetDescendants() do
            if d:IsA("ModuleScript") and d.Name == "ItemData" then
                log("ItemData in RS: " .. d:GetFullName(), G)
                local ok, data = pcall(require, d)
                if ok and type(data) == "table" then
                    for k, v in pairs(data) do
                        local valStr = tostring(v)
                        if #valStr > 80 then valStr = valStr:sub(1,80).."..." end
                        log("  " .. k .. " = " .. valStr, C)
                    end
                end
                break
            end
        end
    end
end)
if not ok6 then log("ERR: " .. tostring(err6), R) end

-- ========== ШАГ 7: Ищем все TextureId в игре ==========
log("", nil)
log("=== STEP 7: All meshes/textures in workspace ===", Y)

local ok7, err7 = pcall(function()
    local meshCount = 0
    for _, d in ws:GetDescendants() do
        if d:IsA("SpecialMesh") then
            meshCount = meshCount + 1
            if meshCount <= 30 then
                log("  " .. d.Parent.Name .. "." .. d.Parent.Parent.Name, C)
                log("    MeshId: " .. tostring(d.MeshId), O)
                log("    TexId: " .. tostring(d.TextureId), O)
            end
        elseif d:IsA("MeshPart") then
            meshCount = meshCount + 1
            if meshCount <= 30 then
                log("  MeshPart: " .. d:GetFullName(), C)
                log("    MeshId: " .. tostring(d.MeshId), O)
                log("    TexID: " .. tostring(d.TextureID), O)
            end
        end
    end
    log("Total meshes: " .. meshCount, G)
end)
if not ok7 then log("ERR: " .. tostring(err7), R) end

-- ========== ШАГ 8: Спавним Gingerscope ==========
log("", nil)
log("=== STEP 8: Spawn Gingerscope ===", Y)

local ok8, err8 = pcall(function()
    local newGun = gunTool:Clone()
    newGun.Name = "Gingerscope"
    newGun.Parent = player:WaitForChild("Backpack")
    log("Cloned to Backpack ✓", G)

    local h = newGun:FindFirstChild("Handle")
    if h then
        log("Handle: " .. h.ClassName, C)
        
        if h:IsA("Part") then
            local mesh = h:FindFirstChildOfClass("SpecialMesh")
            if mesh then
                -- НЕ МЕНЯЕМ MeshId - оставляем базовый!
                log("Keeping MeshId: " .. tostring(mesh.MeshId), C)
                
                -- Пробуем ItemID как TextureId
                mesh.TextureId = "http://www.roblox.com/asset/?id=15666459505"
                log("TextureId set to 15666459505", G)
            end
        elseif h:IsA("MeshPart") then
            log("Keeping MeshId: " .. tostring(h.MeshId), C)
            h.TextureID = "rbxassetid://15666459505"
            log("TextureID set to 15666459505", G)
        end
    end

    -- Attributes
    newGun:SetAttribute("ItemID", "Gingerscope")
    newGun:SetAttribute("ItemName", "Gingerscope")
    newGun:SetAttribute("Rarity", "Ancient")
    newGun:SetAttribute("ItemType", "Gun")
    newGun:SetAttribute("IsGun", true)
    newGun:SetAttribute("IsWeapon", true)
    newGun:SetAttribute("DisplayName", "Gingerscope")
    log("Attributes set ✓", G)

    -- Экипируем
    task.wait(0.3)
    local char = player.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum:EquipTool(newGun)
            log("EQUIPPED! ✓", G)
        end
    end
end)
if not ok8 then log("ERR: " .. tostring(err8), R) end

-- ========== ГОТОВО ==========
log("", nil)
log("=== DONE! Lines: " .. count .. " ===", Y)

-- Кнопка закрыть
local closeBtn = Instance.new("TextButton")
closeBtn.Parent = frame
closeBtn.Position = UDim2.new(1, -25, 0, 3)
closeBtn.Size = UDim2.new(0, 22, 0, 22)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.TextSize = 14
closeBtn.Text = "X"
closeBtn.BorderSizePixel = 0
closeBtn.MouseButton1Click:Connect(function()
    gui:Destroy()
end)
