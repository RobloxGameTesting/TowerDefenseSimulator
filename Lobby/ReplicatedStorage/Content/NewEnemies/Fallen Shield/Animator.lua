local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local Animator = {}
Animator.__index = Animator

local function emitParticles(instance)
	for _, emitter in ipairs(instance:GetChildren()) do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		local emitCount = emitter:GetAttribute("EmitCount")

		if emitCount then
			emitter:Emit(emitCount)
		end
	end
end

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
				TimescaleUtilities.Wait(0.43)
				emitParticles(self.Model.HumanoidRootPart.GroundImpactShield)
			end
		},
		{
			name = "Dashing",
			onEnter = function()
				self._animations.Dashing:Play()
				self.Model.HumanoidRootPart.Dash.Enabled = true
				self.Model.Shield.Particles.Dirt.Enabled = true
				self.Model.Shield.Particles.Dust.Enabled = true
			end,
			onLeave = function()
				self.Model.HumanoidRootPart.Dash.Enabled = false
				self.Model.Shield.Particles.Dirt.Enabled = false
				self.Model.Shield.Particles.Dust.Enabled = false
			end
		},
		{
			name = "DashEnd",
			onEnter = function()
				self._animations.DashEnd:Play()
			end
		},
		{
			name = "Death",
			onEnter = function()
				self._animations.Death:Play()
				TimescaleUtilities.Wait(1.5)
				emitParticles(self.Model.HumanoidRootPart.GroundImpactDeath)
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