-- Weapon Finder (GUI Version) — ЗАВЕРШЁННЫЙ
local rs = game:GetService("ReplicatedStorage")

local old = game.CoreGui:FindFirstChild("FinderGUI")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "FinderGUI"
gui.Parent = game.CoreGui

local frame = Instance.new("Frame")
frame.Parent = gui
frame.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
frame.Position = UDim2.new(0.05, 0, 0.2, 0)
frame.Size = UDim2.new(0, 320, 0, 420)
frame.Active = true
frame.Draggable = true
frame.BorderSizePixel = 0

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = frame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(0, 200, 255)
stroke.Thickness = 1.5
stroke.Parent = frame

local title = Instance.new("TextLabel")
title.Parent = frame
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 14
title.Font = Enum.Font.GothamBold
title.Text = "🔍 Weapon Finder"

local scroll = Instance.new("ScrollingFrame")
scroll.Parent = frame
scroll.Position = UDim2.new(0.03, 0, 0, 35)
scroll.Size = UDim2.new(0.94, 0, 1, -40)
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

-- Функция добавления строки
local function addLine(text, color)
    local label = Instance.new("TextLabel")
    label.Parent = scroll
    label.Size = UDim2.new(1, 0, 0, 18)
    label.BackgroundTransparency = 1
    label.TextColor3 = color
    label.TextSize = 11
    label.Font = Enum.Font.Code
    label.Text = text
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.LayoutOrder = count
    count = count + 1
end

-- Заголовок секции папок
addLine("═══ FOLDERS IN REPLICATEDSTORAGE ═══", Color3.fromRGB(255, 200, 0))

for _, child in rs:GetChildren() do
    if child:IsA("Folder") or child:IsA("Tool") then
        addLine("📁 " .. child.Name .. " [" .. child.ClassName .. "]", Color3.fromRGB(0, 200, 255))
    end
end

-- Заголовок секции Tools
addLine("", Color3.new(1,1,1))
addLine("═══ TOOLS FOUND ═══", Color3.fromRGB(255, 200, 0))

local toolCount = 0
for _, d in rs:GetDescendants() do
    if d:IsA("Tool") then
        toolCount = toolCount + 1
        if toolCount <= 40 then
            addLine("🔫 " .. d.Name .. " → " .. d:GetParent().Name, Color3.fromRGB(100, 255, 100))
        end
    end
end

-- Заголовок секции Models (вдруг оружие хранится как Model)
addLine("", Color3.new(1,1,1))
addLine("═══ MODELS (возможные скины) ═══", Color3.fromRGB(255, 200, 0))

local modelCount = 0
for _, d in rs:GetDescendants() do
    if d:IsA("Model") then
        local name = d.Name:lower()
        if name:find("knife") or name:find("scope") or name:find("gun") or 
           name:find("rifle") or name:find("pistol") or name:find("revolver") or
           name:find("ginger") or name:find("weapon") or name:find("skin") then
            modelCount = modelCount + 1
            if modelCount <= 30 then
                addLine("📦 " .. d.Name .. " → " .. d:GetParent().Name, Color3.fromRGB(255, 180, 50))
            end
        end
    end
end

-- Итого
addLine("", Color3.new(1,1,1))
addLine("═══ ИТОГО ═══", Color3.fromRGB(255, 200, 0))
addLine("Tools: " .. toolCount, Color3.new(1, 1, 1))
addLine("Models (weapon): " .. modelCount, Color3.new(1, 1, 1))
addLine("Total lines: " .. count, Color3.new(1, 1, 1))

-- Кнопка закрытия
local closeBtn = Instance.new("TextButton")
closeBtn.Parent = frame
closeBtn.Position = UDim2.new(1, -25, 0, 3)
closeBtn.Size = UDim2.new(0, 22, 0, 22)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.TextSize = 14
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Text = "✕"
closeBtn.BorderSizePixel = 0

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 4)
closeCorner.Parent = closeBtn

closeBtn.MouseButton1Click:Connect(function()
    gui:Destroy()
end)
