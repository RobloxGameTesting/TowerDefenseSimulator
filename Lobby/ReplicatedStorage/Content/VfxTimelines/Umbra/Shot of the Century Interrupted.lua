return {
	Duration = 3.33,
	PreviewAnimation = "Shot of the Century Interrupted",
	State = "Shot of the Century Interrupted",
	Events = {
		Fade = {
			Type = "Vignette",
			Time = 0,
			Tracks = {
				Color = {
					{ Time = 0, Value = Color3.fromRGB(110, 70, 0), Easing = "Constant" },
					{ Time = 0.15, Value = Color3.fromRGB(170, 140, 255) }
				},
				Transparency = {
					{ Time = 0, Value = 0.15, Easing = "Constant" },
					{ Time = 0.15, Value = 0.3 },
					{ Time = 1.2, Value = 1, Easing = "Quad" }
				}
			}
		},
		Release = {
			Type = "Camera",
			Time = 0,
			Restore = true,
			Tracks = {
				FieldOfView = {
					{ Time = 0, Value = 56, Easing = "Constant" },
					{ Time = 0.2, Value = 74, Easing = "Quad" },
					{ Time = 1.2, Value = 70, Easing = "Sine", Direction = "InOut" }
				}
			}
		},
		Stagger = {
			Type = "Shake",
			Time = 0,
			Duration = 0.3,
			FadeIn = 0,
			FadeOut = 0.8,
			Magnitude = 2.5,
			Preset = "Custom",
			Roughness = 10
		}
	}
}