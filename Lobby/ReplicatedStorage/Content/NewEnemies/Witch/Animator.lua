local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
require(ReplicatedStorage.Client.Modules.Shaker)

local Animator = {}
Animator.__index = Animator

local _ = { throwTime = 0.9, length = 2 }

local _ = { dtMultiplier = 6, gravity = -1.5, velocity = 4 }

function Animator:Initialize()
	function self.HideFlask(flag: boolean)
		local handle = self.Model:FindFirstChild("Handle")

		if handle then
			handle.Transparency = flag and 1 or 0

			local gloop = handle:FindFirstChild("Gloop")

			if gloop then
				gloop.Transparency = flag and 1 or 0
			end
		end
	end

	self.Executables = {
		Attack = function(p, p2, p3)
			Animation.new({
				Track = self.Model.Animations.Throw,
				Target = self.Model.AnimationController
			}):Play()

			self:Delay(0.9)

			local clone = self.Model.Handle:Clone()
			clone.Anchored = true
			clone.Parent = workspace.CurrentCamera

			self.HideFlask(true)

			local cframe = self.Model.Handle.CFrame
			local number = Random.new():NextNumber()

			ItemDrop.Drop(cframe, p, clone, 6, -1.5, 4, function(p4, p5, p6)
				local v = CFrame.lookAt(p5, p6) * CFrame.Angles(number + p4, 0, 0)
				return v - v.Position
			end):andThen(function(p4)
				clone:Destroy()

				EmitterManager.Emit("BileExplosion", CFrame.new(p4 or p), p2)
			end)

			self:Delay(p3 / 2)
			self.HideFlask(false)
		end
	}
end

return Animator