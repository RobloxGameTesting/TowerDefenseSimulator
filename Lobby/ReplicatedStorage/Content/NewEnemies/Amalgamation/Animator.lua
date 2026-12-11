local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Executables = {
		spawnMinion = function()
			self.Model.Head.Summon:Play()
			self.Model.Torso.Center.Drops:Emit(12)
		end
	}
end

return Animator