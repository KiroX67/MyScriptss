-- Tool Deep Inspector - ItemData ModuleScript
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
frame.Size = UDim2.new(0, 420, 0, 550)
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
title.Text = "🔬 Gun Tool Deep Scan"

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

-- ========== Ищем Gun Tool ==========
addLine("=== SEARCHING FOR GUN TOOL ===", Y)

local gunTool = nil
for _, d in ws:GetDescendants() do
    if d:IsA("Tool") and d:FindFirstChild("IsGun") then
        gunTool = d
        break
    end
end

-- Проверяем attributes
if not gunTool then
    for _, d in ws:GetDescendants() do
        if d:IsA("Tool") then
            local attrs = d:GetAttributes()
            if attrs.IsGun then
                gunTool = d
                break
            end
        end
    end
end

if not gunTool then
    -- Ищем по Handle MeshPart
    for _, d in ws:GetDescendants() do
        if d:IsA("Tool") then
            local h = d:FindFirstChild("Handle")
            if h and h:IsA("MeshPart") then
                gunTool = d
                break
            end
        end
    end
end

if not gunTool then
    addLine("NO GUN TOOL FOUND!", R)
    addLine("Make sure a gun is on the map", O)
else
    addLine("FOUND: " .. gunTool.Name, G)
    addLine("Parent: " .. gunTool.Parent.Name, C)
    
    -- ========== HANDLE ==========
    addLine("", nil)
    addLine("=== HANDLE ===", Y)
    local handle = gunTool:FindFirstChild("Handle")
    if handle then
        addLine("ClassName: " .. handle.ClassName, C)
        if handle:IsA("MeshPart") then
            addLine("MeshId: " .. tostring(handle.MeshId), O)
            addLine("TextureID: " .. tostring(handle.TextureID), O)
            addLine("Color: " .. tostring(handle.Color), C)
            addLine("Size: " .. tostring(handle.Size), C)
            addLine("Transparency: " .. tostring(handle.Transparency), C)
            addLine("Material: " .. tostring(handle.Material), C)
            addLine("CFrame: " .. tostring(handle.CFrame), C)
        end
        if handle:IsA("Part") then
            local mesh = handle:FindFirstChildOfClass("SpecialMesh")
            if mesh then
                addLine("MeshType: " .. tostring(mesh.MeshType), O)
                addLine("MeshId: " .. tostring(mesh.MeshId), O)
                addLine("TextureId: " .. tostring(mesh.TextureId), O)
                addLine("Scale: " .. tostring(mesh.Scale), C)
            end
        end
    end
    
    -- ========== ItemData ModuleScript ==========
    addLine("", nil)
    addLine("=== ItemData [ModuleScript] ===", Y)
    local itemData = gunTool:FindFirstChild("ItemData")
    if itemData and itemData:IsA("ModuleScript") then
        addLine("Source length: " .. tostring(#itemData.Source or 0), C)
        
        -- Пытаемся require
        local ok, data = pcall(function()
            return require(itemData)
        end)
        
        if ok then
            addLine("Require OK! Type: " .. type(data), G)
            
            if type(data) == "table" then
                for k, v in pairs(data) do
                    if type(v) == "table" then
                        addLine(k .. " = [table]", C)
                        for k2, v2 in pairs(v) do
                            addLine("  " .. tostring(k2) .. " = " .. tostring(v2):sub(1,50), O)
                        end
                    else
                        addLine(k .. " = " .. tostring(v):sub(1,60), O)
                    end
                end
            else
                addLine("Value: " .. tostring(data), O)
            end
        else
            addLine("Require FAILED: " .. tostring(data), R)
        end
    else
        addLine("ItemData not found or not ModuleScript", R)
    end
    
    -- ========== ALL Attributes ==========
    addLine("", nil)
    addLine("=== ALL ATTRIBUTES ===", Y)
    for attrName, attrVal in pairs(gunTool:GetAttributes()) do
        addLine(attrName .. " = " .. tostring(attrVal):sub(1,60), O)
    end
    
    -- ========== ALL Children ==========
    addLine("", nil)
    addLine("=== ALL CHILDREN (deep) ===", Y)
    for _, child in gunTool:GetDescendants() do
        local depth = 0
        local p = child.Parent
        while p and p ~= gunTool do
            depth = depth + 1
            p = p.Parent
        end
        local indent = string.rep("  ", depth)
        addLine(indent .. child.Name .. " [" .. child.ClassName .. "]", C)
        
        if child:IsA("MeshPart") then
            addLine(indent .. "  MeshId: " .. tostring(child.MeshId), O)
            addLine(indent .. "  TextureID: " .. tostring(child.TextureID), O)
        end
        if child:IsA("SpecialMesh") then
            addLine(indent .. "  MeshId: " .. tostring(child.MeshId), O)
            addLine(indent .. "  TextureId: " .. tostring(child.TextureId), O)
        end
        if child:IsA("Animation") then
            addLine(indent .. "  AnimationId: " .. tostring(child.AnimationId), O)
        end
        if child:IsA("Sound") then
            addLine(indent .. "  SoundId: " .. tostring(child.SoundId), O)
        end
    end
    
    -- ========== Animations folder ==========
    addLine("", nil)
    addLine("=== ANIMATIONS ===", Y)
    local anims = gunTool:FindFirstChild("Animations")
    if anims then
        for _, anim in anims:GetChildren() do
            addLine(anim.Name .. " [" .. anim.ClassName .. "]", C)
            if anim:IsA("Animation") then
                addLine("  AnimationId: " .. tostring(anim.AnimationId), O)
            end
        end
    end
end

-- ========== DONE ==========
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
