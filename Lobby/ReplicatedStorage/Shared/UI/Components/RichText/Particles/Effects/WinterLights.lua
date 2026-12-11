local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return {
	Create("ParticleEmitter", {
		Name = "Sparkles",
		Brightness = 3,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(199, 224, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(199, 224, 255))
		}),
		Drag = 9,
		FlipbookFramerate = NumberRange.new(20, 30),
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(0.3, 1),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 6,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.0998, 0.153, 0.0767),
			NumberSequenceKeypoint.new(0.499, 0.086, 0.0767),
			NumberSequenceKeypoint.new(0.702, 0.258, 0.0767),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(1, 6),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://88682921703843",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.1, 0.0122),
			NumberSequenceKeypoint.new(0.2, 0.0497),
			NumberSequenceKeypoint.new(0.3, 0.114),
			NumberSequenceKeypoint.new(0.4, 0.205),
			NumberSequenceKeypoint.new(0.5, 0.322),
			NumberSequenceKeypoint.new(0.552, 0.397),
			NumberSequenceKeypoint.new(0.599, 1),
			NumberSequenceKeypoint.new(0.647, 0.544),
			NumberSequenceKeypoint.new(0.7, 0.626),
			NumberSequenceKeypoint.new(0.747, 0.71),
			NumberSequenceKeypoint.new(0.796, 1),
			NumberSequenceKeypoint.new(0.845, 0.865),
			NumberSequenceKeypoint.new(0.9, 0.934),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = 1.3
	}),
	Create("ParticleEmitter", {
		Name = "MiniCrystals",
		Brightness = 4,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(151, 110, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(151, 110, 255))
		}),
		Drag = 7,
		FlipbookFramerate = NumberRange.new(20, 30),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(1, 3),
		LightEmission = 0.2,
		LockedToPart = true,
		Rate = 4,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.0998, 0.17, 0.0849),
			NumberSequenceKeypoint.new(1, 0.17, 0.0849)
		}),
		Speed = NumberRange.new(1, 6),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://112369111266807",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.1, 0.0122),
			NumberSequenceKeypoint.new(0.2, 0.0497),
			NumberSequenceKeypoint.new(0.3, 0.114),
			NumberSequenceKeypoint.new(0.4, 0.205),
			NumberSequenceKeypoint.new(0.5, 0.322),
			NumberSequenceKeypoint.new(0.552, 0.397),
			NumberSequenceKeypoint.new(0.599, 1),
			NumberSequenceKeypoint.new(0.647, 0.544),
			NumberSequenceKeypoint.new(0.7, 0.626),
			NumberSequenceKeypoint.new(0.747, 0.71),
			NumberSequenceKeypoint.new(0.796, 1),
			NumberSequenceKeypoint.new(0.845, 0.865),
			NumberSequenceKeypoint.new(0.9, 0.934),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = 1.3
	}),
	Create("ParticleEmitter", {
		Name = "HugeColorFlecks",
		Acceleration = Vector3.new(0, 0.0692, 0),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(60, 0, 255)),
			ColorSequenceKeypoint.new(0.31, Color3.fromRGB(128, 146, 235)),
			ColorSequenceKeypoint.new(0.571, Color3.fromRGB(105, 0, 242)),
			ColorSequenceKeypoint.new(0.804, Color3.fromRGB(0, 96, 240)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(144, 166, 255))
		}),
		Drag = 6,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(0.3, 1.5),
		LightEmission = 1,
		LightInfluence = 1,
		LockedToPart = true,
		Rate = 6,
		RotSpeed = NumberRange.new(-111, 111),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.266, 0.133),
			NumberSequenceKeypoint.new(1, 0.399, 0.133)
		}),
		Speed = NumberRange.new(0.893, 2.68),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://11800451658",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.151, 1),
			NumberSequenceKeypoint.new(0.3, 0.581, 0.244),
			NumberSequenceKeypoint.new(0.481, 0.85, 0.15),
			NumberSequenceKeypoint.new(0.614, 0.788, 0.112),
			NumberSequenceKeypoint.new(0.726, 0.906, 0.0796),
			NumberSequenceKeypoint.new(0.835, 0.85, 0.035),
			NumberSequenceKeypoint.new(0.918, 0.944, 0.0247),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = 2
	}),
	Create("Attachment", {
		Name = "Attachment",
		[Children] = {
			Create("ParticleEmitter", {
				Name = "Outter_Flares",
				Brightness = 4,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(89, 191, 246)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(89, 191, 246))
				}),
				Lifetime = NumberRange.new(1),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 2,
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1.12),
					NumberSequenceKeypoint.new(0.1, 1.42),
					NumberSequenceKeypoint.new(0.2, 1.56),
					NumberSequenceKeypoint.new(0.3, 1.65),
					NumberSequenceKeypoint.new(0.4, 1.72),
					NumberSequenceKeypoint.new(0.5, 1.77),
					NumberSequenceKeypoint.new(0.6, 1.81),
					NumberSequenceKeypoint.new(0.7, 1.84),
					NumberSequenceKeypoint.new(0.8, 1.86),
					NumberSequenceKeypoint.new(0.9, 1.87),
					NumberSequenceKeypoint.new(1, 1.87)
				}),
				Speed = NumberRange.new(0),
				Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, -0.2), NumberSequenceKeypoint.new(1, -0.2) }),
				Texture = "rbxassetid://80958328134740",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.601, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = 1
			}),
			Create("ParticleEmitter", {
				Name = "Rainbow",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(159, 177, 245)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(159, 177, 245))
				}),
				Lifetime = NumberRange.new(1),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 3,
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.977),
					NumberSequenceKeypoint.new(0.1, 0.988),
					NumberSequenceKeypoint.new(0.2, 1.03),
					NumberSequenceKeypoint.new(0.3, 1.09),
					NumberSequenceKeypoint.new(0.4, 1.18),
					NumberSequenceKeypoint.new(0.5, 1.27),
					NumberSequenceKeypoint.new(0.6, 1.35),
					NumberSequenceKeypoint.new(0.7, 1.4),
					NumberSequenceKeypoint.new(0.8, 1.44),
					NumberSequenceKeypoint.new(0.9, 1.46),
					NumberSequenceKeypoint.new(1, 1.46),
					NumberSequenceKeypoint.new(1, 1.46)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://112655169213819",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.507, 0.302),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = -1.1
			})
		}
	}),
	Create("Attachment", {
		Name = "1",
		CFrame = CFrame.new(-2.00057983, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
		[Children] = {
			Create("Beam", {
				Name = "DarkerSmokeSwirls",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(16, 24, 134)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 24, 134))
				}),
				FaceCamera = true,
				LightEmission = 0.2,
				Segments = 22,
				Texture = "rbxassetid://130334422425457",
				TextureLength = 12,
				TextureMode = Enum.TextureMode.Static,
				TextureSpeed = 0.3,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.0996, 0.737),
					NumberSequenceKeypoint.new(0.5, 0.489),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = -0.2
			}),
			Create("Beam", {
				Name = "Shards",
				Brightness = 2,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 21, 52)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 21, 52))
				}),
				FaceCamera = true,
				Segments = 22,
				Texture = "rbxassetid://136120159713730",
				TextureLength = 12,
				TextureMode = Enum.TextureMode.Static,
				TextureSpeed = 0.1,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.0973, 0.258),
					NumberSequenceKeypoint.new(0.501, 0.0794),
					NumberSequenceKeypoint.new(0.897, 0.254),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = -1
			}),
			Create("Beam", {
				Name = "Base2",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(15, 171, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 171, 255))
				}),
				FaceCamera = true,
				LightEmission = 1,
				Texture = "rbxassetid://70528460332776",
				TextureLength = 0.5,
				TextureSpeed = 0.2,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.0275, 0.611),
					NumberSequenceKeypoint.new(0.964, 0.679),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Width0 = 1.2,
				Width1 = 1.2
			}),
			Create("Beam", {
				Name = "Base2",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(131, 58, 167)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(131, 58, 167))
				}),
				FaceCamera = true,
				Texture = "rbxassetid://90158019768086",
				TextureLength = 0.5,
				TextureSpeed = 0.2,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.0275, 0.611),
					NumberSequenceKeypoint.new(0.964, 0.679),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Width0 = 2,
				Width1 = 2,
				ZOffset = -1.2
			})
		}
	}),
	Create("Attachment", {
		Name = "2",
		CFrame = CFrame.new(2.00099993, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
	})
}