local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local LightningBolt = require(ReplicatedStorage.Shared.Modules.Lightning.LightningBolt)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Executables = {
		CallToArms = function()
			Animation.new({
				Track = self.Model.Animations.Ability,
				Target = self.Model.AnimationController
			}):Play()

			self.Model.Head.Effect.Wave.Enabled = true

			self:Delay(1.8)

			self.Model.Head.Effect.Wave.Enabled = false
		end,
		Lightning = function(p, p2)
			local position = p.HumanoidRootPart.Position

			local v = {}
			local v2 = {}
			v.WorldPosition = position + Vector3.new(0, 15, 0)
			v.WorldAxis = Vector3.new(0, 0, 1)
			v2.WorldPosition = position
			v2.WorldAxis = Vector3.new(0, 0, 1)

			local v3 = LightningBolt.new(v, v2, 20)
			v3.Color = Color3.new(1, 1, 0.498039)
			TimescaleUtilities.Delay(0.3, function()
				v3:DestroyDissipate()
			end)

			local speedEffect = self.Model.HumanoidRootPart.SpeedEffect

			for _, emitter in pairs(speedEffect:GetChildren()) do
				if not emitter:IsA("ParticleEmitter") then
					continue
				end

				local clone = emitter:Clone()
				clone.Parent = p.Hitbox
				clone.Enabled = true

				TimescaleUtilities.Delay(p2, function()
					clone:Destroy()
				end)
			end
		end,
		Death = function()
			local v = Animation.new({
				Track = self.Model.Animations.Death,
				Target = self.Model.AnimationController
			})

			v:Play()

			self.Model.Head.Shutdown:Play()

			task.defer(function()
				while v.Controller.Length == 0 do
					self:Delay(0.1)
				end

				self:Delay(v.Controller.Length * 0.98)
				v.Controller:AdjustSpeed(0)
			end)

			for _, part in pairs(self.Model:GetDescendants()) do
				if part:IsA("BasePart") and part.Material == Enum.Material.Neon then
					TweenService:Create(
						part,
						TweenInfo.new(3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 0),
						{
							Color = Color3.new(0.0823529, 0.0823529, 0.0823529)
						}
					):Play()
				end
			end

			for _, emitter in pairs(self.Model.Torso.DeathParticle:GetChildren()) do
				if emitter:IsA("ParticleEmitter") then
					emitter.Enabled = true
				end
			end

			self:Delay(1.5)

			for _, emitter in pairs(self.Model.Torso.DeathParticle:GetChildren()) do
				if emitter:IsA("ParticleEmitter") and emitter.Name ~= "Smoke" then
					emitter.Enabled = false
				end
			end
		end
	}
end

return Animator