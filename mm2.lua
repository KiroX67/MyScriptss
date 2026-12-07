-- MM2 Weapon Spawner (visual skin)
local player = game.Players.LocalPlayer
local rs = game:GetService("ReplicatedStorage")
local ws = game:GetService("Workspace")
local char = player.Character or player.CharacterAdded:Wait()

-- ========== ПОЛУЧИ DATABASE ==========
local db = rs:FindFirstChild("Database")
local sync = db and db:FindFirstChild("Sync")
local items = {}

if sync then
    local syncData = require(sync)
    items = syncData.Item or {}
end

-- ========== GUI ==========
local old = game.CoreGui:FindFirstChild("FinderGUI")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "FinderGUI"
gui.Parent = game.CoreGui

local frame = Instance.new("Frame")
frame.Parent = gui
frame.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
frame.Position = UDim2.new(0.05, 0, 0.05, 0)
frame.Size = UDim2.new(0, 350, 0, 550)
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
title.Text = "⚔️ Weapon Spawner"

-- Фильтр
local filterBox = Instance.new("TextBox")
filterBox.Parent = frame
filterBox.Position = UDim2.new(0.03, 0, 0, 30)
filterBox.Size = UDim2.new(0.94, 0, 0, 24)
filterBox.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
filterBox.TextColor3 = Color3.new(1,1,1)
filterBox.PlaceholderText = "Search knife/gun..."
filterBox.TextSize = 11
filterBox.Font = Enum.Font.Code
filterBox.BorderSizePixel = 0
filterBox.ClearTextOnFocus = false

local fCorner = Instance.new("UICorner")
fCorner.CornerRadius = UDim.new(0, 4)
fCorner.Parent = filterBox

local scroll = Instance.new("ScrollingFrame")
scroll.Parent = frame
scroll.Position = UDim2.new(0.03, 0, 0, 58)
scroll.Size = UDim2.new(0.94, 0, 1, -64)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.ScrollBarThickness = 4

local layout = Instance.new("UIListLayout")
layout.Parent = scroll
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 2)

-- ========== СПИСОК ОРУЖИЯ ==========
local weaponList = {}
local btnOrder = 0

for itemName, data in pairs(items) do
    if type(data) == "table" and data.ItemType then
        local iType = tostring(data.ItemType):lower()
        if iType == "knife" or iType == "gun" then
            local name = data.ItemName or itemName
            local itemID = data.ItemID or "?"
            local rarity = data.Rarity or "?"
            local event = data.Event or ""
            
            local btn = Instance.new("TextButton")
            btn.Parent = scroll
            btn.Size = UDim2.new(1, 0, 0, 36)
            btn.BackgroundColor3 = Color3.fromRGB(25, 25, 45)
            btn.TextColor3 = Color3.new(1, 1, 1)
            btn.TextSize = 11
            btn.Font = Enum.Font.Code
            btn.TextXAlignment = Enum.TextXAlignment.Left
            btn.BorderSizePixel = 0
            btn.LayoutOrder = btnOrder
            btnOrder = btnOrder + 1
            
            local bCorner = Instance.new("UICorner")
            bCorner.CornerRadius = UDim.new(0, 4)
            bCorner.Parent = btn
            
            local icon = ""
            if iType == "knife" then icon = "🔪"
            elseif iType == "gun" then icon = "🔫" end
            
            btn.Text = icon .. " " .. name .. " [" .. rarity .. "] ID:" .. itemID
            
            -- Сохраняем данные для клика
            btn:SetAttribute("ItemName", itemName)
            btn:SetAttribute("ItemType", data.ItemType)
            btn:SetAttribute("ItemID", tostring(itemID))
            btn:SetAttribute("EvolveBaseID", tostring(data.EvolveBaseID or ""))
            
            btn.MouseButton1Click:Connect(function()
                spawnWeapon(itemName, data)
            end)
            
            table.insert(weaponList, {btn = btn, name = name:lower(), type = iType})
        end
    end
end

