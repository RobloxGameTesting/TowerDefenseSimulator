return {
	Duration = 21,
	PreviewAnimation = "Shot of the Century",
	State = "Shot of the Century",
	Events = {
		["Base Targeted"] = {
			Type = "Indicator",
			Time = 0,
			At = "$projectileData.endPosition",
			Color = Color3.fromRGB(255, 205, 40),
			Duration = 21,
			FillTime = 1.5,
			Radius = 14
		},
		Darken = {
			Type = "Vignette",
			Time = 0,
			Tracks = {
				Color = {
					{ Time = 0, Value = Color3.fromRGB(40, 0, 70), Easing = "Constant" }
				},
				Transparency = {
					{ Time = 0, Value = 1 },
					{ Time = 1.8, Value = 0.55, Easing = "Sine" }
				}
			}
		},
		Face = { Type = "Face", Time = 0, Duration = 0.4, Toward = "$projectileData.endPosition" },
		Focus = {
			Type = "Camera",
			Time = 0,
			Restore = true,
			Tracks = {
				FieldOfView = {
					{ Time = 0, Value = 70 },
					{ Time = 2.8, Value = 50, Easing = "Sine", Direction = "InOut" }
				}
			}
		},
		Rumble = {
			Type = "Shake",
			Time = 1.8,
			Duration = 19,
			FadeIn = 1,
			FadeOut = 0.5,
			Magnitude = 0.25,
			Preset = "Custom",
			Roughness = 3
		},
		["Hold Aim"] = {
			Type = "Animation",
			Time = 5.67,
			FadeTime = 0.1,
			Name = "Shot of the Century Loop"
		},
		["Build Up Darken"] = {
			Type = "Vignette",
			Time = 17,
			FromEnd = true,
			Tracks = {
				Color = {
					{ Time = 0, Value = Color3.fromRGB(40, 0, 70) },
					{
						Time = 3,
						Value = Color3.fromRGB(110, 70, 0),
						Easing = "Quad",
						Direction = "In"
					}
				},
				Transparency = {
					{ Time = 0, Value = 0.55 },
					{ Time = 3, Value = 0.15, Easing = "Quad", Direction = "In" }
				}
			}
		},
		["Build Up Focus"] = {
			Type = "Camera",
			Time = 17,
			FromEnd = true,
			Restore = true,
			Tracks = {
				FieldOfView = {
					{ Time = 0, Value = 50 },
					{ Time = 3, Value = 56, Easing = "Quad", Direction = "In" }
				}
			}
		},
		["Build Up Shake"] = {
			Type = "Shake",
			Time = 17,
			Duration = 4,
			FadeIn = 2.5,
			FadeOut = 0.2,
			FromEnd = true,
			Magnitude = 1.2,
			Preset = "Custom",
			Roughness = 8,
			Tracks = {
				Strength = {
					{ Time = 0, Value = 0.2 },
					{ Time = 3, Value = 1, Easing = "Quad", Direction = "In" }
				}
			}
		},
		["Aim Up"] = {
			Type = "Aim",
			Time = 18.8,
			Along = 0.5,
			Duration = 1.2,
			FromEnd = true,
			Hold = 0,
			Keep = "Left Leg, Right Leg",
			Part = "Torso",
			Return = 0.3,
			Toward = "$projectileData.endPosition",
			Up = 30
		}
	}
}