local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local _ = {
	playerIdle = "rbxassetid://129650182596917",
	playerStart = "rbxassetid://83277520491007",
	slimeIdle = 103197320888114,
	slimeStart = 136854274025572
}

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local instance = self.Character.Instance
	local humanoidRootPart = instance:WaitForChild("HumanoidRootPart")
	local slime = instance:WaitForChild("Slime")
	local rootMotor = slime:WaitForChild("RootPart"):WaitForChild("RootMotor")
	local animator = slime:WaitForChild("AnimationController"):WaitForChild("Animator")

	slime:PivotTo(humanoidRootPart.CFrame)
	rootMotor.Part1 = humanoidRootPart
	self.slime = slime

	self:PreloadTrack("rbxassetid://129650182596917")
	local v = Animation.new({ Id = 136854274025572, Target = animator, Preload = true })

	local v2 = Animation.new({ Id = 103197320888114, Target = animator, Preload = true })

	self:OnTrackPlayed("rbxassetid://83277520491007", function(object)
		v:Play()
		task.wait(1.9)
		v:Stop()
		object:Stop()
		v2:Play()
		self:PlayTrack("rbxassetid://129650182596917")
	end)
end

return Animator