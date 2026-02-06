local ReplicatedStorage = game:GetService("ReplicatedStorage")
local remotes = require(ReplicatedStorage.Packages.remotes)

local CameraRecoiler = require(ReplicatedStorage.Shared.CameraRecoiler)
local camera_recoil = remotes:getEventAsync("CameraRecoil")

camera_recoil.OnClientEvent:Connect(function(recoilAmount)
    CameraRecoiler.recoilClient(recoilAmount)
end)