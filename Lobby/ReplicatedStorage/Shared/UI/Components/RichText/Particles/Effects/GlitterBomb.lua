local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return {
	Create("ParticleEmitter", {
		Name = "BackgroundSmoke",
		Brightness = 2,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(230, 144, 241)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 234))
		}),
		Drag = 3,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(2, 3),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 6,
		RotSpeed = NumberRange.new(-33, 33),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.432, 0.144),
			NumberSequenceKeypoint.new(0.1, 0.563, 0.144),
			NumberSequenceKeypoint.new(0.2, 0.655, 0.144),
			NumberSequenceKeypoint.new(0.3, 0.727, 0.144),
			NumberSequenceKeypoint.new(0.4, 0.785, 0.144),
			NumberSequenceKeypoint.new(0.5, 0.832, 0.144),
			NumberSequenceKeypoint.new(0.6, 0.87, 0.144),
			NumberSequenceKeypoint.new(0.7, 0.899, 0.144),
			NumberSequenceKeypoint.new(0.8, 0.919, 0.144),
			NumberSequenceKeypoint.new(0.9, 0.931, 0.144),
			NumberSequenceKeypoint.new(1, 0.935, 0.144),
			NumberSequenceKeypoint.new(1, 0.935, 0.144)
		}),
		Speed = NumberRange.new(0.036, 0.18),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://17285277195",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.497, 0.469, 0.113),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -1
	}),
	Create("ParticleEmitter", {
		Name = "BackgroundSmoke",
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(184, 55, 154)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(184, 55, 154))
		}),
		Drag = 3,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(2, 3),
		LightEmission = 0.1,
		LockedToPart = true,
		Rate = 16,
		RotSpeed = NumberRange.new(-33, 33),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.518, 0.173),
			NumberSequenceKeypoint.new(0.1, 0.676, 0.173),
			NumberSequenceKeypoint.new(0.2, 0.786, 0.173),
			NumberSequenceKeypoint.new(0.3, 0.872, 0.173),
			NumberSequenceKeypoint.new(0.4, 0.942, 0.173),
			NumberSequenceKeypoint.new(0.5, 0.999, 0.173),
			NumberSequenceKeypoint.new(0.6, 1.04, 0.173),
			NumberSequenceKeypoint.new(0.7, 1.08, 0.173),
			NumberSequenceKeypoint.new(0.8, 1.1, 0.173),
			NumberSequenceKeypoint.new(0.9, 1.12, 0.173),
			NumberSequenceKeypoint.new(1, 1.12, 0.173),
			NumberSequenceKeypoint.new(1, 1.12, 0.173)
		}),
		Speed = NumberRange.new(0.0432, 0.216),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://11881355186",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.497, 0.469, 0.113),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -3
	}),
	Create("ParticleEmitter", {
		Name = "Bokeh",
		Brightness = 2,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(247, 158, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(247, 158, 255))
		}),
		Drag = 3,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(1, 2),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 3,
		RotSpeed = NumberRange.new(-33, 33),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.212, 0.0707),
			NumberSequenceKeypoint.new(0.1, 0.277, 0.0707),
			NumberSequenceKeypoint.new(0.2, 0.322, 0.0707),
			NumberSequenceKeypoint.new(0.3, 0.357, 0.0707),
			NumberSequenceKeypoint.new(0.4, 0.386, 0.0707),
			NumberSequenceKeypoint.new(0.5, 0.409, 0.0707),
			NumberSequenceKeypoint.new(0.6, 0.428, 0.0707),
			NumberSequenceKeypoint.new(0.7, 0.442, 0.0707),
			NumberSequenceKeypoint.new(0.8, 0.452, 0.0707),
			NumberSequenceKeypoint.new(0.9, 0.458, 0.0707),
			NumberSequenceKeypoint.new(1, 0.46, 0.0707),
			NumberSequenceKeypoint.new(1, 0.46, 0.0707)
		}),
		Speed = NumberRange.new(0.0177, 0.0884),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://133326024715871",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.101, 0.869, 0.0875),
			NumberSequenceKeypoint.new(0.198, 0.95),
			NumberSequenceKeypoint.new(0.299, 0.719, 0.219),
			NumberSequenceKeypoint.new(0.397, 0.944),
			NumberSequenceKeypoint.new(0.409, 0.5, 0.194),
			NumberSequenceKeypoint.new(0.418, 0.925),
			NumberSequenceKeypoint.new(0.503, 0.875, 0.05),
			NumberSequenceKeypoint.new(0.598, 0.962),
			NumberSequenceKeypoint.new(0.707, 0.625, 0.281),
			NumberSequenceKeypoint.new(0.798, 0.95),
			NumberSequenceKeypoint.new(0.899, 0.9, 0.05),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = 0.1
	}),
	Create("Attachment", {
		Name = "1",
		CFrame = CFrame.new(1.80000305, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
		WorldCFrame = CFrame.new(818.974365, 6.07548809, 889.30188, 1, 0, 0, 0, 1, 0, 0, 0, 1),
		[Children] = { Create("Beam", {
				Name = "Beam",
				Brightness = 3,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(217, 0, 255)),
					ColorSequenceKeypoint.new(0.474, Color3.fromRGB(255, 234, 252)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(217, 0, 255))
				}),
				FaceCamera = true,
				LightEmission = 1,
				Texture = "rbxassetid://82325794737219",
				TextureLength = 1.3,
				TextureMode = Enum.TextureMode.Static,
				TextureSpeed = 0.05,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.0966, 1),
					NumberSequenceKeypoint.new(0.493, 0.375),
					NumberSequenceKeypoint.new(0.901, 1),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Width0 = 1.1,
				Width1 = 1.1
			}) }
	}),
	Create("Attachment", {
		Name = "2",
		CFrame = CFrame.new(-1.80000305, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
		WorldCFrame = CFrame.new(815.37439, 6.07548809, 889.30188, 1, 0, 0, 0, 1, 0, 0, 0, 1)
	}),
	Create("ParticleEmitter", {
		Name = "glitter",
		Brightness = 4,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(243, 112, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(243, 112, 255))
		}),
		Drag = 6,
		FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		Lifetime = NumberRange.new(0.4, 0.8),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 16,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.351, 0.111, 0.0505),
			NumberSequenceKeypoint.new(0.503, 0.0428, 0.00857),
			NumberSequenceKeypoint.new(0.701, 0.12, 0.0428),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(1, 2),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://93568981720793",
		ZOffset = 0.1
	}),
	Create("ParticleEmitter", {
		Name = "StarCluster",
		Acceleration = Vector3.new(0, -0.268, 0),
		Brightness = 8,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 146, 244)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 146, 244))
		}),
		Drag = 3,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(1, 2),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 8,
		RotSpeed = NumberRange.new(-5, 5),
		Rotation = NumberRange.new(-360, 360),
		Shape = Enum.ParticleEmitterShape.Sphere,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.805, 0.268),
			NumberSequenceKeypoint.new(0.1, 0.837, 0.268),
			NumberSequenceKeypoint.new(0.2, 0.868, 0.268),
			NumberSequenceKeypoint.new(0.3, 0.898, 0.268),
			NumberSequenceKeypoint.new(0.4, 0.93, 0.268),
			NumberSequenceKeypoint.new(0.5, 0.963, 0.268),
			NumberSequenceKeypoint.new(0.6, 1, 0.268),
			NumberSequenceKeypoint.new(0.7, 1.04, 0.268),
			NumberSequenceKeypoint.new(0.8, 1.09, 0.268),
			NumberSequenceKeypoint.new(0.9, 1.14, 0.268),
			NumberSequenceKeypoint.new(1, 1.21, 0.268),
			NumberSequenceKeypoint.new(1, 1.21, 0.268)
		}),
		Speed = NumberRange.new(0.134, 0.671),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://17696603161",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.497, 0.469, 0.113),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = 0.1
	}),
	Create("ParticleEmitter", {
		Name = "Stars",
		Brightness = 4,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(238, 0, 255)),
			ColorSequenceKeypoint.new(0.202, Color3.fromRGB(254, 3, 120)),
			ColorSequenceKeypoint.new(0.208, Color3.fromRGB(239, 0, 247)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(252, 160, 255)),
			ColorSequenceKeypoint.new(0.507, Color3.fromRGB(255, 0, 115)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(232, 103, 255))
		}),
		Drag = 6,
		FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		Lifetime = NumberRange.new(2, 3),
		LockedToPart = true,
		Rate = 14,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.3, 0),
			NumberSequenceKeypoint.new(0.4, 0.159, 0.0796),
			NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(0.7, 0),
			NumberSequenceKeypoint.new(0.8, 0.0796, 0.0477),
			NumberSequenceKeypoint.new(0.9, 0),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(0.955, 2.55),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://100235720010709",
		ZOffset = 0.1
	})
}