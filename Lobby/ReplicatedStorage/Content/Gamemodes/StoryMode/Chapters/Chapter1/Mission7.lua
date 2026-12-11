return function(startsAt)
	return {
		Title = "Surface Tension",
		Map = "Excavation Point",
		Loadout = nil,
		StartsAt = startsAt,
		FirstClearCoinMultiplier = 5,
		SuggestedTowers = { "Demoman" },
		StarThresholds = {
			[3] = { Time = 390, Health = 0.75 },
			[2] = { Time = 540, Health = 0.5 }
		}
	}
end