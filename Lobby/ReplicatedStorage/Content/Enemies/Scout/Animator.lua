local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Executables = {
		Death = function()
			local v = Animation.new({
				Track = self.Model.Animations.Death,
				Target = self.Model.AnimationController,
				ShouldStopAtEnd = true
			})

			v:Play()

			self.Model.Head.Shutdown.PlaybackSpeed = 1 * GameState.TimeScale

			self.Model.Head.Shutdown:Play()

			task.defer(function()
				while v.Controller.Length == 0 do
					self:Delay(0.01)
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