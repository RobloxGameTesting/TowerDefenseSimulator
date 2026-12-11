local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	self._stateManager = StateManager.new()
	self._animations = {}

	for _, child in ipairs(animations:GetChildren()) do
		self._animations[child.Name] = Animation.new({
			Track = child,
			Target = animationController,
			Preload = true
		})
	end

	self._stateManager:addStates({
		{
			name = "Walking",
			onEnter = function()
				self._animations.Walk:Play()
			end
		},
		{
			name = "DashStart",
			onEnter = function()
				self._animations.DashStart:Play()
			end
		},
		{
			name = "Dashing",
			onEnter = function()
				self._animations.Dashing:Play()
			end
		},
		{
			name = "DashEnd",
			onEnter = function()
				self._animations.DashEnd:Play()
			end
		},
		{
			name = "ShieldBreak",
			onEnter = function()
				local v = self._animations.Break:Play()

				local connection = v:GetMarkerReachedSignal("CloneShield"):Connect(function(_)
					local shieldPart = self.Model:FindFirstChild("ShieldPart")
					shieldPart.Transparency = 1
				end)
				v.Ended:Connect(function()
					connection:Disconnect()
				end)
			end
		},
		{
			name = "Death",
			onEnter = function()
				local value = self.Model.Configuration.VFX.GroundImpactDeath.Value

				self._animations.Death:Play()
				TimescaleUtilities.Wait(2.33)
				EmitterManager.manualEmit(value)
			end
		}
	})

	self.Executables = {
		StateChanged = function(p: string)
			self._stateManager:changeState(p)
		end
	}

	self._stateManager:changeState("Walking")
end

return Animator