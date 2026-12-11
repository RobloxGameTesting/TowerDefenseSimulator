local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameRules = require(ReplicatedStorage.Shared.Modules.GameRules)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)
local SkillsUtil = require(ReplicatedStorage.Shared.Modules.SkillsUtil)
local Math = require(ReplicatedStorage.Shared.Modules.Utils.math)
local content = Content("Gamemodes")

local random = Random.new()

local function isLogbookDisabled()
	if typeof(GameState.GameMode) ~= "string" or typeof(GameState.Difficulty) ~= "string" then
		return false
	end

	local child = content:FindFirstChild(GameState.GameMode)
	local difficulties = child and child:FindFirstChild("Difficulties")
	local child2 = difficulties and difficulties:FindFirstChild(GameState.Difficulty)
	local displayInfo = child2 and child2:FindFirstChild("DisplayInfo")

	if not (displayInfo and displayInfo:IsA("ModuleScript")) then
		return false
	end

	local success, result = pcall(require, displayInfo)

	if success then
		if typeof(result) == "table" then
			success = result.DisableLogbookSpawning == true
		else
			success = false
		end
	end

	return success
end

return {
	onEnableServer = function(p, _, _)
		local ItemPickupService = require(ServerStorage.Server.Services.Game.ItemPickupService)
		local PlayerService = require(ServerStorage.Server.Services.Shared.PlayerService)
		local FFlagService = require(ServerStorage.Server.Services.Shared.FFlagService)

		local v = FFlagService.get("sandbox.enemy-pity-overrides", {})
		local logbookDisabled = isLogbookDisabled()

		local v2 = {}

		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.OnRewardCalculated,
			LegacyMiddleware.Boundedness.Inbound,
			function(_, p2)
				if not GameState.Won then
					return p2
				end

				local players = Players:GetPlayers()

				for _, player in players do
					local entity = PlayerService.GetEntityFromPlayer(player)

					if entity then
						local session = entity.Session

						if session then
							local maps = session.Data.Sandbox.Unlocks.Maps or {}
							maps[GameState.MapName] = true

							local gamemodes = session.Data.Sandbox.Unlocks.Gamemodes or {}
							gamemodes[`{GameState.GameMode}/{GameState.Difficulty}`] = true

							session.Data.Sandbox.Unlocks.Maps = maps
							session.Data.Sandbox.Unlocks.Gamemodes = gamemodes
						else
							warn("No session for player", player)
						end
					else
						warn("No entity for player", player)
					end
				end

				return p2
			end
		))

		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.SpawnEnemy,
			LegacyMiddleware.Boundedness.Outbound,
			function(_, data)
				if
					logbookDisabled
					or data.Owner and data.Owner.UserId
					or (GameState.GameMode == "Sandbox" or GameState.GameMode == "PVP")
				then
					return data
				end

				local clamped = Math.clamp(Math.map(data.MaxHealth, 10, 100000, 0.001, 0.05), 0.001, 0.05)

				local v3 = not GameRules.HasSkill(Enum2.SkillTreeNode.Scholar) and 0
					or SkillsUtil.avgSkillEval(Enum2.SkillTreeNode.Scholar) / 100

				local v4 = random:NextNumber() <= clamped + v3

				data.OnDeath:Connect(function()
					local players = Players:GetPlayers()

					if #players == 0 then
						return
					end

					if v4 then
						local v5 = nil

						while not v5 and #players > 0 do
							local integer = random:NextInteger(1, #players)
							v5 = players[integer]
							local v6 = false

							local entity = PlayerService.GetEntityFromPlayer(v5)

							if entity then
								local session = entity.Session

								if session then
									v6 = (session.Data.Sandbox.Unlocks.Enemies or {})[data.Name] ~= true
								end

								local v7 = v2[v5]

								if v7 and v7[data.Name] then
									v6 = false
								end
							end

							if v6 then
								continue
							end

							table.remove(players, integer)
							v5 = nil
						end

						if not v5 then
							return
						end

						local v6 = v2[v5] or {}
						v6[data.Name] = true
						v2[v5] = v6

						ItemPickupService.new(
							Enum2.ItemPickupType.EnemyLorebook,
							data.Position,
							data.Replicator.ReplicationFolder,
							nil,
							{ v5 },
							{ name = data.Name },
							0
						)
					else
						local v5 = v()

						for _, player in players do
							local entity = PlayerService.GetEntityFromPlayer(player)

							if entity then
								local session = entity.Session

								if session then
									if (session.Data.Sandbox.Unlocks.Enemies or {})[data.Name] ~= true then
										local pityStats = session.Data.Sandbox.PityStats or {}
										pityStats[data.Name] = (pityStats[data.Name] or 0) + 1
										session.Data.Sandbox.PityStats = pityStats

										if (v5[data.Name] or 60) <= pityStats[data.Name] then
											pityStats[data.Name] = nil

											local v6 = v2[player] or {}
											v6[data.Name] = true
											v2[player] = v6

											ItemPickupService.new(
												Enum2.ItemPickupType.EnemyLorebook,
												data.Position,
												data.Replicator.ReplicationFolder,
												nil,
												{ player },
												{ name = data.Name },
												0
											)
										end
									end
								else
									warn("No session for player", player)
								end
							else
								warn("No entity for player", player)
							end
						end
					end
				end)

				return data
			end
		))
	end
}