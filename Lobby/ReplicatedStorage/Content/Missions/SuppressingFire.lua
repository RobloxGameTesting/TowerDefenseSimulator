local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Suppressing Fire").cost({ amount = 525, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	permanent = true
}).objective({
	id = "objective_1",
	amount = 200000,
	description = "Deal 200,000 damage with the Minigunner tower",
	filter = { tower = "Minigunner" },
	type = "damage_enemy_from_tower"
}).objective({
	id = "objective_2",
	amount = 2000,
	description = "Defeat 2,000 enemies with the Minigunner tower",
	filter = { tower = "Minigunner" },
	type = "kill_enemies_with_tower"
}).objective({
	id = "objective_3",
	amount = 3,
	description = "Complete Wrecked Battlefield 3 times with Minigunner tower on Fallen Mode difficulty",
	filter = { difficulty = "Fallen", map = "Wrecked Battlefield", tower = "Minigunner" },
	type = "triumph_map_with_tower_on_difficulty"
}).reward({ id = "xp", amount = 250, type = "xp" }).reward({
	id = "tower",
	skin = "Phantom",
	tower = "Minigunner",
	type = "tower"
})