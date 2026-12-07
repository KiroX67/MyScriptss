-- 🔬 FINAL SCAN + SPAWN
-- Проверяем asset + читаем bytecode + ищем texture

local player = game.Players.LocalPlayer
local ws = game:GetService("Workspace")
local rs = game:GetService("ReplicatedStorage")
local httpService = game:GetService("HttpService")
local assetService = game:GetService("AssetService")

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
frame.Size = UDim2.new(0, 520, 0, 600)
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
title.Text = "🔬 Final Scan"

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

-- ========== 1: Проверяем ItemID как Asset ==========
log("=== 1: AssetService check ===", Y)

local ok1, err1 = pcall(function()
    local ids = {15666459505, 196751820, 79401392, 91723031}
    for _, id in ids do
        local ok, result = pcall(function()
            return assetService:GetAssetDetailsAsync(id)
        end)
        if ok and result then
            log("  " .. id .. ": " .. tostring(result.AssetTypeId) .. " (" .. tostring(result.Name) .. ")", G)
        else
            log("  " .. id .. ": FAILED (" .. tostring(result) .. ")", O)
        end
    end
end)
if not ok1 then log("ERR: " .. tostring(err1), R) end

-- ========== 2: Пробуем HttpService ==========
log("", nil)
log("=== 2: HttpService asset info ===", Y)

local ok2, err2 = pcall(function()
    local url = "https://catalog.roblox.com/v1/catalog/items/details"
    local body = httpService:JSONEncode({items = {{itemType = "Asset", id = 15666459505}}})
    local result = httpService:PostAsync(url, body, Enum.HttpContentType.ApplicationJson)
    local data = httpService:JSONDecode(result)
    if data and data.data and data.data[1] then
        local item = data.data[1]
        log("  Name: " .. tostring(item.name), G)
        log("  ItemType: " .. tostring(item.itemType), C)
        log("  AssetType: " .. tostring(item.assetType), C)
    else
        log("  No data returned", O)
    end
end)
if not ok2 then log("  ERR: " .. tostring(err2), R) end

-- ========== 3: Декомпилируем KnifeVisuals ==========
log("", nil)
log("=== 3: Decompile KnifeVisuals ===", Y)

