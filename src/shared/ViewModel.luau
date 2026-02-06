local RunService = game:GetService("RunService")

local ViewModel = {}
ViewModel.__index = ViewModel

local camera = workspace.CurrentCamera

type ViewModelParams = {
    Tool: Tool,
    Model: Model,
    ViewModelOffset: CFrame
}

local BIND_NAME = "GunViewModel"

function ViewModel.new(params: ViewModelParams)
    local self = setmetatable({}, ViewModel)

    self.Model = params.Model
    self.handle = params.Tool.Handle
    print(self.handle)
    if not self.Model then
        self.Model = self.handle:Clone()

        if self.Model:IsA("Model") then
            self.Model:PivotTo(params.Tool.Grip)
        else
            self.Model.CFrame = params.Tool.Grip
        end
    end

    self.ViewModelOffset = params.ViewModelOffset or CFrame.new(0.9, -1.3, -1.3)

    self.BobbingSpeed = 0.4
    self.BobbingTransitionSpeed = 10
    self.BobbingAmount = 0.05

    self.stride = 0
    self.bobbing = 0

    return self
end

function ViewModel:Enable()
    RunService:BindToRenderStep(
		BIND_NAME,
		Enum.RenderPriority.Camera.Value, 
		function(deltaTime: number)
			self:Update(deltaTime)
		end
	)
    self.handle.Transparency = 1
	self.Model.Parent = workspace
end

function ViewModel:Disable()
    RunService:UnbindFromRenderStep(BIND_NAME)
	self.Model.Parent = nil
    self.handle.Transparency = 0
end

function ViewModel:Update(deltaTime)
    local moveSpeed = (self.handle.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude
	local bobbingSpeed = moveSpeed * self.BobbingSpeed
	local bobbing = math.min(bobbingSpeed, 1)

	self.stride = (self.stride + bobbingSpeed * deltaTime) % (math.pi * 2)
	self.bobbing = math.lerp(self.bobbing, bobbing, math.min(deltaTime * self.BobbingTransitionSpeed, 1))

	local x = math.sin(self.stride)
	local y = math.sin(self.stride * 2)
	local bobbingOffset = Vector3.new(x, y, 0) * self.BobbingAmount* self.bobbing
	local bobbingCFrame = CFrame.new(bobbingOffset)

    self.Model:PivotTo(camera.CFrame * self.ViewModelOffset * bobbingCFrame)
end

return ViewModel :: typeof(ViewModel)