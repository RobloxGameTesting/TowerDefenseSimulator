local ReplicatedStorage = game:GetService("ReplicatedStorage")

local useReplicatedState = require(script.Parent.useReplicatedState)
local useTagReplicatorInstance = require(script.Parent.useTagReplicatorInstance)

local StateReplicators = ReplicatedStorage:WaitForChild("StateReplicators")

local function useGlobalTrial()
	return (useReplicatedState(
		useTagReplicatorInstance(StateReplicators, "TrialsStateReplicator", "TrialsState"),
		"GlobalTrial",
		""
	))
end

return useGlobalTrial