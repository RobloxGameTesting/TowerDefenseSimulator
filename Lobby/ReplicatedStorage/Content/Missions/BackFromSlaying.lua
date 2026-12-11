local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Back From Infernal").cost({ amount = 525, currency = "coins" }).withMetadata({
	expirationPolicy = "RETAIN",
	permanent = true,
	productId = 1893634677
}).objective({
	id = "objective_1",
	amount = 100000,
	description = "Deal 100,000 Damage with Shotgunner tower",
	filter = { tower = "Shotgunner" },
	type = "damage_enemy_from_tower"
}).objective({
	id = "objective_2",
	amount = 3,
	description = "Defeat Molten Warlord 3 times with Shotgunner tower used",
	filter = { enemy = "Molten Warlord", tower = "Shotgunner" },
	type = "kill_enemies_with_tower_and_enemy"
}).objective({
	id = "objective_3",
	amount = 2,
	description = "Complete Infernal Abyss 2 times with Shotgunner tower on Molten Mode difficulty",
	filter = { difficulty = "Molten", map = "Infernal Abyss", tower = "Shotgunner" },
	type = "triumph_map_with_tower_on_difficulty"
}).reward({ id = "xp", amount = 250, type = "xp" }).reward({
	id = "tower",
	skin = "Slayer",
	tower = "Shotgunner",
	type = "tower"
})