local ok3, err3 = pcall(function()
    -- Находим Knife tool
    local knifeTool = nil
    local bp = player:FindFirstChild("Backpack")
    if bp then
        for _, d in bp:GetChildren() do
            if d:IsA("Tool") then
                local attrs = d:GetAttributes()
                if attrs.ItemType == "Knife" or attrs.IsWeapon then
                    knifeTool = d
                    break
                end
            end
        end
    end
    if not knifeTool and player.Character then
        for _, d in player.Character:GetChildren() do
            if d:IsA("Tool") then
                knifeTool = d
                break
            end
        end
    end
    if not knifeTool and bp then
        for _, d in bp:GetChildren() do
            if d:IsA("Tool") then knifeTool = d break end
        end
    end
    
    if not knifeTool then
        log("No tool found for decompile", R)
        return
    end
    
    log("Tool: " .. knifeTool.Name, C)
    
    -- Пробуем getscriptbytecode + decompiler
    local knifeVisuals = knifeTool:FindFirstChild("KnifeVisuals")
    if knifeVisuals then
        log("KnifeVisuals found!", G)
        
        -- Пробуем разные декомпиляторы
        local decompileFuncs = {"decompile", "get_decompiled_script", "GetDecompiledScript"}
        local decompiled = nil
        
        for _, fname in decompileFuncs do
            if type(_G[fname]) == "function" then
                log("Trying: " .. fname .. "()", C)
                local ok, src = pcall(_G[fname], knifeVisuals)
                if ok and src and #src > 10 then
                    decompiled = src
                    log("SUCCESS with " .. fname .. "! (" .. #src .. " chars)", G)
                    break
                end
            end
        end
        
        -- Пробуем getscriptbytecode
        if not decompiled and type(getscriptbytecode) == "function" then
            log("Trying getscriptbytecode()", C)
            local ok, bytecode = pcall(getscriptbytecode, knifeVisuals)
            if ok and bytecode then
                log("Bytecode: " .. #bytecode .. " bytes", C)
                -- Пробуем декомпилировать
                if type(decompile) == "function" then
                    local ok2, src = pcall(decompile, bytecode)
                    if ok2 and src then
                        decompiled = src
                        log("Decompiled! (" .. #src .. " chars)", G)
                    end
                end
            end
        end
        
        -- Если есть debug.info
        if not decompiled then
            log("No decompiler available, trying debug.info", O)
            local ok, info = pcall(function()
                return debug and debug.info and debug.info(knifeVisuals, "s")
            end)
            if ok then log("debug.info: " .. tostring(info), C) end
        end
        
        -- Показываем результат
        if decompiled then
            local lineNum = 0
            for line in decompiled:gmatch("[^\r\n]+") do
                lineNum = lineNum + 1
                if lineNum <= 200 then
                    local show = line
                    if #show > 100 then show = show:sub(1,100).."..." end
                    log("  " .. lineNum .. ": " .. show, C)
                end
            end
            log("Total: " .. lineNum .. " lines", G)
        else
            log("❌ Could not decompile!", R)
            log("Available globals:", O)
            local testGlobals = {"decompile", "getscriptbytecode", "getdecompiledscript", 
                "debug_getscriptbytecode", "getmcscript", "hookfunction", "getrawscript"}
            for _, g in testGlobals do
                if type(_G[g]) == "function" then
                    log("  ✓ " .. g, G)
                end
            end
        end
    else
        log("No KnifeVisuals on tool", O)
    end
end)
if not ok3 then log("ERR: " .. tostring(err3), R) end

-- ========== 4: Все ModuleScripts в RS (глубоко) ==========
log("", nil)
log("=== 4: ALL ModuleScripts in RS ===", Y)

local ok4, err4 = pcall(function()
    local moduleCount = 0
    for _, d in rs:GetDescendants() do
        if d:IsA("ModuleScript") then
            moduleCount = moduleCount + 1
            if moduleCount <= 50 then
                log("  " .. d:GetFullName(), C)
            end
        end
    end
    log("  Total: " .. moduleCount .. " modules", G)
end)
if not ok4 then log("ERR: " .. tostring(err4), R) end

-- ========== 5: Sync - все ключи + первый Item ==========
log("", nil)
log("=== 5: Sync keys + sample ===", Y)

local ok5, err5 = pcall(function()
    local sync = require(rs.Database.Sync)
    
    log("Top keys:", C)
    for k, v in pairs(sync) do
        local vType = type(v)
        if vType == "table" then
            local subCount = 0
            for _ in pairs(v) do subCount = subCount + 1 end
            log("  " .. k .. " [" .. subCount .. "]", C)
        else
            log("  " .. k .. " = " .. tostring(v), C)
        end
    end
    
    -- Первый Item для проверки структуры
    log("", nil)
    log("First 3 items:", O)
    local itemNum = 0
    for name, data in pairs(sync.Item) do
        itemNum = itemNum + 1
        if itemNum <= 3 then
            log("  " .. name .. ":", G)
            for k, v in pairs(data) do
                local valStr = tostring(v)
                if #valStr > 80 then valStr = valStr:sub(1,80).."..." end
                log("    " .. k .. " = " .. valStr, C)
            end
        end
    end
end)
if not ok5 then log("ERR: " .. tostring(err5), R) end

-- ========== 6: Проверяем Gun Client - что когда экипируешь ==========
log("", nil)
log("=== 6: GunClient bytecode ===", Y)

local ok6, err6 = pcall(function()
    local gunTool = nil
    local bp = player:FindFirstChild("Backpack")
    if bp then
        for _, d in bp:GetChildren() do
            if d:IsA("Tool") then
                local attrs = d:GetAttributes()
                if attrs.ItemType == "Gun" or attrs.IsGun then
                    gunTool = d
                    break
                end
            end
        end
    end
    
    if not gunTool then
        log("No gun tool", O)
        return
    end
    
    local gunClient = gunTool:FindFirstChild("GunClient")
    if gunClient then
        log("GunClient found!", G)
        
        if type(getscriptbytecode) == "function" then
            local ok, bytecode = pcall(getscriptbytecode, gunClient)
            if ok and bytecode then
                log("Bytecode: " .. #bytecode .. " bytes", C)
            else
                log("getscriptbytecode failed: " .. tostring(bytecode), R)
            end
        else
            log("No getscriptbytecode function", O)
        end
        
        -- Проверяем все доступные функции
        log("Checking available functions:", O)
        local funcs = {"decompile", "getscriptbytecode", "getdecompiledscript", 
                       "debug_getscriptbytecode", "getrawscript", "saveinstance",
                       "readfile", "writefile", "listfiles", "delfile", "isfile",
                       "identifyexecutor", "getexecutorname"}
        for _, fname in funcs do
            local exists = false
            if type(_G[fname]) == "function" then exists = true end
            if type(rawget(_G, fname)) == "function" then exists = true end
            if exists then
                log("  ✓ " .. fname, G)
            end
        end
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
