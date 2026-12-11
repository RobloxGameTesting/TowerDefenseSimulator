local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local TeamOctrees = require(ReplicatedStorage.Shared.Modules.TeamOctrees)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local v = {}

local v2 = {
	Hidden = function(hidden, p)
		if v[p].Hidden then
			p.StatusEffects:removeBySource(Enum2.StatusEffect.HiddenDetection, "EasterEgg_" .. v[p].Hidden)
		end

		v[p].Hidden = hidden
		p.StatusEffects:apply(Enum2.StatusEffect.HiddenDetection, "EasterEgg_" .. hidden, 20)

		TimescaleUtilities.Delay(20, function()
			if v[p].Hidden ~= hidden then
				return
			end

			v[p].Hidden = nil
		end)
	end,
	Range = function(range, object)
		if v[object].Range then
			object:UpdateBuff("Range", "RangeEasterEgg", 0, v[object].Range)
		end

		v[object].Range = range

		object:Buff({
			Type = "Range",
			Name = "RangeEasterEgg",
			Stackable = false,
			Value = 30,
			UID = range
		})
		object.AbilityEffects:AddTimed(Enum2.BuffType.Range, 20)

		TimescaleUtilities.Delay(20, function()
			if v[object].Range ~= range then
				return
			end

			v[object].Range = nil

			object:UpdateBuff("Range", "RangeEasterEgg", 0, range)
		end)
	end,
	Speed = function(speed, object)
		if v[object].Speed then
			object:UpdateBuff("Cooldown", "SpeedEasterEgg", 0, v[object].Speed)
		end

		v[object].Speed = speed

		object:Buff({
			Type = "Cooldown",
			Name = "SpeedEasterEgg",
			Stackable = false,
			Value = 30,
			UID = speed
		})
		object.AbilityEffects:AddTimed(Enum2.BuffType.Cooldown, 20)

		TimescaleUtilities.Delay(20, function()
			if v[object].Speed ~= speed then
				return
			end

			v[object].Speed = nil

			object:UpdateBuff("Cooldown", "SpeedEasterEgg", 0, speed)
		end)
	end
}

local function giveBuff(teammate)
	local guid = HttpService:GenerateGUID(false)

	local v3 = tbl.shuffle(tbl.keys(v2))[1]

	if not v[teammate] then
		v[teammate] = {}
	end

	v2[v3](guid, teammate)
end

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

	state.useData = { explosionDamage = 120, explosionRadius = 6 }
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
			local teammates = TeamOctrees.getTeammates(
				Enum2.Team.Player,
				context.position,
				context.useData.explosionRadius
			)

			for _, teammate in teammates do
				if teammate.Type == "Towers" then
					giveBuff(teammate)
				end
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