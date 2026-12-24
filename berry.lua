
-- ALB HUB | BERRY FINDER V2
-- Dành cho game Roblox Studio do bạn sở hữu

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer

local berryColors = {
    ["Red"] = Color3.fromRGB(239, 68, 68),
    ["Blue"] = Color3.fromRGB(37, 131, 232),
    ["Green"] = Color3.fromRGB(34, 164, 71),
    ["Purple"] = Color3.fromRGB(147, 51, 234),
    ["Orange"] = Color3.fromRGB(249, 115, 22),
    ["Yellow"] = Color3.fromRGB(234, 179, 8),
    ["Pink"] = Color3.fromRGB(236, 72, 153),
    ["White"] = Color3.fromRGB(245, 245, 245)
}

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

Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 45)
title.Position = UDim2.fromOffset(10, 5)
title.BackgroundTransparency = 1
title.Text = "ALB HUB | BERRY FINDER"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.Parent = main

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -24, 0, 25)
status.Position = UDim2.fromOffset(12, 48)
status.BackgroundTransparency = 1
status.Text = "Status: Waiting..."
status.TextColor3 = Color3.fromRGB(150, 190, 255)
status.Font = Enum.Font.Gotham
status.TextSize = 12
status.Parent = main

local refresh = Instance.new("TextButton")
refresh.Size = UDim2.new(1, -24, 0, 36)
refresh.Position = UDim2.fromOffset(12, 78)
refresh.BackgroundColor3 = Color3.fromRGB(37, 99, 235)
refresh.Text = "REFRESH"
refresh.TextColor3 = Color3.new(1, 1, 1)
refresh.Font = Enum.Font.GothamBold
refresh.TextSize = 14
refresh.Parent = main

Instance.new("UICorner", refresh).CornerRadius = UDim.new(0, 8)

local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -24, 1, -130)
list.Position = UDim2.fromOffset(12, 122)
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollBarThickness = 4
list.CanvasSize = UDim2.new()
list.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.Parent = list

local labels = {}

for name, color in pairs(berryColors) do
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -8, 0, 48)
    card.BackgroundColor3 = Color3.fromRGB(31, 41, 55)
    card.Parent = list

    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)

    local dot = Instance.new("Frame")
    dot.Size = UDim2.fromOffset(18, 18)
    dot.Position = UDim2.fromOffset(12, 15)
    dot.BackgroundColor3 = color
    dot.Parent = card

    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -48, 1, 0)
    label.Position = UDim2.fromOffset(42, 0)
    label.BackgroundTransparency = 1
    label.Text = name .. " Berry: Chưa tìm thấy"
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.Parent = card

    labels[name] = label
end

local function getPosition(obj)
    if obj:IsA("BasePart") then
        return obj.Position
    elseif obj:IsA("Model") then
        local part = obj.PrimaryPart
            or obj:FindFirstChildWhichIsA("BasePart", true)

        if part then
            return part.Position
        end
    end

    return nil
end

local function scanBerries()
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")

    if not root then
        status.Text = "Status: Character unavailable"
        return
    end

    local nearest = {}

    for name in pairs(berryColors) do
        nearest[name] = math.huge
    end

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") or obj:IsA("BasePart") then
            local objectName = string.lower(obj.Name)

            for name in pairs(berryColors) do
                local target = string.lower(name) .. " berry"

                if objectName == target then
                    local position = getPosition(obj)

                    if position then
                        local distance =
                            (root.Position - position).Magnitude

                        nearest[name] = math.min(
                            nearest[name],
                            distance
                        )
                    end

                    break
                end
            end
        end
    end

    local found = 0

    for name, distance in pairs(nearest) do
        if distance == math.huge then
            labels[name].Text = name .. " Berry: Not found"
        else
            labels[name].Text = name .. " Berry: "
                .. math.floor(distance) .. " studs"

            found += 1
        end
    end

    status.Text = "Status: Scanned | Found: " .. found .. "/8"
    list.CanvasSize = UDim2.fromOffset(
        0,
        layout.AbsoluteContentSize.Y + 5
    )
end

refresh.MouseButton1Click:Connect(scanBerries)

local elapsed = 0

RunService.Heartbeat:Connect(function(dt)
    elapsed += dt

    if elapsed >= 1 then
        elapsed = 0
        scanBerries()
    end
end)

scanBerries()
