local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)

local SkillEffectsReplicator = {
	Emit = function(value: string, position: Vector3)
		if not (value and position) then
			warn("Invalid arguments for SkillEffectsReplicator.Emit:", value, position)
		elseif type(value) == "string" and typeof(position) == "Vector3" then
			EmitterManager.Emit(value, CFrame.new(position))
		else
			warn(
				"Invalid argument types for SkillEffectsReplicator.Emit. Expected (string, Vector3), got:",
				type(value),
				(typeof(position))
			)
		end
	end
}
NewNetwork.Channel("SkillEffects"):onUnreliableEvent("Emit", function(...)
	SkillEffectsReplicator.Emit(...)
end)

return SkillEffectsReplicator