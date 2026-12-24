
-- ALB HUB BERRY FINDER
-- Roblox Studio / game do bạn sở hữu

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer

local COLORS = {
    Red = Color3.fromRGB(255, 60, 60),
    Blue = Color3.fromRGB(40, 130, 255),
    Green = Color3.fromRGB(40, 210, 100),
    Purple = Color3.fromRGB(160, 70, 255),
    Orange = Color3.fromRGB(255, 145, 30),
    Yellow = Color3.fromRGB(255, 220, 40),
    Pink = Color3.fromRGB(255, 100, 190),
    White = Color3.fromRGB(245, 245, 245)
}

local gui = Instance.new("ScreenGui")
gui.Name = "ALBBerryFinder"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(320, 430)
main.Position = UDim2.new(0.5, -160, 0.5, -215)
main.BackgroundColor3 = Color3.fromRGB(18, 24, 38)
main.BorderSizePixel = 0
main.Parent = gui

Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -45, 0, 45)
title.Position = UDim2.fromOffset(12, 0)
title.BackgroundTransparency = 1
title.Text = "ALB HUB | BERRY FINDER"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 17
title.Parent = main

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(30, 30)
close.Position = UDim2.new(1, -38, 0, 7)
close.Text = "X"
close.Parent = main
close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 25)
status.Position = UDim2.fromOffset(10, 42)
status.BackgroundTransparency = 1
status.Text = "Status: Ready"
status.TextColor3 = Color3.fromRGB(80, 190, 255)
status.Font = Enum.Font.Gotham
status.TextSize = 12
status.Parent = main

local refresh = Instance.new("TextButton")
refresh.Size = UDim2.new(1, -20, 0, 35)
refresh.Position = UDim2.fromOffset(10, 72)
refresh.Text = "REFRESH"
refresh.BackgroundColor3 = Color3.fromRGB(40, 100, 220)
refresh.TextColor3 = Color3.new(1, 1, 1)
refresh.Font = Enum.Font.GothamBold
refresh.Parent = main

local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -20, 1, -120)
list.Position = UDim2.fromOffset(10, 115)
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollBarThickness = 4
list.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 7)
layout.Parent = list

local labels = {}

for name, color in pairs(COLORS) do
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -5, 0, 42)
    card.BackgroundColor3 = Color3.fromRGB(35, 45, 62)
    card.Parent = list
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)

    local dot = Instance.new("Frame")
    dot.Size = UDim2.fromOffset(17, 17)
    dot.Position = UDim2.fromOffset(10, 12)
    dot.BackgroundColor3 = color
    dot.Parent = card
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

    local textLabel = Instance.new("TextLabel")
    textLabel.Size = UDim2.new(1, -40, 1, 0)
    textLabel.Position = UDim2.fromOffset(38, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.Text = name .. " Berry | Not found"
    textLabel.TextColor3 = Color3.new(1, 1, 1)
    textLabel.TextXAlignment = Enum.TextXAlignment.Left
    textLabel.Font = Enum.Font.Gotham
    textLabel.TextSize = 13
    textLabel.Parent = card

    labels[name] = textLabel
end

local function scan()
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")

    if not root then
        status.Text = "Character unavailable"
        return
    end

    local nearest = {}
    for name in pairs(COLORS) do
        nearest[name] = math.huge
    end

    for _, obj in ipairs(Workspace:GetDescendants()) do
        local lower = string.lower(obj.Name)
        local matched

        for name in pairs(COLORS) do
            if string.find(lower, string.lower(name) .. " berry", 1, true) then
                matched = name
                break
            end
        end

        if matched then
            local part

            if obj:IsA("BasePart") then
                part = obj
            elseif obj:IsA("Model") then
                part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
            end

            if part then
                local distance = (root.Position - part.Position).Magnitude
                nearest[matched] = math.min(nearest[matched], distance)
            end
        end
    end

    local count = 0

    for name, distance in pairs(nearest) do
        if distance == math.huge then
            labels[name].Text = name .. " Berry | Not found"
        else
            labels[name].Text = name .. " Berry | " .. math.floor(distance) .. " studs"
            count += 1
        end
    end

    status.Text = "Found: " .. count .. "/8"
    list.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 5)
end

refresh.MouseButton1Click:Connect(scan)

task.spawn(function()
    while gui.Parent do
        scan()
        task.wait(1)
    end
end)
