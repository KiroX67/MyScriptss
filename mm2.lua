-- MM2 Deep Finder v3 (с защитой от ошибок)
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
frame.Position = UDim2.new(0.05, 0, 0.05, 0)
frame.Size = UDim2.new(0, 380, 0, 550)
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
title.Text = "🔍 Deep Finder v3"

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
local C = Color3.fromRGB(0, 200, 255)
local O = Color3.fromRGB(255, 180, 50)
local R = Color3.fromRGB(255, 80, 80)

-- ========== 1. WORKSPACE ==========
addLine("=== WORKSPACE ===", Y)
local ok, err = pcall(function()
    local found = 0
    for _, d in ws:GetDescendants() do
        if d:IsA("Tool") then
            addLine("TOOL: " .. d.Name .. " in " .. d.Parent.Name, G)
            found = found + 1
            if found > 20 then break end
        end
    end
    if found == 0 then
        addLine("  (no tools in workspace)", R)
    end
end)
if not ok then addLine("  ERROR: " .. tostring(err), R) end

-- ========== 2. REPLICATEDSTORAGE - все папки ==========
addLine("", nil)
addLine("=== RS FOLDERS ===", Y)
for _, child in rs:GetChildren() do
    addLine("  " .. child.Name .. " [" .. child.ClassName .. "]", C)
end

-- ========== 3. RESOURCES ==========
addLine("", nil)
addLine("=== Resources folder ===", Y)
ok, err = pcall(function()
    local res = rs:FindFirstChild("Resources")
    if res then
        for _, child in res:GetChildren() do
            addLine("  " .. child.Name .. " [" .. child.ClassName .. "]", C)
        end
    else
        addLine("  NOT FOUND", R)
    end
end)
if not ok then addLine("  ERR: " .. tostring(err), R) end

-- ========== 4. DATABASE ==========
addLine("", nil)
addLine("=== Database folder ===", Y)
ok, err = pcall(function()
    local db = rs:FindFirstChild("Database")
    if db then
        for _, child in db:GetChildren() do
            addLine("  " .. child.Name .. " [" .. child.ClassName .. "]", C)
            local sub = child:GetChildren()
            for i = 1, math.min(#sub, 5) do
                addLine("    - " .. sub[i].Name .. " [" .. sub[i].ClassName .. "]", C)
            end
            if #sub > 5 then
                addLine("    ... and " .. (#sub - 5) .. " more", R)
            end
        end
    else
        addLine("  NOT FOUND", R)
    end
end)
if not ok then addLine("  ERR: " .. tostring(err), R) end

-- ========== 5. INSIGHT ==========
addLine("", nil)
addLine("=== Insight folder ===", Y)
ok, err = pcall(function()
    local ins = rs:FindFirstChild("Insight")
    if ins then
        for _, child in ins:GetChildren() do
            addLine("  " .. child.Name .. " [" .. child.ClassName .. "]", C)
        end
    else
        addLine("  NOT FOUND", R)
    end
end)
if not ok then addLine("  ERR: " .. tostring(err), R) end

-- ========== 6. ПОИСК GINGER ==========
addLine("", nil)
addLine("=== SEARCH 'ginger' ===", Y)
ok, err = pcall(function()
    local found = 0
    for _, d in rs:GetDescendants() do
        if d.Name:lower():find("ginger") then
            addLine("  RS: " .. d.Name .. " [" .. d.ClassName .. "]", O)
            found = found + 1
        end
    end
    for _, d in ws:GetDescendants() do
        if d.Name:lower():find("ginger") then
            addLine("  WS: " .. d.Name .. " [" .. d.ClassName .. "]", O)
            found = found + 1
        end
    end
    if found == 0 then addLine("  nothing found", R) end
end)
if not ok then addLine("  ERR: " .. tostring(err), R) end

-- ========== 7. ПОИСК SCOPE ==========
addLine("", nil)
addLine("=== SEARCH 'scope' ===", Y)
ok, err = pcall(function()
    local found = 0
    for _, d in rs:GetDescendants() do
        if d.Name:lower():find("scope") then
            addLine("  RS: " .. d.Name .. " [" .. d.ClassName .. "]", O)
            found = found + 1
        end
    end
    for _, d in ws:GetDescendants() do
        if d.Name:lower():find("scope") then
            addLine("  WS: " .. d.Name .. " [" .. d.ClassName .. "]", O)
            found = found + 1
        end
    end
    if found == 0 then addLine("  nothing found", R) end
end)
if not ok then addLine("  ERR: " .. tostring(err), R) end

-- ========== 8. MY BACKPACK ==========
addLine("", nil)
addLine("=== MY BACKPACK ===", Y)
ok, err = pcall(function()
    local bp = player:FindFirstChild("Backpack")
    if bp then
        for _, t in bp:GetChildren() do
            addLine("  " .. t.Name .. " [" .. t.ClassName .. "]", G)
        end
    else
        addLine("  no backpack", R)
    end
end)
if not ok then addLine("  ERR: " .. tostring(err), R) end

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
