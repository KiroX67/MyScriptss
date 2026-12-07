-- 🎯 REAL ASSET ID TEST
-- ItemID ≠ TextureId! Image URL содержит реальные asset IDs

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
title.Text = "🎯 Real Asset ID Test"

local scroll = Instance.new("ScrollingFrame")
scroll.Parent = frame
scroll.Position = UDim2.new(0.03, 0, 0, 32)
scroll.Size = UDim2.new(0.94, 0, 1, -80)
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
local textBuffer = ""
local function log(text, color)
    textBuffer = textBuffer .. text .. "\n"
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

local function extractAssetId(imageStr)
    if not imageStr then return nil end
    local id = imageStr:match("asset/%?id=(%d+)")
    if not id then id = imageStr:match("assetId=(%d+)") end
    if not id then id = imageStr:match("rbxassetid://(%d+)") end
    if not id then id = imageStr:match("rbxthumb://.*id=(%d+)") end
    return id
end

-- ========== 1: Parse Image URLs ==========
log("=== 1: Parse Image URLs ===", Y)

local ok1, err1 = pcall(function()
    local sync = require(rs.Database.Sync)
    
    local gs = nil
    for name, data in pairs(sync.Item) do
        if name:lower():find("gingerscope") and not name:lower():find("bronze") and not name:lower():find("gold") then
            gs = data
            log("Key: " .. name, C)
            break
        end
    end
    
    if gs then
        log("Gingerscope:", G)
        log("  ItemID: " .. tostring(gs.ItemID), C)
        log("  Image: " .. tostring(gs.Image), C)
        log("  Extracted assetId: " .. tostring(extractAssetId(gs.Image)), G)
    end
    
    log("", nil)
    local dg = sync.Item["DefaultGun"]
    if dg then
        log("DefaultGun:", G)
        log("  ItemID: " .. tostring(dg.ItemID), C)
        log("  Image: " .. tostring(dg.Image), C)
        log("  Extracted assetId: " .. tostring(extractAssetId(dg.Image)), G)
        log("  Known TextureId: 91723031", O)
        log("  Known MeshId: 79401392", O)
    end
    
    log("", nil)
    local dk = sync.Item["DefaultKnife"]
    if dk then
        log("DefaultKnife:", G)
        log("  ItemID: " .. tostring(dk.ItemID), C)
        log("  Image: " .. tostring(dk.Image), C)
        log("  Extracted assetId: " .. tostring(extractAssetId(dk.Image)), G)
        log("  Known TextureId: 121944805", O)
        log("  Known MeshId: 121944778", O)
    end
end)
if not ok1 then log("ERR: " .. tostring(err1), R) end

-- ========== 2: ServerScriptService scan ==========
log("", nil)
log("=== 2: ServerScriptService scan ===", Y)

