local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Underworld Warden").cost({ amount = 650, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	permanent = true,
	productId = 1912786443
}).objective({
	id = "objective_1",
	amount = 150,
	description = "Defeat 150 hidden enemies with Warden",
	filter = { tower = "Warden" },
	type = "kill_enemy_with_hidden"
}).objective({
	id = "objective_2",
	amount = 1200,
	description = "Stun enemies 1200 times using Warden",
	filter = { tower = "Warden" },
	type = "shock_enemy"
}).objective({
	id = "objective_3",
	amount = 2,
	description = "Complete Pizza Party with Warden placed down 2 times",
	filter = { difficulty = "PizzaParty", map = "Pizza Party", tower = "Warden" },
	type = "triumph_map_with_tower_on_difficulty"
}).objective({
	id = "objective_4",
	amount = 2,
	description = "Triumph Pizza Party 2 times with 12 Wardens placed down.",
	filter = { map = "Pizza Party", result = "Triumph", tower = "Warden", towerCount = ">=12" },
	type = "quest_tower_match_used"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	skin = "Fallen",
	tower = "Warden",
	type = "tower"
})