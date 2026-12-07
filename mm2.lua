-- MM2 Weapon List - все ножи и пушки
local rs = game:GetService("ReplicatedStorage")
local db = rs:FindFirstChild("Database")
local syncModule = db:FindFirstChild("Sync")
local sync = require(syncModule)

local old = game.CoreGui:FindFirstChild("FinderGUI")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "FinderGUI"
gui.Parent = game.CoreGui

local frame = Instance.new("Frame")
frame.Parent = gui
frame.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
frame.Position = UDim2.new(0.05, 0, 0.05, 0)
frame.Size = UDim2.new(0, 400, 0, 550)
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
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 14
title.Font = Enum.Font.GothamBold
title.Text = "🔫 All Weapons"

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
layout.Padding = UDim.new(0, 1)

local count = 0
local function addLine(text, color)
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
local G = Color3.fromRGB(100, 255, 100)
local O = Color3.fromRGB(255, 180, 50)
local C = Color3.fromRGB(0, 200, 255)
local R = Color3.fromRGB(255, 80, 80)

-- Получаем Item таблицу
local items = sync.Item
local knifeCount = 0
local gunCount = 0

if items then
    addLine("=== KNIVES ===", G)
    
    for name, item in pairs(items) do
        if type(item) == "table" then
            local itemType = item.ItemType or item.itemType or ""
            if itemType:lower() == "knife" then
                knifeCount = knifeCount + 1
                local rarity = item.Rarity or "Unknown"
                local id = item.ItemID or "?"
                addLine(name .. " [" .. rarity .. "] ID:" .. id, G)
            end
        end
    end
    
    addLine("", nil)
    addLine("=== GUNS ===", O)
    
    for name, item in pairs(items) do
        if type(item) == "table" then
            local itemType = item.ItemType or item.itemType or ""
            if itemType:lower() == "gun" then
                gunCount = gunCount + 1
                local rarity = item.Rarity or "Unknown"
                local id = item.ItemID or "?"
                addLine(name .. " [" .. rarity .. "] ID:" .. id, O)
            end
        end
    end
    
    addLine("", nil)
    addLine("=== TOTAL: " .. knifeCount .. " knives, " .. gunCount .. " guns ===", Y)
    
    -- Ищем ginger
    addLine("", nil)
    addLine("=== SEARCH 'ginger' ===", Y)
    for name, item in pairs(items) do
        if type(item) == "table" then
            if name:lower():find("ginger") then
                addLine("FOUND: " .. name, R)
                for k, v in pairs(item) do
                    if type(v) ~= "table" then
                        addLine("  " .. k .. " = " .. tostring(v):sub(1,50), C)
                    end
                end
            end
        end
    end
    
    -- Ищем scope
    addLine("", nil)
    addLine("=== SEARCH 'scope' ===", Y)
    for name, item in pairs(items) do
        if type(item) == "table" then
            if name:lower():find("scope") then
                addLine("FOUND: " .. name, R)
                for k, v in pairs(item) do
                    if type(v) ~= "table" then
                        addLine("  " .. k .. " = " .. tostring(v):sub(1,50), C)
                    end
                end
            end
        end
    end
    
else
    addLine("Sync.Item is nil!", R)
    addLine("Trying alternatives...", Y)
    
    -- Попробуем другие пути
    for key, val in pairs(sync) do
        addLine(key .. " = " .. type(val), C)
        if type(val) == "table" then
            local subCount = 0
            for _, _ in pairs(val) do
                subCount = subCount + 1
            end
            addLine("  (" .. subCount .. " entries)", O)
        end
    end
end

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
