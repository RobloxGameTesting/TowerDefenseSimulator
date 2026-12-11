local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Model.Bomb.Fuse:Play()

	self.Executables = {
		Explode = function(p, p2)
			Shaker:Shake({ 1.5, 20, 0.1, 1 }, 0.2, 0.5)
			EmitterManager.Emit("ImpactExplosion", p, p2)
		end
	}
end

return Animator