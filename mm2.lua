-- 🔬 SYNC DEEP SCAN
-- Ищем ВСЮ структуру Sync + резолвер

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
frame.Size = UDim2.new(0, 500, 0, 600)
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
title.Text = "🔬 Sync Deep Scan"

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

-- ========== 1: Все ключи Sync ==========
log("=== 1: Sync top-level keys ===", Y)

local sync = nil
local ok1, err1 = pcall(function()
    sync = require(rs.Database.Sync)
    for k, v in pairs(sync) do
        local vType = type(v)
        if vType == "table" then
            local subCount = 0
            for _ in pairs(v) do subCount = subCount + 1 end
            log("  " .. k .. " [table] (" .. subCount .. " entries)", C)
        else
            log("  " .. k .. " = " .. tostring(v), C)
        end
    end
end)
if not ok1 then log("ERR: " .. tostring(err1), R) end

-- ========== 2: Sync.Item.DefaultGun полный ==========
log("", nil)
log("=== 2: DefaultGun FULL ===", Y)

local ok2, err2 = pcall(function()
    local item = sync.Item["DefaultGun"]
    if not item then log("Not found!", R) return end
    for k, v in pairs(item) do
        local valStr = tostring(v)
        if #valStr > 90 then valStr = valStr:sub(1,90).."..." end
        log("  " .. k .. " = " .. valStr, C)
    end
end)
if not ok2 then log("ERR: " .. tostring(err2), R) end

-- ========== 3: Sync.Item.Gingerscope полный ==========
log("", nil)
log("=== 3: Gingerscope FULL ===", Y)

local ok3, err3 = pcall(function()
    local item = sync.Item["Gingerscope"]
    if not item then log("Not found!", R) return end
    for k, v in pairs(item) do
        local valStr = tostring(v)
        if #valStr > 90 then valStr = valStr:sub(1,90).."..." end
        log("  " .. k .. " = " .. valStr, C)
    end
end)
if not ok3 then log("ERR: " .. tostring(err3), R) end

-- ========== 4: Sync.Item.DefaultKnife полный ==========
log("", nil)
log("=== 4: DefaultKnife FULL ===", Y)

local ok4, err4 = pcall(function()
    local item = sync.Item["DefaultKnife"]
    if not item then 
        -- Попробуем найти
        for name, data in pairs(sync.Item) do
            if type(data) == "table" and data.ItemName == "Default Knife" then
                log("Found as: " .. name, C)
                for k, v in pairs(data) do
                    local valStr = tostring(v)
                    if #valStr > 90 then valStr = valStr:sub(1,90).."..." end
                    log("  " .. k .. " = " .. valStr, C)
                end
                return
            end
        end
        log("Not found!", R)
        return
    end
    for k, v in pairs(item) do
        local valStr = tostring(v)
        if #valStr > 90 then valStr = valStr:sub(1,90).."..." end
        log("  " .. k .. " = " .. valStr, C)
    end
end)
if not ok4 then log("ERR: " .. tostring(err4), R) end

-- ========== 5: Ищем Sync.Shop / Sync.Recipes ==========
log("", nil)
log("=== 5: Sync.Shop sample ===", Y)

local ok5, err5 = pcall(function()
    if sync.Shop then
        local shopCount = 0
        for k, v in pairs(sync.Shop) do
            shopCount = shopCount + 1
            if shopCount <= 5 then
                log("  " .. tostring(k) .. ":", O)
                if type(v) == "table" then
                    for k2, v2 in pairs(v) do
                        local valStr = tostring(v2)
                        if #valStr > 80 then valStr = valStr:sub(1,80).."..." end
                        log("    " .. k2 .. " = " .. valStr, C)
                    end
                else
                    log("    = " .. tostring(v), C)
                end
            end
        end
        log("  Total shop entries: " .. shopCount, C)
    else
        log("No Sync.Shop", O)
    end
end)
if not ok5 then log("ERR: " .. tostring(err5), R) end

