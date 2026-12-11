local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Undead Soldier").cost({ amount = 525, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	permanent = true,
	productId = 1902866335
}).objective({
	id = "objective_1",
	amount = 400000,
	description = "Deal 400,000 Damage with Militant",
	filter = { tower = "Militant" },
	type = "damage_enemy_from_tower"
}).objective({
	id = "objective_2",
	amount = 42000,
	description = "Fire 42,000 rounds with Militant",
	filter = { tower = "Militant" },
	type = "ammo_used"
}).objective({
	id = "objective_3",
	amount = 2,
	description = "Triumph 2 Fallen matches with Militant placed down",
	filter = { difficulty = "Fallen", tower = "Militant" },
	type = "triumph_with_tower_on_difficulty"
}).reward({ id = "xp", amount = 250, type = "xp" }).reward({
	id = "tower",
	skin = "Fallen",
	tower = "Militant",
	type = "tower"
})