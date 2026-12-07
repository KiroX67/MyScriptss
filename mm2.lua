-- MM2 Weapon Finder v3
local rs = game:GetService("ReplicatedStorage")
local player = game.Players.LocalPlayer

local old = game.CoreGui:FindFirstChild("FinderGUI")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "FinderGUI"
gui.Parent = game.CoreGui

local frame = Instance.new("Frame")
frame.Parent = gui
frame.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
frame.Position = UDim2.new(0.05, 0, 0.05, 0)
frame.Size = UDim2.new(0, 420, 0, 600)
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
title.Text = "⚔️ Weapon Finder"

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
local W = Color3.new(1,1,1)
local G = Color3.fromRGB(100, 255, 100)

local function safeRequire(mod)
    local ok, result = pcall(function() return require(mod) end)
    if ok then return result end
    return nil, result
end

-- Рекурсивный поиск по таблице на Weapon/Knife/Gun
local function searchTable(tbl, path, depth, maxDepth, keywords)
    if depth > maxDepth then return end
    for k, v in pairs(tbl) do
        local kStr = tostring(k):lower()
        local vStr = ""
        if type(v) == "string" then vStr = v:lower() end
        
        for _, kw in keywords do
            if kStr:find(kw) or vStr:find(kw) then
                addLine("🎯 " .. path .. "." .. tostring(k) .. " [" .. type(v) .. "]", O)
                if type(v) == "table" then
                    for k2, v2 in pairs(v) do
                        local val = ""
                        if type(v2) ~= "table" then
                            val = tostring(v2):sub(1, 50)
                        else
                            val = "[table]"
                        end
                        addLine("    " .. tostring(k2) .. " = " .. val, W)
                    end
                else
                    addLine("    = " .. tostring(v):sub(1, 60), W)
                end
                break
            end
        end
        
        if type(v) == "table" and depth < maxDepth then
            searchTable(v, path .. "." .. tostring(k), depth + 1, maxDepth, keywords)
        end
    end
end

-- ========== REQUIRE ВСЕ МОДУЛИ И ИСКАТЬ ОРУЖИЕ ==========
addLine("=== SCANNING ALL DATABASE MODULES ===", Y)

local db = rs:FindFirstChild("Database")
local keywords = {"knife", "gun", "weapon", "scope", "ginger", "sword",
                  "pistol", "revolver", "shotgun", "blaster", "knife",
                  "meshid", "mesh", "texture", "asset"}

if db then
    for _, mod in db:GetChildren() do
        if mod:IsA("ModuleScript") then
            addLine("", nil)
            addLine("📦 " .. mod.Name, Y)
            
            local data, err = safeRequire(mod)
            if data and type(data) == "table" then
                local keyCount = 0
                for _ in pairs(data) do keyCount = keyCount + 1 end
                addLine("  keys: " .. keyCount, C)
                
                -- Список всех ключей верхнего уровня
                local keyList = ""
                local kc = 0
                for k in pairs(data) do
                    keyList = keyList .. tostring(k) .. ", "
                    kc = kc + 1
                    if kc > 30 then keyList = keyList .. "..." break end
                end
                addLine("  [" .. keyList .. "]", C)
                
                -- Ищем оружие по ключевым словам
                searchTable(data, mod.Name, 1, 5, keywords)
                
            elseif data then
                addLine("  type: " .. type(data), C)
            else
                addLine("  ERR: " .. tostring(err):sub(1, 60), R)
            end
        end
    end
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
