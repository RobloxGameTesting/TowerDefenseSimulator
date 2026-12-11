return function(p)
	return {
		Title = "Off The Rails",
		Map = "U-Turn",
		Loadout = nil,
		StartsAt = p or nil,
		FirstClearCoinMultiplier = 3,
		SuggestedTowers = { "Soldier" },
		StarThresholds = {
			[3] = { Time = 360, Health = 0.75 },
			[2] = { Time = 450, Health = 0.5 }
		}
	}
end