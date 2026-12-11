local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Damage = require(ServerStorage.Server.Modules.Damage)
local EnemyService = require(ServerStorage.Server.Services.Game.EnemyService)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local PlayerService = require(ServerStorage.Server.Services.Shared.PlayerService)
local Projectile = require(ReplicatedStorage.Shared.Modules.Projectile)
local TeamOctrees = require(ReplicatedStorage.Shared.Modules.TeamOctrees)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local Controller = {}

function Controller.CreateContext(state)
	local playerByUserId = Players:GetPlayerByUserId(state.playerId)

	state.lifeTime = math.max(
		0.5,
		((not (playerByUserId and playerByUserId.Character) and Vector3.new(0, 0, 0) or playerByUserId.Character.PrimaryPart.Position) - state.position).Magnitude / 100
	)
	state.noise = Random.new():NextNumber()
end

function Controller.OnUse(p)
	return TypedPromise.new(function(callback, callback2, callback3)
		local context = p.Context

		local v = 8
		local total = 0
		local v2 = {}
		local steppedConnection = nil

		local playerByUserId = Players:GetPlayerByUserId(context.playerId)

		if not playerByUserId then
			callback2("Invalid player")
			return
		end

		local total2 = 0
		local handle = ReplicatedStorage.Assets.Effects.Client.HolyHandGrenade:Clone().Handle
		handle.Anchored = true
		handle:PivotTo(playerByUserId.Character.RightHand.CFrame)

		local v3 = Projectile:throwWithPhysics({
			asset = handle,
			duration = context.lifeTime,
			start = handle.Position,
			target = context.position,
			rotation = function(vector3: Vector3)
				total2 += 0.1 * vector3.Magnitude / 10
				return CFrame.Angles(context.noise + total2, context.noise + total2, 0)
			end,
			include = { workspace:WaitForChild("Map") }
		}):andThen(function(vector3: Vector3)
			local entity = PlayerService.GetEntityFromPlayer(p.Executor)

			local targets = TeamOctrees.getTargets(Enum2.Team.Player, vector3, 1000)

			TimescaleUtilities.Wait(8.5)

			for _, target in pairs(targets) do
				if entity and target.Type ~= "Towers" then
					Damage.dealDamage({ Owner = entity }, target, 1000000, Enum2.DamageType.Energy)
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

				if total > 0.5 then
					for k in v2 do
						if k.StatusEffects:has(Enum2.StatusEffect.Boss) then
							continue
						end

						local v4 = k.MaxHealth * 0.05

						local entity2 = PlayerService.GetEntityFromPlayer(p.Executor)

						if entity2 then
							Damage.dealDamage({ Owner = entity2 }, k, v4, Enum2.DamageType.Energy)
						end
					end

					total = 0
				end
			end)
		end)

		v3:finally(function()
			v3 = nil
			handle:Destroy()
			callback()
		end)

		callback3(function()
			if v3 then
				v3:cancel()
			end
		end)
	end)
end

return Controller