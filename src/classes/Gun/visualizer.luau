local Visualizer  = {}
local Debris = game:GetService("Debris")

function Visualizer.ray(self, raycast, origin, direction)
	if not self.DEBUG then return end
	
	local container = Visualizer[self] or Instance.new("Folder", workspace)
	
	local length = direction.Magnitude
	local hitPos = raycast and raycast.Position or (origin + direction)

	local part = Instance.new("Part")
	part.Size = Vector3.new(0.15, 0.15, length)
	part.Color = raycast and Color3.fromRGB(42, 255, 85) or Color3.fromRGB(255, 43, 71)
	part.Material = Enum.Material.Neon
	part.CFrame = CFrame.new(origin, hitPos) * CFrame.new(0, 0, -length / 2)
	part.Anchored = true
	part.CanTouch = false
	part.CanQuery = false
	part.CanCollide = false
	part.Parent = container

	Debris:AddItem(part, .1)

	if raycast then

		local p = Instance.new("Part")
		p.Shape = "Ball"
		p.Size = Vector3.one*.6
		p.Material = Enum.Material.Neon
		p.Color = Color3.fromRGB(188, 255, 235)
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Position = raycast.Position
		p.Name = tostring(raycast.Position)
		p.Parent = container

		Debris:AddItem(p, .1)	

	end
end

return Visualizer