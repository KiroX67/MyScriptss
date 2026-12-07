-- 🎄 GINGERSCOPE SPAWNER v1
-- Пробуем заспавнить Gingerscope визуально
local player = game.Players.LocalPlayer
local ws = game:GetService("Workspace")
local rs = game:GetService("ReplicatedStorage")

-- Данные Gingerscope из Sync.Item
local GINGERSCOPE_ID = 15666459505
local GINGERSCOPE_TEXTURE = nil -- пока не знаем

-- ========== Ищем базовый Gun Tool ==========
local baseGun = nil
for _, d in ws:GetDescendants() do
    if d:IsA("Tool") then
        local attrs = d:GetAttributes()
        if attrs.IsGun then
            baseGun = d
            break
        end
    end
end

if not baseGun then
    -- Ищем по Handle
    for _, d in ws:GetDescendants() do
        if d:IsA("Tool") then
            local h = d:FindFirstChild("Handle")
            if h then
                local attrs = d:GetAttributes()
                if attrs.IsGun or attrs.ItemType == "Gun" then
                    baseGun = d
                    break
                end
            end
        end
    end
end

if not baseGun then
    player:Print("❌ No gun tool found! Need gun on map.")
    return
end

player:Print("✅ Found base gun: " .. baseGun.Name)

-- ========== Склоняем и применяем ==========
local newGun = baseGun:Clone()
newGun.Name = "Gingerscope_Visual"
newGun.Parent = player:WaitForChild("Backpack")

-- Ждём пока появится в backpack
task.wait(0.2)

-- Меняем Handle
local handle = newGun:FindFirstChild("Handle")
if handle then
    player:Print("Handle type: " .. handle.ClassName)
    
    if handle:IsA("Part") then
        -- Part + SpecialMesh вариант
        local mesh = handle:FindFirstChildOfClass("SpecialMesh")
        if mesh then
            mesh.MeshId = "http://www.roblox.com/asset/?id=" .. GINGERSCOPE_ID
            mesh.TextureId = "http://www.roblox.com/asset/?id=" .. GINGERSCOPE_ID
            player:Print("✅ Applied to SpecialMesh!")
        end
    elseif handle:IsA("MeshPart") then
        -- MeshPart вариант  
        handle.MeshId = "rbxassetid://" .. GINGERSCOPE_ID
        if GINGERSCOPE_TEXTURE then
            handle.TextureID = "rbxassetid://" .. GINGERSCOPE_TEXTURE
        end
        player:Print("✅ Applied to MeshPart!")
    end
end

-- Обновляем attributes
newGun:SetAttribute("ItemID", "Gingerscope")
newGun:SetAttribute("ItemName", "Gingerscope")
newGun:SetAttribute("Rarity", "Ancient")
newGun:SetAttribute("ItemType", "Gun")
newGun:SetAttribute("IsGun", true)
newGun:SetAttribute("IsWeapon", true)
newGun:SetAttribute("DisplayName", "Gingerscope")

-- ========== Экипируем ==========
task.wait(0.3)

local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
if humanoid then
    humanoid:EquipTool(newGun)
    player:Print("✅ EQUIPPED Gingerscope!")
end

-- ========== GUI статус ==========
local old = game.CoreGui:FindFirstChild("FinderGUI")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "FinderGUI"
gui.Parent = game.CoreGui

local frame = Instance.new("Frame")
frame.Parent = gui
frame.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
frame.Position = UDim2.new(0.05, 0, 0.05, 0)
frame.Size = UDim2.new(0, 300, 0, 100)
frame.Active = true
frame.Draggable = true
frame.BorderSizePixel = 0

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Parent = frame
title.Size = UDim2.new(1, 0, 0, 25)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(255, 200, 0)
title.TextSize = 13
title.Font = Enum.Font.GothamBold
title.Text = "🎄 Gingerscope Spawner"

local status = Instance.new("TextLabel")
status.Parent = frame
status.Position = UDim2.new(0, 10, 0, 28)
status.Size = UDim2.new(1, -20, 0, 60)
status.BackgroundTransparency = 1
status.TextColor3 = Color3.new(1, 1, 1)
status.TextSize = 10
status.Font = Enum.Font.Code
status.TextXAlignment = Enum.TextXAlignment.Left
status.Text = "Base: " .. baseGun.Name .. "\nMeshId: " .. GINGERSCOPE_ID .. "\nStatus: Spawned!"

local closeBtn = Instance.new("TextButton")
closeBtn.Parent = frame
closeBtn.Position = UDim2.new(1, -22, 0, 2)
closeBtn.Size = UDim2.new(0, 20, 0, 20)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.TextSize = 12
closeBtn.Text = "X"
closeBtn.BorderSizePixel = 0
closeBtn.MouseButton1Click:Connect(function()
    gui:Destroy()
end)
    task.wait(0.3)
    
    local char = player.Character
    if char then
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid:EquipTool(newGun)
            log("Equipped via Humanoid ✓", G)
        else
            log("No Humanoid!", R)
        end
    else
        log("No Character!", R)
    end
end)

if not ok then
    log("❌ ERROR: " .. tostring(err), R)
end

-- ========== ШАГ 4: Проверяем что получилось ==========
log("", nil)
log("=== STEP 4: Verify ===", Y)

task.wait(0.5)

local bp = player:FindFirstChild("Backpack")
local char = player.Character

if char then
    local equipped = char:FindFirstChild("Gingerscope")
    if equipped then
        log("✅ Gingerscope EQUIPPED!", G)
        local h = equipped:FindFirstChild("Handle")
        if h then
            log("Handle: " .. h.ClassName, C)
            if h:IsA("Part") then
                local m = h:FindFirstChildOfClass("SpecialMesh")
                if m then
                    log("MeshId: " .. tostring(m.MeshId), O)
                    log("TextureId: " .. tostring(m.TextureId), O)
                end
            elseif h:IsA("MeshPart") then
                log("MeshId: " .. tostring(h.MeshId), O)
                log("TextureID: " .. tostring(h.TextureID), O)
            end
        end
    else
        log("Not equipped in character", O)
    end
end

if bp then
    for _, t in bp:GetChildren() do
        log("Backpack: " .. t.Name .. " [" .. t.ClassName .. "]", C)
    end
end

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
