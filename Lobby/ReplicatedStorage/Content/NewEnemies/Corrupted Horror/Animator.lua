local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Executables = {
		Death = function(p: number)
			EffectsController.StunRaidus(self.Model.PrimaryPart.Node.WorldCFrame, p)
			EmitterManager.Emit("EnergyExplosion", CFrame.new(self.Model.PrimaryPart.Position), 2)
		end
	}
end

return Animator