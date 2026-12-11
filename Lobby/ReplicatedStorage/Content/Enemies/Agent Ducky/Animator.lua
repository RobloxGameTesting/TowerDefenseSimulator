local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)
require(ReplicatedStorage.Shared.Modules.Projectile)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

function Animator:Initialize()
	function self.Face(p)
		local humanoidRootPart = self.Model.HumanoidRootPart

		humanoidRootPart.CFrame = CFrame.new(
			humanoidRootPart.CFrame.Position,
			(Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z))
		)
	end

	self.Executables = {
		Fire = function(pos, p)
			self.Face(pos)
			self.Model.Weapon.Transparency = 0

			local v = Animation.new({
				Track = self.Model.Animations.FireGun,
				Target = self.Model.AnimationController
			}):Play()

			TimescaleUtilities.Delay(p, function()
				if self.Maid then
					self.Model.Weapon.Transparency = 1
				end
			end)

			v:GetMarkerReachedSignal("FireGun"):Wait()

			self.Model.Weapon.Start.Flash:Emit(1)
			self.Model.Weapon.Start.Spark:Emit(1)
			self.Model.Weapon.Fire:Play()

			Laser:Cast({
				["Start"] = self.Model.Weapon.Start.WorldPosition,
				Pos = pos,
				Color = BrickColor.new("Cork"),
				Transparency = 0.1,
				Size = 0.04,
				Fade = 90,
				Type = "Bullet",
				Bullet = "Normal"
			})
		end
	}
end

return Animator