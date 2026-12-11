local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	function self.Face(p)
		local humanoidRootPart = self.Model.HumanoidRootPart

		return CFrame.new(humanoidRootPart.CFrame.Position, (Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z)))
	end

	self.Executables = {
		Stab = function(p)
			Animation.new({
				Track = self.Model.Animations.Attack,
				Target = self.Model.AnimationController
			}):Play()

			local face = self.Face(p)
			TweenService:Create(
				self.Model.HumanoidRootPart,
				TweenInfo.new(0.7, Enum.EasingStyle.Cubic, Enum.EasingDirection.In, 0, false, 0),
				{ CFrame = face }
			):Play()

			self:Delay(0.7)
			self.Model.Head.Slash:Play()
		end,
		Death = function()
			local v = Animation.new({
				Track = self.Model.Animations.Death,
				Target = self.Model.AnimationController
			})

			v:Play()

			self.Model.Head.Scream:Play()

			task.defer(function()
				while v.Controller.Length == 0 do
					task.wait()
				end

				self:Delay(v.Controller.Length * 0.98)
				v.Controller:AdjustSpeed(0)
			end)

			local lastTime = tick()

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

			while (tick() - lastTime) * GameState.TimeScale < 4.2 do
				local cframe = CFrame.new(
					Random.new():NextNumber(-2.5, 2.5),
					Random.new():NextNumber(-1.25, 1.25),
					Random.new():NextNumber(-1.25, 1.25)
				)

				local v2 = self.Model.HumanoidRootPart.CFrame * cframe

				EffectsController.Explosion({
					["Position"] = v2.Position,
					Radius = Random.new():NextNumber(1.5, 3.5),
					Color = BrickColor.new(Color3.new(1, 0.666667, 0)),
					Sound = 5264403010,
					Material = Enum.Material.Neon,
					Particles = true,
					Visible = true
				})

				self:Delay(Random.new():NextNumber(0.2, 0.4))
			end

			for _, emitter in pairs(self.Model.Torso.DeathParticle:GetChildren()) do
				if emitter:IsA("ParticleEmitter") and emitter.Name ~= "Smoke" then
					emitter.Enabled = false
				end
			end
		end
	}
end

return Animator