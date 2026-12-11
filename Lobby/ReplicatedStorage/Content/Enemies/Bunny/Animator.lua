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
		Fireball = function(p, position, radius)
			Animation.new({
				Track = self.Model.Animations.Throw,
				Target = self.Model.AnimationController
			}):Play()

			local club = self.Model.Club
			club.Transparency = 0
			self:Delay(0.45)
			p.Start = club.CFrame
			local calcDuration = Projectile:CalcDuration(p)
			Projectile:Throw(p)
			club.Transparency = 1
			self.Model.Club.Throw:Play()

			TimescaleUtilities.Delay(calcDuration, function()
				EffectsController.Explosion({
					["Position"] = position,
					Radius = radius,
					Color = BrickColor.new("White"),
					Sound = 425160136,
					Material = Enum.Material.Neon,
					Particles = false,
					Visible = false
				})

				club.Transparency = 0
			end)
		end,
		Death = function()
			Animation.new({
				Track = self.Model.Animations.Died,
				Target = self.Model.AnimationController
			}):Play()
		end
	}
end

return Animator