-- MM2 Deep Finder v2
-- Ищет оружие везде: workspace, Resources, Database, Insight

local player = game.Players.LocalPlayer
local rs = game:GetService("ReplicatedStorage")
local ws = game:GetService("Workspace")

local old = game.CoreGui:FindFirstChild("FinderGUI")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "FinderGUI"
gui.Parent = game.CoreGui

local frame = Instance.new("Frame")
frame.Parent = gui
frame.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
frame.Position = UDim2.new(0.05, 0, 0.1, 0)
frame.Size = UDim2.new(0, 350, 0, 500)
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
title.Text = "🔍 Deep Finder v2"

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
local function addLine(text, color)
    local label = Instance.new("TextLabel")
    label.Parent = scroll
    label.Size = UDim2.new(1, 0, 0, 16)
    label.BackgroundTransparency = 1
    label.TextColor3 = color
    label.TextSize = 10
    label.Font = Enum.Font.Code
    label.Text = text
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.LayoutOrder = count
    count = count + 1
end

local YELLOW = Color3.fromRGB(255, 200, 0)
local GREEN = Color3.fromRGB(100, 255, 100)
local CYAN = Color3.fromRGB(0, 200, 255)
local ORANGE = Color3.fromRGB(255, 180, 50)

-- ========== 1. WORKSPACE ==========
addLine("═══ WORKSPACE (Tools/Models) ═══", YELLOW)
for _, d in ws:GetDescendants() do
    if d:IsA("Tool") then
        addLine("🔫 TOOL: " .. d.Name .. " → " .. d:GetParent().Name, GREEN)
    end
end

-- Ищем Model в workspace с ключевыми словами
for _, d in ws:GetDescendants() do
    if d:IsA("Model") then
        local n = d.Name:lower()
        if n:find("knife") or n:find("scope") or n:find("gun") or 
           n:find("rifle") or n:find("revolver") or n:find("ginger") or
           n:find("weapon") or n:find("pistol") or n:find("shotgun") then
            addLine("📦 MODEL: " .. d.Name .. " → " .. d:GetParent().Name, ORANGE)
        end
    end
end

-- ========== 2. RESOURCES ==========
addLine("", Color3.new(1,1,1))
addLine("═══ REPLICATEDSTORAGE → Resources ═══", YELLOW)

local resources = rs:FindFirstChild("Resources")
if resources then
    for _, child in resources:GetChildren() do
        addLine("📁 " .. child.Name .. " [" .. child.ClassName .. "]", CYAN)
    end
    -- Ищем Tool/Model внутри
    for _, d in resources:GetDescendants() do
        if d:IsA("Tool") or (d:IsA("Model") and d.Name:lower():find("knife")) then
            addLine("  → " .. d.Name .. " [" .. d.ClassName .. "]", GREEN)
        end
    end
end

-- ========== 3. DATABASE ==========
addLine("", Color3.new(1,1,1))
addLine("═══ REPLICATEDSTORAGE → Database ═══", YELLOW)

local db = rs:FindFirstChild("Database")
if db then
    for _, child in db:GetChildren() do
        addLine("📁 " .. child.Name .. " [" .. child.ClassName .. "]", CYAN)
        if child:IsA("Folder") then
            for _, sub in child:GetChildren() do
                addLine("  └ " .. sub.Name .. " [" .. sub.ClassName .. "]", CYAN)
            end
        end
    end
end

-- ========== 4. INSIGHT ==========
addLine("", Color3.new(1,1,1))
addLine("═══ REPLICATEDSTORAGE → Insight ═══", YELLOW)

local insight = rs:FindFirstChild("Insight")
if insight then
    for _, child in insight:GetChildren() do
        addLine("📁 " .. child.Name .. " [" .. child.ClassName .. "]", CYAN)
        if child:IsA("Folder") then
            for _, sub in child:GetChildren() do
                addLine("  └ " .. sub.Name .. " [" .. sub.ClassName .. "]", CYAN)
            end
        end
    end
end

-- ========== 5. PLAYER BACKPACK ==========
addLine("", Color3.new(1,1,1))
addLine("═══ MY BACKPACK ═══", YELLOW)

local bp = player:FindFirstChild("Backpack")
if bp then
    for _, t in bp:GetChildren() do
        addLine("🎒 " .. t.Name .. " [" .. t.ClassName .. "]", GREEN)
    end
end

-- ========== 6. STARTER GEAR ==========
addLine("", Color3.new(1,1,1))
addLine("═══ STARTER GEAR ═══", YELLOW)

local sg = game:GetService("StarterGear")
if sg then
    for _, t in sg:GetChildren() do
        addLine("⚙️ " .. t.Name .. " [" .. t.ClassName .. "]", GREEN)
    end
end

-- ========== 7. Ищем всё что содержит "ginger" ==========
addLine("", Color3.new(1,1,1))
addLine("═══ ПОИСК 'ginger' ВЕЗДЕ ═══", YELLOW)

local function searchGinger(parent, label)
    for _, d in parent:GetDescendants() do
        local n = d.Name:lower()
        if n:find("ginger") then
            addLine("🔎 " .. d.Name .. " [" .. d.ClassName .. "] → " .. label, ORANGE)
        end
    end
end

searchGinger(rs, "ReplicatedStorage")
searchGinger(ws, "Workspace")

-- ========== 8. Ищем "scope" ==========
addLine("", Color3.new(1,1,1))
addLine("═══ ПОИСК 'scope' ВЕЗДЕ ═══", YELLOW)

local function searchScope(parent, label)
    for _, d in parent:GetDescendants() do
        local n = d.Name:lower()
        if n:find("scope") then
            addLine("🔎 " .. d.Name .. " [" .. d.ClassName .. "] → " .. label, ORANGE)
        end
    end
end

searchScope(rs, "ReplicatedStorage")
searchScope(ws, "Workspace")

-- ========== ИТОГО ==========
addLine("", Color3.new(1,1,1))
addLine("═══ ГОТОВО! Строк: " .. count .. " ═══", YELLOW)

-- Кнопка закрытия
local closeBtn = Instance.new("TextButton")
closeBtn.Parent = frame
closeBtn.Position = UDim2.new(1, -25, 0, 3)
closeBtn.Size = UDim2.new(0, 22, 0, 22)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.TextSize = 14
closeBtn.Text = "✕"
closeBtn.BorderSizePixel = 0

local cc = Instance.new("UICorner")
cc.CornerRadius = UDim.new(0, 4)
cc.Parent = closeBtn

closeBtn.MouseButton1Click:Connect(function()
    gui:Destroy()
end)
