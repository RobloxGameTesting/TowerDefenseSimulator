return {
	Duration = 4.33,
	PreviewAnimation = "Shot of the Century Fire",
	State = "Shot of the Century Fire",
	Events = {
		["Aim Up"] = {
			Type = "Aim",
			Time = 0,
			Along = 0.5,
			Duration = 0,
			Hold = 0.6,
			Keep = "Left Leg, Right Leg",
			Part = "Torso",
			Return = 0.9,
			Toward = "$projectileData.endPosition",
			Up = 30
		},
		Face = { Type = "Face", Time = 0, Duration = 0.15, Toward = "$projectileData.endPosition" },
		Flash = {
			Type = "Vignette",
			Time = 0,
			Tracks = {
				Color = {
					{ Time = 0, Value = Color3.fromRGB(110, 70, 0), Easing = "Constant" },
					{ Time = 0.05, Value = Color3.fromRGB(110, 70, 0), Easing = "Constant" },
					{ Time = 0.12, Value = Color3.fromRGB(255, 215, 90) }
				},
				["Color 2"] = {
					Property = "Color",
					Keys = {
						{ Time = 0, Value = Color3.fromRGB(255, 150, 50) }
					}
				},
				Transparency = {
					{ Time = 0, Value = 0.15, Easing = "Constant" },
					{ Time = 0.05, Value = 0.15, Easing = "Constant" },
					{ Time = 0.12, Value = 0 },
					{ Time = 1.5, Value = 1, Easing = "Quad" }
				}
			}
		},
		Punch = {
			Type = "Camera",
			Time = 0,
			Restore = true,
			Tracks = {
				FieldOfView = {
					{ Time = 0, Value = 56, Easing = "Constant" },
					{ Time = 0.05, Value = 56, Easing = "Constant" },
					{ Time = 0.15, Value = 80, Easing = "Quad" },
					{ Time = 1.4, Value = 70, Easing = "Sine", Direction = "InOut" }
				}
			}
		},
		["Arrow Loosed"] = { Type = "Visibility", Time = 0.05, Part = "Arrow", Visible = false },
		Recoil = {
			Type = "Shake",
			Time = 0.05,
			Duration = 0.15,
			FadeIn = 0,
			FadeOut = 0.7,
			Magnitude = 4,
			Preset = "Custom",
			Roughness = 14
		},
		["Base Hit"] = {
			Type = "Vignette",
			Time = 1.62,
			Tracks = {
				Color = {
					{ Time = 0, Value = Color3.fromRGB(255, 0, 40), Easing = "Constant" }
				},
				Transparency = {
					{ Time = 0, Value = 1 },
					{ Time = 0.08, Value = 0.2 },
					{ Time = 1.2, Value = 1, Easing = "Quad" }
				}
			}
		},
		["Impact Mark"] = {
			Type = "Indicator",
			Time = 1.62,
			At = "$projectileData.endPosition",
			Color = Color3.fromRGB(255, 0, 64),
			Duration = 0.8,
			FillTime = 0.1,
			Radius = 14
		},
		["Arrow Back"] = { Type = "Visibility", Time = 3.3, Part = "Arrow", Visible = true }
	}
}