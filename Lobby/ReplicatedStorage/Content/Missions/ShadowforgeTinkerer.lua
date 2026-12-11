local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Shadowforge Tinkerer").cost({ amount = 825, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	permanent = true,
	productId = 1912786319
}).objective({
	id = "engineer_sentries",
	amount = 250,
	description = "Create 250 Turrets with Engineer",
	filter = {},
	type = "spawn_engineer_sentry"
}).objective({
	id = "engineer_damage",
	amount = 750000,
	description = "Deal 750,000 damage with Engineer tower",
	filter = { tower = "Engineer" },
	type = "damage_enemy_from_tower"
}).objective({
	id = "fallen_rocket_arena_engineer",
	amount = 2,
	description = "Triumph 2 Fallen matches on the map Rocket Arena with Engineer placed down",
	filter = { difficulty = "Fallen", map = "Rocket Arena", tower = "Engineer" },
	type = "triumph_map_with_tower_on_difficulty"
}).objective({
	id = "hardcore_engineer",
	amount = 1,
	description = "Triumph Hardcore with Engineer placed down",
	filter = { difficulty = "Easy", mode = "Hardcore", result = "Triumph", tower = "Engineer" },
	type = "quest_tower_match_used"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	skin = "Fallen",
	tower = "Engineer",
	type = "tower"
})