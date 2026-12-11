local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("For the Commander!").cost({ amount = 825, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	permanent = true,
	productId = 1930402700
}).objective({
	id = "militant_kills",
	amount = 2500,
	description = "Get 2,500 Kills with Militant",
	filter = { tower = "Militant" },
	type = "kill_enemies_with_tower"
}).objective({
	id = "militant_damage",
	amount = 400000,
	description = "Deal 400,000 Damage with Militant",
	filter = { tower = "Militant" },
	type = "damage_enemy_from_tower"
}).objective({
	id = "fallen_militant_triumphs",
	amount = 2,
	description = "Triumph 2 Fallen matches with Militant placed down",
	filter = { difficulty = "Fallen", tower = "Militant" },
	type = "triumph_with_tower_on_difficulty"
}).objective({
	id = "militant_ammo",
	amount = 40000,
	description = "Fire 40,000 rounds with Militant",
	filter = { tower = "Militant" },
	type = "ammo_used"
}).objective({
	id = "hardcore_militant",
	amount = 1,
	description = "Triumph Hardcore with Militant placed down",
	filter = { difficulty = "Easy", mode = "Hardcore", result = "Triumph", tower = "Militant" },
	type = "quest_tower_match_used"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	skin = "Star Spartan",
	tower = "Militant",
	type = "tower"
})