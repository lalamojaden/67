-- JADEN HUB | Size 1.1 | Delta Executor
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local root = character:WaitForChild("HumanoidRootPart")

local noclip = false
local infJump = false
local espEnabled = false
local espObjects = {}

-- =============== GUI (Size 1.1) ===============
local sg = Instance.new("ScreenGui")
sg.Name = "JadenHub"
sg.ResetOnSpawn = false
sg.Parent = (gethui and gethui()) or player.PlayerGui

local main = Instance.new("Frame")
main.Size = UDim2.new(1.1, 0, 0.65, 0)   -- Size 1.1 as requested
main.Position = UDim2.new(0.5, -main.Size.X.Offset/2, 0.15, 0)
main.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
main.Active = true
main.Draggable = true
main.Parent = sg

Instance.new("UICorner", main).CornerRadius = UDim.new(0, 18)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0.09, 0)
title.BackgroundTransparency = 1
title.Text = "🌀 JADEN HUB"
title.TextColor3 = Color3.fromRGB(0, 255, 180)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = main

-- Fling Section
local flingBox = Instance.new("TextBox")
flingBox.Size = UDim2.new(0.85, 0, 0.08, 0)
flingBox.Position = UDim2.new(0.075, 0, 0.13, 0)
flingBox.PlaceholderText = "Type player name to search..."
flingBox.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
flingBox.TextColor3 = Color3.fromRGB(255,255,255)
flingBox.TextScaled = true
flingBox.Parent = main
Instance.new("UICorner", flingBox).CornerRadius = UDim.new(0, 10)

local flingBtn = Instance.new("TextButton")
flingBtn.Size = UDim2.new(0.85, 0, 0.08, 0)
flingBtn.Position = UDim2.new(0.075, 0, 0.23, 0)
flingBtn.BackgroundColor3 = Color3.fromRGB(220, 20, 60)
flingBtn.Text = "🚀 FLING PLAYER"
flingBtn.TextColor3 = Color3.fromRGB(255,255,255)
flingBtn.TextScaled = true
flingBtn.Parent = main
Instance.new("UICorner", flingBtn).CornerRadius = UDim.new(0, 10)

-- Toggles
local function makeToggle(text, yPos, defaultState)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.85, 0, 0.08, 0)
    btn.Position = UDim2.new(0.075, 0, yPos, 0)
    btn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    btn.Text = text .. " : OFF"
    btn.TextColor3 = Color3.fromRGB(255,255,255)
    btn.TextScaled = true
    btn.Parent = main
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
    return btn
end

local noclipBtn = makeToggle("Noclip", 0.35)
local jumpBtn   = makeToggle("Infinite Jump", 0.45)
local espBtn    = makeToggle("Rainbow ESP", 0.55)

-- =============== LOGIC ===============
local function getPlayer(query)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player and string.find(string.lower(p.Name), string.lower(query)) then
            return p
        end
    end
    return nil
end

local function fling(target)
    if not target or not target.Character then return end
    local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
    if not tRoot then return end
    
    local oldCFrame = root.CFrame
    root.Velocity = (tRoot.Position - root.Position).Unit * 300 + Vector3.new(0, 80, 0)
    
    task.wait(0.5)
    root.CFrame = oldCFrame
    root.Velocity = Vector3.new(0,0,0)
    
    game.StarterGui:SetCore("SendNotification", {Title="JADEN HUB", Text="Flung "..target.Name, Duration=2})
end

-- Noclip
RunService.Stepped:Connect(function()
    if noclip and character then
        for _, part in pairs(character:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end
end)

-- Infinite Jump
UserInputService.JumpRequest:Connect(function()
    if infJump and character:FindFirstChild("Humanoid") then
        character.Humanoid:ChangeState("Jumping")
    end
end)

-- Rainbow ESP
local function updateESP()
    while espEnabled do
        local hue = (tick() % 4) / 4
        for _, esp in ipairs(espObjects) do
            if esp.Adornee and esp.Adornee.Parent then
                esp.FillColor = Color3.fromHSV(hue, 1, 1)
            end
        end
        RunService.Heartbeat:Wait()
    end
end

-- Toggle Functions
noclipBtn.MouseButton1Click:Connect(function()
    noclip = not noclip
    noclipBtn.Text = "Noclip : " .. (noclip and "ON" or "OFF")
    noclipBtn.BackgroundColor3 = noclip and Color3.fromRGB(0,180,0) or Color3.fromRGB(35,35,35)
end)

jumpBtn.MouseButton1Click:Connect(function()
    infJump = not infJump
    jumpBtn.Text = "Infinite Jump : " .. (infJump and "ON" or "OFF")
    jumpBtn.BackgroundColor3 = infJump and Color3.fromRGB(0,180,0) or Color3.fromRGB(35,35,35)
end)

espBtn.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled
    espBtn.Text = "Rainbow ESP : " .. (espEnabled and "ON" or "OFF")
    espBtn.BackgroundColor3 = espEnabled and Color3.fromRGB(0,180,0) or Color3.fromRGB(35,35,35)
    
    if espEnabled then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player and p.Character then
                local h = Instance.new("Highlight")
                h.Adornee = p.Character
                h.FillTransparency = 0.6
                h.OutlineTransparency = 0
                h.Parent = p.Character
                table.insert(espObjects, h)
            end
        end
        task.spawn(updateESP)
    else
        for _, h in ipairs(espObjects) do h:Destroy() end
        espObjects = {}
    end
end)

-- Fling
flingBtn.MouseButton1Click:Connect(function()
    local target = getPlayer(flingBox.Text)
    if target then
        fling(target)
    else
        game.StarterGui:SetCore("SendNotification", {Title="JADEN HUB", Text="Player not found!", Duration=2})
    end
end)

print("✅ JADEN HUB Loaded | UI Size 1.1 | Drag the frame!")
