local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tome = require(ReplicatedStorage.Shared.Tome)

return Tome.create().name("Korblox Beatdown").cost({ amount = 825, currency = "coins" }).withMetadata({
	expirationPolicy = "REMOVE",
	disabled = true,
	productId = 3238792676
}).objective({
	id = "objective_1",
	amount = 1,
	description = "Triumph in Molten mode on Wrecked Battlefield II with Warden",
	filter = { difficulty = "Molten", map = "Wrecked Battlefield II", tower = "Warden" },
	type = "triumph_map_with_tower_on_difficulty"
}).objective({
	id = "objective_2",
	amount = 1,
	description = "Triumph in the Hunt Event with Warden",
	filter = { map = "Huevous Hunt V2", tower = "Warden" },
	type = "triumph_map_with_tower_on_map"
}).objective({
	id = "objective_3",
	amount = 1000,
	description = "Get 1,000 kills with Warden",
	filter = { tower = "Warden" },
	type = "kill_enemies_with_tower"
}).objective({
	id = "objective_4",
	amount = 1,
	description = "Triumph in the Hunt Event with Warden",
	filter = { map = "Huevous Hunt V2", tower = "Warden" },
	type = "triumph_map_with_tower_on_map"
}).objective({
	id = "objective_5",
	amount = 1,
	description = "Triumph in Fallen mode on Iceville with Warden",
	filter = { difficulty = "Fallen", map = "Iceville", tower = "Warden" },
	type = "triumph_map_with_tower_on_difficulty"
}).reward({ id = "xp", amount = 300, type = "xp" }).reward({
	id = "tower",
	skin = "Korblox",
	tower = "Warden",
	type = "tower"
})