-- 🔬 SOURCE READER
-- Читаем исходники чтобы найти резолвер скинов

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
title.Text = "🔬 Source Reader"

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

-- ========== 1: Находим любой Tool ==========
log("=== 1: Find any Tool ===", Y)

local tool = nil

-- Character
if player.Character then
    for _, d in player.Character:GetChildren() do
        if d:IsA("Tool") then
            tool = d
            break
        end
    end
end

-- Backpack
if not tool then
    local bp = player:FindFirstChild("Backpack")
    if bp then
        for _, d in bp:GetChildren() do
            if d:IsA("Tool") then
                tool = d
                break
            end
        end
    end
end

-- Workspace
if not tool then
    for _, d in ws:GetDescendants() do
        if d:IsA("Tool") then
            tool = d
            break
        end
    end
end

if not tool then
    log("❌ NO TOOL ANYWHERE!", R)
    return
end

log("Found: " .. tool.Name, G)
log("Parent: " .. tool.Parent.Name, C)
log("Class: " .. tool.ClassName, C)

-- Children
log("Children:", C)
for _, child in tool:GetChildren() do
    log("  " .. child.Name .. " [" .. child.ClassName .. "]", C)
end

-- ========== 2: Читаем ВСЕ LocalScripts ==========
log("", nil)
log("=== 2: Read LocalScripts ===", Y)

for _, child in tool:GetChildren() do
    if child:IsA("LocalScript") then
        log("", nil)
        log("📜 " .. child.Name .. ":", G)
        
        local ok, src = pcall(function() return child.Source end)
        if ok and src then
            log("Source length: " .. #src .. " chars", C)
            
            -- Показываем первые 200 строк
            local lineNum = 0
            for line in src:gmatch("[^\r\n]+") do
                lineNum = lineNum + 1
                if lineNum <= 150 then
                    local show = line
                    if #show > 90 then show = show:sub(1,90).."..." end
                    log("  " .. lineNum .. ": " .. show, C)
                end
            end
            if lineNum > 150 then
                log("  ... (" .. lineNum .. " total lines)", O)
            end
        else
            log("Source = nil (protected!)", R)
        end
    end
end

-- ========== 3: Читаем ВСЕ Scripts ==========
log("", nil)
log("=== 3: Read Scripts ===", Y)

for _, child in tool:GetChildren() do
    if child:IsA("Script") then
        log("", nil)
        log("📜 " .. child.Name .. " [Script]:", G)
        
        local ok, src = pcall(function() return child.Source end)
        if ok and src then
            log("Source length: " .. #src .. " chars", C)
            
            local lineNum = 0
            for line in src:gmatch("[^\r\n]+") do
                lineNum = lineNum + 1
                if lineNum <= 100 then
                    local show = line
                    if #show > 90 then show = show:sub(1,90).."..." end
                    log("  " .. lineNum .. ": " .. show, C)
                end
            end
            if lineNum > 100 then
                log("  ... (" .. lineNum .. " total lines)", O)
            end
        else
            log("Source = nil (protected!)", R)
        end
    end
end

-- ========== 4: Читаем Sync.Item.Gingerscope ==========
log("", nil)
log("=== 4: Sync.Item.Gingerscope ===", Y)

local ok4, err4 = pcall(function()
    local sync = require(rs.Database.Sync)
    local item = sync.Item["Gingerscope"]
    if not item then
        log("❌ Not found!", R)
        return
    end
    
    for k, v in pairs(item) do
        local valStr = tostring(v)
        if #valStr > 80 then valStr = valStr:sub(1,80).."..." end
        if type(v) == "table" then
            log("  " .. k .. " [table]:", O)
            for k2, v2 in pairs(v) do
                local v2Str = tostring(v2)
                if #v2Str > 70 then v2Str = v2Str:sub(1,70).."..." end
                log("    " .. k2 .. " = " .. v2Str, C)
            end
        else
            log("  " .. k .. " = " .. valStr, C)
        end
    end
end)
if not ok4 then log("ERR: " .. tostring(err4), R) end

-- ========== 5: Ищем модули резолвера ==========
log("", nil)
log("=== 5: Resolver modules in RS ===", Y)

local ok5, err5 = pcall(function()
    -- Ищем в ReplicatedStorage модули со словами skin/visual/texture/item
    local found = 0
    for _, d in rs:GetDescendants() do
        if d:IsA("ModuleScript") then
            local name = string.lower(d.Name)
            if string.find(name, "skin") or 
               string.find(name, "visual") or 
               string.find(name, "texture") or 
               string.find(name, "itemdata") or
               string.find(name, "mesh") or
               string.find(name, "tool") then
                found = found + 1
                log("  " .. d:GetFullName(), C)
                
                local ok, data = pcall(require, d)
                if ok and type(data) == "table" then
                    for k, v in pairs(data) do
                        local valStr = tostring(v)
                        if #valStr > 80 then valStr = valStr:sub(1,80).."..." end
                        log("    " .. k .. " = " .. valStr, C)
                    end
                elseif ok then
                    log("    [non-table]: " .. tostring(data), C)
                end
                
                if found >= 15 then
                    log("  ... (showing first 15)", O)
                    break
                end
            end
        end
    end
    if found == 0 then
        log("  No matching modules found", O)
    end
end)
if not ok5 then log("ERR: " .. tostring(err5), R) end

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
