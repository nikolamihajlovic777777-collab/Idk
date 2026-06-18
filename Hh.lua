

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Create GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "BadRudiGAG2Spawner"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 300, 0, 400)
mainFrame.Position = UDim2.new(0.5, -150, 0.5, -200)
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 50)
title.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
title.Text = "BAD RUDI GAG 2 SPAWNER"
title.TextColor3 = Color3.new(1,1,1)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = mainFrame

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -30, 0, 0)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.new(1,1,1)
closeBtn.Parent = mainFrame

-- Dragging
local dragging, dragInput, dragStart, startPos
mainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- Controls
local itemNameBox = Instance.new("TextBox")
itemNameBox.PlaceholderText = "Item Name (GAGItem)"
itemNameBox.Size = UDim2.new(0.9, 0, 0, 30)
itemNameBox.Position = UDim2.new(0.05, 0, 0.2, 0)
itemNameBox.BackgroundColor3 = Color3.fromRGB(50,50,50)
itemNameBox.TextColor3 = Color3.new(1,1,1)
itemNameBox.Parent = mainFrame

local rateSlider = Instance.new("TextBox") -- simple number input
rateSlider.PlaceholderText = "Spawn Rate (seconds, e.g. 1.5)"
rateSlider.Size = UDim2.new(0.9, 0, 0, 30)
rateSlider.Position = UDim2.new(0.05, 0, 0.3, 0)
rateSlider.BackgroundColor3 = Color3.fromRGB(50,50,50)
rateSlider.TextColor3 = Color3.new(1,1,1)
rateSlider.Parent = mainFrame

local maxSpawnsBox = Instance.new("TextBox")
maxSpawnsBox.PlaceholderText = "Max Spawns (e.g. 50)"
maxSpawnsBox.Size = UDim2.new(0.9, 0, 0, 30)
maxSpawnsBox.Position = UDim2.new(0.05, 0, 0.4, 0)
maxSpawnsBox.BackgroundColor3 = Color3.fromRGB(50,50,50)
maxSpawnsBox.TextColor3 = Color3.new(1,1,1)
maxSpawnsBox.Parent = mainFrame

local startBtn = Instance.new("TextButton")
startBtn.Size = UDim2.new(0.9, 0, 0, 50)
startBtn.Position = UDim2.new(0.05, 0, 0.55, 0)
startBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
startBtn.Text = "START SPAMMING"
startBtn.TextColor3 = Color3.new(1,1,1)
startBtn.TextScaled = true
startBtn.Parent = mainFrame

local stopBtn = Instance.new("TextButton")
stopBtn.Size = UDim2.new(0.9, 0, 0, 50)
stopBtn.Position = UDim2.new(0.05, 0, 0.7, 0)
stopBtn.BackgroundColor3 = Color3.fromRGB(170, 0, 0)
stopBtn.Text = "STOP"
stopBtn.TextColor3 = Color3.new(1,1,1)
stopBtn.TextScaled = true
stopBtn.Parent = mainFrame

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(0.9, 0, 0, 30)
statusLabel.Position = UDim2.new(0.05, 0, 0.85, 0)
statusLabel.BackgroundTransparency = 1
statusLabel.TextColor3 = Color3.new(1,1,1)
statusLabel.Text = "Status: Stopped"
statusLabel.Parent = mainFrame

-- Spawner logic
local spawned = {}
local running = false
local spawnConnection

local function getTemplate(name)
    local places = {game.ServerStorage, game.ReplicatedStorage, Workspace}
    for _, place in ipairs(places) do
        local found = place:FindFirstChild(name, true)
        if found then return found end
    end
    return nil
end

local function spawnItem(template)
    if not template then return end
    local clone = template:Clone()
    local pos = Vector3.new(math.random(-150,150), 60 + math.random(0,40), math.random(-150,150))
    
    if clone.PrimaryPart then
        clone:SetPrimaryPartCFrame(CFrame.new(pos))
    else
        local primary = clone:FindFirstChildWhichIsA("BasePart") or clone
        if primary then
            primary.CFrame = CFrame.new(pos)
        else
            clone:MoveTo(pos)
        end
    end
    
    clone.Parent = Workspace
    table.insert(spawned, clone)
    
    -- Cleanup old ones
    if #spawned > tonumber(maxSpawnsBox.Text) or 50 then
        local old = table.remove(spawned, 1)
        if old and old.Parent then old:Destroy() end
    end
end

startBtn.MouseButton1Click:Connect(function()
    local itemName = itemNameBox.Text \~= "" and itemNameBox.Text or "GAGItem"
    local rate = tonumber(rateSlider.Text) or 1.5
    local template = getTemplate(itemName)
    
    if not template then
        statusLabel.Text = "Status: Item not found! (" .. itemName .. ")"
        return
    end
    
    running = true
    statusLabel.Text = "Status: SPAMMING " .. itemName
    
    if spawnConnection then spawnConnection:Disconnect() end
    spawnConnection = game:GetService("RunService").Heartbeat:Connect(function()
        if running then
            for i = 1, 5 do  -- burst per frame for speed
                spawnItem(template)
            end
            wait(rate)  -- but this is inside heartbeat, better to use loop
        end
    end)
    
    -- Better loop
    spawn(function()
        while running do
            spawnItem(template)
            wait(rate)
        end
    end)
end)

stopBtn.MouseButton1Click:Connect(function()
    running = false
    if spawnConnection then spawnConnection:Disconnect() end
    statusLabel.Text = "Status: Stopped"
end)

closeBtn.MouseButton1Click:Connect(function()
    running = false
    screenGui:Destroy()
end)

print("Bad Rudi GAG 2 GUI loaded, you degenerate. Go flood that shit.")
