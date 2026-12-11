local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Do The Wave!").cost({ amount = 525, currency = "coins" }).withMetadata({
	expirationPolicy = "REMOVE",
	disabled = true,
	missionSection = "adidas",
	productId = 3594835461
}).objective({
	id = "objective_1",
	amount = 400000,
	description = "Deal 400,000 Damage with Militant",
	filter = { tower = "Militant" },
	type = "damage_enemy_from_tower"
}).objective({
	id = "objective_2",
	amount = 40000,
	description = "Fire 40,000 rounds with Militant",
	filter = { tower = "Militant" },
	type = "ammo_used"
}).objective({
	id = "objective_3",
	amount = 1,
	description = "Triumph on Backyard Legends Mission 3",
	filter = { map = "Map3Adidas", tower = "Militant" },
	type = "triumph_map_with_tower_on_map"
}).reward({ id = "xp", amount = 250, type = "xp" }).reward({
	id = "tower",
	skin = "SuperFan",
	tower = "Militant",
	type = "tower"
})