local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
require(ReplicatedStorage.Shared.Modules.ItemDrop)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

local VoidReaper = ReplicatedStorage.Assets.Effects.Mob.VoidReaper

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

	function self:_face(vector3: Vector3)
		local position = self.Model.PrimaryPart.Position
		TweenService:Create(
			self.Model.PrimaryPart,
			TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
			{
				CFrame = CFrame.new(position, (Vector3.new(vector3.X, position.Y, vector3.Z)))
			}
		):Play()
	end

	self._stateManager:addStates({
		{
			name = "Walking",
			onEnter = function()
				self._animations.Walk:Play()
			end
		},
		{
			name = "Summoning",
			onEnter = function()
				self._animations.Summon:Play()
				TimescaleUtilities.Wait(0.8)

				local clone = VoidReaper.NewSummonVFX:Clone()
				clone.CFrame = CFrame.new(self.Model.SpawnEffect.Value.WorldPosition + Vector3.new(0, 0.05, 0))
				EmitterManager.manualEmit(clone)
				clone.Parent = workspace

				TimescaleUtilities.CleanUp(clone, 3)

				self.Model.SpawnEffect.Value.Sound:Play()
			end
		},
		{
			name = "Attacking",
			onEnter = function(p)
				self._animations.SpellThrow:Play()
				self:_face(p)
			end
		},
		{
			name = "Death",
			onEnter = function()
				self._animations.Death:Play()
			end
		}
	})

	self.Executables = {
		SummonCircle = function(parent)
			if not parent then
				return
			end

			local clone = ReplicatedStorage.Assets.Effects.Mob.VoidReaper.SummonCircle:Clone()

			task.delay(0.1, function()
				for _, emitter in clone:GetDescendants() do
					if emitter:IsA("ParticleEmitter") then
						emitter.Enabled = true
					end
				end
			end)

			local rigidConstraint = Instance.new("RigidConstraint")
			rigidConstraint.Attachment0 = clone.VFX
			rigidConstraint.Attachment1 = parent.PrimaryPart.Node
			rigidConstraint.Parent = clone
			clone.Parent = parent

			TimescaleUtilities.Delay(4, function()
				for _, emitter in clone:GetDescendants() do
					if emitter:IsA("ParticleEmitter") then
						emitter.Enabled = false
					end
				end

				TimescaleUtilities.CleanUp(clone, 3)
			end)
		end,
		StateChanged = function(p: string, ...)
			self._stateManager:changeState(p, ...)
		end
	}

	self._stateManager:changeState("Walking")
end

return Animator