return function(p)
	return {
		Title = "Ghost Town",
		Map = "Abandoned City_SM",
		Loadout = nil,
		StartsAt = p or nil,
		FirstClearCoinMultiplier = 3,
		SuggestedTowers = { "Demoman" },
		StarThresholds = {
			[3] = { Time = 300, Health = 0.75 },
			[2] = { Time = 420, Health = 0.5 }
		}
	}
end