return {
	Duration = 4.3,
	PreviewAnimation = "Weighted Chains",
	State = "Weighted Chains",
	Events = {
		["Face 1"] = { Type = "Face", Time = 0.2, Duration = 0.5, Toward = "$endPositions.1" },
		["Warning 1"] = {
			Type = "Indicator",
			Time = 0.2,
			At = "$endPositions.1",
			Color = Color3.fromRGB(255, 205, 40),
			Duration = 1.98,
			Radius = 10
		},
		["Arrow Loosed 1"] = { Type = "Visibility", Time = 1.63, Part = "Arrow", Visible = false },
		["Face 2"] = { Type = "Face", Time = 1.9, Duration = 0.3, Toward = "$endPositions.2" },
		["Warning 2"] = {
			Type = "Indicator",
			Time = 1.9,
			At = "$endPositions.2",
			Color = Color3.fromRGB(255, 205, 40),
			Duration = 1.08,
			Radius = 10
		},
		["Arrow Nocked 2"] = { Type = "Visibility", Time = 1.93, Part = "Arrow", Visible = true },
		["Arrow Loosed 2"] = { Type = "Visibility", Time = 2.43, Part = "Arrow", Visible = false },
		["Arrow Nocked 3"] = { Type = "Visibility", Time = 2.73, Part = "Arrow", Visible = true },
		["Face 3"] = { Type = "Face", Time = 2.8, Duration = 0.3, Toward = "$endPositions.3" },
		["Warning 3"] = {
			Type = "Indicator",
			Time = 2.8,
			At = "$endPositions.3",
			Color = Color3.fromRGB(255, 205, 40),
			Duration = 1.15,
			Radius = 10
		},
		["Arrow Loosed 3"] = { Type = "Visibility", Time = 3.4, Part = "Arrow", Visible = false },
		["Arrow Back"] = { Type = "Visibility", Time = 3.9, Part = "Arrow", Visible = true }
	}
}