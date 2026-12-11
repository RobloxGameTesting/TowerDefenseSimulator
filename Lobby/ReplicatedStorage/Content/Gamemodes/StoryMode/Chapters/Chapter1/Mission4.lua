return function(p)
	return {
		Title = "Burning Bridges",
		Map = "Severing Connection",
		Loadout = nil,
		StartsAt = p or nil,
		FirstClearCoinMultiplier = 3,
		SuggestedTowers = { "Demoman" },
		StarThresholds = {
			[3] = { Time = 450, Health = 0.75 },
			[2] = { Time = 600, Health = 0.5 }
		}
	}
end