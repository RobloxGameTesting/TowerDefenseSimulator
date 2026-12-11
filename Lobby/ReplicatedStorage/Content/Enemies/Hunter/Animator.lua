local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local Projectile = require(ReplicatedStorage.Shared.Modules.Projectile)

function Animator:Initialize()
	self.ArrowType = "Arrow"
	function self:Arrow(_, childName)
		self.Part = ReplicatedStorage:WaitForChild("Effects"):WaitForChild(childName)

		Projectile:CalcDuration(self)

		Projectile:Throw(self)
	end

	self.Executables = {
		Projectile = function(p)
			local v = Animation.new({
				Track = self.Model.Animations.Shoot,
				Target = self.Model.AnimationController
			})

			local connection = nil
			connection = v.Controller:GetMarkerReachedSignal("Action"):Connect(function(p2)
				if p2 == "Fire" then
					self.Model.Weapon.Arrow.Transparency = 1
					self.Arrow(p, self.Model.Weapon.Pull, self.ArrowType)
					Create("Sound", {
						SoundId = self.Model.Weapon.Handle.Fire.SoundId,
						PlayOnRemove = true,
						Parent = self.Model.Weapon.Handle
					}):Destroy()
				elseif p2 == "Arrow" then
					self.Model.Weapon.FakeArrow.Transparency = 0
				elseif p2 == "Pull" then
					self.Model.Weapon.Arrow.Transparency = 0
					self.Model.Weapon.FakeArrow.Transparency = 1
					Create("Sound", {
						SoundId = self.Model.Weapon.Handle.Draw.SoundId,
						PlayOnRemove = true,
						Parent = self.Model.Weapon.Handle
					}):Destroy()
					connection:Disconnect()
				end
			end)

			v:Play()
		end
	}
end

return Animator