-- ========== 6: Ищем все ModuleScripts в Database ==========
log("", nil)
log("=== 6: Database folder ===", Y)

local ok6, err6 = pcall(function()
    local db = rs:FindFirstChild("Database")
    if not db then
        log("No Database folder in RS!", R)
        return
    end
    
    for _, d in db:GetDescendants() do
        if d:IsA("ModuleScript") then
            log("  " .. d.Name .. " [" .. d:GetFullName() .. "]", C)
        elseif d:IsA("Folder") then
            log("  📁 " .. d.Name, O)
        end
    end
end)
if not ok6 then log("ERR: " .. tostring(err6), R) end

-- ========== 7: Ищем RemoteEvents (get skin data) ==========
log("", nil)
log("=== 7: RemoteEvents in RS ===", Y)

local ok7, err7 = pcall(function()
    local remoteCount = 0
    for _, d in rs:GetDescendants() do
        if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
            remoteCount = remoteCount + 1
            if remoteCount <= 30 then
                log("  " .. d.Name .. " [" .. d.ClassName .. "]", C)
            end
        end
    end
    log("  Total remotes: " .. remoteCount, C)
end)
if not ok7 then log("ERR: " .. tostring(err7), R) end

-- ========== 8: Ищем числовые поля = asset IDs ==========
log("", nil)
log("=== 8: Scan 10 items for asset fields ===", Y)

local ok8, err8 = pcall(function()
    local scanned = 0
    local targets = {"Gingerscope", "DefaultGun", "DefaultKnife", "ChromaGingerscope", "Frostblade", "Lootified", "Timpani", "SpookyScythe"}
    
    for _, targetName in targets do
        local item = sync.Item[targetName]
        if item and scanned < 8 then
            scanned = scanned + 1
            log("", nil)
            log("  📦 " .. targetName .. ":", G)
            for k, v in pairs(item) do
                local valStr = tostring(v)
                if #valStr > 90 then valStr = valStr:sub(1,90).."..." end
                log("    " .. k .. " = " .. valStr, C)
            end
        end
    end
end)
if not ok8 then log("ERR: " .. tostring(err8), R) end

-- ========== 9: Проверяем текущий Gun Handle ==========
log("", nil)
log("=== 9: Current Gun Handle ===", Y)

local ok9, err9 = pcall(function()
    local gunTool = nil
    local bp = player:FindFirstChild("Backpack")
    if bp then
        for _, d in bp:GetChildren() do
            if d:IsA("Tool") then
                local attrs = d:GetAttributes()
                if attrs.ItemType == "Gun" or attrs.IsGun then
                    gunTool = d
                    break
                end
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
    
    if not gunTool then
        log("No gun tool found", O)
        return
    end
    
    log("Gun: " .. gunTool.Name, G)
    local handle = gunTool:FindFirstChild("Handle")
    if handle then
        log("Handle: " .. handle.ClassName, C)
        if handle:IsA("Part") then
            local mesh = handle:FindFirstChildOfClass("SpecialMesh")
            if mesh then
                log("MeshId: " .. tostring(mesh.MeshId), O)
                log("TextureId: " .. tostring(mesh.TextureId), O)
                log("Scale: " .. tostring(mesh.Scale), C)
            end
        elseif handle:IsA("MeshPart") then
            log("MeshId: " .. tostring(handle.MeshId), O)
            log("TextureID: " .. tostring(handle.TextureID), O)
        end
        
        -- Все children handle
        for _, child in handle:GetChildren() do
            log("  child: " .. child.Name .. " [" .. child.ClassName .. "]", C)
        end
    end
    
    -- Attributes
    log("Attributes:", C)
    for k, v in pairs(gunTool:GetAttributes()) do
        log("  " .. k .. " = " .. tostring(v), C)
    end
end)
if not ok9 then log("ERR: " .. tostring(err9), R) end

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
