local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ClientAtoms = require(ReplicatedStorage.Shared.Modules.ClientAtoms)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local PVPUtilities = require(ReplicatedStorage.Shared.Modules.PVPUtilities)
local Sift = require(ReplicatedStorage.Packages.Sift)

local v = {}
local pvpLeaderboardPlayers = ClientAtoms.pvpLeaderboardPlayers
local channel = NewNetwork.Channel("PVPLeaderboard")

local function updateLeaderboardState() -- 2 equivalent calls inferred from this helper
	pvpLeaderboardPlayers(function(_)
		local clone = table.clone(v)
		return (Sift.Array.map(clone, function(p, globalRank)
			local key = tonumber(p.key)
			local elo = tonumber(p.value.elo) or -1
			return {
				userId = key,
				rank = PVPUtilities.getRankFromRating(elo) or Enum2.Rank.PrivateI,
				wins = p.value.wins or 0,
				losses = p.value.losses or 0,
				globalRank = globalRank
			}
		end))
	end)
end

local PVPLeaderboardController = {
	init = function()
		channel:onEvent("LeaderboardMonthlyUpdated", function(p)
			v = p
			updateLeaderboardState() -- inferred equivalent call
		end)

		channel:onEvent("LeaderboardMonthlyKeyUpdated", function(p: string, p2)
			local where = Sift.Array.findWhere(v, function(p3): boolean
				return p3.key == p
			end)

			if where then
				v[where] = p2
			else
				table.insert(v, p2)

				table.sort(v, function(a, b): boolean
					return a.sortKey > b.sortKey
				end)
			end

			updateLeaderboardState() -- inferred equivalent call
		end)

		channel:fireServer("Request")
	end
}

task.spawn(PVPLeaderboardController.init)
return PVPLeaderboardController