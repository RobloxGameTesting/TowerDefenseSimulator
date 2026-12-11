local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Damage = require(ServerStorage.Server.Modules.Damage)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local PlayerService = require(ServerStorage.Server.Services.Shared.PlayerService)
local TeamOctrees = require(ReplicatedStorage.Shared.Modules.TeamOctrees)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local WeightTable = require(ReplicatedStorage.Shared.Modules.WeightTable)

local v = {
	Nimble = function(p)
		p.StatusEffects:apply(Enum2.StatusEffect.Nimble, "innate")
	end,
	Bloated = function(p)
		p.StatusEffects:apply(Enum2.StatusEffect.Bloated, "innate")
	end,
	["Health Regen"] = function(p)
		p.StatusEffects:apply(Enum2.StatusEffect.HealthRegen, "innate")
	end
}

local v2 = {
	Freeze = function(object)
		object:ApplyDebuff(Enum2.DebuffType.Freeze, 2, { DefenseMelt = 20 })
	end,
	["Remove Detections"] = function(p)
		p.StatusEffects:remove(Enum2.StatusEffect.Aggro)
		p.StatusEffects:remove(Enum2.StatusEffect.Hidden)
	end,
	["Bleed Stack"] = function(object, p)
		local playerByUserId = Players:GetPlayerByUserId(p.Context.playerId)

		if not playerByUserId then
			return
		end

		for _ = 1, 3 do
			object:ApplyDebuff(
				Enum2.DebuffType.Bleed,
				0,
				{ MaxStacks = 10, WaitTimeTilDamage = 0.65, EV = 0.375, BaseDamage = 2 },
				playerByUserId
			)
		end
	end
}
local Controller = {}

function Controller.CreateContext(state)
	local playerByUserId = Players:GetPlayerByUserId(state.playerId)

	state.lifeTime = math.max(
		0.5,
		((not (playerByUserId and playerByUserId.Character) and Vector3.new(0, 0, 0) or playerByUserId.Character.PrimaryPart.Position) - state.position).Magnitude / 100
	)
	state.noise = Random.new():NextNumber()
	state.dtMultiplier = 6
	state.gravity = -1
	state.velocity = 2

	state.useData = {
		explosionDamage = 120,
		explosionRadius = 6,
		weightedTable = WeightTable.new({
			{ Chance = 60, Value = "debuffs" },
			{ Chance = 40, Value = "buff" }
		})
	}

	state.use = state.useData.weightedTable:Select().Value
end

function Controller.OnUse(p)
	return TypedPromise.new(function(callback, callback2, callback3)
		local context = p.Context

		local playerByUserId = Players:GetPlayerByUserId(context.playerId)

		if not playerByUserId then
			callback2("Invalid player")
			return
		end

		local v3 = ItemDrop.GetTimeToDestinationWithGV(
			playerByUserId.Character.PrimaryPart.Position,
			context.position,
			context.gravity,
			context.velocity
		) / context.dtMultiplier

		local v4 = TypedPromise.delay(v3):andThen(function()
			local targets = TeamOctrees.getTargets(Enum2.Team.Player, context.position, context.useData.explosionRadius)

			local v4 = {}

			for k, hook in context.use == "buff" and v or v2 do
				table.insert(v4, { name = k, hook = hook })
			end

			if #v4 == 0 then
				return
			end

			local v5 = v4[math.random(1, #v4)]

			local entity = PlayerService.GetEntityFromPlayer(p.Executor)

			for _, target in targets do
				if target.Type == "Towers" then
					continue
				end

				if context.use ~= "buff" then
					Damage.dealDamage(
						{ Owner = entity },
						target,
						context.useData.explosionDamage,
						Enum2.DamageType.Energy
					)
				end

				v5.hook(target, p)
			end

			callback()
		end):finally(callback)

		callback3(function()
			if v4 then
				v4:cancel()
			end
		end)
	end)
end

return Controller