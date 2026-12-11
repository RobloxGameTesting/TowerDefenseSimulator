return function(startsAt)
	return {
		Title = "Rock Bottom",
		Map = "Crystal Cave",
		Loadout = nil,
		StartsAt = startsAt,
		FirstClearCoinMultiplier = 4.5,
		SuggestedTowers = { "Soldier" },
		StarThresholds = {
			[3] = { Time = 360, Health = 0.75 },
			[2] = { Time = 450, Health = 0.5 }
		}
	}
end