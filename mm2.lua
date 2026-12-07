-- 🔬 ITEM MODULE DECOMPILE + LOBBY SCAN
-- Декомпилируем ItemModule + ищем реальные текстуры в лобби

local player = game.Players.LocalPlayer
local ws = game:GetService("Workspace")
local rs = game:GetService("ReplicatedStorage")
local httpService = game:GetService("HttpService")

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
frame.Size = UDim2.new(0, 540, 0, 650)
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
title.Text = "🔬 ItemModule + Lobby Scan"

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

local function logMulti(text, color)
    for line in (text .. "\n"):gmatch("([^\n]*)\n?") do
        if #line > 0 then
            log("  " .. line, color)
        end
    end
end

local Y = Color3.fromRGB(255, 200, 0)
local C = Color3.fromRGB(0, 200, 255)
local O = Color3.fromRGB(255, 180, 50)
local R = Color3.fromRGB(255, 80, 80)
local G = Color3.fromRGB(100, 255, 100)
local W = Color3.fromRGB(255, 255, 255)

-- ========== COPY SYSTEM ==========
local textBuffer = ""

-- Заменяем log на версию которая тоже пишет в buffer
local rawLog = log
log = function(text, color)
    textBuffer = textBuffer .. text .. "\n"
    rawLog(text, color)
end

-- Фрейм для текста + кнопки
local copyFrame = Instance.new("Frame")
copyFrame.Parent = frame
copyFrame.Position = UDim2.new(0, 0, 1, 0)
copyFrame.Size = UDim2.new(1, 0, 0, 50)
copyFrame.BackgroundTransparency = 1

-- Кнопка Copy
local copyBtn = Instance.new("TextButton")
copyBtn.Parent = copyFrame
copyBtn.Position = UDim2.new(0.02, 0, 0.1, 0)
copyBtn.Size = UDim2.new(0.3, 0, 0, 30)
copyBtn.BackgroundColor3 = Color3.fromRGB(40, 120, 40)
copyBtn.TextColor3 = Color3.new(1, 1, 1)
copyBtn.TextSize = 13
copyBtn.Font = Enum.Font.GothamBold
copyBtn.Text = "📋 Copy All"
copyBtn.BorderSizePixel = 0

local copyCorner = Instance.new("UICorner")
copyCorner.CornerRadius = UDim.new(0, 6)
copyCorner.Parent = copyBtn

-- Кнопка Save to file
local saveBtn = Instance.new("TextButton")
saveBtn.Parent = copyFrame
saveBtn.Position = UDim2.new(0.35, 0, 0.1, 0)
saveBtn.Size = UDim2.new(0.3, 0, 0, 30)
saveBtn.BackgroundColor3 = Color3.fromRGB(40, 80, 160)
saveBtn.TextColor3 = Color3.new(1, 1, 1)
saveBtn.TextSize = 13
saveBtn.Font = Enum.Font.GothamBold
saveBtn.Text = "💾 Save File"
saveBtn.BorderSizePixel = 0

local saveCorner = Instance.new("UICorner")
saveCorner.CornerRadius = UDim.new(0, 6)
saveCorner.Parent = saveBtn

-- Статус
local copyStatus = Instance.new("TextLabel")
copyStatus.Parent = copyFrame
copyStatus.Position = UDim2.new(0.68, 0, 0.1, 0)
copyStatus.Size = UDim2.new(0.3, 0, 0, 30)
copyStatus.BackgroundTransparency = 1
copyStatus.TextColor3 = Color3.fromRGB(100, 255, 100)
copyStatus.TextSize = 11
copyStatus.Font = Enum.Font.Code
copyStatus.Text = ""
copyStatus.TextXAlignment = Enum.TextXAlignment.Left

