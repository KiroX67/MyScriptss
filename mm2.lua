-- ============================================
-- MM2 TOOL DUMPER — Копирует в буфер
-- ============================================
local player = game.Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local rs = game:GetService("ReplicatedStorage")

local tool = char:FindFirstChildOfClass("Tool") or player.Backpack:FindFirstChildOfClass("Tool")
if not tool then
    for _, desc in char:GetDescendants() do
        if desc:IsA("Tool") then tool = desc break end
    end
end

if not tool then
    -- Копируем ошибку
    if setclipboard then setclipboard("ERROR: No tool found") end
    warn("Нет Tool! Экипируй нож.")
    return
end

local out = {}
function L(s) table.insert(out, s) end

L("=== TOOL: " .. tool.Name .. " ===")
L("Class: " .. tool.ClassName)
L("Parent: " .. tool.Parent:GetFullName())
L("")

-- Attributes
L("--- ATTRIBUTES ---")
for k, v in pairs(tool:GetAttributes()) do
    L(k .. " = " .. tostring(v))
end
L("")

-- Tags
L("--- TAGS ---")
for _, t in tool:GetTags() do L(t) end
L("")

-- Все descendants
L("--- DESCENDANTS ---")
for _, d in tool:GetDescendants() do
    local line = d:GetFullName():gsub(tool.Name, "...") .. " [" .. d.ClassName .. "]"
    if d:IsA("BasePart") then
        line ..= " | Size=" .. tostring(d.Size) .. " Color=" .. tostring(d.Color) .. " Mat=" .. tostring(d.Material) .. " Transp=" .. tostring(d.Transparency)
    end
    if d:IsA("MeshPart") then
        line ..= " | MeshId=" .. tostring(d.MeshId) .. " TexID=" .. tostring(d.TextureID)
    end
    if d:IsA("SpecialMesh") then
        line ..= " | MeshId=" .. tostring(d.MeshId) .. " TexId=" .. tostring(d.TextureId) .. " Type=" .. tostring(d.MeshType) .. " Scale=" .. tostring(d.Scale)
    end
    if d:IsA("Texture") then
        line ..= " | Tex=" .. tostring(d.Texture) .. " Face=" .. tostring(d.Face)
    end
    if d:IsA("Decal") then
        line ..= " | Texture=" .. tostring(d.Texture)
    end
    if d:IsA("Weld") then
        line ..= " | P0=" .. tostring(d.Part0 and d.Part0.Name) .. " P1=" .. tostring(d.Part1 and d.Part1.Name) .. " C0=" .. tostring(d.C0)
    end
    if d:IsA("WeldConstraint") then
        line ..= " | P0=" .. tostring(d.Part0 and d.Part0.Name) .. " P1=" .. tostring(d.Part1 and d.Part1.Name)
    end
    if d:IsA("Attachment") then
        line ..= " | CFrame=" .. tostring(d.CFrame)
    end
    if d:IsA("Sound") then
        line ..= " | SoundId=" .. tostring(d.SoundId)
    end
    if d:IsA("Animation") then
        line ..= " | AnimId=" .. tostring(d.AnimationId)
    end
    if d:IsA("BoolValue") or d:IsA("IntValue") or d:IsA("StringValue") or d:IsA("NumberValue") then
        line ..= " | Value=" .. tostring(d.Value)
    end
    L(line)
end
L("")

-- Все Tool в RS
L("--- ALL TOOLS IN RS ---")
local tc = 0
for _, d in rs:GetDescendants() do
    if d:IsA("Tool") then
        L("TOOL: " .. d:GetFullName())
        for _, sub in d:GetDescendants() do
            if sub:IsA("MeshPart") then
                L("  MeshPart: MeshId=" .. sub.MeshId .. " TexID=" .. sub.TextureID .. " Color=" .. tostring(sub.Color))
            elseif sub:IsA("SpecialMesh") then
                L("  SpecialMesh: MeshId=" .. sub.MeshId .. " TexId=" .. sub.TextureId)
            elseif sub:IsA("BasePart") then
                L("  Part: " .. sub.Name .. " Size=" .. tostring(sub.Size) .. " Transp=" .. tostring(sub.Transparency))
            end
        end
        tc = tc + 1
        if tc >= 50 then L("  ...(truncated)") break end
    end
end
L("")

-- Remotes связанные с оружием
L("--- WEAPON REMOTES ---")
for _, d in rs:GetDescendants() do
    if d:IsA("RemoteFunction") or d:IsA("RemoteEvent") then
        local n = d.Name:lower()
        if n:find("equip") or n:find("tool") or n:find("knife") or n:find("gun") or n:find("spawn") or n:find("item") or n:find("give") or n:find("weapon") or n:find("skin") then
            L(d:GetFullName() .. " [" .. d.ClassName .. "]")
        end
    end
end
L("")

-- Все MeshId в игре связанные с оружием
L("--- WEAPON MESHIDS IN GAME ---")
local seen = {}
for _, d in game:GetDescendants() do
    local mid = nil
    if d:IsA("MeshPart") then mid = d.MeshId
    elseif d:IsA("SpecialMesh") then mid = d.MeshId end
    
    if mid and mid ~= "" and not seen[mid] then
        local full = d:GetFullName():lower()
        if full:find("knife") or full:find("gun") or full:find("blade") or full:find("sword") or full:find("tool") or full:find("weapon") then
            seen[mid] = true
            L(mid .. " → " .. d:GetFullName() .. " [" .. d.ClassName .. "]")
            if d:IsA("MeshPart") then L("  TexID: " .. d.TextureID) end
            if d:IsA("SpecialMesh") then L("  TexId: " .. d.TextureId) end
        end
    end
end

-- === КОПИРУЕМ ===
local result = table.concat(out, "\n")

if setclipboard then
    setclipboard(result)
    print("✅ COPIED TO CLIPBOARD! (" .. #result .. " chars)")
else
    -- Fallback: пишем в файл или показываем
    print("setclipboard не найден, пробую TextService...")
    
    -- Показываем в GUI
    local sg = Instance.new("ScreenGui")
    sg.Name = "DumpResult"
    sg.Parent = player.PlayerGui
    
    local tf = Instance.new("TextBox")
    tf.Parent = sg
    tf.Size = UDim2.new(0.8, 0, 0.8, 0)
    tf.Position = UDim2.new(0.1, 0, 0.1, 0)
    tf.BackgroundTransparency = 1
    tf.Text = result
    tf.TextSize = 10
    tf.TextXAlignment = Enum.TextXAlignment.Left
    tf.TextYAlignment = Enum.TextYAlignment.Top
    tf.TextEditable = true
    tf.TextWrapped = false
    tf.ClearTextOnFocus = false
    
    -- Пытаемся скопировать через GuiService
    local gs = game:GetService("GuiService")
    pcall(function()
        tf:CaptureFocus()
        wait(0.1)
        -- Ctrl+A + Ctrl+C эмуляция
    end)
    
    print("📋 TextBox открыт — выдели всё (Ctrl+A) и скопируй (Ctrl+C)")
end
