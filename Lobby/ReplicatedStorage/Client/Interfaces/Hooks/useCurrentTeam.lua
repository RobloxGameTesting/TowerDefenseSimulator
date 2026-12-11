local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local usePlayerTeams = require(ReplicatedStorage.Client.Interfaces.Hooks.usePlayerTeams)

local useMemo = React.useMemo
local LocalPlayer = Players.LocalPlayer

local function useCurrentTeam()
	local v = usePlayerTeams()
	return useMemo(function()
		for k, v2 in v do
			if v2[LocalPlayer] then
				return k
			end
		end

		return Enum2.Team.Player
	end, { v })
end

return useCurrentTeam