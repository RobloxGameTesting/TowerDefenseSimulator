local ReplicatedStorage = game:GetService("ReplicatedStorage")

local useReplicatedState = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatedState)

local useTagReplicatorInstance = require(ReplicatedStorage.Client.Interfaces.Hooks.useTagReplicatorInstance)

local StateReplicators = ReplicatedStorage:WaitForChild("StateReplicators")

local function useModifierVoteLocked(): boolean
	return useReplicatedState(
		useTagReplicatorInstance(StateReplicators, "ModifierReplicator", "ModifierManager"),
		"Locked",
		nil
	) == true
end

return useModifierVoteLocked