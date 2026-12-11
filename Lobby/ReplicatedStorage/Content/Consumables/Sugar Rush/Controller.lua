local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TowerService = require(ServerStorage.Server.Services.Game.TowerService)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local random = Random.new()
local Controller = {}

function Controller.CreateContext(p)
	p.MaxDuration = 30
	p.MinDuration = 10
	p.FireRate = 60
	p.FatigueRate = 40
end

function Controller.OnUse(p)
	return TypedPromise.new(function(p2, _, callback)
		local context = p.Context
		local playerByUserId = Players:GetPlayerByUserId(context.playerId)
		local allTowersByPlayer = TowerService.getAllTowersByPlayer(playerByUserId)

		local function buffTower(allTower, flag: boolean, fireRate: number, number: number) -- 1 equivalent call inferred from this helper
			return TypedPromise.new(function(callback2, _, callback3)
				local candyBar = {
					Type = flag and "Cooldown" or "Fatigue",
					Name = "Candy Bar",
					Stackable = false,
					Value = fireRate,
					UID = context.playerId
				}

				allTower:Buff(candyBar)

				if flag and fireRate > 0 then
					allTower.AbilityEffects:AddTimed(Enum2.BuffType.Cooldown, number)
				end

				callback3(function()
					allTower:CancelBuff(candyBar)
				end)

				TimescaleUtilities.Delay(number, function()
					allTower:CancelBuff(candyBar)
					callback2()
				end)
			end)
		end

		local maxValue = 1
		local v = {}

		for _, allTower in allTowersByPlayer do
			local number = random:NextNumber(context.MinDuration, context.MaxDuration)
			maxValue = math.max(number, maxValue)

			local v2 = buffTower(allTower, true, context.FireRate, number) -- inferred equivalent call
			v2:andThenCall(buffTower, allTower, false, context.FatigueRate, number / 2)

			v[allTower] = v2
		end

		callback(function()
			for _, v2 in v do
				v2:cancel()
			end
		end)

		TimescaleUtilities.Delay(maxValue, p2)
	end)
end

return Controller