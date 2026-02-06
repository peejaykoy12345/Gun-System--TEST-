local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remotes = require(ReplicatedStorage.Packages.remotes)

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

function Gun:Init()
	self.Model.Activated:Connect(function()
		print("Ran")
		self:Recoil()
		self:Shoot()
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

	local result = workspace:Raycast(origin, lookVector * 100, raycastParams)

	if result and result.Instance and result.Instance.Parent  then
		local humanoid = result.Instance.Parent:FindFirstChildOfClass("Humanoid")
		if not humanoid then return end

		humanoid:TakeDamage(50)
	end
end

return Gun
