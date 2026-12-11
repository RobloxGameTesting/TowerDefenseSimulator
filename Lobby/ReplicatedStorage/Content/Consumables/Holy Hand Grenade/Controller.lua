local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Damage = require(ServerStorage.Server.Modules.Damage)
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

		local playerByUserId = Players:GetPlayerByUserId(context.playerId)

		if not playerByUserId then
			callback2("Invalid player")
			return
		end

		local total = 0
		local handle = ReplicatedStorage.Assets.Effects.Client.HolyHandGrenade:Clone().Handle
		handle.Anchored = true
		handle:PivotTo(playerByUserId.Character.RightHand.CFrame)

		local v = Projectile:throwWithPhysics({
			asset = handle,
			duration = context.lifeTime,
			start = handle.Position,
			target = context.position,
			rotation = function(vector3: Vector3)
				total += 0.1 * vector3.Magnitude / 10
				return CFrame.Angles(context.noise + total, context.noise + total, 0)
			end,
			include = { workspace:WaitForChild("Map") }
		}):andThen(function(vector3: Vector3)
			handle.Anchored = true

			local entity = PlayerService.GetEntityFromPlayer(p.Executor)

			local targets = TeamOctrees.getTargets(Enum2.Team.Player, vector3, 50)

			TimescaleUtilities.Wait(3.5)

			for _, target in pairs(targets) do
				if entity and target.Type ~= "Towers" then
					Damage.dealDamage({ Owner = entity }, target, 30000, Enum2.DamageType.Energy)
				end
			end
		end)

		v:finally(function()
			v = nil
			handle:Destroy()

			callback()
		end)

		callback3(function()
			if v then
				v:cancel()
			end
		end)
	end)
end

return Controller