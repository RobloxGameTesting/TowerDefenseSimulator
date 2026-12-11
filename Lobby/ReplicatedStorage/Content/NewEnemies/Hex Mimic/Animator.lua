local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self._animations = {}
	self._stateManager = StateManager.new()

	local animator = self.Model.AnimationController.Animator

	local transform = self.Model.Animations:WaitForChild("Transform")
	self._animations.Transform = Animation.new({ Track = transform, Target = animator })

	local runOpen = self.Model.Animations:WaitForChild("RunOpen")
	self._animations.Run = Animation.new({ Track = runOpen, Target = animator })

	self._stateManager:addStates({
		{
			name = "Walk",
			onEnter = function() end
		},
		{
			name = "Transform",
			onEnter = function()
				self._animations.Transform:Play()
			end
		},
		{
			name = "Run",
			onEnter = function()
				self._animations.Run:Play()
			end
		}
	})

	self.Executables = {
		StateChanged = function(p: string)
			self._stateManager:changeState(p)
		end
	}

	self._stateManager:changeState("Walk")
end

return Animator