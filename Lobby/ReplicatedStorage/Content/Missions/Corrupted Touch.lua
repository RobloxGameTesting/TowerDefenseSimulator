local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Corrupted Touch").cost({ amount = 650, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	permanent = true,
	productId = 3303907205
}).objective({
	id = "hacker_damage",
	amount = 400000,
	description = "Deal 400,000 damage with Hacker",
	filter = { tower = "Hacker" },
	type = "damage_enemy_from_tower"
}).objective({
	id = "hacker_units",
	amount = 500,
	description = "Create 500 units with Hacker",
	filter = { tower = "Hacker" },
	type = "create_hacked_enemies_with_tower"
}).objective({
	id = "fallen_cyber_city_hacker",
	amount = 1,
	description = "Triumph Fallen mode with Hacker on Cyber City",
	filter = { difficulty = "Fallen", map = "Cyber City", tower = "Hacker" },
	type = "triumph_map_with_tower_on_difficulty"
}).objective({
	id = "hacker_single_match_damage",
	amount = 80000,
	description = "Deal 80,000 damage with a Hacker Tower in one match",
	filter = { tower = "Hacker" },
	resetOnFail = true,
	type = "largest_single_damage_enemy_using_tower"
}).objective({
	id = "hardcore_hacker",
	amount = 1,
	description = "Triumph Hardcore with Hacker placed down",
	filter = { difficulty = "Easy", mode = "Hardcore", result = "Triumph", tower = "Hacker" },
	type = "quest_tower_match_used"
}).reward({ id = "nametag", tag = "CircuitHacker", type = "nametag" }).reward({
	id = "xp",
	amount = 300,
	type = "xp"
}).reward({ id = "tower", skin = "Fallen", tower = "Hacker", type = "tower" })