return {
	enabled = false,
	eventNight = "Halloween2026",
	nav = {
		title = "Event",
		icon = 116604544455226,
		highlightColor = Color3.fromRGB(207, 188, 255),
		iconScale = 1.25,
		glow = {
			frameRate = 15,
			scale = 3.4,
			sheets = {
				{ id = 113715827716840, grid = Vector2.new(4, 4), size = Vector2.new(128, 128) },
				{
					id = 98883838205637,
					grid = Vector2.new(4, 4),
					size = Vector2.new(128, 128),
					max = 14
				}
			}
		}
	},
	header = {
		title = "Solar Requiem",
		subtitle = "💫 Battle through four fateful nights and uncover the haunted past... 🌘",
		titleScale = 1.4,
		titleGradient = {
			rotation = 90,
			color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 184, 28)),
				ColorSequenceKeypoint.new(0.413, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(0.481, Color3.fromRGB(255, 221, 51)),
				ColorSequenceKeypoint.new(0.758, Color3.fromRGB(255, 64, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(190, 110, 255))
			})
		}
	},
	title = "Solar Requiem",
	subtitle = "",
	tag = "Limited",
	maxPlayers = 4,
	characterAnchorPoint = Vector2.new(0.49, 0.9),
	character = 0,
	background = 0,
	image = 0,
	imageOffset = UDim2.fromScale(0, 0),
	imageScale = 1,
	lockedNightImages = { [2] = 71696757377306, [3] = 117314702130612, [4] = 121633490220827 },
	nights = {
		{
			id = "halloween-2026-night-1-easy",
			title = "Night 1",
			subtitle = "Easy",
			mode = "halloween2026",
			difficulty = "Act1Easy",
			night = 1,
			replayCutscene = "halloween2026-night-1",
			character = 0,
			background = 0,
			image = 104116157623789,
			difficultyArtwork = {
				background = {
					image = 127707544654477,
					imageColor = Color3.fromRGB(255, 255, 255),
					scaleType = Enum.ScaleType.Crop,
					scale = 1.1,
					offset = UDim2.fromScale(0, 0),
					parallaxStrength = 1
				},
				character = {
					image = 139695381193082,
					scaleType = Enum.ScaleType.Fit,
					scale = 1.35,
					offset = UDim2.fromScale(-0.05, 0.12),
					parallaxStrength = 1.5
				}
			}
		},
		{
			id = "halloween-2026-night-1-hard",
			title = "Night 1",
			subtitle = "Hard",
			mode = "halloween2026",
			difficulty = "Act1",
			night = 1,
			replayCutscene = "halloween2026-night-1",
			character = 0,
			background = 0,
			image = 104116157623789,
			difficultyArtwork = {
				background = {
					image = 127707544654477,
					imageColor = Color3.fromRGB(255, 255, 255),
					scaleType = Enum.ScaleType.Crop,
					scale = 1.1,
					offset = UDim2.fromScale(0, 0),
					parallaxStrength = 1
				},
				character = {
					image = 81618968380745,
					scaleType = Enum.ScaleType.Fit,
					scale = 1.35,
					offset = UDim2.fromScale(0, 0.12),
					parallaxStrength = 1.5
				}
			}
		},
		{
			id = "halloween-2026-night-2-easy",
			title = "Night 2",
			subtitle = "Easy",
			mode = "halloween2026",
			difficulty = "Act2Easy",
			night = 2,
			character = 0,
			background = 0,
			image = 137511067843339,
			difficultyArtwork = {
				fadeColor = Color3.fromRGB(23, 3, 39),
				background = {
					image = 111370186989341,
					imageColor = Color3.fromRGB(117, 87, 122),
					scaleType = Enum.ScaleType.Crop,
					scale = 1.5,
					offset = UDim2.fromScale(0, 0),
					parallaxStrength = 1
				},
				character = {
					image = 120302772967293,
					scaleType = Enum.ScaleType.Fit,
					scale = 1.6,
					offset = UDim2.fromScale(0, 0.15),
					parallaxStrength = 1.5
				}
			}
		},
		{
			id = "halloween-2026-night-2-hard",
			title = "Night 2",
			subtitle = "Hard",
			mode = "halloween2026",
			difficulty = "Act2",
			night = 2,
			character = 0,
			background = 0,
			image = 137511067843339,
			difficultyArtwork = {
				fadeColor = Color3.fromRGB(23, 3, 39),
				background = {
					image = 111370186989341,
					imageColor = Color3.fromRGB(117, 87, 122),
					scaleType = Enum.ScaleType.Crop,
					scale = 1.4,
					offset = UDim2.fromScale(0, 0),
					parallaxStrength = 1
				},
				character = {
					image = 75726277110006,
					scaleType = Enum.ScaleType.Fit,
					scale = 1.6,
					offset = UDim2.fromScale(0, 0.15),
					parallaxStrength = 1.5
				}
			}
		},
		{
			id = "halloween-2026-night-3-easy",
			title = "Night 3",
			subtitle = "Easy",
			mode = "halloween2026",
			difficulty = "Act3Easy",
			night = 3,
			character = 0,
			background = 0,
			image = 79908553229760,
			difficultyArtwork = {
				fadeColor = Color3.fromRGB(23, 3, 39),
				background = {
					image = 82391305692120,
					imageColor = Color3.fromRGB(117, 87, 122),
					scaleType = Enum.ScaleType.Crop,
					scale = 1.4,
					offset = UDim2.fromScale(0, 0),
					parallaxStrength = 1
				},
				character = {
					image = 99531524813790,
					scaleType = Enum.ScaleType.Fit,
					scale = 1.6,
					offset = UDim2.fromScale(0, 0.15),
					parallaxStrength = 1.5
				}
			}
		},
		{
			id = "halloween-2026-night-3-hard",
			title = "Night 3",
			subtitle = "Hard",
			mode = "halloween2026",
			difficulty = "Act3",
			night = 3,
			character = 0,
			background = 0,
			image = 115390879779175,
			difficultyArtwork = {
				fadeColor = Color3.fromRGB(23, 3, 39),
				background = {
					image = 82391305692120,
					imageColor = Color3.fromRGB(117, 87, 122),
					scaleType = Enum.ScaleType.Crop,
					scale = 1.4,
					offset = UDim2.fromScale(0, 0),
					parallaxStrength = 1
				},
				character = {
					image = 115390879779175,
					scaleType = Enum.ScaleType.Fit,
					scale = 1.6,
					offset = UDim2.fromScale(0, 0.15),
					parallaxStrength = 1.5
				}
			}
		},
		{
			id = "halloween-2026-night-4-easy",
			title = "Night 4",
			subtitle = "Easy",
			mode = "halloween2026",
			difficulty = "Act4Easy",
			night = 4,
			image = 126343527000440,
			difficultyArtwork = {
				fadeColor = Color3.fromRGB(23, 3, 39),
				background = {
					image = 6782967987,
					imageColor = Color3.fromRGB(117, 87, 122),
					scaleType = Enum.ScaleType.Crop,
					scale = 1.4,
					offset = UDim2.fromScale(0, 0),
					parallaxStrength = 1
				},
				character = {
					image = 77847671104886,
					scaleType = Enum.ScaleType.Fit,
					scale = 1.6,
					offset = UDim2.fromScale(0, 0.15),
					parallaxStrength = 1.5
				}
			}
		},
		{
			id = "halloween-2026-night-4-hard",
			title = "Night 4",
			subtitle = "Hard",
			mode = "halloween2026",
			difficulty = "Act4",
			night = 4,
			image = 126343527000440,
			difficultyArtwork = {
				fadeColor = Color3.fromRGB(23, 3, 39),
				background = {
					image = 6782967987,
					imageColor = Color3.fromRGB(117, 87, 122),
					scaleType = Enum.ScaleType.Crop,
					scale = 1.4,
					offset = UDim2.fromScale(0, 0),
					parallaxStrength = 1
				},
				character = {
					image = 118295704525213,
					scaleType = Enum.ScaleType.Fit,
					scale = 1.6,
					offset = UDim2.fromScale(0, 0.15),
					parallaxStrength = 1.5
				}
			}
		}
	}
}