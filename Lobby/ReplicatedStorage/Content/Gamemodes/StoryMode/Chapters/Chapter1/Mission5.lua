return function(startsAt)
	return {
		Title = "Derailed",
		Map = "Night Station",
		Loadout = nil,
		StartsAt = startsAt,
		FirstClearCoinMultiplier = 3.5,
		SuggestedTowers = { "Soldier" },
		StarThresholds = {
			[3] = { Time = 300, Health = 0.75 },
			[2] = { Time = 420, Health = 0.5 }
		}
	}
end