local ok2, err2 = pcall(function()
    local ss = game:GetService("ServerScriptService")
    local scripts = {}
    for _, d in ss:GetDescendants() do
        local n = d.Name:lower()
        if (n:find("weapon") or n:find("gun") or n:find("knife") or n:find("skin") or 
            n:find("visual") or n:find("mesh") or n:find("texture") or n:find("spawn")) 
           and (d:IsA("Script") or d:IsA("LocalScript")) then
            table.insert(scripts, d)
        end
    end
    
    log("Found " .. #scripts .. " scripts in SSS:", C)
    for i, s in scripts do
        if i <= 20 then
            log("  " .. s:GetFullName(), C)
        end
    end
    
    if type(getscriptbytecode) == "function" and type(decompile) == "function" then
        for i, s in scripts do
            if i > 5 then break end
            log("", nil)
            log(">>> " .. s.Name .. ":", G)
            local ok, bytecode = pcall(getscriptbytecode, s)
            if ok and bytecode then
                local ok2, src = pcall(decompile, bytecode)
                if ok2 and src then
                    local lineNum = 0
                    for line in src:gmatch("[^\r\n]+") do
                        lineNum = lineNum + 1
                        if lineNum <= 80 then
                            local show = line
                            if #show > 110 then show = show:sub(1,110).."..." end
                            log("  " .. lineNum .. ": " .. show, C)
                        end
                    end
                    if lineNum > 80 then
                        log("  ... " .. (lineNum-80) .. " more", O)
                    end
                end
            end
        end
    end
end)
if not ok2 then log("ERR: " .. tostring(err2), R) end

-- ========== 3: PlayerScripts scan ==========
log("", nil)
log("=== 3: PlayerScripts scan ===", Y)

local ok3, err3 = pcall(function()
    local sps = player.PlayerScripts
    local scripts = {}
    for _, d in sps:GetDescendants() do
        local n = d.Name:lower()
        if (n:find("weapon") or n:find("gun") or n:find("knife") or n:find("skin") or 
            n:find("visual") or n:find("mesh") or n:find("texture") or n:find("tool")) 
           and (d:IsA("Script") or d:IsA("LocalScript")) then
            table.insert(scripts, d)
        end
    end
    
    log("Found " .. #scripts .. " scripts in PlayerScripts:", C)
    for i, s in scripts do
        if i <= 20 then
            log("  " .. s:GetFullName(), C)
        end
    end
    
    if type(getscriptbytecode) == "function" and type(decompile) == "function" then
        for i, s in scripts do
            if i > 5 then break end
            log("", nil)
            log(">>> " .. s.Name .. ":", G)
            local ok, bytecode = pcall(getscriptbytecode, s)
            if ok and bytecode then
                local ok2, src = pcall(decompile, bytecode)
                if ok2 and src then
                    local lineNum = 0
                    for line in src:gmatch("[^\r\n]+") do
                        lineNum = lineNum + 1
                        if lineNum <= 60 then
                            local show = line
                            if #show > 110 then show = show:sub(1,110).."..." end
                            log("  " .. lineNum .. ": " .. show, C)
                        end
                    end
                    if lineNum > 60 then
                        log("  ... " .. (lineNum-60) .. " more", O)
                    end
                end
            end
        end
    end
end)
if not ok3 then log("ERR: " .. tostring(err3), R) end

-- ========== 4: SPAWN с asset ID из Image ==========
log("", nil)
log("=== 4: SPAWN Gingerscope ===", Y)

local ok4, err4 = pcall(function()
    local sync = require(rs.Database.Sync)
    
    local gs = nil
    local gsKey = nil
    for name, data in pairs(sync.Item) do
        if name:lower():find("gingerscope") and not name:lower():find("bronze") and not name:lower():find("gold") then
            gs = data
            gsKey = name
            break
        end
    end
    
    if not gs then
        log("Gingerscope not found!", R)
        return
    end
    
    local realAssetId = extractAssetId(gs.Image)
    log("Spawning: " .. gsKey, G)
    log("  ItemID: " .. tostring(gs.ItemID), C)
    log("  Real assetId: " .. tostring(realAssetId), G)
    
    -- Находим базовый tool
    local baseTool = nil
    local bp = player:FindFirstChild("Backpack")
    if bp then
        for _, d in bp:GetChildren() do
            if d:IsA("Tool") then
                baseTool = d
                break
            end
        end
    end
    if not baseTool and player.Character then
        for _, d in player.Character:GetChildren() do
            if d:IsA("Tool") then
                baseTool = d
                break
            end
        end
    end
    if not baseTool then
        for _, char in pairs(ws:GetChildren()) do
            if char:IsA("Model") and char:FindFirstChild("Humanoid") then
                local tool = char:FindFirstChildWhichIsA("Tool")
                if tool then
                    baseTool = tool
                    break
                end
            end
        end
    end
    
    if not baseTool then
        log("No base tool found!", R)
        return
    end
    
    log("Base tool: " .. baseTool.Name, C)
    
    -- Читаем текущий MeshId (базовый меш)
    local handle = baseTool:FindFirstChild("Handle")
    local mesh = handle and handle:FindFirstChildOfClass("SpecialMesh")
    local baseMeshId = nil
    if mesh then
        baseMeshId = mesh.MeshId
        log("Base MeshId: " .. tostring(baseMeshId), C)
        log("Base TextureId: " .. tostring(mesh.TextureId), C)
    end
    
    -- Клонируем
    local newTool = baseTool:Clone()
    newTool.Name = "Gingerscope"
    
    -- Ставим в Backpack
    if not bp then
        bp = Instance.new("Folder")
        bp.Name = "Backpack"
        bp.Parent = player
    end
    newTool.Parent = bp
    
    -- Меняем TextureId
    local newHandle = newTool:FindFirstChild("Handle")
    local newMesh = newHandle and newHandle:FindFirstChildOfClass("SpecialMesh")
    
    if newMesh then
        local textureUrl = "http://www.roblox.com/asset/?id=" .. realAssetId
        newMesh.TextureId = textureUrl
        log("New TextureId: " .. textureUrl, G)
        
        -- MeshId оставляем базовый (или тоже ставим?)
        -- Пробуем оба варианта:
        -- Вариант A: только TextureId меняется
        log("MeshId unchanged: " .. tostring(newMesh.MeshId), C)
    else
        log("No SpecialMesh on clone!", R)
        -- Пробуем MeshPart
        if newHandle and newHandle:IsA("MeshPart") then
            newHandle.TextureID = realAssetId
            log("MeshPart TextureID set: " .. realAssetId, G)
        end
    end
    
    -- Атрибуты
    if realAssetId then
        newTool:SetAttribute("ItemID", realAssetId)
    end
    newTool:SetAttribute("ItemType", "Gun")
    newTool:SetAttribute("IsGun", true)
    newTool:SetAttribute("IsWeapon", true)
    newTool:SetAttribute("Rarity", "Ancient")
    
    log("Attributes set ✓", G)
    
    -- Экипируем
    local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        task.wait(0.3)
        humanoid:EquipTool(newTool)
        task.wait(0.5)
        log("Equipped! Check hands!", G)
        
        -- Verify
        if player.Character:FindFirstChild("Gingerscope") then
            local equipped = player.Character.Gingerscope
            local eHandle = equipped:FindFirstChild("Handle")
            local eMesh = eHandle and eHandle:FindFirstChildOfClass("SpecialMesh")
            if eMesh then
                log("Equipped MeshId: " .. tostring(eMesh.MeshId), C)
                log("Equipped TextureId: " .. tostring(eMesh.TextureId), G)
            end
            log("✅ EQUIPPED!", G)
        end
    else
        log("No Humanoid, tool in Backpack", O)
    end
end)
if not ok4 then log("ERR: " .. tostring(err4), R) end

-- ========== 5: Пробуем ещё - MeshId = assetId too ==========
log("", nil)
log("=== 5: Retry with MeshId=assetId ===", Y)

local ok5, err5 = pcall(function()
    local sync = require(rs.Database.Sync)
    
    local gs = nil
    for name, data in pairs(sync.Item) do
        if name:lower():find("gingerscope") and not name:lower():find("bronze") and not name:lower():find("gold") then
            gs = data
            break
        end
    end
    
    local realAssetId = extractAssetId(gs.Image)
    
    -- Находим наш клон
    local bp = player:FindFirstChild("Backpack")
    local tool = nil
    if bp then
        tool = bp:FindFirstChild("Gingerscope")
    end
    if not tool and player.Character then
        tool = player.Character:FindFirstChild("Gingerscope")
    end
    
    if not tool then
        log("Gingerscope tool not found for retry", R)
        return
    end
    
    -- Пробуем второй клон с MeshId = assetId
    local baseTool = nil
    if bp then
        for _, d in bp:GetChildren() do
            if d:IsA("Tool") and d.Name ~= "Gingerscope" then
                baseTool = d
                break
            end
        end
    end
    
    if not baseTool then
        log("No base tool for clone #2", R)
        return
    end
    
    local tool2 = baseTool:Clone()
    tool2.Name = "Gingerscope2"
    tool2.Parent = bp
    
    local h2 = tool2:FindFirstChild("Handle")
    local m2 = h2 and h2:FindFirstChildOfClass("SpecialMesh")
    
    if m2 then
        local assetUrl = "http://www.roblox.com/asset/?id=" .. realAssetId
        m2.MeshId = assetUrl
        m2.TextureId = assetUrl
        log("Gingerscope2: MeshId+TextureId = " .. assetUrl, G)
    end
    
    tool2:SetAttribute("ItemType", "Gun")
    tool2:SetAttribute("IsGun", true)
    tool2:SetAttribute("IsWeapon", true)
    tool2:SetAttribute("Rarity", "Ancient")
    
    -- Экипируем
    local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        task.wait(0.3)
        humanoid:EquipTool(tool2)
        task.wait(0.5)
        log("Gingerscope2 equipped!", G)
    end
    
    log("", nil)
    log("Check: Gingerscope vs Gingerscope2", O)
    log("  1 = only TextureId changed", C)
    log("  2 = MeshId + TextureId both changed", C)
end)
if not ok5 then log("ERR: " .. tostring(err5), R) end

-- ========== ГОТОВО ==========
log("", nil)
log("=== DONE! Lines: " .. count .. " ===", Y)

-- Кнопки Copy/Save
local copyBtn = Instance.new("TextButton")
copyBtn.Parent = frame
copyBtn.Position = UDim2.new(0.02, 0, 1, -40)
copyBtn.Size = UDim2.new(0.28, 0, 0, 30)
copyBtn.BackgroundColor3 = Color3.fromRGB(40, 120, 40)
copyBtn.TextColor3 = Color3.new(1, 1, 1)
copyBtn.TextSize = 13
copyBtn.Font = Enum.Font.GothamBold
copyBtn.Text = "📋 Copy All"
copyBtn.BorderSizePixel = 0
copyBtn.ZIndex = 10

local copyCorner = Instance.new("UICorner")
copyCorner.CornerRadius = UDim.new(0, 6)
copyCorner.Parent = copyBtn

local saveBtn = Instance.new("TextButton")
saveBtn.Parent = frame
saveBtn.Position = UDim2.new(0.33, 0, 1, -40)
saveBtn.Size = UDim2.new(0.28, 0, 0, 30)
saveBtn.BackgroundColor3 = Color3.fromRGB(40, 80, 160)
saveBtn.TextColor3 = Color3.new(1, 1, 1)
saveBtn.TextSize = 13
saveBtn.Font = Enum.Font.GothamBold
saveBtn.Text = "💾 Save File"
saveBtn.BorderSizePixel = 0
saveBtn.ZIndex = 10

local saveCorner = Instance.new("UICorner")
saveCorner.CornerRadius = UDim.new(0, 6)
saveCorner.Parent = saveBtn

local copyStatus = Instance.new("TextLabel")
copyStatus.Parent = frame
copyStatus.Position = UDim2.new(0.64, 0, 1, -40)
copyStatus.Size = UDim2.new(0.33, 0, 0, 30)
copyStatus.BackgroundTransparency = 1
copyStatus.TextColor3 = Color3.fromRGB(100, 255, 100)
copyStatus.TextSize = 11
copyStatus.Font = Enum.Font.Code
copyStatus.Text = ""
copyStatus.TextXAlignment = Enum.TextXAlignment.Left
copyStatus.ZIndex = 10

copyBtn.MouseButton1Click:Connect(function()
    pcall(function()
        if setclipboard then
            setclipboard(textBuffer)
            copyStatus.Text = "✓ Copied!"
        else
            copyStatus.Text = "✗ No clipboard"
        end
    end)
    task.delay(3, function() copyStatus.Text = "" end)
end)

saveBtn.MouseButton1Click:Connect(function()
    pcall(function()
        if writefile then
            writefile("mm2_scan.txt", textBuffer)
            copyStatus.Text = "✓ Saved!"
        else
            copyStatus.Text = "✗ No writefile"
        end
    end)
    task.delay(3, function() copyStatus.Text = "" end)
end)

-- Close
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
