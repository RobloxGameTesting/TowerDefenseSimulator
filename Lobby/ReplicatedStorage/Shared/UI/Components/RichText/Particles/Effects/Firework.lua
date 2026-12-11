local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return {
	Create("Attachment", {
		Name = "Firework2",
		CFrame = CFrame.new(0.333496094, 0.333382607, -0.596801758),
		[Children] = {
			Create("ParticleEmitter", {
				Name = "FireworkColor1",
				Brightness = 2,
				Lifetime = NumberRange.new(0.6, 0.98),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0, 0.3),
					NumberSequenceKeypoint.new(0.1, 0.21, 0.3),
					NumberSequenceKeypoint.new(0.2, 0.35, 0.3),
					NumberSequenceKeypoint.new(0.3, 0.462, 0.3),
					NumberSequenceKeypoint.new(0.4, 0.555, 0.3),
					NumberSequenceKeypoint.new(0.5, 0.635, 0.3),
					NumberSequenceKeypoint.new(0.6, 0.704, 0.3),
					NumberSequenceKeypoint.new(0.7, 0.761, 0.3),
					NumberSequenceKeypoint.new(0.8, 0.807, 0.3),
					NumberSequenceKeypoint.new(0.9, 0.839, 0.3),
					NumberSequenceKeypoint.new(1, 0.852, 0.3),
					NumberSequenceKeypoint.new(1, 0.852, 0.3)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://114521533757548",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.602, 0.00625),
					NumberSequenceKeypoint.new(1, 1)
				})
			}),
			Create("ParticleEmitter", {
				Name = "TinySprklesColor2",
				Acceleration = Vector3.new(0, -3.51, 0),
				Brightness = 3,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 8)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 255, 8))
				}),
				Drag = 9,
				Lifetime = NumberRange.new(0.4, 1),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				RotSpeed = NumberRange.new(-222, 222),
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.0585, 0.0293),
					NumberSequenceKeypoint.new(0.599, 0.00693, 0.00693),
					NumberSequenceKeypoint.new(0.699, 0.0312, 0.0052),
					NumberSequenceKeypoint.new(0.798, 0.00693, 0.00349),
					NumberSequenceKeypoint.new(0.901, 0.0381, 0.0191),
					NumberSequenceKeypoint.new(1, 0)
				}),
				Speed = NumberRange.new(3.22, 6.44),
				SpreadAngle = Vector2.new(-360, 360),
				Texture = "rbxassetid://14959880383"
			}),
			Create("ParticleEmitter", {
				Name = "TinySprklesColor1",
				Acceleration = Vector3.new(0, -3.51, 0),
				Brightness = 3,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
				}),
				Drag = 9,
				Lifetime = NumberRange.new(0.4, 1),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				RotSpeed = NumberRange.new(-222, 222),
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.0585, 0.0293),
					NumberSequenceKeypoint.new(0.599, 0.00693, 0.00693),
					NumberSequenceKeypoint.new(0.699, 0.0312, 0.0052),
					NumberSequenceKeypoint.new(0.798, 0.00693, 0.00349),
					NumberSequenceKeypoint.new(0.901, 0.0381, 0.0191),
					NumberSequenceKeypoint.new(1, 0)
				}),
				Speed = NumberRange.new(3.22, 6.44),
				SpreadAngle = Vector2.new(-360, 360),
				Texture = "rbxassetid://14959880383"
			}),
			Create("ParticleEmitter", {
				Name = "SoftGlow",
				Brightness = 3,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(60, 255, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 255, 0))
				}),
				Lifetime = NumberRange.new(0.4),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				RotSpeed = NumberRange.new(-100, 100),
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.234),
					NumberSequenceKeypoint.new(0.1, 0.523),
					NumberSequenceKeypoint.new(0.2, 0.663),
					NumberSequenceKeypoint.new(0.3, 0.766),
					NumberSequenceKeypoint.new(0.4, 0.847),
					NumberSequenceKeypoint.new(0.5, 0.911),
					NumberSequenceKeypoint.new(0.6, 0.963),
					NumberSequenceKeypoint.new(0.7, 1),
					NumberSequenceKeypoint.new(0.8, 1.03),
					NumberSequenceKeypoint.new(0.9, 1.05),
					NumberSequenceKeypoint.new(1, 1.05),
					NumberSequenceKeypoint.new(1, 1.05)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://127718272670560",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.499, 0.387),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = 0.5
			}),
			Create("ParticleEmitter", {
				Name = "ImageBase",
				FlipbookFramerate = NumberRange.new(0),
				FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
				FlipbookStartRandom = true,
				Lifetime = NumberRange.new(2),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				RotSpeed = NumberRange.new(-5, 5),
				Rotation = NumberRange.new(-22, 22),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.075, 0.681),
					NumberSequenceKeypoint.new(1, 0.681)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://112081097455216",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.602, 0.00625),
					NumberSequenceKeypoint.new(1, 1)
				})
			})
		}
	}),
	Create("Attachment", {
		Name = "Firework6",
		CFrame = CFrame.new(-0.947387695, -0.0430526733, -0.0224609375),
		[Children] = {
			Create("ParticleEmitter", {
				Name = "FireworkColor1",
				Brightness = 2,
				Lifetime = NumberRange.new(0.6, 0.98),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0, 0.273),
					NumberSequenceKeypoint.new(0.1, 0.191, 0.273),
					NumberSequenceKeypoint.new(0.2, 0.319, 0.273),
					NumberSequenceKeypoint.new(0.3, 0.42, 0.273),
					NumberSequenceKeypoint.new(0.4, 0.505, 0.273),
					NumberSequenceKeypoint.new(0.5, 0.578, 0.273),
					NumberSequenceKeypoint.new(0.6, 0.64, 0.273),
					NumberSequenceKeypoint.new(0.7, 0.692, 0.273),
					NumberSequenceKeypoint.new(0.8, 0.733, 0.273),
					NumberSequenceKeypoint.new(0.9, 0.762, 0.273),
					NumberSequenceKeypoint.new(1, 0.774, 0.273),
					NumberSequenceKeypoint.new(1, 0.774, 0.273)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://114521533757548",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.602, 0.00625),
					NumberSequenceKeypoint.new(1, 1)
				})
			}),
			Create("ParticleEmitter", {
				Name = "TinySprklesColor2",
				Acceleration = Vector3.new(0, -3.19, 0),
				Brightness = 3,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 8)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 255, 8))
				}),
				Drag = 9,
				Lifetime = NumberRange.new(0.4, 1),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				RotSpeed = NumberRange.new(-222, 222),
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.0532, 0.0266),
					NumberSequenceKeypoint.new(0.599, 0.0063, 0.0063),
					NumberSequenceKeypoint.new(0.699, 0.0283, 0.00473),
					NumberSequenceKeypoint.new(0.798, 0.0063, 0.00317),
					NumberSequenceKeypoint.new(0.901, 0.0346, 0.0173),
					NumberSequenceKeypoint.new(1, 0)
				}),
				Speed = NumberRange.new(2.93, 5.85),
				SpreadAngle = Vector2.new(-360, 360),
				Texture = "rbxassetid://14959880383"
			}),
			Create("ParticleEmitter", {
				Name = "TinySprklesColor1",
				Acceleration = Vector3.new(0, -3.19, 0),
				Brightness = 3,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
				}),
				Drag = 9,
				Lifetime = NumberRange.new(0.4, 1),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				RotSpeed = NumberRange.new(-222, 222),
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.0532, 0.0266),
					NumberSequenceKeypoint.new(0.599, 0.0063, 0.0063),
					NumberSequenceKeypoint.new(0.699, 0.0283, 0.00473),
					NumberSequenceKeypoint.new(0.798, 0.0063, 0.00317),
					NumberSequenceKeypoint.new(0.901, 0.0346, 0.0173),
					NumberSequenceKeypoint.new(1, 0)
				}),
				Speed = NumberRange.new(2.93, 5.85),
				SpreadAngle = Vector2.new(-360, 360),
				Texture = "rbxassetid://14959880383"
			}),
			Create("ParticleEmitter", {
				Name = "SoftGlow",
				Brightness = 3,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(60, 255, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 255, 0))
				}),
				Lifetime = NumberRange.new(0.4),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				RotSpeed = NumberRange.new(-100, 100),
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.213),
					NumberSequenceKeypoint.new(0.1, 0.476),
					NumberSequenceKeypoint.new(0.2, 0.603),
					NumberSequenceKeypoint.new(0.3, 0.696),
					NumberSequenceKeypoint.new(0.4, 0.77),
					NumberSequenceKeypoint.new(0.5, 0.829),
					NumberSequenceKeypoint.new(0.6, 0.875),
					NumberSequenceKeypoint.new(0.7, 0.911),
					NumberSequenceKeypoint.new(0.8, 0.937),
					NumberSequenceKeypoint.new(0.9, 0.953),
					NumberSequenceKeypoint.new(1, 0.958),
					NumberSequenceKeypoint.new(1, 0.958)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://127718272670560",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.499, 0.387),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = 0.5
			}),
			Create("ParticleEmitter", {
				Name = "ImageBase",
				FlipbookFramerate = NumberRange.new(0),
				FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
				FlipbookStartRandom = true,
				Lifetime = NumberRange.new(2),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				RotSpeed = NumberRange.new(-5, 5),
				Rotation = NumberRange.new(-22, 22),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.075, 0.62),
					NumberSequenceKeypoint.new(1, 0.62)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://112081097455216",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.602, 0.00625),
					NumberSequenceKeypoint.new(1, 1)
				})
			})
		}
	}),
	Create("Attachment", {
		Name = "Firework3",
		CFrame = CFrame.new(-0.333312988, 0.481691837, -0.843017578),
		[Children] = {
			Create("ParticleEmitter", {
				Name = "FireworkColor1",
				Brightness = 2,
				Lifetime = NumberRange.new(0.6, 0.98),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0, 0.225),
					NumberSequenceKeypoint.new(0.1, 0.158, 0.225),
					NumberSequenceKeypoint.new(0.2, 0.263, 0.225),
					NumberSequenceKeypoint.new(0.3, 0.347, 0.225),
					NumberSequenceKeypoint.new(0.4, 0.417, 0.225),
					NumberSequenceKeypoint.new(0.5, 0.477, 0.225),
					NumberSequenceKeypoint.new(0.6, 0.529, 0.225),
					NumberSequenceKeypoint.new(0.7, 0.572, 0.225),
					NumberSequenceKeypoint.new(0.8, 0.606, 0.225),
					NumberSequenceKeypoint.new(0.9, 0.63, 0.225),
					NumberSequenceKeypoint.new(1, 0.64, 0.225),
					NumberSequenceKeypoint.new(1, 0.64, 0.225)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://114521533757548",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.602, 0.00625),
					NumberSequenceKeypoint.new(1, 1)
				})
			}),
			Create("ParticleEmitter", {
				Name = "TinySprklesColor2",
				Acceleration = Vector3.new(0, -2.64, 0),
				Brightness = 3,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 8)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 255, 8))
				}),
				Drag = 9,
				Lifetime = NumberRange.new(0.4, 1),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				RotSpeed = NumberRange.new(-222, 222),
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.044, 0.022),
					NumberSequenceKeypoint.new(0.599, 0.0052, 0.0052),
					NumberSequenceKeypoint.new(0.699, 0.0234, 0.00391),
					NumberSequenceKeypoint.new(0.798, 0.0052, 0.00262),
					NumberSequenceKeypoint.new(0.901, 0.0286, 0.0143),
					NumberSequenceKeypoint.new(1, 0)
				}),
				Speed = NumberRange.new(2.42, 4.84),
				SpreadAngle = Vector2.new(-360, 360),
				Texture = "rbxassetid://14959880383"
			}),
			Create("ParticleEmitter", {
				Name = "TinySprklesColor1",
				Acceleration = Vector3.new(0, -2.64, 0),
				Brightness = 3,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
				}),
				Drag = 9,
				Lifetime = NumberRange.new(0.4, 1),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				RotSpeed = NumberRange.new(-222, 222),
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.044, 0.022),
					NumberSequenceKeypoint.new(0.599, 0.0052, 0.0052),
					NumberSequenceKeypoint.new(0.699, 0.0234, 0.00391),
					NumberSequenceKeypoint.new(0.798, 0.0052, 0.00262),
					NumberSequenceKeypoint.new(0.901, 0.0286, 0.0143),
					NumberSequenceKeypoint.new(1, 0)
				}),
				Speed = NumberRange.new(2.42, 4.84),
				SpreadAngle = Vector2.new(-360, 360),
				Texture = "rbxassetid://14959880383"
			}),
			Create("ParticleEmitter", {
				Name = "SoftGlow",
				Brightness = 3,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(60, 255, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 255, 0))
				}),
				Lifetime = NumberRange.new(0.4),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				RotSpeed = NumberRange.new(-100, 100),
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.176),
					NumberSequenceKeypoint.new(0.1, 0.393),
					NumberSequenceKeypoint.new(0.2, 0.498),
					NumberSequenceKeypoint.new(0.3, 0.575),
					NumberSequenceKeypoint.new(0.4, 0.636),
					NumberSequenceKeypoint.new(0.5, 0.685),
					NumberSequenceKeypoint.new(0.6, 0.723),
					NumberSequenceKeypoint.new(0.7, 0.753),
					NumberSequenceKeypoint.new(0.8, 0.774),
					NumberSequenceKeypoint.new(0.9, 0.787),
					NumberSequenceKeypoint.new(1, 0.792),
					NumberSequenceKeypoint.new(1, 0.792)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://127718272670560",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.499, 0.387),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = 0.5
			}),
			Create("ParticleEmitter", {
				Name = "ImageBase",
				FlipbookFramerate = NumberRange.new(0),
				FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
				FlipbookStartRandom = true,
				Lifetime = NumberRange.new(2),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				RotSpeed = NumberRange.new(-5, 5),
				Rotation = NumberRange.new(-22, 22),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.075, 0.512),
					NumberSequenceKeypoint.new(1, 0.512)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://112081097455216",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.602, 0.00625),
					NumberSequenceKeypoint.new(1, 1)
				})
			})
		}
	}),
	Create("Attachment", {
		Name = "Firework1",
		CFrame = CFrame.new(0.631835938, -0.202813148, -0.843017578),
		[Children] = {
			Create("ParticleEmitter", {
				Name = "FireworkColor1",
				Brightness = 2,
				Lifetime = NumberRange.new(0.6, 0.98),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0, 0.248),
					NumberSequenceKeypoint.new(0.1, 0.174, 0.248),
					NumberSequenceKeypoint.new(0.2, 0.29, 0.248),
					NumberSequenceKeypoint.new(0.3, 0.382, 0.248),
					NumberSequenceKeypoint.new(0.4, 0.459, 0.248),
					NumberSequenceKeypoint.new(0.5, 0.525, 0.248),
					NumberSequenceKeypoint.new(0.6, 0.582, 0.248),
					NumberSequenceKeypoint.new(0.7, 0.629, 0.248),
					NumberSequenceKeypoint.new(0.8, 0.667, 0.248),
					NumberSequenceKeypoint.new(0.9, 0.693, 0.248),
					NumberSequenceKeypoint.new(1, 0.704, 0.248),
					NumberSequenceKeypoint.new(1, 0.704, 0.248)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://114521533757548",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.602, 0.00625),
					NumberSequenceKeypoint.new(1, 1)
				})
			}),
			Create("ParticleEmitter", {
				Name = "TinySprklesColor2",
				Acceleration = Vector3.new(0, -2.9, 0),
				Brightness = 3,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 8)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 255, 8))
				}),
				Drag = 9,
				Lifetime = NumberRange.new(0.4, 1),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				RotSpeed = NumberRange.new(-222, 222),
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.0484, 0.0242),
					NumberSequenceKeypoint.new(0.599, 0.00573, 0.00573),
					NumberSequenceKeypoint.new(0.699, 0.0258, 0.0043),
					NumberSequenceKeypoint.new(0.798, 0.00573, 0.00288),
					NumberSequenceKeypoint.new(0.901, 0.0315, 0.0158),
					NumberSequenceKeypoint.new(1, 0)
				}),
				Speed = NumberRange.new(2.66, 5.32),
				SpreadAngle = Vector2.new(-360, 360),
				Texture = "rbxassetid://14959880383"
			}),
			Create("ParticleEmitter", {
				Name = "TinySprklesColor1",
				Acceleration = Vector3.new(0, -2.9, 0),
				Brightness = 3,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
				}),
				Drag = 9,
				Lifetime = NumberRange.new(0.4, 1),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				RotSpeed = NumberRange.new(-222, 222),
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.0484, 0.0242),
					NumberSequenceKeypoint.new(0.599, 0.00573, 0.00573),
					NumberSequenceKeypoint.new(0.699, 0.0258, 0.0043),
					NumberSequenceKeypoint.new(0.798, 0.00573, 0.00288),
					NumberSequenceKeypoint.new(0.901, 0.0315, 0.0158),
					NumberSequenceKeypoint.new(1, 0)
				}),
				Speed = NumberRange.new(2.66, 5.32),
				SpreadAngle = Vector2.new(-360, 360),
				Texture = "rbxassetid://14959880383"
			}),
			Create("ParticleEmitter", {
				Name = "SoftGlow",
				Brightness = 3,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(60, 255, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 255, 0))
				}),
				Lifetime = NumberRange.new(0.4),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				RotSpeed = NumberRange.new(-100, 100),
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.194),
					NumberSequenceKeypoint.new(0.1, 0.432),
					NumberSequenceKeypoint.new(0.2, 0.548),
					NumberSequenceKeypoint.new(0.3, 0.633),
					NumberSequenceKeypoint.new(0.4, 0.7),
					NumberSequenceKeypoint.new(0.5, 0.753),
					NumberSequenceKeypoint.new(0.6, 0.796),
					NumberSequenceKeypoint.new(0.7, 0.828),
					NumberSequenceKeypoint.new(0.8, 0.852),
					NumberSequenceKeypoint.new(0.9, 0.866),
					NumberSequenceKeypoint.new(1, 0.871),
					NumberSequenceKeypoint.new(1, 0.871)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://127718272670560",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.499, 0.387),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = 0.5
			}),
			Create("ParticleEmitter", {
				Name = "ImageBase",
				FlipbookFramerate = NumberRange.new(0),
				FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
				FlipbookStartRandom = true,
				Lifetime = NumberRange.new(2),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				RotSpeed = NumberRange.new(-5, 5),
				Rotation = NumberRange.new(-22, 22),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.075, 0.563),
					NumberSequenceKeypoint.new(1, 0.563)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://112081097455216",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.602, 0.00625),
					NumberSequenceKeypoint.new(1, 1)
				})
			})
		}
	}),
	Create("Attachment", {
		Name = "Firework4",
		CFrame = CFrame.new(-0.0311279297, -0.752176285, 0.254516602),
		[Children] = {
			Create("ParticleEmitter", {
				Name = "FireworkColor1",
				Brightness = 2,
				Lifetime = NumberRange.new(0.6, 0.98),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0, 0.144),
					NumberSequenceKeypoint.new(0.1, 0.101, 0.144),
					NumberSequenceKeypoint.new(0.2, 0.168, 0.144),
					NumberSequenceKeypoint.new(0.3, 0.222, 0.144),
					NumberSequenceKeypoint.new(0.4, 0.267, 0.144),
					NumberSequenceKeypoint.new(0.5, 0.306, 0.144),
					NumberSequenceKeypoint.new(0.6, 0.338, 0.144),
					NumberSequenceKeypoint.new(0.7, 0.366, 0.144),
					NumberSequenceKeypoint.new(0.8, 0.388, 0.144),
					NumberSequenceKeypoint.new(0.9, 0.403, 0.144),
					NumberSequenceKeypoint.new(1, 0.41, 0.144),
					NumberSequenceKeypoint.new(1, 0.41, 0.144)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://114521533757548",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.602, 0.00625),
					NumberSequenceKeypoint.new(1, 1)
				})
			}),
			Create("ParticleEmitter", {
				Name = "TinySprklesColor2",
				Acceleration = Vector3.new(0, -1.69, 0),
				Brightness = 3,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 8)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 255, 8))
				}),
				Drag = 9,
				Lifetime = NumberRange.new(0.4, 1),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				RotSpeed = NumberRange.new(-222, 222),
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.0281, 0.0141),
					NumberSequenceKeypoint.new(0.599, 0.00333, 0.00333),
					NumberSequenceKeypoint.new(0.699, 0.015, 0.0025),
					NumberSequenceKeypoint.new(0.798, 0.00333, 0.00168),
					NumberSequenceKeypoint.new(0.901, 0.0183, 0.00917),
					NumberSequenceKeypoint.new(1, 0)
				}),
				Speed = NumberRange.new(1.55, 3.1),
				SpreadAngle = Vector2.new(-360, 360),
				Texture = "rbxassetid://14959880383"
			}),
			Create("ParticleEmitter", {
				Name = "TinySprklesColor1",
				Acceleration = Vector3.new(0, -1.69, 0),
				Brightness = 3,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
				}),
				Drag = 9,
				Lifetime = NumberRange.new(0.4, 1),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				RotSpeed = NumberRange.new(-222, 222),
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.0281, 0.0141),
					NumberSequenceKeypoint.new(0.599, 0.00333, 0.00333),
					NumberSequenceKeypoint.new(0.699, 0.015, 0.0025),
					NumberSequenceKeypoint.new(0.798, 0.00333, 0.00168),
					NumberSequenceKeypoint.new(0.901, 0.0183, 0.00917),
					NumberSequenceKeypoint.new(1, 0)
				}),
				Speed = NumberRange.new(1.55, 3.1),
				SpreadAngle = Vector2.new(-360, 360),
				Texture = "rbxassetid://14959880383"
			}),
			Create("ParticleEmitter", {
				Name = "SoftGlow",
				Brightness = 3,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(60, 255, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 255, 0))
				}),
				Lifetime = NumberRange.new(0.4),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				RotSpeed = NumberRange.new(-100, 100),
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.113),
					NumberSequenceKeypoint.new(0.1, 0.252),
					NumberSequenceKeypoint.new(0.2, 0.319),
					NumberSequenceKeypoint.new(0.3, 0.368),
					NumberSequenceKeypoint.new(0.4, 0.407),
					NumberSequenceKeypoint.new(0.5, 0.438),
					NumberSequenceKeypoint.new(0.6, 0.463),
					NumberSequenceKeypoint.new(0.7, 0.482),
					NumberSequenceKeypoint.new(0.8, 0.496),
					NumberSequenceKeypoint.new(0.9, 0.504),
					NumberSequenceKeypoint.new(1, 0.507),
					NumberSequenceKeypoint.new(1, 0.507)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://127718272670560",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.499, 0.387),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = 0.5
			}),
			Create("ParticleEmitter", {
				Name = "ImageBase",
				FlipbookFramerate = NumberRange.new(0),
				FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
				FlipbookStartRandom = true,
				Lifetime = NumberRange.new(2),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				RotSpeed = NumberRange.new(-5, 5),
				Rotation = NumberRange.new(-22, 22),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.075, 0.328),
					NumberSequenceKeypoint.new(1, 0.328)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://112081097455216",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.602, 0.00625),
					NumberSequenceKeypoint.new(1, 1)
				})
			})
		}
	}),
	Create("Attachment", {
		Name = "Firework5",
		CFrame = CFrame.new(1.5333252, 0.564880848, 0.543212891),
		[Children] = {
			Create("ParticleEmitter", {
				Name = "FireworkColor1",
				Brightness = 2,
				Lifetime = NumberRange.new(0.6, 0.98),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0, 0.18),
					NumberSequenceKeypoint.new(0.1, 0.126, 0.18),
					NumberSequenceKeypoint.new(0.2, 0.211, 0.18),
					NumberSequenceKeypoint.new(0.3, 0.278, 0.18),
					NumberSequenceKeypoint.new(0.4, 0.334, 0.18),
					NumberSequenceKeypoint.new(0.5, 0.382, 0.18),
					NumberSequenceKeypoint.new(0.6, 0.423, 0.18),
					NumberSequenceKeypoint.new(0.7, 0.457, 0.18),
					NumberSequenceKeypoint.new(0.8, 0.485, 0.18),
					NumberSequenceKeypoint.new(0.9, 0.504, 0.18),
					NumberSequenceKeypoint.new(1, 0.512, 0.18),
					NumberSequenceKeypoint.new(1, 0.512, 0.18)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://114521533757548",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.602, 0.00625),
					NumberSequenceKeypoint.new(1, 1)
				})
			}),
			Create("ParticleEmitter", {
				Name = "TinySprklesColor2",
				Acceleration = Vector3.new(0, -2.11, 0),
				Brightness = 3,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 8)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 255, 8))
				}),
				Drag = 9,
				Lifetime = NumberRange.new(0.4, 1),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				RotSpeed = NumberRange.new(-222, 222),
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.0352, 0.0176),
					NumberSequenceKeypoint.new(0.599, 0.00416, 0.00416),
					NumberSequenceKeypoint.new(0.699, 0.0187, 0.00313),
					NumberSequenceKeypoint.new(0.798, 0.00416, 0.0021),
					NumberSequenceKeypoint.new(0.901, 0.0229, 0.0115),
					NumberSequenceKeypoint.new(1, 0)
				}),
				Speed = NumberRange.new(1.94, 3.87),
				SpreadAngle = Vector2.new(-360, 360),
				Texture = "rbxassetid://14959880383"
			}),
			Create("ParticleEmitter", {
				Name = "TinySprklesColor1",
				Acceleration = Vector3.new(0, -2.11, 0),
				Brightness = 3,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
				}),
				Drag = 9,
				Lifetime = NumberRange.new(0.4, 1),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				RotSpeed = NumberRange.new(-222, 222),
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.0352, 0.0176),
					NumberSequenceKeypoint.new(0.599, 0.00416, 0.00416),
					NumberSequenceKeypoint.new(0.699, 0.0187, 0.00313),
					NumberSequenceKeypoint.new(0.798, 0.00416, 0.0021),
					NumberSequenceKeypoint.new(0.901, 0.0229, 0.0115),
					NumberSequenceKeypoint.new(1, 0)
				}),
				Speed = NumberRange.new(1.94, 3.87),
				SpreadAngle = Vector2.new(-360, 360),
				Texture = "rbxassetid://14959880383"
			}),
			Create("ParticleEmitter", {
				Name = "SoftGlow",
				Brightness = 3,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(60, 255, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 255, 0))
				}),
				Lifetime = NumberRange.new(0.4),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				RotSpeed = NumberRange.new(-100, 100),
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.141),
					NumberSequenceKeypoint.new(0.1, 0.315),
					NumberSequenceKeypoint.new(0.2, 0.399),
					NumberSequenceKeypoint.new(0.3, 0.46),
					NumberSequenceKeypoint.new(0.4, 0.509),
					NumberSequenceKeypoint.new(0.5, 0.548),
					NumberSequenceKeypoint.new(0.6, 0.579),
					NumberSequenceKeypoint.new(0.7, 0.603),
					NumberSequenceKeypoint.new(0.8, 0.619),
					NumberSequenceKeypoint.new(0.9, 0.63),
					NumberSequenceKeypoint.new(1, 0.633),
					NumberSequenceKeypoint.new(1, 0.633)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://127718272670560",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.499, 0.387),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = 0.5
			}),
			Create("ParticleEmitter", {
				Name = "ImageBase",
				FlipbookFramerate = NumberRange.new(0),
				FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
				FlipbookStartRandom = true,
				Lifetime = NumberRange.new(2),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				RotSpeed = NumberRange.new(-5, 5),
				Rotation = NumberRange.new(-22, 22),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.075, 0.41),
					NumberSequenceKeypoint.new(1, 0.41)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://112081097455216",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.602, 0.00625),
					NumberSequenceKeypoint.new(1, 1)
				})
			})
		}
	}),
	Create("Attachment", {
		Name = "Firework7",
		CFrame = CFrame.new(-0.917602539, -0.00480175018, -1.03649902),
		[Children] = {
			Create("ParticleEmitter", {
				Name = "FireworkColor1",
				Brightness = 2,
				Lifetime = NumberRange.new(0.6, 0.98),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0, 0.248),
					NumberSequenceKeypoint.new(0.1, 0.174, 0.248),
					NumberSequenceKeypoint.new(0.2, 0.29, 0.248),
					NumberSequenceKeypoint.new(0.3, 0.382, 0.248),
					NumberSequenceKeypoint.new(0.4, 0.459, 0.248),
					NumberSequenceKeypoint.new(0.5, 0.525, 0.248),
					NumberSequenceKeypoint.new(0.6, 0.582, 0.248),
					NumberSequenceKeypoint.new(0.7, 0.629, 0.248),
					NumberSequenceKeypoint.new(0.8, 0.667, 0.248),
					NumberSequenceKeypoint.new(0.9, 0.693, 0.248),
					NumberSequenceKeypoint.new(1, 0.704, 0.248),
					NumberSequenceKeypoint.new(1, 0.704, 0.248)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://114521533757548",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.602, 0.00625),
					NumberSequenceKeypoint.new(1, 1)
				})
			}),
			Create("ParticleEmitter", {
				Name = "TinySprklesColor2",
				Acceleration = Vector3.new(0, -2.9, 0),
				Brightness = 3,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 8)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 255, 8))
				}),
				Drag = 9,
				Lifetime = NumberRange.new(0.4, 1),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				RotSpeed = NumberRange.new(-222, 222),
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.0484, 0.0242),
					NumberSequenceKeypoint.new(0.599, 0.00573, 0.00573),
					NumberSequenceKeypoint.new(0.699, 0.0258, 0.0043),
					NumberSequenceKeypoint.new(0.798, 0.00573, 0.00288),
					NumberSequenceKeypoint.new(0.901, 0.0315, 0.0158),
					NumberSequenceKeypoint.new(1, 0)
				}),
				Speed = NumberRange.new(2.66, 5.32),
				SpreadAngle = Vector2.new(-360, 360),
				Texture = "rbxassetid://14959880383"
			}),
			Create("ParticleEmitter", {
				Name = "TinySprklesColor1",
				Acceleration = Vector3.new(0, -2.9, 0),
				Brightness = 3,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
				}),
				Drag = 9,
				Lifetime = NumberRange.new(0.4, 1),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				RotSpeed = NumberRange.new(-222, 222),
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.0484, 0.0242),
					NumberSequenceKeypoint.new(0.599, 0.00573, 0.00573),
					NumberSequenceKeypoint.new(0.699, 0.0258, 0.0043),
					NumberSequenceKeypoint.new(0.798, 0.00573, 0.00288),
					NumberSequenceKeypoint.new(0.901, 0.0315, 0.0158),
					NumberSequenceKeypoint.new(1, 0)
				}),
				Speed = NumberRange.new(2.66, 5.32),
				SpreadAngle = Vector2.new(-360, 360),
				Texture = "rbxassetid://14959880383"
			}),
			Create("ParticleEmitter", {
				Name = "SoftGlow",
				Brightness = 3,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(60, 255, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 255, 0))
				}),
				Lifetime = NumberRange.new(0.4),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				RotSpeed = NumberRange.new(-100, 100),
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.194),
					NumberSequenceKeypoint.new(0.1, 0.432),
					NumberSequenceKeypoint.new(0.2, 0.548),
					NumberSequenceKeypoint.new(0.3, 0.633),
					NumberSequenceKeypoint.new(0.4, 0.7),
					NumberSequenceKeypoint.new(0.5, 0.753),
					NumberSequenceKeypoint.new(0.6, 0.796),
					NumberSequenceKeypoint.new(0.7, 0.828),
					NumberSequenceKeypoint.new(0.8, 0.852),
					NumberSequenceKeypoint.new(0.9, 0.866),
					NumberSequenceKeypoint.new(1, 0.871),
					NumberSequenceKeypoint.new(1, 0.871)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://127718272670560",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.499, 0.387),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = 0.5
			}),
			Create("ParticleEmitter", {
				Name = "ImageBase",
				FlipbookFramerate = NumberRange.new(0),
				FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
				FlipbookStartRandom = true,
				Lifetime = NumberRange.new(2),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 0,
				RotSpeed = NumberRange.new(-5, 5),
				Rotation = NumberRange.new(-22, 22),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.075, 0.563),
					NumberSequenceKeypoint.new(1, 0.563)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://112081097455216",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.602, 0.00625),
					NumberSequenceKeypoint.new(1, 1)
				})
			})
		}
	})
}