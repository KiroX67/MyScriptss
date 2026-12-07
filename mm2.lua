-- MM2 Database Explorer v2 (полный)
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
title.Text = "🗄️ Database Explorer v2"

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

-- Функция: безопасный require
local function safeRequire(mod)
    local ok, result = pcall(function()
        return require(mod)
    end)
    if ok then return result end
    return nil, result
end

-- Функция: рекурсивный дамп таблицы (с лимитом глубины)
local function dumpTable(tbl, prefix, depth, maxDepth, maxLines)
    if depth > maxDepth then
        addLine(prefix .. "... [max depth]", R)
        return
    end
    local lines = 0
    for k, v in pairs(tbl) do
        if lines >= maxLines then
            addLine(prefix .. "... [" .. maxLines .. " lines limit]", R)
            break
        end
        local indent = string.rep("  ", depth)
        local valType = type(v)
        if valType == "table" then
            addLine(indent .. tostring(k) .. " = [table]", C)
            dumpTable(v, prefix, depth + 1, maxDepth, maxLines - lines)
            lines = lines + 1
        elseif valType == "string" then
            addLine(indent .. tostring(k) .. " = \"" .. v:sub(1, 60) .. "\"", W)
        elseif valType == "number" then
            addLine(indent .. tostring(k) .. " = " .. tostring(v), W)
        elseif valType == "boolean" then
            addLine(indent .. tostring(k) .. " = " .. tostring(v), W)
        elseif valType == "function" then
            addLine(indent .. tostring(k) .. " = [function]", O)
        elseif valType == "Instance" or valType == "userdata" then
            local className = "?"
            pcall(function()
                className = v.ClassName or tostring(v)
            end)
            local instName = "?"
            pcall(function()
                instName = v.Name or "?"
            end)
            addLine(indent .. tostring(k) .. " = [" .. className .. ":" .. instName .. "]", G)
        else
            addLine(indent .. tostring(k) .. " = " .. tostring(v):sub(1, 60), W)
        end
        lines = lines + 1
    end
end

-- ========== 1. DATABASE - СТРУКТУРА ==========
addLine("=== DATABASE STRUCTURE ===", Y)

local db = rs:FindFirstChild("Database")
if not db then
    addLine("  Database NOT FOUND in ReplicatedStorage!", R)
    addLine("", nil)
    -- Попробуем найти в других местах
    for _, child in rs:GetChildren() do
        if child.Name:lower():find("data") or child.Name:lower():find("db") then
            addLine("  Found alt: " .. child.Name .. " [" .. child.ClassName .. "]", O)
        end
    end
else
    for _, child in db:GetChildren() do
        addLine("📁 " .. child.Name .. " [" .. child.ClassName .. "]", C)
        for _, sub in child:GetChildren() do
            addLine("   - " .. sub.Name .. " [" .. sub.ClassName .. "]", C)
        end
    end
end

-- ========== 2. REQUIRE КАЖДЫЙ MODULESCRIPT ==========
addLine("", nil)
addLine("=== REQUIRE ALL MODULES ===", Y)

if db then
    for _, child in db:GetChildren() do
        if child:IsA("ModuleScript") then
            addLine("", nil)
            addLine("📦 REQUIRING: " .. child.Name, O)
            
            local data, err = safeRequire(child)
            if data then
                addLine("  type: " .. type(data), G)
                if type(data) == "table" then
                    -- Сколько ключей?
                    local keyCount = 0
                    for _ in pairs(data) do keyCount = keyCount + 1 end
                    addLine("  keys: " .. keyCount, C)
                    
                    -- Дамп с ограничением
                    dumpTable(data, "", 1, 4, 50)
                else
                    addLine("  value: " .. tostring(data):sub(1, 80), W)
                end
            else
                addLine("  ERROR: " .. tostring(err):sub(1, 80), R)
            end
        end
    end
end

-- ========== 3. RECURSIVE SEARCH: weapons/guns/knives ==========
addLine("", nil)
addLine("=== DEEP SEARCH IN DATABASE ===", Y)

