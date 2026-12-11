local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Player = require(ServerStorage.Server.Modules.Player)
local TeamOctrees = require(ReplicatedStorage.Shared.Modules.TeamOctrees)
local TimerClass = require(ReplicatedStorage.Shared.Modules.TimerClass)
local TowerService = require(ServerStorage.Server.Services.Game.TowerService)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local Controller = {}

function Controller.CreateContext(p)
	p.lifeTime = 45
	p.radius = 16
	p.buff = 20
end

function Controller.OnUse(p)
	return TypedPromise.new(function(callback, callback2, callback3)
		local context = p.Context
		local v = {}

		local playerId = context.playerId
		local uid = HttpService:GenerateGUID(false):gsub("-", "")
		local playerByUserId = Players:GetPlayerByUserId(playerId)
		local v2 = playerByUserId and Player.GetEntityFromPlayer(playerByUserId)

		if not playerByUserId then
			callback2("Invalid player")
			return
		end

		local function buffTower(teammate)
			teammate:Buff({
				Type = "Cooldown",
				Name = "Cooldown Flag",
				Stackable = false,
				Value = context.buff,
				UID = uid
			})

			teammate.AbilityEffects:AddTimed(Enum2.BuffType.Cooldown, context.lifeTime)
			v[teammate] = teammate
		end

		local function buffNearbyTowers()
			local teammates = TeamOctrees.getTeammates(v2.Team, context.position, context.radius)

			if teammates and #teammates > 0 then
				for _, teammate in ipairs(teammates) do
					if teammate.Type ~= "Towers" or v[teammate] then
						continue
					end

					buffTower(teammate)
				end
			end
		end

		local towerSpawnedEventConnection = TowerService.TowerSpawnedEvent:Connect(buffNearbyTowers)
		buffNearbyTowers()

		p.Replicator:Set("Position", context.position)
		p.Replicator:Set("TimeLeft", context.lifeTime)
		p.Replicator:Set("LifeTime", context.lifeTime)

		local function cleanUp()
			towerSpawnedEventConnection:Disconnect()

			for _, v3 in pairs(v) do
				v3:UpdateBuff("Cooldown", "Cooldown Flag", 0, uid)
			end
		end

		local cooldownFlag = TimerClass.new("CooldownFlag", context.lifeTime, nil, nil, true)
		cooldownFlag.OnFinish:Connect(function()
			cleanUp()
			callback()
		end)

		cooldownFlag.OnSecond:Connect(function()
			local timeLeft = cooldownFlag:GetTimeLeft()
			p.Replicator:Set("TimeLeft", timeLeft)
		end)

		callback3(function()
			cleanUp()
			cooldownFlag:Destroy()
		end)
	end)
end

return Controller