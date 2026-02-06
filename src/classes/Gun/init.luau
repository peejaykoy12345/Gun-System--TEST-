local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remotes = require(ReplicatedStorage.Packages.remotes)

local visualizer = require(script.visualizer)

local Gun = {}
Gun.__index = Gun

function Gun.new(plr: Player, model: Tool)
	local self = setmetatable({}, Gun)

	self.plr = plr
	self.Model = model:Clone()

	self.maxAmmo = 10
	self.ammo = self.maxAmmo

	local backpack = plr:WaitForChild("Backpack")
	self.Model.Parent = backpack

	self:Init()

	return self
end

local EquippedEvent = remotes:getEventAsync("Equipped")
local UnequippedEvent = remotes:getEventAsync("Unequipped")

function Gun:Init()
	self.Model.Activated:Connect(function()
		print("Ran")
		self:Recoil()
		self:Shoot()
	end)

	self.Model.Equipped:Connect(function()
		EquippedEvent:FireClient(self.plr)
	end)

	self.Model.Unequipped:Connect(function()
		UnequippedEvent:FireClient(self.plr)
	end)
end

local RecoilEvent = remotes:getEventAsync("CameraRecoil")

function Gun:Recoil()
	local random = Random.new()

	local recoilMin = Vector2.new(0, 10)
	local recoilMax = Vector2.new(5, 20)

	local xDif = recoilMax.X - recoilMin.X
	local yDif = recoilMax.Y - recoilMin.Y
	local x = recoilMin.X + random:NextNumber() * xDif
	local y = recoilMin.Y + random:NextNumber() * yDif

	local recoil = Vector2.new(math.rad(-x), math.rad(y))

	RecoilEvent:FireClient(self.plr, recoil)
end

function Gun:CanShoot()
	return self.ammo > 0
end

local GetCameraOriginAndLookVector: RemoteFunction = remotes:getFunctionAsync("GetCameraOriginAndLookVector")

function Gun:Shoot()
	if not self:CanShoot() then return end

	print("pew pew")
	local origin, lookVector = GetCameraOriginAndLookVector:InvokeClient(self.plr)

	local raycastParams = RaycastParams.new()
	raycastParams.FilterDescendantsInstances = {self.plr.Character} -- optional
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude

	local direction = lookVector * 100

	local result = workspace:Raycast(origin, direction, raycastParams)

	if result then
		local char = self:getCharacterFromInstance(result.Instance)
		if not char then return end

		local humanoid = char.Humanoid

		if result.Instance.Name == "Head" then
			humanoid:TakeDamage(100)
		else
			humanoid:TakeDamage(50)
		end
	end

	visualizer:ray(result, origin, direction)
end

function Gun:getCharacterFromInstance(instance: Instance): Model?
    local current = instance
    while current do
        if current:IsA("Model") and current:FindFirstChildWhichIsA("Humanoid") then
            return current
        end
        current = current.Parent
    end
    return nil
end

return Gun
