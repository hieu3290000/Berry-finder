-- ALB HUB | BERRY FINDER
-- Roblox Studio / LocalScript
-- Scans client-visible Workspace objects whose names contain "berry".
-- This is a finder only; it does not teleport, collect, or modify game state.

local Players = game:GetService("Players")
local player = Players.LocalPlayer

local SCAN_INTERVAL = 3

local function findPart(instance)
    if instance:IsA("BasePart") then
        return instance
    end
    return instance:FindFirstChildWhichIsA("BasePart", true)
end

local function scanBerries()
    local found = 0

    for _, instance in ipairs(workspace:GetDescendants()) do
        if string.find(string.lower(instance.Name), "berry", 1, true) then
            local part = findPart(instance)
            if part then
                found += 1
                print(string.format(
                    "[ALB] Berry #%d | %s | Position: %s",
                    found,
                    instance:GetFullName(),
                    tostring(part.Position)
                ))
            end
        end
    end

    print(string.format("[ALB] Scan complete | %d matching object(s)", found))
end

while true do
    scanBerries()
    task.wait(SCAN_INTERVAL)
end
