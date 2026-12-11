local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Chance of Drizzle").cost({ amount = 825, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	permanent = true,
	productId = 1893635430
}).objective({
	id = "ranger_damage",
	amount = 250000,
	description = "Deal 250,000 damage with Ranger tower",
	filter = { tower = "Ranger" },
	type = "damage_enemy_from_tower"
}).objective({
	id = "ranger_cash_from_kills",
	amount = 50000,
	description = "Earn 50,000 cash getting kills with the Ranger",
	filter = { tower = "Ranger" },
	type = "earn_cash_with_kills_from_tower"
}).objective({
	id = "hardcore_unknown_garden_ranger",
	amount = 1,
	description = "Triumph Hardcore on Unknown Garden with Ranger placed down",
	filter = {
		difficulty = "Easy",
		map = "Unknown Garden",
		mode = "Hardcore",
		result = "Triumph",
		tower = "Ranger"
	},
	type = "quest_tower_match_used"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	skin = "Railgunner",
	tower = "Ranger",
	type = "tower"
})