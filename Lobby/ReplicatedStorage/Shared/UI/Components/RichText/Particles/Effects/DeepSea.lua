local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return {
	Create("Attachment", {
		Name = "Ground",
		Axis = Vector3.new(-0.141, 0.866, 0.48),
		CFrame = CFrame.new(
			0.25982666,
			-6.13283443,
			0.510498047,
			-0.14119795,
			0.244205743,
			-0.959388733,
			0.865709543,
			0.500546753,
			0,
			0.480218947,
			-0.830551922,
			-0.282087415
		),
		SecondaryAxis = Vector3.new(0.244, 0.501, -0.831),
		[Children] = { Create("Beam", {
				Name = "Beam",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 42, 104)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 42, 104))
				}),
				CurveSize0 = 4.05,
				CurveSize1 = -4.05,
				FaceCamera = true,
				LightEmission = 0.5,
				Texture = "rbxassetid://91160708831718",
				TextureLength = 0.44,
				TextureSpeed = 0.33,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.027, 1),
					NumberSequenceKeypoint.new(0.0988, 0.225),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Width0 = 6,
				Width1 = 9,
				ZOffset = -1
			}) }
	}),
	Create("Attachment", {
		Name = "Up",
		Axis = Vector3.new(-0.0824, -0.956, 0.28),
		CFrame = CFrame.new(
			-0.558166504,
			2.76721478,
			3.29272461,
			-0.0823638588,
			-0.269795299,
			-0.959388733,
			-0.956424475,
			0.291979939,
			-7.4505806e-9,
			0.28012228,
			0.91758281,
			-0.282087415
		),
		SecondaryAxis = Vector3.new(-0.27, 0.292, 0.918)
	}),
	Create("ParticleEmitter", {
		Name = "Dots",
		Acceleration = Vector3.new(0, -3, 0),
		Brightness = 4,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 13, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 234, 255))
		}),
		Drag = 3,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(2, 5),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 4,
		RotSpeed = NumberRange.new(-33, 33),
		Rotation = NumberRange.new(-360, 360),
		ShapePartial = 0.4,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.13, 0.491, 0.079),
			NumberSequenceKeypoint.new(0.3, 0.264, 0.11),
			NumberSequenceKeypoint.new(0.4, 0.906, 0.149),
			NumberSequenceKeypoint.new(0.5, 0.679, 0.189),
			NumberSequenceKeypoint.new(0.6, 0.151, 0.15),
			NumberSequenceKeypoint.new(0.698, 0.302, 0.113),
			NumberSequenceKeypoint.new(0.799, 0.83, 0.153),
			NumberSequenceKeypoint.new(0.895, 0.566, 0.195),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(2, 4),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://16815709936",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.497, 0.462, 0.137),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = 1
	}),
	Create("ParticleEmitter", {
		Name = "DarkCaustic",
		Brightness = 2,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(1, 83, 216)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
		}),
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		Lifetime = NumberRange.new(2),
		LightEmission = 0.2,
		LockedToPart = true,
		Rate = 6,
		Rotation = NumberRange.new(-360, 360),
		Shape = Enum.ParticleEmitterShape.Disc,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.391, 0.156),
			NumberSequenceKeypoint.new(0.1, 0.453, 0.156),
			NumberSequenceKeypoint.new(0.2, 0.495, 0.156),
			NumberSequenceKeypoint.new(0.3, 0.528, 0.156),
			NumberSequenceKeypoint.new(0.4, 0.554, 0.156),
			NumberSequenceKeypoint.new(0.5, 0.575, 0.156),
			NumberSequenceKeypoint.new(0.6, 0.592, 0.156),
			NumberSequenceKeypoint.new(0.7, 0.606, 0.156),
			NumberSequenceKeypoint.new(0.8, 0.616, 0.156),
			NumberSequenceKeypoint.new(0.9, 0.623, 0.156),
			NumberSequenceKeypoint.new(1, 0.625, 0.156),
			NumberSequenceKeypoint.new(1, 0.625, 0.156)
		}),
		Speed = NumberRange.new(0.00782),
		Texture = "rbxassetid://83776930144699",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.606, 0.00625),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = 2
	}),
	Create("ParticleEmitter", {
		Name = "CommonSparkle",
		Acceleration = Vector3.new(0, 1.02, 0),
		Brightness = 12,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(29, 183, 249)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(29, 183, 249))
		}),
		Drag = 4,
		Lifetime = NumberRange.new(0.3, 0.6),
		LightEmission = 1,
		Rate = 7,
		Shape = Enum.ParticleEmitterShape.Sphere,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.347, 0.49),
			NumberSequenceKeypoint.new(0.498, 0.24),
			NumberSequenceKeypoint.new(0.649, 0.563),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(0),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://10888718050",
		ZOffset = 2
	}),
	Create("ParticleEmitter", {
		Name = "BrightCaustic",
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(103, 152, 225)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(103, 152, 225))
		}),
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		Lifetime = NumberRange.new(2),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 6,
		Rotation = NumberRange.new(-360, 360),
		Shape = Enum.ParticleEmitterShape.Disc,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.399, 0.16),
			NumberSequenceKeypoint.new(0.1, 0.462, 0.16),
			NumberSequenceKeypoint.new(0.2, 0.505, 0.16),
			NumberSequenceKeypoint.new(0.3, 0.538, 0.16),
			NumberSequenceKeypoint.new(0.4, 0.565, 0.16),
			NumberSequenceKeypoint.new(0.5, 0.586, 0.16),
			NumberSequenceKeypoint.new(0.6, 0.604, 0.16),
			NumberSequenceKeypoint.new(0.7, 0.618, 0.16),
			NumberSequenceKeypoint.new(0.8, 0.629, 0.16),
			NumberSequenceKeypoint.new(0.9, 0.636, 0.16),
			NumberSequenceKeypoint.new(1, 0.638, 0.16),
			NumberSequenceKeypoint.new(1, 0.638, 0.16)
		}),
		Speed = NumberRange.new(0.00798),
		Texture = "rbxassetid://107912029248798",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.606, 0.00625),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = 2
	}),
	Create("Attachment", {
		Name = "Root",
		CFrame = CFrame.new(0, -2.82662606, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
		[Children] = {
			Create("ParticleEmitter", {
				Name = "Glow",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 26, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 26, 255))
				}),
				Lifetime = NumberRange.new(2),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 2,
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 3), NumberSequenceKeypoint.new(1, 3) }),
				Speed = NumberRange.new(0),
				Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 0.2) }),
				Texture = "rbxassetid://16788448905",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.498, 0.762),
					NumberSequenceKeypoint.new(1, 1)
				})
			}),
			Create("ParticleEmitter", {
				Name = "BGsmoke",
				Acceleration = Vector3.new(-3.19, 0.106, 0),
				Brightness = 4,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 40, 61)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 14, 61))
				}),
				Drag = 3,
				FlipbookFramerate = NumberRange.new(0),
				FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
				FlipbookStartRandom = true,
				Lifetime = NumberRange.new(2),
				LightEmission = 0.4,
				LockedToPart = true,
				Rate = 3,
				RotSpeed = NumberRange.new(-33, 33),
				Rotation = NumberRange.new(-360, 360),
				ShapePartial = 0.4,
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 2.13, 0.531),
					NumberSequenceKeypoint.new(0.1, 2.34, 0.531),
					NumberSequenceKeypoint.new(0.2, 2.54, 0.531),
					NumberSequenceKeypoint.new(0.3, 2.74, 0.531),
					NumberSequenceKeypoint.new(0.4, 2.95, 0.531),
					NumberSequenceKeypoint.new(0.5, 3.17, 0.531),
					NumberSequenceKeypoint.new(0.6, 3.41, 0.531),
					NumberSequenceKeypoint.new(0.7, 3.67, 0.531),
					NumberSequenceKeypoint.new(0.8, 3.98, 0.531),
					NumberSequenceKeypoint.new(0.9, 4.33, 0.531),
					NumberSequenceKeypoint.new(1, 4.78, 0.531),
					NumberSequenceKeypoint.new(1, 4.78, 0.531)
				}),
				Speed = NumberRange.new(0),
				SpreadAngle = Vector2.new(-360, 360),
				Texture = "rbxassetid://16815653373",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.494, 0.625, 0.0563),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = -2
			}),
			Create("ParticleEmitter", {
				Name = "Caustic1",
				Brightness = 12,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(119, 212, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 26, 255))
				}),
				Drag = 3,
				FlipbookFramerate = NumberRange.new(0),
				FlipbookStartRandom = true,
				Lifetime = NumberRange.new(3),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 1,
				RotSpeed = NumberRange.new(-5, 5),
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 2.04, 0.741),
					NumberSequenceKeypoint.new(0.1, 2.18, 0.741),
					NumberSequenceKeypoint.new(0.2, 2.29, 0.741),
					NumberSequenceKeypoint.new(0.3, 2.37, 0.741),
					NumberSequenceKeypoint.new(0.4, 2.43, 0.741),
					NumberSequenceKeypoint.new(0.5, 2.48, 0.741),
					NumberSequenceKeypoint.new(0.6, 2.52, 0.741),
					NumberSequenceKeypoint.new(0.7, 2.55, 0.741),
					NumberSequenceKeypoint.new(0.8, 2.57, 0.741),
					NumberSequenceKeypoint.new(0.9, 2.58, 0.741),
					NumberSequenceKeypoint.new(1, 2.59, 0.741),
					NumberSequenceKeypoint.new(1, 2.59, 0.741)
				}),
				Speed = NumberRange.new(0),
				SpreadAngle = Vector2.new(-360, 360),
				Texture = "rbxassetid://17899483450",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5, 0.121, 0.113),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = 2.5
			}),
			Create("ParticleEmitter", {
				Name = "Flipbook1",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(71, 184, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 55, 255))
				}),
				FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
				FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
				Lifetime = NumberRange.new(0.6, 0.9),
				LockedToPart = true,
				Rate = 4,
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1.72),
					NumberSequenceKeypoint.new(0.1, 2.03),
					NumberSequenceKeypoint.new(0.2, 2.22),
					NumberSequenceKeypoint.new(0.3, 2.36),
					NumberSequenceKeypoint.new(0.4, 2.49),
					NumberSequenceKeypoint.new(0.5, 2.59),
					NumberSequenceKeypoint.new(0.6, 2.67),
					NumberSequenceKeypoint.new(0.7, 2.74),
					NumberSequenceKeypoint.new(0.8, 2.8),
					NumberSequenceKeypoint.new(0.9, 2.84),
					NumberSequenceKeypoint.new(1, 2.86),
					NumberSequenceKeypoint.new(1, 2.86)
				}),
				Speed = NumberRange.new(0.000573),
				Texture = "rbxassetid://98849047735908",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.487, 0.3, 0.0562),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = -1
			}),
			Create("ParticleEmitter", {
				Name = "Flipbook2",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(47, 60, 89)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(47, 60, 89))
				}),
				FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
				FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
				Lifetime = NumberRange.new(0.8, 1.4),
				LockedToPart = true,
				Rate = 2.5,
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1.72),
					NumberSequenceKeypoint.new(0.1, 2.03),
					NumberSequenceKeypoint.new(0.2, 2.22),
					NumberSequenceKeypoint.new(0.3, 2.36),
					NumberSequenceKeypoint.new(0.4, 2.49),
					NumberSequenceKeypoint.new(0.5, 2.59),
					NumberSequenceKeypoint.new(0.6, 2.67),
					NumberSequenceKeypoint.new(0.7, 2.74),
					NumberSequenceKeypoint.new(0.8, 2.8),
					NumberSequenceKeypoint.new(0.9, 2.84),
					NumberSequenceKeypoint.new(1, 2.86),
					NumberSequenceKeypoint.new(1, 2.86)
				}),
				Speed = NumberRange.new(0.000573),
				Texture = "rbxassetid://95661623975015",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.487, 0.3, 0.0562),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = -1.2
			})
		}
	})
}