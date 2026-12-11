local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.praiseAnim = Animation.new({
		Track = self.Model.Animations.Praise,
		Target = self.Model.AnimationController
	})

	self.Model.HumanoidRootPart.Spell.MaxVelocity = 0.025

	self.Executables = {
		Start = function(p)
			self.praiseAnim:Play()
			self.Model.Spell.Size = Vector3.new(0, self.Model.Spell.Size.Y, 0)
			TweenService:Create(
				self.Model.Spell,
				TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
				{ Transparency = 0.35 }
			):Play()
			TweenService:Create(
				self.Model.Spell.Mesh,
				TweenInfo.new(1.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, 0),
				{
					Scale = Vector3.new(p * 0.4, 1, p * 0.4)
				}
			):Play()
			self.Model.Head.Praise:Play()
			self.Model["Left Arm"].View.ParticleEmitter.Enabled = true
			self.Model["Right Arm"].View.ParticleEmitter.Enabled = true
		end,
		End = function()
			self.praiseAnim:Stop()
			TweenService:Create(
				self.Model.Spell,
				TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
				{ Transparency = 1 }
			):Play()
			TweenService:Create(
				self.Model.Spell.Mesh,
				TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
				{ Scale = Vector3.new(0, 1, 0) }
			):Play()
			self.Model["Left Arm"].View.ParticleEmitter.Enabled = false
			self.Model["Right Arm"].View.ParticleEmitter.Enabled = false
		end,
		Heal = function(instance)
			local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")

			if humanoidRootPart then
				local enemyHeal = humanoidRootPart:FindFirstChild("EnemyHeal")

				if enemyHeal then
					enemyHeal.Wave2:Emit(1)
					return
				end

				local clone = self.Model.HumanoidRootPart.EnemyHeal:Clone()
				clone.Parent = humanoidRootPart
				clone.Glow:Emit(1)
				clone.Icon:Emit(1)
				clone.Wave:Emit(1)
			end
		end,
		Death = function()
			Animation.new({
				Track = self.Model.Animations.Dead,
				Target = self.Model.AnimationController
			}):Play()

			for _, emitter in pairs(self.Model.Torso.DeathEffect:GetChildren()) do
				if emitter:IsA("ParticleEmitter") then
					emitter.Enabled = true
				end
			end

			wait(3.8)

			Laser:Bolt({
				["Start"] = self.Model.Torso.Position + Vector3.new(0, 30, 0),
				Pos = self.Model.Torso.Position,
				Color = BrickColor.new("Artichoke"),
				Transparency = 0.1,
				Size = 0.3,
				Fade = 2,
				Type = "Fade"
			})

			EffectsController.Explosion({
				["Position"] = self.Model.Torso.Position,
				Radius = 20,
				Color = BrickColor.new("Artichoke"),
				Sound = 440145223,
				Material = Enum.Material.Neon,
				Particles = true,
				Visible = true
			})
		end
	}
end

return Animator