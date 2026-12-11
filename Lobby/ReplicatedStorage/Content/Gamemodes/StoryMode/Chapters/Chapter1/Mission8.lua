return function(startsAt)
	return {
		Title = "Lights Out",
		Map = "Cyber City",
		Loadout = nil,
		StartsAt = startsAt,
		FirstClearCoinMultiplier = 5.5,
		SuggestedTowers = { "Boomerang" },
		StarThresholds = {
			[3] = { Time = 480, Health = 0.75 },
			[2] = { Time = 720, Health = 0.5 }
		}
	}
end