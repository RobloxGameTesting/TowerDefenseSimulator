local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("🦅 Eagle Screech").cost({ amount = 825, currency = "coins" }).withMetadata({
	expirationPolicy = "REMOVE",
	disabled = true,
	productId = 3321973621
}).objective({
	id = "objective_1",
	amount = 100,
	description = "Summon 100 Tanks with Military Base",
	filter = { tower = "Military Base" },
	type = "spawn_tank_unit"
}).objective({
	id = "objective_2",
	amount = 1,
	description = "Triumph on Wrecked Battlefield",
	filter = { map = "Wrecked Battlefield" },
	progressType = "SET_VALUE",
	type = "triumph_map"
}).objective({
	id = "objective_3",
	amount = 1,
	description = "Triumph 1 Molten match with Military Base",
	filter = { difficulty = "Molten", tower = "Military Base" },
	type = "triumph_with_tower_on_difficulty"
}).objective({
	id = "objective_4",
	amount = 1,
	description = "Triumph on Wrecked Battlefield II",
	filter = { map = "Wrecked Battlefield II" },
	progressType = "SET_VALUE",
	type = "triumph_map"
}).objective({
	id = "objective_5",
	amount = 80,
	description = "Summon 80 Railgun Tank with Military Base",
	filter = { unit = "Railgun Tank" },
	type = "spawn_unit"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	skin = "Base 1776",
	tower = "Military Base",
	type = "tower"
})