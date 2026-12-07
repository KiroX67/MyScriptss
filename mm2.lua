-- 🎄 GINGERSCOPE SPAWNER v2
-- Полный скрипт - копируй ЦЕЛИКОМ

local player = game.Players.LocalPlayer
local ws = game:GetService("Workspace")
local rs = game:GetService("ReplicatedStorage")

-- GUI для вывода логов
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
title.TextColor3 = Color3.fromRGB(255, 200, 0)
title.TextSize = 14
title.Font = Enum.Font.GothamBold
title.Text = "🎄 Gingerscope Spawner v2"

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

-- ========== ШАГ 1: Ищем любой Tool ==========
log("=== STEP 1: Finding base tool ===", Y)

local baseTool = nil

for _, d in ws:GetDescendants() do
    if d:IsA("Tool") then
        baseTool = d
        break
    end
end

if baseTool then
    log("Found in workspace: " .. baseTool.Name, G)
else
    local bp = player:FindFirstChild("Backpack")
    if bp then
        for _, d in bp:GetChildren() do
            if d:IsA("Tool") then
                baseTool = d
                break
            end
        end
    end
end

if baseTool then
    log("Base tool: " .. baseTool.Name, G)
    log("Parent: " .. baseTool.Parent.Name, C)
else
    log("NO TOOL IN WORKSPACE/BACKPACK!", R)
    log("Searching ReplicatedStorage...", O)

    for _, d in rs:GetDescendants() do
        if d:IsA("Tool") then
            baseTool = d
            log("Found in RS: " .. d.Name, G)
            break
        end
    end
end

if not baseTool then
    log("❌ NO BASE TOOL ANYWHERE!", R)
    return
end

-- ========== ШАГ 2: Клонируем и применяем ==========
log("", nil)
log("=== STEP 2: Clone & apply skin ===", Y)

local ok, err = pcall(function()
    local newGun = baseTool:Clone()
    newGun.Name = "Gingerscope"
    newGun.Parent = player:WaitForChild("Backpack")
    log("Cloned to Backpack ✓", G)

    local handle = newGun:FindFirstChild("Handle")
    if not handle then
        log("No Handle found!", R)
        return
    end

    log("Handle type: " .. handle.ClassName, C)

    -- Вариант A: Part + SpecialMesh
    if handle:IsA("Part") then
        local mesh = handle:FindFirstChildOfClass("SpecialMesh")
        if mesh then
            log("SpecialMesh found!", C)
            log("Old MeshId: " .. tostring(mesh.MeshId), O)
            log("Old TextureId: " .. tostring(mesh.TextureId), O)

            mesh.MeshId = "http://www.roblox.com/asset/?id=15666459505"
            mesh.TextureId = "http://www.roblox.com/asset/?id=15666459505"

            log("New MeshId applied ✓", G)
            log("New TextureId applied ✓", G)
        else
            log("No SpecialMesh in Part!", R)
        end
    end

    -- Вариант B: MeshPart
    if handle:IsA("MeshPart") then
        log("MeshPart found!", C)
        log("Old MeshId: " .. tostring(handle.MeshId), O)
        log("Old TextureID: " .. tostring(handle.TextureID), O)

        handle.MeshId = "rbxassetid://15666459505"
        handle.TextureID = "rbxassetid://15666459505"

        log("New MeshId applied ✓", G)
        log("New TextureID applied ✓", G)
    end

    -- Обновляем attributes
    newGun:SetAttribute("ItemID", "Gingerscope")
    newGun:SetAttribute("ItemName", "Gingerscope")
    newGun:SetAttribute("Rarity", "Ancient")
    newGun:SetAttribute("ItemType", "Gun")
    newGun:SetAttribute("IsGun", true)
    newGun:SetAttribute("IsWeapon", true)
    newGun:SetAttribute("DisplayName", "Gingerscope")
    log("Attributes updated ✓", G)

    -- ========== ШАГ 3: Экипируем ==========
    log("", nil)
    log("=== STEP 3: Equipping ===", Y)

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

-- ========== ШАГ 4: Проверяем ==========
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
