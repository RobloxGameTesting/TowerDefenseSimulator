local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CrosshairStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.CrosshairStore)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local EffectsController = require(script.Parent.EffectsController)
local NPCReplicator = require(ReplicatedStorage.Client.Modules.Replicators.NPCReplicator)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local TowerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.TowerReplicator)
local UpgradesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.UpgradesStore)

local channel = NewNetwork.Channel("Damage")

local colors = {
	[Enum2.DamageDisplayType.Normal] = Color3.fromRGB(255, 0, 0),
	[Enum2.DamageDisplayType.Explosion] = Color3.fromRGB(255, 128, 0),
	[Enum2.DamageDisplayType.Poison] = Color3.fromRGB(3, 192, 88),
	[Enum2.DamageDisplayType.Energy] = Color3.fromRGB(172, 7, 255),
	[Enum2.DamageDisplayType.Melee] = Color3.fromRGB(253, 253, 124),
	[Enum2.DamageDisplayType.Heal] = Color3.fromRGB(81, 255, 0),
	[Enum2.DamageDisplayType.Frost] = Color3.fromRGB(0, 255, 255)
}

local function getDamageIndicatorEnemy(forcedModel, p, p2) -- 1 equivalent call inferred from this helper
	local v = p and TowerReplicator.getTowerByModel(p)
	local npc = NPCReplicator.GetNPCFromFolder(p2)

	if not npc then
		return nil
	end

	if v and forcedModel and v.Model == forcedModel then
		return npc
	end

	return nil
end

local function showDamageIndicator(instance, p: number, value: number?)
	local v = colors[value or 1] or colors[1]
	EffectsController.NewDamageIndicator(instance.Hitbox or instance.PrimaryPart or instance.Model, p, v)
end

channel:onUnreliableEvent("DisplayDamage", function(items)
	local model = UpgradesStore.getState().model

	local forcedModel = CrosshairStore.getState().forcedModel or model

	local v = {}
	local v2 = {}

	for _, list in items do
		local v3, v4, damage, v5 = unpack(list)
		local damageIndicatorEnemy = getDamageIndicatorEnemy(forcedModel, v3, v4) -- inferred equivalent call

		if not damageIndicatorEnemy then
			continue
		end

		local damageType = v5 or 1

		local v6 = v[damageIndicatorEnemy]

		if not v6 then
			v6 = {}
			v[damageIndicatorEnemy] = v6
		end

		local v7 = v6[damageType]

		if v7 then
			v7.damage += damage
		else
			local v8 = { enemy = damageIndicatorEnemy, damage = damage, damageType = damageType }

			v6[damageType] = v8
			table.insert(v2, v8)
		end
	end

	for _, v3 in v2 do
		local enemy = v3.enemy
		local damage = v3.damage
		local damageType = v3.damageType or 1
		local v4 = colors[damageType] or colors[1]
		EffectsController.NewDamageIndicator(enemy.Hitbox or enemy.PrimaryPart or enemy.Model, damage, v4)
	end
end)

return nil