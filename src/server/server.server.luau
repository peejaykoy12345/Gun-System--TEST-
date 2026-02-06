local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Remotes = require(ReplicatedStorage.Packages.remotes)
local GunClass = require(ServerScriptService.Classes.Gun)

local GunModel = ReplicatedStorage.Gun

local PlayerGuns = {}

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Wait()

    local gun = GunClass.new(player, GunModel)
    PlayerGuns[player] = gun
end)

local Shoot = Remotes.new({
    
})