local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local _ = {
	equip = "rbxassetid://137220010575770",
	loop = "rbxassetid://83701340486129",
	unequip = "rbxassetid://109154974023448"
}

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local instance = self.Character.Instance
	local humanoidRootPart = instance:WaitForChild("HumanoidRootPart")
	local tomebook = instance:WaitForChild("tomebook")
	local clone = tomebook:Clone()
	self.OutroMaid:Mark(clone)
	clone.Parent = instance

	local tomebookfinal = clone:WaitForChild("tomebookfinal"):WaitForChild("tomebookfinal")
	tomebookfinal.Part0 = humanoidRootPart
	tomebook:Destroy()

	for i = 1, 3 do
		local child = instance:WaitForChild("Skeleton" .. i)
		local clone2 = child:Clone()
		self.OutroMaid:Mark(clone2)
		clone2.Parent = child.Parent
		child:Destroy()
		local torso = clone2:WaitForChild("Torso" .. i):WaitForChild("Torso")
		torso.Part0 = humanoidRootPart
	end

	local tomeEffect = instance:WaitForChild("TomeEffect")
	local clone2 = tomeEffect:Clone()
	self.OutroMaid:Mark(clone2)
	clone2.Parent = instance
	tomeEffect:Destroy()
	local cast = instance:WaitForChild("Cast")
	local clone3 = cast:Clone()
	self.OutroMaid:Mark(clone3)
	clone3.Parent = instance
	cast:Destroy()

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = { instance }

	local raycastResult = workspace:Raycast(humanoidRootPart.Position, Vector3.new(0, -15, 0), raycastParams)

	if raycastResult then
		clone2:PivotTo(CFrame.new(raycastResult.Position))
		clone3:PivotTo(CFrame.new(raycastResult.Position))
	else
		clone2:PivotTo(humanoidRootPart.CFrame * CFrame.new(0, -3, 0))
		clone3:PivotTo(humanoidRootPart.CFrame * CFrame.new(0, -3, 0))
	end

	self._animations = {
		loop = self:LoadAnimation("rbxassetid://83701340486129"),
		unequip = self:LoadAnimation("rbxassetid://109154974023448", true)
	}
	self._initialized = true

	self:OnTrackPlayed("rbxassetid://137220010575770", function(object)
		EmitterManager.manualEmit(clone3)
		task.wait(0.25)
		EmitterManager.toggle(clone2, true)
		task.wait(4.01)
		object:Stop()
		self._animations.loop:Play()
	end)
end

function Animator:Destroy()
	if self._initialized and not self.Preview then
		self._animations.unequip:Play()
		self:FinishAfter(1.6)
	else
		self.OutroMaid:Sweep()
	end
end

return Animator