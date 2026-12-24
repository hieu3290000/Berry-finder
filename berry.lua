
-- ALB HUB | BERRY FINDER + DISTANCE
-- Roblox Studio LocalScript
-- Dành cho game do bạn sở hữu

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local SCAN_INTERVAL = 1

local berryColors = {
    Red = Color3.fromRGB(239, 68, 68),
    Blue = Color3.fromRGB(37, 131, 232),
    Green = Color3.fromRGB(34, 164, 71),
    Purple = Color3.fromRGB(147, 51, 234),
    Orange = Color3.fromRGB(249, 115, 22),
    Yellow = Color3.fromRGB(234, 179, 8),
    Pink = Color3.fromRGB(236, 72, 153),
    White = Color3.fromRGB(245, 245, 245)
}

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "ALBBerryFinder"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(330, 440)
main.Position = UDim2.new(0.5, -165, 0.5, -220)
main.BackgroundColor3 = Color3.fromRGB(17, 24, 39)
main.BorderSizePixel = 0
main.Parent = gui

Instance.new("UICorner", main).CornerRadius =
    UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -50, 0, 45)
title.Position = UDim2.fromOffset(12, 3)
title.BackgroundTransparency = 1
title.Text = "ALB HUB | BERRY FINDER"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 17
title.Parent = main

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(30, 30)
close.Position = UDim2.new(1, -38, 0, 8)
close.Text = "X"
close.TextColor3 = Color3.new(1, 1, 1)
close.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
close.Parent = main
close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -24, 0, 25)
status.Position = UDim2.fromOffset(12, 45)
status.BackgroundTransparency = 1
status.Text = "Status: Ready"
status.TextColor3 = Color3.fromRGB(100, 200, 255)
status.Font = Enum.Font.Gotham
status.TextSize = 12
status.Parent = main

local refresh = Instance.new("TextButton")
refresh.Size = UDim2.new(1, -24, 0, 35)
refresh.Position = UDim2.fromOffset(12, 73)
refresh.Text = "SCAN BERRIES"
refresh.TextColor3 = Color3.new(1, 1, 1)
refresh.BackgroundColor3 = Color3.fromRGB(37, 99, 235)
refresh.Font = Enum.Font.GothamBold
refresh.TextSize = 14
refresh.Parent = main

Instance.new("UICorner", refresh).CornerRadius =
    UDim.new(0, 8)

local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -24, 1, -120)
list.Position = UDim2.fromOffset(12, 115)
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollBarThickness = 4
list.CanvasSize = UDim2.new()
list.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 7)
layout.Parent = list

local labels = {}

for name, color in pairs(berryColors) do
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -8, 0, 45)
    card.BackgroundColor3 = Color3.fromRGB(31, 41, 55)
    card.Parent = list

    Instance.new("UICorner", card).CornerRadius =
        UDim.new(0, 8)

    local dot = Instance.new("Frame")
    dot.Size = UDim2.fromOffset(17, 17)
    dot.Position = UDim2.fromOffset(12, 14)
    dot.BackgroundColor3 = color
    dot.Parent = card

    Instance.new("UICorner", dot).CornerRadius =
        UDim.new(1, 0)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -45, 1, 0)
    label.Position = UDim2.fromOffset(40, 0)
    label.BackgroundTransparency = 1
    label.Text = name .. " Berry | Not found"
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.Parent = card

    labels[name] = label
end

local function findPart(obj)
    if obj:IsA("BasePart") then
        return obj
    end

    if obj:IsA("Model") then
        return obj.PrimaryPart
            or obj:FindFirstChildWhichIsA("BasePart", true)
    end

    return nil
end

local function scanBerries()
    local character = player.Character
    local root = character and
        character:FindFirstChild("HumanoidRootPart")

    if not root then
        status.Text = "Character unavailable"
        return
    end

    local nearest = {}
    local seenParts = {}

    for name in pairs(berryColors) do
        nearest[name] = math.huge
    end

    local found = 0

    for _, obj in ipairs(Workspace:GetDescendants()) do
        local objectName = string.lower(obj.Name)

        if string.find(objectName, "berry", 1, true) then
            local part = findPart(obj)

            if part and not seenParts[part] then
                seenParts[part] = true

                local matchedColor

                for colorName in pairs(berryColors) do
                    if string.find(
                        objectName,
                        string.lower(colorName),
                        1,
                        true
                    ) then
                        matchedColor = colorName
                        break
                    end
                end

                if matchedColor then
                    local distance =
                        (root.Position - part.Position).Magnitude

                    nearest[matchedColor] = math.min(
                        nearest[matchedColor],
                        distance
                    )

                    found += 1
                end
            end
        end
    end

    for name, distance in pairs(nearest) do
        if distance == math.huge then
            labels[name].Text =
                name .. " Berry | Not found"
        else
            labels[name].Text =
                name .. " Berry | " ..
                math.floor(distance) .. " studs"
        end
    end

    status.Text = "Scan complete | Found: " .. found
    list.CanvasSize = UDim2.fromOffset(
        0,
        layout.AbsoluteContentSize.Y + 5
    )
end

refresh.MouseButton1Click:Connect(scanBerries)

task.spawn(function()
    while gui.Parent do
        scanBerries()
        task.wait(SCAN_INTERVAL)
    end
end)
