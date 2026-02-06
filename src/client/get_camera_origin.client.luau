local ReplicatedStorage = game:GetService("ReplicatedStorage")
local remotes = require(ReplicatedStorage.Packages.remotes)

local GetCameraOrigin = remotes:getFunctionAsync("GetCameraOriginAndLookVector")
local camera = workspace.CurrentCamera

GetCameraOrigin.OnClientInvoke = function()
    local position = camera.CFrame.Position
    local lookVector = camera.CFrame.LookVector
    return position, lookVector
end