-- ========== ФУНКЦИЯ СПАВНА ==========
function spawnWeapon(itemName, data)
    local itemType = data.ItemType -- "Knife" or "Gun"
    local itemID = data.ItemID
    local evolveBaseID = data.EvolveBaseID or itemName
    
    print("[SPAWN] " .. itemName .. " (" .. itemType .. ") ID: " .. itemID)
    
    -- Удаляем старый
    local oldTool = char:FindFirstChild("Knife") or char:FindFirstChild("Gun")
    if oldTool then oldTool:Destroy() end
    local oldBP = player.Backpack:FindFirstChild("Knife") or player.Backpack:FindFirstChild("Gun")
    if oldBP then oldBP:Destroy() end
    
    -- Создаём Tool
    local tool = Instance.new("Tool")
    tool.Name = itemType
    tool.RequiresHandle = true
    tool.CanBeDropped = false
    
    local handle = Instance.new("Part")
    handle.Name = "Handle"
    handle.Size = Vector3.new(0.5, 0.5, 4)
    handle.Transparency = 1
    handle.Parent = tool
    
    -- Пытаемся найти mesh через EvolveBaseID
    -- MM2 хранит модели в ReplicatedStorage.Assets илиsimilar
    local model = nil
    
    -- Вариант 1: ищем в RS по EvolveBaseID
    pcall(function()
        model = rs:FindFirstChild(evolveBaseID, true)
    end)
    
    -- Вариант 2: ищем в Workspace
    if not model then
        pcall(function()
            model = ws:FindFirstChild(evolveBaseID, true)
        end)
    end
    
    -- Вариант 3: ищем Tool по имени в RS
    if not model then
        pcall(function()
            for _, d in rs:GetDescendants() do
                if d:IsA("Tool") and d.Name:lower():find(itemName:lower()) then
                    model = d
                    break
                end
            end
        end)
    end
    
    if model then
        print("[FOUND MODEL] " .. model.Name .. " [" .. model.ClassName .. "]")
        -- Клонируем модель как handle
        if model:IsA("Tool") then
            -- Просто клонируем весь tool
            local clone = model:Clone()
            clone.Parent = char
            print("[SPAWNED] cloned tool: " .. clone.Name)
            return
        elseif model:IsA("BasePart") then
            model = model:Clone()
            model.Parent = handle
        elseif model:IsA("Model") then
            for _, part in model:GetDescendants() do
                if part:IsA("BasePart") then
                    local c = part:Clone()
                    c.Parent = handle
                elseif part:IsA("SpecialMesh") then
                    part:Clone().Parent = handle
                end
            end
        end
    else
        print("[NO MODEL FOUND] trying MeshId from itemID...")
        -- Fallback: используем ItemID как asset ID
        local mesh = Instance.new("SpecialMesh")
        mesh.MeshType = Enum.MeshType.FileMesh
        mesh.MeshId = "rbxassetid://" .. tostring(itemID)
        mesh.Parent = handle
    end
    
    -- Weld к руке
    local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right LowerArm")
    if hand then
        local weld = Instance.new("Weld")
        weld.Part0 = handle
        weld.Part1 = hand
        weld.C0 = CFrame.new(0, 0, -0.5)
        weld.Parent = handle
    end
    
    tool.Parent = char
    
    -- Экипируем
    tool:Activate()
    print("[DONE] Equipped: " .. itemName)
end

-- ========== ФИЛЬТР ==========
filterBox:GetPropertyChangedSignal("Text"):Connect(function()
    local q = filterBox.Text:lower()
    for _, entry in weaponList do
        if q == "" or entry.name:find(q) or entry.type:find(q) then
            entry.btn.Visible = true
        else
            entry.btn.Visible = false
        end
    end
end)

-- ========== INFO ==========
local infoLabel = Instance.new("TextLabel")
infoLabel.Parent = frame
infoLabel.Position = UDim2.new(0, 5, 1, -20)
infoLabel.Size = UDim2.new(1, -30, 0, 18)
infoLabel.BackgroundTransparency = 1
infoLabel.TextColor3 = Color3.fromRGB(100, 100, 100)
infoLabel.TextSize = 9
infoLabel.Font = Enum.Font.Code
infoLabel.TextXAlignment = Enum.TextXAlignment.Left
infoLabel.Text = "Weapons: " .. btnOrder .. " | Click to spawn"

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
