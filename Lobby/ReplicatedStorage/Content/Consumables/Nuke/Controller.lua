local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Damage = require(ServerStorage.Server.Modules.Damage)
local EnemyService = require(ServerStorage.Server.Services.Game.EnemyService)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local PlayerService = require(ServerStorage.Server.Services.Shared.PlayerService)
local TeamOctrees = require(ReplicatedStorage.Shared.Modules.TeamOctrees)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local function linearDropOff(p: number, p2: number, p3: number, max: number, min: number)
	return (math.clamp((min - max) / (p3 - p2) * (p - p2) + max, min, max))
end

local Controller = {}

function Controller.CreateContext(p)
	p.explosionTime = 2
	p.explosionRadius = 100
	p.explosionStarts = p.started + 2
end

function Controller.OnUse(p)
	return TypedPromise.new(function(callback, _, callback2)
		local context = p.Context
		local flag = false
		local steppedConnection = nil

		local v = 25
		local total = 0
		local v2 = {}

		callback2(function()
			if steppedConnection then
				steppedConnection:Disconnect()
			end

			flag = true

			table.clear(v2)
		end)

		TimescaleUtilities.Wait(context.explosionStarts - workspace:GetServerTimeNow())

		if flag then
			return
		end

		local targets = TeamOctrees.getTargets(Enum2.Team.Player, context.position, 100)

		for _, target in pairs(targets) do
			if target.Type == "Towers" then
				continue
			end

			local v3 = math.clamp(((context.position - target.Position).Magnitude - 0) * -750 + 75000, 0, 75000)

			local entity = PlayerService.GetEntityFromPlayer(p.Executor)

			if entity then
				Damage.dealDamage({ Owner = entity }, target, v3, Enum2.DamageType.Energy)
			end
		end

		steppedConnection = RunService.Stepped:Connect(function(_, dt: number)
			local v3 = dt * GameState.TimeScale

			v -= v3
			total += v3

			if v <= 0 then
				steppedConnection:Disconnect()
				callback()
			end

			for _, v4 in EnemyService.GetEnemies() do
				if not v2[v4] then
					v2[v4] = v4
				end
			end

			if total > 1 then
				for k in v2 do
					if k.StatusEffects:has(Enum2.StatusEffect.Boss) then
						continue
					end

					local v4 = k.MaxHealth * 0.05

					local entity = PlayerService.GetEntityFromPlayer(p.Executor)

					if entity then
						Damage.dealDamage({ Owner = entity }, k, v4, Enum2.DamageType.Energy)
					end
				end

				total = 0
			end
		end)
	end)
end

return Controller