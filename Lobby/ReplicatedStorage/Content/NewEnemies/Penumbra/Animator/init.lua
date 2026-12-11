local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local PenumbraAnimatorStates = require(script:WaitForChild("PenumbraAnimatorStates"))

local Animator = {}
Animator.__index = Animator

function Animator:Animate(p: string, p2: number?)
	local animation = self._animations[p]

	if animation then
		return animation:Play(p2)
	end

	return nil
end

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")

	self._animations = {}

	for _, animation in animations:GetChildren() do
		if animation:IsA("Animation") and animation.Name ~= "Walk" then
			self._animations[animation.Name] = Animation.new({
				Track = animation,
				Target = self.AnimationAnimator,
				IsPersistent = true,
				IgnorePriority = true,
				Preload = true,
				Entity = self
			})
		end
	end

	self._greyboxMarkers = {}
	self.stateManager = StateManager.new()
	self.stateManager:addStates(PenumbraAnimatorStates(self))

	self.Maid:Mark(function()
		for _, greyboxMarker in self._greyboxMarkers do
			greyboxMarker:Destroy()
		end

		self._greyboxMarkers = {}
	end)

	self.Executables = {
		ChangeState = function(p: string, ...)
			self.stateManager:changeState(p, self, ...)
		end,
		SummoningEclipse = function()
			self.stateManager:changeState("SummoningEclipse", self)
		end,
		Death = function()
			self.stateManager:changeState("Death", self)
		end
	}
end

return Animator