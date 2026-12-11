local ReplicatedStorage = game:GetService("ReplicatedStorage")

local useGamepass = require(ReplicatedStorage.Client.Interfaces.Hooks.useGamepass)

local function useVIP()
	return useGamepass(10518590)
end

return useVIP