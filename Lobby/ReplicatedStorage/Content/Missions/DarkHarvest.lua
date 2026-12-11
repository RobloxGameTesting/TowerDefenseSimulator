local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Dark Harvest").cost({ amount = 825, currency = "coins" }).withMetadata({
	expirationPolicy = "REMOVE",
	disabled = true,
	productId = 2567515198
}).objective({
	id = "thorns_uses",
	amount = 120,
	description = "Use Thorns 120 times",
	filter = { ability = "Thorns" },
	type = "use_tower_ability"
}).objective({
	id = "harvester_kills",
	amount = 800,
	description = "Get 800 Kills with Harvester",
	filter = { tower = "Harvester" },
	type = "kill_enemies_with_tower"
}).objective({
	id = "harvester_damage",
	amount = 40000,
	description = "Deal 40,000 Damage with Harvester",
	filter = { tower = "Harvester" },
	type = "damage_enemy_from_tower"
}).objective({
	id = "hardcore_harvester",
	amount = 1,
	description = "Triumph Hardcore with Harvester placed down",
	filter = { difficulty = "Easy", mode = "Hardcore", result = "Triumph", tower = "Harvester" },
	type = "quest_tower_match_used"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	skin = "Wasteland",
	tower = "Harvester",
	type = "tower"
})