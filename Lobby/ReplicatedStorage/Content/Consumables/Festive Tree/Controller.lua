local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local ServerStorage = game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Player = require(ServerStorage.Server.Modules.Player)
local TeamOctrees = require(ReplicatedStorage.Shared.Modules.TeamOctrees)
local TimerClass = require(ReplicatedStorage.Shared.Modules.TimerClass)
require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TowerService = require(ServerStorage.Server.Services.Game.TowerService)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local v = {}

local function TrackTree(teammate, p)
	local v2 = v[teammate]

	if not v2 then
		v2 = { Count = 0, Trees = {} }

		v[teammate] = v2
	end

	if not v2.Trees[p] then
		v2.Trees[p] = true
		v2.Count += 1
	end
end

local function UntrackTree(k, p) -- 1 equivalent call inferred from this helper
	local v2 = v[k]

	if not v2 then
		return
	end

	if v2.Trees[p] then
		v2.Trees[p] = nil
		v2.Count -= 1
	end
end

local function TowerHasNoTrackers(p): boolean -- 2 equivalent calls inferred from this helper
	return not v[p] or v[p].Count <= 0
end

local Controller = {}

function Controller.CreateContext(p)
	p.lifeTime = 45
	p.radius = 16
	p.buff = 30
end

function Controller.OnUse(p)
	return TypedPromise.new(function(callback, callback2, callback3)
		local context = p.Context
		local replicator = p.Replicator
		local playerByUserId = Players:GetPlayerByUserId(context.playerId)
		local v2 = playerByUserId and Player.GetEntityFromPlayer(playerByUserId)

		if not playerByUserId then
			callback2("Invalid player")
			return
		end

		local v3 = {}
		local buff = context.buff
		local function buffNearbyTowers()
			local teammates = TeamOctrees.getTeammates(v2.Team, context.position, context.radius)

			if teammates and #teammates > 0 then
				for _, teammate in ipairs(teammates) do
					if teammate.Type == "Units" or v3[teammate] then
						continue
					end

					if TowerHasNoTrackers(teammate) then -- inferred equivalent call
						teammate.StatusEffects:addDtMultiplier(Enum2.StatusEffect.Stunned, "FestiveTree", buff)

						if not teammate.StatusEffects:has(Enum2.StatusEffect.FreezeImmune) then
							teammate.StatusEffects:addDtMultiplier(Enum2.StatusEffect.Frozen, "FestiveTree", buff)
						end
					end

					TrackTree(teammate, p)

					v3[teammate] = true
				end
			end
		end

		local towerSpawnedEventConnection = TowerService.TowerSpawnedEvent:Connect(buffNearbyTowers)
		buffNearbyTowers()

		local festiveTree = TimerClass.new("FestiveTree", context.lifeTime, nil, nil, true, true)
		festiveTree.OnSecond:Connect(function(p2: number)
			replicator:Set("Health", p2)
		end)
		replicator:Set("Health", context.lifeTime)
		replicator:Set("MaxHealth", context.lifeTime)

		local function cleanUp()
			if towerSpawnedEventConnection then
				towerSpawnedEventConnection:Disconnect()
				towerSpawnedEventConnection = nil
			end

			for k, _ in pairs(v3) do
				v3[k] = nil
				UntrackTree(k, p) -- inferred equivalent call

				if not TowerHasNoTrackers(k) then -- inferred equivalent call
					continue
				end

				k.StatusEffects:removeDtMultiplier(Enum2.StatusEffect.Stunned, "FestiveTree")

				k.StatusEffects:removeDtMultiplier(Enum2.StatusEffect.Frozen, "FestiveTree")
			end

			festiveTree:Destroy()
		end

		festiveTree.OnFinish:Connect(function()
			cleanUp()
			callback()
		end)

		callback3(cleanUp)
	end)
end

return Controller