if db then
    local keywords = {"knife", "gun", "weapon", "sword", "pistol", "revolver", 
                      "shotgun", "smg", "rifle", "blaster", "ginger", "scope",
                      "skin", "crate", "box", "drop", "reward"}
    
    local found = {}
    for _, d in db:GetDescendants() do
        local nameLower = d.Name:lower()
        for _, kw in keywords do
            if nameLower:find(kw) then
                if not found[d] then
                    addLine("  🎯 " .. d.Name .. " [" .. d.ClassName .. "] (match: " .. kw .. ")", O)
                    found[d] = true
                    
                    -- Если это ModuleScript, попробуем require
                    if d:IsA("ModuleScript") then
                        local data = safeRequire(d)
                        if data and type(data) == "table" then
                            dumpTable(data, "    ", 1, 3, 20)
                        end
                    end
                end
                break
            end
        end
    end
    
    if next(found) == nil then
        addLine("  nothing matched keywords", R)
    end
end

-- ========== 4. ИЩЕМ ВСЕ TOOL / MESH / ASSET ==========
addLine("", nil)
addLine("=== TOOL & MESH SEARCH ===", Y)

local toolFound = 0
local meshFound = 0

-- В RS
for _, d in rs:GetDescendants() do
    if d:IsA("Tool") then
        addLine("  RS TOOL: " .. d.Name, G)
        toolFound = toolFound + 1
    end
    if d:IsA("MeshPart") or d:IsA("SpecialMesh") or d:IsA("FileMesh") then
        local meshId = ""
        pcall(function()
            if d.MeshId then meshId = d.MeshId end
            if d.TextureId then meshId = meshId .. " tex:" .. d.TextureId end
        end)
        addLine("  RS MESH: " .. d.Name .. " -> " .. meshId:sub(1, 60), C)
        meshFound = meshFound + 1
    end
end

-- В Workspace
for _, d in game:GetService("Workspace"):GetDescendants() do
    if d:IsA("Tool") then
        addLine("  WS TOOL: " .. d.Name .. " [" .. d.Parent.Name .. "]", G)
        toolFound = toolFound + 1
    end
end

if toolFound == 0 then addLine("  no tools found anywhere", R) end
if meshFound == 0 then addLine("  no meshes in RS", R) end

-- ========== 5. SHARED TABLE / REMOTES ==========
addLine("", nil)
addLine("=== REMOTES & SHARED ===", Y)

for _, d in rs:GetDescendants() do
    if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d:IsA("BindableEvent") or d:IsA("BindableFunction") then
        addLine("  " .. d.ClassName .. ": " .. d:GetFullName(), C)
    end
    if d:IsA("ValueBase") then
        local val = "?"
        pcall(function() val = tostring(d.Value):sub(1, 40) end)
        addLine("  " .. d.ClassName .. ": " .. d.Name .. " = " .. val, O)
    end
end

-- ========== 6. PLAYER STATS ==========
addLine("", nil)
addLine("=== PLAYER LEADERSTATS ===", Y)

local ls = player:FindFirstChild("leaderstats")
if ls then
    for _, stat in ls:GetChildren() do
        addLine("  " .. stat.Name .. " = " .. tostring(stat.Value), G)
    end
else
    addLine("  no leaderstats", R)
end

-- Ищем данные игрока в Database если есть
addLine("", nil)
addLine("=== PLAYER IN DATABASE? ===", Y)
if db then
    for _, child in db:GetChildren() do
        if child:IsA("ModuleScript") then
            local data = safeRequire(child)
            if type(data) == "table" then
                for k, v in pairs(data) do
                    local kStr = tostring(k):lower()
                    if kStr:find(player.Name:lower()) or kStr:find(player.UserId) then
                        addLine("  FOUND player in " .. child.Name .. " key=" .. tostring(k), G)
                        if type(v) == "table" then
                            dumpTable(v, "    ", 1, 3, 30)
                        end
                    end
                end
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
