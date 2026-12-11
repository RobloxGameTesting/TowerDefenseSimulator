return function(p)
	return {
		Title = "Radio Silence",
		Map = "Forest Camp",
		Loadout = nil,
		StartsAt = p or nil,
		FirstClearCoinMultiplier = 3,
		SuggestedTowers = { "Soldier" },
		StarThresholds = {
			[3] = { Time = 300, Health = 0.75 },
			[2] = { Time = 420, Health = 0.5 }
		}
	}
end