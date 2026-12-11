local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
require(ReplicatedStorage.Shared.Modules.Projectile)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

function Animator:Initialize()
	self.Executables = {
		Stab = function()
			Animation.new({
				Track = self.Model.Animations.Swing,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Head.Grunt:Play()
			self:Delay(0.4)
			self.Model.Head.Slash:Play()
		end,
		FireBreath = function(_, p)
			local v = Animation.new({
				Track = self.Model.Animations.Fire,
				Target = self.Model.AnimationController
			})

			v:Play(1)

			TimescaleUtilities.Wait(0.5)

			self.Model.Head.Fire:Play()
			self.Model.Spell.Frost.Fire.Enabled = true
			self.Model.Spell.Fire.Enabled = true
			self.Model.Spell.Embers.Enabled = true

			TimescaleUtilities.Wait(p)

			v:Stop(1)
			self.Model.Head.Fire:Stop()
			self.Model.Spell.Frost.Fire.Enabled = false
			self.Model.Spell.Fire.Enabled = false
			self.Model.Spell.Embers.Enabled = false
		end,
		Death = function()
			Animation.new({
				Track = self.Model.Animations.Died,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Sword:Destroy()
			self.Model.Head.Died:Play()
		end
	}
end

return Animator