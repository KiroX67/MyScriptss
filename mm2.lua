-- Tool Inspector - запусти в РАУНДЕ когда кто-то держит weapon
local player = game.Players.LocalPlayer
local ws = game:GetService("Workspace")
local rs = game:GetService("ReplicatedStorage")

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
title.Text = "🔧 Tool Inspector"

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
local C = Color3.fromRGB(0, 200, 255)
local O = Color3.fromRGB(255, 180, 50)
local R = Color3.fromRGB(255, 80, 80)
local G = Color3.fromRGB(100, 255, 100)

-- ========== Ищем все Tools в Workspace ==========
addLine("=== TOOLS IN WORKSPACE ===", Y)

local tools = {}
for _, d in ws:GetDescendants() do
    if d:IsA("Tool") then
        table.insert(tools, d)
    end
end

addLine("Found: " .. #tools .. " tools", O)

-- ========== Инspect'им каждый Tool ==========
for _, tool in tools do
    addLine("", nil)
    addLine(">>> TOOL: " .. tool.Name, G)
    addLine("    Parent: " .. tool.Parent.Name, C)
    addLine("    ClassName: " .. tool.ClassName, C)
    
    -- Дети Tool
    for _, child in tool:GetChildren() do
        addLine("    ├── " .. child.Name .. " [" .. child.ClassName .. "]", C)
        
        -- Если MeshPart - покажем MeshId
        if child:IsA("MeshPart") then
            addLine("    │   MeshId: " .. tostring(child.MeshId), O)
            addLine("    │   TextureID: " .. tostring(child.TextureID), O)
        end
        
        -- Если Model - покажем детей
        if child:IsA("Model") then
            for _, sub in child:GetChildren() do
                addLine("    │   └ " .. sub.Name .. " [" .. sub.ClassName .. "]", C)
                if sub:IsA("MeshPart") then
                    addLine("    │       MeshId: " .. tostring(sub.MeshId), O)
                elseif sub:IsA("Part") then
                    addLine("    │       Size: " .. tostring(sub.Size), C)
                end
            end
        end
    end
    
    -- Children в Handle
    local handle = tool:FindFirstChild("Handle")
    if handle then
        addLine("    HANDLE: " .. handle.Name .. " [" .. handle.ClassName .. "]", O)
        if handle:IsA("MeshPart") then
            addLine("      MeshId: " .. tostring(handle.MeshId), O)
            addLine("      TextureID: " .. tostring(handle.TextureID), O)
        end
        for _, sub in handle:GetChildren() do
            addLine("      └ " .. sub.Name .. " [" .. sub.ClassName .. "]", C)
            if sub:IsA("MeshPart") then
                addLine("        MeshId: " .. tostring(sub.MeshId), O)
            end
        end
    end
    
    -- Attributes
    addLine("    ATTRIBUTES:", C)
    for attrName, attrVal in pairs(tool:GetAttributes()) do
        addLine("      " .. attrName .. " = " .. tostring(attrVal):sub(1,40), O)
    end
end

-- ========== Ищем Tool в Backpack / Character ==========
addLine("", nil)
addLine("=== MY CHARACTER TOOLS ===", Y)

local char = player.Character
if char then
    for _, d in char:GetDescendants() do
        if d:IsA("Tool") then
            addLine("EQUIPPED: " .. d.Name, G)
            for _, child in d:GetChildren() do
                addLine("  " .. child.Name .. " [" .. child.ClassName .. "]", C)
                if child:IsA("MeshPart") then
                    addLine("    MeshId: " .. tostring(child.MeshId), O)
                end
            end
            local h = d:FindFirstChild("Handle")
            if h and h:IsA("MeshPart") then
                addLine("  Handle.MeshId: " .. tostring(h.MeshId), O)
            end
        end
    end
end

-- ========== Ищем в StarterGear ==========
addLine("", nil)
addLine("=== STARTER GEAR ===", Y)
local sg = game:GetService("StarterGear")
if sg then
    for _, t in sg:GetChildren() do
        addLine(t.Name .. " [" .. t.ClassName .. "]", G)
        for _, child in t:GetChildren() do
            addLine("  " .. child.Name .. " [" .. child.ClassName .. "]", C)
        end
    end
end

-- ========== Ищем MeshPart с MeshId 15666459505 (Gingerscope) ==========
addLine("", nil)
addLine("=== SEARCH MESHID 15666459505 ===", Y)

local found = false
local function searchMesh(parent)
    for _, d in parent:GetDescendants() do
        if d:IsA("MeshPart") then
            if tostring(d.MeshId):find("15666459505") then
                addLine("FOUND: " .. d.Name .. " in " .. d.Parent.Parent.Name, R)
                found = true
            end
        end
    end
end

searchMesh(ws)
searchMesh(rs)

if not found then
    addLine("Not in workspace/RS (normal - only when equipped)", O)
end

-- ========== ИТОГО ==========
addLine("", nil)
addLine("=== DONE! Lines: " .. count .. " ===", Y)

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
