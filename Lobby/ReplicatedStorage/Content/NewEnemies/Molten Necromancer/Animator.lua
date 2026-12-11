local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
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
		{ name = "Walking" },
		{
			name = "Summoning",
			onEnter = function()
				self._animations.Summon:Play()
				TimescaleUtilities.Wait(0.8)
				EmitterManager.Emit("MoltenSummon", self.Model.PrimaryPart.Node.WorldCFrame)
			end
		}
	})

	self.Executables = {
		StateChanged = function(p: string, ...)
			self._stateManager:changeState(p, ...)
		end
	}

	self._stateManager:changeState("Walking")
end

return Animator