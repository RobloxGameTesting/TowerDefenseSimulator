local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Abyssal Bruiser").cost({ amount = 825, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	permanent = true,
	productId = 1902865759
}).objective({
	id = "brawler_knockbacks",
	amount = 400,
	description = "Knockback Enemies 400 Times with Brawler",
	filter = { tower = "Brawler" },
	type = "knockback_enemy"
}).objective({
	id = "frost_brawler_triumphs",
	amount = 3,
	description = "Triumph 3 Frost matches with 10 Brawlers placed down",
	filter = { difficulty = "Frost", result = "Triumph", tower = "Brawler", towerCount = ">=10" },
	type = "quest_tower_match_used"
}).objective({
	id = "fallen_winter_abyss_brawler",
	amount = 2,
	description = "Triumph 2 Fallen matches on the map Winter Abyss with Brawler placed down",
	filter = { difficulty = "Fallen", map = "Winter Abyss", tower = "Brawler" },
	type = "triumph_map_with_tower_on_difficulty"
}).objective({
	id = "hardcore_brawler",
	amount = 1,
	description = "Triumph Hardcore with Brawler placed down",
	filter = { difficulty = "Easy", mode = "Hardcore", result = "Triumph", tower = "Brawler" },
	type = "quest_tower_match_used"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	skin = "Fallen",
	tower = "Brawler",
	type = "tower"
})