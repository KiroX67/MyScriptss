-- 🎄 GINGERSCOPE SPAWNER v4 - FIXED
-- MeshId stays BASE, only TextureId changes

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
frame.Size = UDim2.new(0, 420, 0, 500)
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
title.Text = "🎄 Gingerscope v4"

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

-- ========== ШАГ 1: Находим Gun Tool ==========
log("=== STEP 1: Find GUN ===", Y)

local gunTool = nil

-- Сначала ищем в Character (экипированный)
if player.Character then
    for _, d in player.Character:GetChildren() do
        if d:IsA("Tool") then
            local attrs = d:GetAttributes()
            log("Equipped: " .. d.Name .. " | ItemType=" .. tostring(attrs.ItemType), C)
            if attrs.ItemType == "Gun" or attrs.IsGun then
                gunTool = d
                log("  ^ GUN!", G)
            end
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
                log("Backpack: " .. d.Name .. " | ItemType=" .. tostring(attrs.ItemType), C)
                if attrs.ItemType == "Gun" or attrs.IsGun then
                    gunTool = d
                    log("  ^ GUN!", G)
                end
            end
        end
    end
end

-- Ищем в Workspace
if not gunTool then
    for _, d in ws:GetDescendants() do
        if d:IsA("Tool") then
            local attrs = d:GetAttributes()
            if attrs.IsGun or attrs.ItemType == "Gun" then
                gunTool = d
                log("Workspace gun: " .. d.Name, G)
                break
            end
        end
    end
end

-- Fallback: любой Tool
if not gunTool then
    local bp = player:FindFirstChild("Backpack")
    if bp then
        for _, d in bp:GetChildren() do
            if d:IsA("Tool") then
                gunTool = d
                break
            end
        end
    end
    if not gunTool and player.Character then
        for _, d in player.Character:GetChildren() do
            if d:IsA("Tool") then
                gunTool = d
                break
            end
        end
    end
end

if not gunTool then
    log("❌ NO TOOL!", R)
    return
end

log("Base: " .. gunTool.Name, G)
log("Parent: " .. gunTool.Parent.Name, C)

-- ========== ШАГ 2: Читаем текущий Handle ==========
log("", nil)
log("=== STEP 2: Read current mesh ===", Y)

local handle = gunTool:FindFirstChild("Handle")
local baseMeshId = nil
local baseTextureId = nil

if handle then
    log("Handle: " .. handle.ClassName, C)
    if handle:IsA("Part") then
        local mesh = handle:FindFirstChildOfClass("SpecialMesh")
        if mesh then
            baseMeshId = mesh.MeshId
            baseTextureId = mesh.TextureId
            log("MeshId: " .. tostring(mesh.MeshId), O)
            log("TextureId: " .. tostring(mesh.TextureId), O)
        end
    elseif handle:IsA("MeshPart") then
        baseMeshId = handle.MeshId
        baseTextureId = handle.TextureID
        log("MeshId: " .. tostring(handle.MeshId), O)
        log("TextureID: " .. tostring(handle.TextureID), O)
    end
end

-- ========== ШАГ 3: Читаем Sync.Item.Gingerscope ==========
log("", nil)
log("=== STEP 3: Sync.Item.Gingerscope ===", Y)

local ok3, err3 = pcall(function()
    local sync = require(rs.Database.Sync)
    local item = sync.Item["Gingerscope"]
    if not item then
        log("❌ Not found!", R)
        return
    end
    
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
if not ok3 then log("ERR: " .. tostring(err3), R) end

-- ========== ШАГ 4: Читаем Sync.Item.DefaultGun ==========
log("", nil)
log("=== STEP 4: Sync.Item.DefaultGun ===", Y)

local ok4, err4 = pcall(function()
    local sync = require(rs.Database.Sync)
    local item = sync.Item["DefaultGun"]
    if not item then
        log("Not found!", O)
        return
    end
    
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
if not ok4 then log("ERR: " .. tostring(err4), R) end

-- ========== ШАГ 5: Читаем GunClient/KnifeVisuals ==========
log("", nil)
log("=== STEP 5: LocalScript source ===", Y)

local ok5, err5 = pcall(function()
    for _, name in {"GunClient", "KnifeVisuals", "KnifeClient"} do
        local script = gunTool:FindFirstChild(name)
        if script and script:IsA("LocalScript") then
            local src = script.Source
            if src then
                log(name .. ".Source found! (" .. #src .. " chars)", G)
                -- Ищем строки с texture/mesh/skin/asset
                local lineNum = 0
                for line in src:gmatch("[^\r\n]+") do
                    lineNum = lineNum + 1
                    local lower = line:lower()
                    if string.find(lower, "texture") or 
                       string.find(lower, "mesh") or 
                       string.find(lower, "skin") or
                       string.find(lower, "rbxasset") or
                       string.find(lower, "itemdata") or
                       string.find(lower, "visual") or
                       string.find(lower, "http") then
                        local show = line
                        if #show > 100 then show = show:sub(1,100).."..." end
                        log("  L" .. lineNum .. ": " .. show, C)
                    end
                end
                log("Total lines: " .. lineNum, C)
                break
            else
                log(name .. ".Source = nil (protected)", O)
            end
        end
    end
end)
if not ok5 then log("ERR: " .. tostring(err5), R) end

-- ========== ШАГ 6: SPAWN - MeshId stays, TextureId changes ==========
log("", nil)
log("=== STEP 6: Spawn Gingerscope ===", Y)

local ok6, err6 = pcall(function()
    local newGun = gunTool:Clone()
    newGun.Name = "Gingerscope"
    newGun.Parent = player:WaitForChild("Backpack")
    log("Cloned ✓", G)

    local h = newGun:FindFirstChild("Handle")
    if h then
        if h:IsA("Part") then
            local mesh = h:FindFirstChildOfClass("SpecialMesh")
            if mesh then
                -- ✅ НЕ МЕНЯЕМ MeshId! Оставляем базовый!
                log("MeshId KEPT: " .. tostring(mesh.MeshId), C)
                
                -- Меняем ТОЛЬКО TextureId
                mesh.TextureId = "http://www.roblox.com/asset/?id=15666459505"
                log("TextureId → 15666459505 ✓", G)
            end
        elseif h:IsA("MeshPart") then
            log("MeshId KEPT: " .. tostring(h.MeshId), C)
            h.TextureID = "rbxassetid://15666459505"
            log("TextureID → 15666459505 ✓", G)
        end
    end

    newGun:SetAttribute("ItemID", "Gingerscope")
    newGun:SetAttribute("ItemName", "Gingerscope")
    newGun:SetAttribute("Rarity", "Ancient")
    newGun:SetAttribute("ItemType", "Gun")
    newGun:SetAttribute("IsGun", true)
    newGun:SetAttribute("IsWeapon", true)
    newGun:SetAttribute("DisplayName", "Gingerscope")
    log("Attributes ✓", G)

    task.wait(0.3)
    local char = player.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum:EquipTool(newGun)
            log("EQUIPPED ✓", G)
        end
    end
end)
if not ok6 then log("ERR: " .. tostring(err6), R) end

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
