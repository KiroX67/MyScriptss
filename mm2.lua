-- ============================================
-- MM2 DEEP SCANNER — находит Tool где угодно
-- ============================================
local player = game.Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local rs = game:GetService("ReplicatedStorage")
local pg = player.PlayerGui
local ws = game:GetService("Workspace")

local out = {}
function L(s) table.insert(out, s) end

L("=== DEEP TOOL SCANNER ===")
L("Player: " .. player.Name)
L("Character: " .. char.Name)
L("")

-- 1. Ищем Tool в Character (глубоко)
L("--- TOOLS IN CHARACTER ---")
for _, d in char:GetDescendants() do
    if d:IsA("Tool") then
        L("FOUND: " .. d:GetFullName())
    end
end

-- 2. Ищем в Backpack
L("--- TOOLS IN BACKPACK ---")
for _, d in player.Backpack:GetDescendants() do
    if d:IsA("Tool") then
        L("FOUND: " .. d:GetFullName())
    end
end

-- 3. Ищем в PlayerGui (весь интерфейс)
L("--- TOOLS IN PLAYERGUI ---")
for _, d in pg:GetDescendants() do
    if d:IsA("Tool") then
        L("FOUND: " .. d:GetFullName())
    end
end

-- 4. Ищем в Workspace (модель персонажа + окружение)
L("--- TOOLS IN WORKSPACE (персонаж) ---")
local charModel = char
for _, d in charModel:GetDescendants() do
    if d:IsA("Tool") then
        L("FOUND: " .. d:GetFullName())
    end
end

-- 5. Ищем в Workspace все Tool (другие игроки, пикапы)
L("--- TOOLS IN WORKSPACE (всё) ---")
local wsCount = 0
for _, d in ws:GetDescendants() do
    if d:IsA("Tool") then
        L("FOUND: " .. d:GetFullName())
        wsCount = wsCount + 1
        if wsCount >= 30 then L("...(truncated)") break end
    end
end

-- 6. Ищем в ReplicatedStorage
L("--- TOOLS IN REPLICATEDSTORAGE ---")
local rsCount = 0
for _, d in rs:GetDescendants() do
    if d:IsA("Tool") then
        L("FOUND: " .. d:GetFullName())
        -- Показываем содержимое
        for _, sub in d:GetDescendants() do
            if sub:IsA("MeshPart") then
                L("  MeshPart: MeshId=" .. sub.MeshId .. " TexID=" .. sub.TextureID)
            elseif sub:IsA("SpecialMesh") then
                L("  SpecialMesh: MeshId=" .. sub.MeshId .. " TexId=" .. sub.TextureId)
            elseif sub:IsA("BasePart") then
                L("  Part: " .. sub.Name .. " Transp=" .. tostring(sub.Transparency))
            end
        end
        rsCount = rsCount + 1
        if rsCount >= 50 then L("...(truncated)") break end
    end
end

-- 7. Ищем Model которые могут быть оружием
L("--- WEAPON-LIKE MODELS IN RS ---")
for _, d in rs:GetDescendants() do
    if d:IsA("Model") then
        local n = d.Name:lower()
        if n:find("knife") or n:find("gun") or n:find("sword") or n:find("blade") 
            or n:find("weapon") or n:find("pistol") or n:find("revolver") then
            L("MODEL: " .. d:GetFullName() .. " [" .. #d:GetChildren() .. " children]")
        end
    end
end

-- 8. Всё в Backpack (покажем что там вообще есть)
L("--- BACKPACK CONTENTS ---")
for _, c in player.Backpack:GetChildren() do
    L("  " .. c.Name .. " [" .. c.ClassName .. "]")
end

-- 9. Character contents
L("--- CHARACTER CONTENTS ---")
for _, c in char:GetChildren() do
    L("  " .. c.Name .. " [" .. c.ClassName .. "]")
end

-- 10. PlayerGui top-level
L("--- PLAYERGUI CONTENTS ---")
for _, c in pg:GetChildren() do
    L("  " .. c.Name .. " [" .. c.ClassName .. "]")
    for _, sub in c:GetChildren() do
        L("    " .. sub.Name .. " [" .. sub.ClassName .. "]")
    end
end

-- 11. Remotes
L("--- REMOTES (weapon related) ---")
for _, d in rs:GetDescendants() do
    if d:IsA("RemoteFunction") or d:IsA("RemoteEvent") then
        local n = d.Name:lower()
        if n:find("equip") or n:find("tool") or n:find("knife") or n:find("gun") 
            or n:find("spawn") or n:find("item") or n:find("give") or n:find("weapon") 
            or n:find("skin") or n:find("load") or n:find("round") then
            L(d:GetFullName() .. " [" .. d.ClassName .. "]")
        end
    end
end

-- === COPY ===
local result = table.concat(out, "\n")

if setclipboard then
    setclipboard(result)
    print("✅ COPIED! (" .. #result .. " chars)")
else
    print("📋 No setclipboard, showing in console...")
    print(result)
end
