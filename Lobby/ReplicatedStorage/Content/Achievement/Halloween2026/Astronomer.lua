local enemies = {
	"Artemis",
	"Astral Spore",
	"Black Hole",
	"Cherub",
	"Cobalt Guard",
	"Comet",
	"Dust",
	"Echo of Grief",
	"EchoesOfResentment",
	"EchoOfGuilt",
	"Huntress",
	"Lunar Servant",
	"Lunar Shard",
	"Lunar Shield",
	"Lunar Titan",
	"Meteorite",
	"Moon Shade",
	"Penumbra",
	"Solar Servant",
	"Solar Shard",
	"Super Nova",
	"Trailblazer",
	"Umbra",
	"Unstable Core",
	"Wormhole"
}

return {
	title = "Astronomer",
	description = "Collect all Halloween 2026 Logbooks",
	season = "Solar Requiem",
	objective = {
		type = "logbook",
		amount = #enemies,
		enemies = enemies
	},
	rewards = {
		{ type = "stat", stat = "Coins", amount = 500 },
		{ type = "consumable", name = "Unholy Storm", amount = 2 },
		{ type = "crate", name = "Spooky2026", amount = 1 }
	}
}