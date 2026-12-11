local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage.Client.Modules

local Charm = require(ReplicatedStorage.Packages.Charm)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local PlayerReplicator = require(Modules.Replicators.PlayerReplicator)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local useAtom = require(ReplicatedStorage.Client.Interfaces.Hooks.useAtom)

local function createEmptyTeams()
	local emptyTeams = {}

	for _, v in Enum2.Team do
		emptyTeams[v] = {}
	end

	return emptyTeams
end

local signal, v = Charm.signal(createEmptyTeams(), tbl.deepCompare)

local function updateTeams()
	local emptyTeams = createEmptyTeams()

	for k in PlayerReplicator.GetPlayers() do
		local player = k.Player

		if player then
			emptyTeams[k.Team][player] = true
		end
	end

	v(emptyTeams)
end

local function setupPlayer(p)
	if PlayerReplicator.WaitForPlayer(p):timeout(5):await() and p.Parent == Players then
		updateTeams()
	end
end

local function initialize()
	Players.PlayerAdded:Connect(setupPlayer)
	Players.PlayerRemoving:Connect(function(player)
		v(function(items)
			for k, item in items do
				if item[player] then
					local clone = table.clone(items)
					local clone2 = table.clone(item)
					clone2[player] = nil
					clone[k] = clone2

					return clone
				end
			end

			return items
		end)
	end)

	for _, v2 in ipairs(Players:GetPlayers()) do
		task.spawn(setupPlayer, v2)
	end
end

local function useTeams()
	return useAtom(signal)
end

initialize()

return useTeams