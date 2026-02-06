local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remotes = require(ReplicatedStorage.Packages.remotes)
local ViewModel = require(ReplicatedStorage.Shared.ViewModel)

local EquippedEvent = remotes:getEventAsync("Equipped")
local UnequippedEvent = remotes:getEventAsync("Unequipped")

local plr = Players.LocalPlayer
local char = plr.Character or plr.CharacterAdded:Wait()

local ViewModelInstance: typeof(ViewModel)?

EquippedEvent.OnClientEvent:Connect(function()
    local gun = char:FindFirstChild("Gun")
    if not gun then return end

    ViewModelInstance = ViewModel.new({Tool = gun})
    ViewModelInstance:Enable()
end)

UnequippedEvent.OnClientEvent:Connect(function()
    ViewModelInstance:Disable()
    ViewModelInstance = nil
end)