-- Copy logic
copyBtn.MouseButton1Click:Connect(function()
    pcall(function()
        if setclipboard then
            setclipboard(textBuffer)
            copyStatus.Text = "✓ Copied!"
        elseif tocIpc then
            tocIpc:set_clipboard(textBuffer)
            copyStatus.Text = "✓ Copied!"
        else
            copyStatus.Text = "✗ No clipboard func"
        end
    end)
    task.delay(3, function() copyStatus.Text = "" end)
end)

-- Save to file logic
saveBtn.MouseButton1Click:Connect(function()
    pcall(function()
        if writefile then
            writefile("mm2_scan.txt", textBuffer)
            copyStatus.Text = "✓ Saved mm2_scan.txt"
        else
            copyStatus.Text = "✗ No writefile"
        end
    end)
    task.delay(3, function() copyStatus.Text = "" end)
end)

-- ========== 1: Декомпилируем ItemModule ==========
log("=== 1: ItemModule decompile ===", Y)

local ok1, err1 = pcall(function()
    local itemModule = rs:FindFirstChild("Modules") and rs.Modules:FindFirstChild("ItemModule")
    if not itemModule then
        log("ItemModule not found in RS.Modules", R)
        return
    end
    
    log("Found: " .. itemModule:GetFullName(), G)
    
    local decompiled = nil
    
    -- Пробуем декомпилятор
    if type(getscriptbytecode) == "function" then
        local ok, bytecode = pcall(getscriptbytecode, itemModule)
        if ok and bytecode then
            log("Bytecode: " .. #bytecode .. " bytes", C)
            if type(decompile) == "function" then
                local ok2, src = pcall(decompile, bytecode)
                if ok2 and src then
                    decompiled = src
                    log("Decompiled! (" .. #src .. " chars)", G)
                end
            end
        end
    end
    
    -- Пробуем другие декомпиляторы
    if not decompiled then
        local funcs = {"decompile", "get_decompiled_script", "GetDecompiledScript"}
        for _, fname in funcs do
            if type(_G[fname]) == "function" then
                local ok, src = pcall(_G[fname], itemModule)
                if ok and src and #src > 10 then
                    decompiled = src
                    log("Decompiled via " .. fname .. "! (" .. #src .. " chars)", G)
                    break
                end
            end
        end
    end
    
    if decompiled then
        -- Ищем ключевые слова: texture, mesh, asset, visual, skin
        log("", nil)
        log(">>> Searching for texture/mesh keywords:", O)
        local lineNum = 0
        local keywords = {"texture", "mesh", "asset", "visual", "skin", "handle", 
                          "MeshId", "TextureId", "MeshPart", "SpecialMesh", "file", "FileMesh"}
        for line in decompiled:gmatch("[^\r\n]+") do
            lineNum = lineNum + 1
            local lineLower = line:lower()
            for _, kw in keywords do
                if lineLower:find(kw:lower()) then
                    local show = line
                    if #show > 110 then show = show:sub(1,110).."..." end
                    log("  L" .. lineNum .. ": " .. show, G)
                    break
                end
            end
        end
        
        log("", nil)
        log(">>> Full source (" .. lineNum .. " lines):", C)
        lineNum = 0
        for line in decompiled:gmatch("[^\r\n]+") do
            lineNum = lineNum + 1
            if lineNum <= 300 then
                local show = line
                if #show > 110 then show = show:sub(1,110).."..." end
                log("  " .. lineNum .. ": " .. show, C)
            end
        end
        if lineNum > 300 then
            log("  ... (" .. (lineNum - 300) .. " more lines)", O)
        end
    else
        log("❌ No decompiler for ItemModule", R)
        -- Показываем require результат
        log("Trying require(ItemModule):", O)
        local ok, mod = pcall(require, itemModule)
        if ok and mod then
            log("Module type: " .. type(mod), C)
            if type(mod) == "table" then
                for k, v in pairs(mod) do
                    log("  " .. tostring(k) .. " = " .. type(v) .. " [" .. tostring(v):sub(1,60) .. "]", C)
                end
            end
        end
    end
end)
if not ok1 then log("ERR: " .. tostring(err1), R) end

-- ========== 2: Декомпилируем Database module ==========
log("", nil)
log("=== 2: Database module decompile ===", Y)

local ok2, err2 = pcall(function()
    local dbModule = rs.Modules:FindFirstChild("Database")
    if not dbModule then
        log("Database module not found", R)
        return
    end
    
    log("Found: " .. dbModule:GetFullName(), G)
    
    local decompiled = nil
    if type(getscriptbytecode) == "function" and type(decompile) == "function" then
        local ok, bytecode = pcall(getscriptbytecode, dbModule)
        if ok and bytecode then
            local ok2, src = pcall(decompile, bytecode)
            if ok2 and src then
                decompiled = src
                log("Decompiled! (" .. #src .. " chars)", G)
            end
        end
    end
    
    if not decompiled then
        local funcs = {"decompile", "get_decompiled_script"}
        for _, fname in funcs do
            if type(_G[fname]) == "function" then
                local ok, src = pcall(_G[fname], dbModule)
                if ok and src and #src > 10 then
                    decompiled = src
                    break
                end
            end
        end
    end
    
    if decompiled then
        log(">>> Searching keywords:", O)
        local lineNum = 0
        local keywords = {"texture", "mesh", "asset", "visual", "skin", "MeshId", "TextureId", "ItemID", "SpecialMesh"}
        for line in decompiled:gmatch("[^\r\n]+") do
            lineNum = lineNum + 1
            local lineLower = line:lower()
            for _, kw in keywords do
                if lineLower:find(kw:lower()) then
                    local show = line
                    if #show > 110 then show = show:sub(1,110).."..." end
                    log("  L" .. lineNum .. ": " .. show, G)
                    break
                end
            end
        end
        
        log("", nil)
        log(">>> Full source:", C)
        lineNum = 0
        for line in decompiled:gmatch("[^\r\n]+") do
            lineNum = lineNum + 1
            if lineNum <= 200 then
                local show = line
                if #show > 110 then show = show:sub(1,110).."..." end
                log("  " .. lineNum .. ": " .. show, C)
            end
        end
    else
        log("❌ No decompile available", R)
    end
end)
if not ok2 then log("ERR: " .. tostring(err2), R) end

-- ========== 3: Скан лобби - ищем реальные Tool у игроков ==========
log("", nil)
log("=== 3: Lobby weapon scan ===", Y)

local ok3, err3 = pcall(function()
    local toolCount = 0
    local meshData = {}
    
    for _, char in pairs(ws:GetChildren()) do
        if char:IsA("Model") and char:FindFirstChild("Humanoid") then
            local tool = char:FindFirstChildWhichIsA("Tool")
            if tool then
                toolCount = toolCount + 1
                local handle = tool:FindFirstChild("Handle")
                local mesh = handle and handle:FindFirstChildOfClass("SpecialMesh")
                local attrs = tool:GetAttributes()
                
                local info = {
                    name = tool.Name,
                    owner = char.Name,
                    itemType = attrs.ItemType or "?",
                    itemID = attrs.ItemID or "?",
                    rarity = attrs.Rarity or "?",
                    meshId = mesh and mesh.MeshId or "no mesh",
                    textureId = mesh and mesh.TextureId or "no texture",
                    meshType = mesh and tostring(mesh.MeshType) or "?",
                    scale = mesh and tostring(mesh.Scale) or "?"
                }
                
                log(toolCount .. ". " .. info.name .. " [" .. info.itemType .. "] (" .. info.owner .. ")", O)
                log("   ItemID attr: " .. tostring(info.itemID), C)
                log("   MeshId: " .. tostring(info.meshId), C)
                log("   TextureId: " .. tostring(info.textureId), C)
                log("   MeshType: " .. info.meshType .. " Scale: " .. info.scale, C)
                
                -- Проверяем все children Handle
                if handle then
                    for _, child in handle:GetChildren() do
                        if child:IsA("SpecialMesh") or child:IsA("MeshPart") then
                            log("   Handle child: " .. child.ClassName .. " = " .. child:GetFullName(), G)
                        end
                    end
                end
                log("", nil)
            end
        end
    end
    
    -- Также Backpack всех игроков
    for _, p in pairs(game.Players:GetPlayers()) do
        if p:FindFirstChild("Backpack") then
            for _, tool in p.Backpack:GetChildren() do
                if tool:IsA("Tool") then
                    local attrs = tool:GetAttributes()
                    if attrs.IsWeapon or attrs.ItemType then
                        toolCount = toolCount + 1
                        local handle = tool:FindFirstChild("Handle")
                        local mesh = handle and handle:FindFirstChildOfClass("SpecialMesh")
                        
                        log("BP " .. toolCount .. ". " .. tool.Name .. " [" .. tostring(attrs.ItemType or "?") .. "] (" .. p.Name .. ")", O)
                        log("   ItemID attr: " .. tostring(attrs.ItemID or "?"), C)
                        log("   MeshId: " .. tostring(mesh and mesh.MeshId or "no mesh"), C)
                        log("   TextureId: " .. tostring(mesh and mesh.TextureId or "no texture"), C)
                        log("", nil)
                    end
                end
            end
        end
    end
    
    log("Total tools found: " .. toolCount, G)
end)
if not ok3 then log("ERR: " .. tostring(err3), R) end

-- ========== 4: Sync.Item - ищем Gingerscope + все поля ==========
log("", nil)
log("=== 4: Gingerscope full dump ===", Y)

local ok4, err4 = pcall(function()
    local sync = require(rs.Database.Sync)
    
    -- Gingerscope
    local gs = sync.Item["Gingerscope_G_2023"] or sync.Item["Gingerscope"]
    if not gs then
        -- Ищем по части имени
        for name, data in pairs(sync.Item) do
            if name:find("Gingerscope") or name:find("Gingersco") then
                gs = data
                log("Found as key: " .. name, G)
                break
            end
        end
    end
    
    if gs then
        log("Gingerscope entry:", G)
        for k, v in pairs(gs) do
            local vStr = tostring(v)
            if type(v) == "table" then
                vStr = "table {"
                for tk, tv in pairs(v) do
                    vStr = vStr .. tk .. "=" .. tostring(tv) .. ", "
                end
                vStr = vStr .. "}"
            end
            if #vStr > 120 then vStr = vStr:sub(1,120).."..." end
            log("  " .. k .. " = " .. vStr, C)
        end
    else
        log("Gingerscope NOT FOUND in Sync.Item!", R)
        -- Показываем все ключи с "ginger"
        for name, _ in pairs(sync.Item) do
            if name:lower():find("ginger") then
                log("  Key: " .. name, O)
            end
        end
    end
    
    -- Также DefaultGun и DefaultKnife для сравнения
    log("", nil)
    log("DefaultGun entry:", O)
    for name, data in pairs(sync.Item) do
        if name:lower():find("defaultgun") or name:lower():find("default_gun") then
            log("  Key: " .. name, C)
            for k, v in pairs(data) do
                local vStr = tostring(v)
                if #vStr > 100 then vStr = vStr:sub(1,100).."..." end
                log("    " .. k .. " = " .. vStr, C)
            end
            break
        end
    end
    
    log("", nil)
    log("DefaultKnife entry:", O)
    for name, data in pairs(sync.Item) do
        if name:lower():find("defaultknife") or name:lower():find("default_knife") then
            log("  Key: " .. name, C)
            for k, v in pairs(data) do
                local vStr = tostring(v)
                if #vStr > 100 then vStr = vStr:sub(1,100).."..." end
                log("    " .. k .. " = " .. vStr, C)
            end
            break
        end
    end
end)
if not ok4 then log("ERR: " .. tostring(err4), R) end

-- ========== 5: Ищем WeaponVisuals / SkinResolver модули ==========
log("", nil)
log("=== 5: Weapon visual modules ===", Y)

local ok5, err5 = pcall(function()
    -- Ищем в StartPlayer и StarterPlayerScripts
    local sps = rs:FindFirstChild("StartPlayer") or rs:FindFirstChild("Scripts")
    
    -- Ищем все LocalScript/Script с "visual" или "skin" или "gun" в имени
    local visualScripts = {}
    for _, d in rs:GetDescendants() do
        local n = d.Name:lower()
        if (n:find("visual") or n:find("skin") or n:find("gun") or n:find("weapon") or n:find("knife")) 
           and (d:IsA("Script") or d:IsA("LocalScript") or d:IsA("ModuleScript")) then
            table.insert(visualScripts, d)
        end
    end
    
    log("Found " .. #visualScripts .. " visual/skin/gun scripts:", C)
    for i, s in visualScripts do
        if i <= 30 then
            log("  " .. s:GetFullName() .. " [" .. s.ClassName .. "]", C)
        end
    end
    
    -- Декомпилируем каждый (до 5)
    if type(getscriptbytecode) == "function" and type(decompile) == "function" then
        log("", nil)
        log(">>> Decompiling first 5:", O)
        for i = 1, math.min(5, #visualScripts) do
            local s = visualScripts[i]
            log("", nil)
            log("  [" .. i .. "] " .. s.Name .. ":", G)
            local ok, bytecode = pcall(getscriptbytecode, s)
            if ok and bytecode then
                local ok2, src = pcall(decompile, bytecode)
                if ok2 and src then
                    local lineNum = 0
                    for line in src:gmatch("[^\r\n]+") do
                        lineNum = lineNum + 1
                        if lineNum <= 50 then
                            local show = line
                            if #show > 110 then show = show:sub(1,110).."..." end
                            log("    " .. lineNum .. ": " .. show, C)
                        end
                    end
                    log("    Total: " .. lineNum .. " lines", G)
                else
                    log("    decompile failed", R)
                end
            end
        end
    end
end)
if not ok5 then log("ERR: " .. tostring(err5), R) end

-- ========== 6: Проверяем Tool у Gingerscope в Sync.Weapons ==========
log("", nil)
log("=== 6: Sync.Weapons (if exists) ===", Y)

local ok6, err6 = pcall(function()
    local sync = require(rs.Database.Sync)
    
    if sync.Weapons then
        log("Sync.Weapons exists! Keys:", C)
        local wCount = 0
        for name, data in pairs(sync.Weapons) do
            wCount = wCount + 1
            if wCount <= 5 then
                log("  " .. name .. ":", G)
                if type(data) == "table" then
                    for k, v in pairs(data) do
                        local vStr = tostring(v)
                        if #vStr > 100 then vStr = vStr:sub(1,100).."..." end
                        log("    " .. k .. " = " .. vStr, C)
                    end
                else
                    log("    value: " .. tostring(data), C)
                end
            end
        end
        log("  Total: " .. wCount .. " weapons", G)
        
        -- Ищем Gingerscope
        for name, data in pairs(sync.Weapons) do
            if name:lower():find("ginger") then
                log("", nil)
                log("  >>> Gingerscope in Weapons: " .. name, G)
                if type(data) == "table" then
                    for k, v in pairs(data) do
                        local vStr = tostring(v)
                        if type(v) == "table" then
                            vStr = "table {"
                            for tk, tv in pairs(v) do
                                vStr = vStr .. tk .. "=" .. tostring(tv) .. ", "
                            end
                            vStr = vStr .. "}"
                        end
                        if #vStr > 120 then vStr = vStr:sub(1,120).."..." end
                        log("      " .. k .. " = " .. vStr, C)
                    end
                end
            end
        end
    else
        log("No sync.Weapons", O)
    end
end)
if not ok6 then log("ERR: " .. tostring(err6), R) end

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
