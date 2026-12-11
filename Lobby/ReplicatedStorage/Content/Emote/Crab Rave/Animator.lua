local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)

local _ = { intro = "rbxassetid://134558138326100", loop = "rbxassetid://128117708781178" }

local Animator = {}
Animator.__index = Animator

local function toggleParticles(folder, enabled: boolean)
	for _, emitter in folder:GetDescendants() do
		if emitter:IsA("ParticleEmitter") then
			emitter.Enabled = enabled
		end
	end
end

function Animator:Initialize()
	local instance = self.Character.Instance
	local humanoidRootPart = instance:WaitForChild("HumanoidRootPart")
	local humanoid = instance:WaitForChild("Humanoid")

	local crabs = instance:WaitForChild("CRABs")
	local animations = crabs:WaitForChild("Animations")
	local rootPart = crabs:WaitForChild("RootPart")
	local rootMotor = crabs:WaitForChild("RootMotor")

	local animator = crabs:WaitForChild("AnimationController"):WaitForChild("Animator")
	rootMotor.Part0 = humanoidRootPart
	rootMotor.Part1 = rootPart
	rootMotor.C0 = CFrame.new(0, -humanoid.HipHeight - humanoidRootPart.Size.Y / 2, 0)

	if not self.Preview and self.Local then
		self._sound = EasySound.Play({
			id = 100398234728079,
			looped = true,
			volume = 0.5,
			soundGroupName = "Emotes",
			position = humanoidRootPart.Position,
			timeScaled = false
		})
	end

	self._crabAnimations = {
		intro = animator:LoadAnimation(animations:WaitForChild("Intro")),
		loop = animator:LoadAnimation(animations:WaitForChild("Loop"))
	}

	self._crabAnimations.intro.Looped = false
	self._crabAnimations.intro:Play()
	self:PreloadTrack("rbxassetid://134558138326100")
	self:PreloadTrack("rbxassetid://128117708781178")
	self:OnTrackPlayed("rbxassetid://134558138326100", function(object)
		toggleParticles(rootPart, true)
		task.wait(0.5)
		toggleParticles(humanoidRootPart, false)
		self:PlayTrack("rbxassetid://128117708781178")
		object:Stop()
		self._crabAnimations.loop:Play()
	end)
end

function Animator.update(_, _: number) end

function Animator:Destroy()
	if self._sound then
		self._sound:Destroy()
	end
end

return Animator