local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local Projectile = require(ReplicatedStorage.Shared.Modules.Projectile)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

function Animator:Initialize()
	self.Executables = {
		Fireball = function(position, radius)
			Animation.new({
				Track = self.Model.Animations.Throw,
				Target = self.Model.AnimationController
			}):Play()

			local fireball = self.Model.Fireball
			fireball.Transparency = 0
			fireball.Fire.Enabled = true
			local coal = ReplicatedStorage.Effects.Coal
			self:Delay(0.34)
			local v = {
				["Part"] = coal,
				Speed = 10,
				Gravity = 0,
				Type = "Linear",
				Start = fireball.CFrame,
				End = position,
				Turn = 0
			}

			local calcDuration = Projectile:CalcDuration(v)
			Projectile:Throw(v)
			fireball.Transparency = 1
			fireball.Fire.Enabled = false
			self.Model.Head.Throw:Play()

			TimescaleUtilities.Delay(calcDuration, function()
				EffectsController.Explosion({
					["Position"] = position,
					Radius = radius,
					Color = BrickColor.new("Br. yellowish orange"),
					Sound = 440145223,
					Material = Enum.Material.Neon,
					Particles = true,
					Visible = true
				})
			end)
		end
	}
end

return Animator