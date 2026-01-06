--[[
AUTO TELEPORT COINS + COORDENADA FIX (BOTÓN, GODMODE)
- Botón ON/OFF
- Teleporta a cualquier coin
- Espera 1.5s
- Teleporta a coordenadas fijas
- Espera 2s
- Funciona tras respawn
- GodMode activo
- GUI movible (misma que AutoCoin Fly)
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")

-- ===== GUI =====
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "TeleportFixGui"
screenGui.Parent = PlayerGui
screenGui.ResetOnSpawn = false

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 250, 0, 110)
frame.Position = UDim2.new(0.04, 0, 0.7, 0)
frame.BackgroundColor3 = Color3.fromRGB(30,30,30)
frame.BorderSizePixel = 0
frame.Parent = screenGui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0,8)

-- Título
local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1, -12, 0, 28)
title.Position = UDim2.new(0, 6, 0, 6)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(220,220,220)
title.Font = Enum.Font.SourceSansBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "Auto collect coins"

-- Contador
local countLabel = Instance.new("TextLabel", frame)
countLabel.Size = UDim2.new(1, -12, 0, 26)
countLabel.Position = UDim2.new(0,6,0,36)
countLabel.BackgroundTransparency = 1
countLabel.TextColor3 = Color3.fromRGB(255,255,255)
countLabel.Font = Enum.Font.SourceSansBold
countLabel.TextSize = 16
countLabel.Text = "Coins: 0"

-- Botón activar
local btn = Instance.new("TextButton", frame)
btn.Size = UDim2.new(1, -12, 0, 34)
btn.Position = UDim2.new(0,6,1,-44)
btn.Text = "ACTIVAR"
btn.Font = Enum.Font.SourceSansBold
btn.TextScaled = true
btn.BackgroundColor3 = Color3.fromRGB(60,150,80)
btn.TextColor3 = Color3.fromRGB(255,255,255)

-- ===== Variables =====
local autofarmActive = false
local coinsCollected = 0
local char = player.Character or player.CharacterAdded:Wait()
local hrp = char:WaitForChild("HumanoidRootPart")
local collected = {}
local noclipConn
local fixedPos = Vector3.new(-5071, 303, 83)

-- ===== GodMode =====
local healthConn
local function applyGodMode()
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    humanoid.Health = humanoid.MaxHealth

    if healthConn then healthConn:Disconnect() end
    healthConn = humanoid.HealthChanged:Connect(function()
        if autofarmActive and humanoid.Health < humanoid.MaxHealth then
            humanoid.Health = humanoid.MaxHealth
        end
    end)
end

local function deactivateGodMode()
    if healthConn then
        healthConn:Disconnect()
        healthConn = nil
    end
end

-- 🔹 Reaplicar GodMode al respawnear
player.CharacterAdded:Connect(function(c)
    char = c
    hrp = char:WaitForChild("HumanoidRootPart")
    if autofarmActive then
        applyGodMode()
    end
end)

-- ===== Noclip =====
local function enableNoclip()
    if noclipConn then return end
    noclipConn = RunService.Stepped:Connect(function()
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end)
end

-- ===== Detectar coins =====
local function isCoin(part)
    if not part:IsA("BasePart") then return false end
    if part.Transparency >= 1 then return false end
    local n = part.Name:lower()
    return n:find("coin") or n:find("money") or n:find("cash")
end

local function getAnyCoin()
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if isCoin(obj) and not collected[obj] then
            return obj
        end
    end
    return nil
end

local function collectCoin(coin)
    if collected[coin] then return end
    collected[coin] = true
    coinsCollected += 1
    countLabel.Text = "Coins: "..coinsCollected
    pcall(function() coin:Destroy() end)
end

-- ===== Loop Teleport =====
local function startTeleportLoop()
    enableNoclip()
    applyGodMode()
    task.spawn(function()
        while autofarmActive do
            local coin = getAnyCoin()
            if coin and coin.Parent then
                hrp.CFrame = CFrame.new(coin.Position + Vector3.new(0,2,0))
                task.wait(1.5)
                collectCoin(coin)
            end

            hrp.CFrame = CFrame.new(fixedPos)
            task.wait(2)
        end
    end)
end

-- ===== Botón =====
btn.MouseButton1Click:Connect(function()
    autofarmActive = not autofarmActive
    if autofarmActive then
        btn.Text = "DETENER"
        char = player.Character or player.CharacterAdded:Wait()
        hrp = char:WaitForChild("HumanoidRootPart")
        startTeleportLoop()
    else
        btn.Text = "ACTIVAR"
        deactivateGodMode()
    end
end)

-- ===== GUI Movible =====
local dragging, dragInput, dragStart, startPos

local function updatePosition(input)
    local delta = input.Position - dragStart
    frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

title.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        updatePosition(input)
    end
end)
