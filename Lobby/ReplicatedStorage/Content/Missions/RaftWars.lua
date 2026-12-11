local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Raft Wars").cost({ amount = 825, currency = "coins" }).withMetadata({
	expirationPolicy = "REMOVE",
	disabled = true,
	productId = 3372181604
}).objective({
	id = "objective_1",
	amount = 1,
	description = "Triumph a Fallen match on Tropical Isles with a Turret placed down.",
	filter = { difficulty = "Fallen", map = "Tropical Isles", tower = "Turret" },
	type = "triumph_map_with_tower_on_difficulty"
}).objective({
	id = "objective_2",
	amount = 1,
	description = "Triumph on any map with 3 fully upgraded Turrets",
	filter = { amount = 3, level = 5, tower = "Turret" },
	type = "triumph_with_level_tower"
}).objective({
	id = "objective_3",
	amount = 800000,
	description = "Deal 800,000 damage with Turret",
	filter = { tower = "Turret" },
	type = "damage_enemy_from_tower"
}).objective({
	id = "objective_4",
	amount = 1,
	description = "Triumph a Fallen match on Lighthaos with a Turret placed down.",
	filter = { difficulty = "Fallen", map = "Lighthaos", tower = "Turret" },
	type = "triumph_map_with_tower_on_difficulty"
}).objective({
	id = "objective_5",
	amount = 1,
	description = "Triumph a Fallen match on Abyssal Trench with a Turret placed down.",
	filter = { difficulty = "Fallen", map = "Abyssal Trench", tower = "Turret" },
	type = "triumph_map_with_tower_on_difficulty"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	skin = "Jetski",
	tower = "Turret",
	type = "tower"
}).reward({ id = "nametag", tag = "Bubbles", type = "nametag" })