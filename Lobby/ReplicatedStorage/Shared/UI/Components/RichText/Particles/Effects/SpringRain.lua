local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return {
	Create("Attachment", {
		Name = "Attachment",
		CFrame = CFrame.new(1.22308, 0.38491, 0.304382, 1, 0, 0, 0, 1, 0, 0, 0, 1),
		[Children] = {
			Create("ParticleEmitter", {
				Name = "Sun",
				Brightness = 22,
				Lifetime = NumberRange.new(2),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 1,
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.413764),
					NumberSequenceKeypoint.new(1, 0.413764)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://17027508562",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.498313, 0.04375),
					NumberSequenceKeypoint.new(1, 1)
				})
			}),
			Create("ParticleEmitter", {
				Name = "SunRays",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 140, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 140, 0))
				}),
				Lifetime = NumberRange.new(2),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 2,
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.413764),
					NumberSequenceKeypoint.new(0.1, 0.47153),
					NumberSequenceKeypoint.new(0.2, 0.515301),
					NumberSequenceKeypoint.new(0.3, 0.547873),
					NumberSequenceKeypoint.new(0.4, 0.571797),
					NumberSequenceKeypoint.new(0.5, 0.58914),
					NumberSequenceKeypoint.new(0.6, 0.601487),
					NumberSequenceKeypoint.new(0.7, 0.610028),
					NumberSequenceKeypoint.new(0.8, 0.615652),
					NumberSequenceKeypoint.new(0.9, 0.619024),
					NumberSequenceKeypoint.new(1, 0.620646),
					NumberSequenceKeypoint.new(1, 0.620646)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://17027523903",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.498313, 0.04375),
					NumberSequenceKeypoint.new(1, 1)
				})
			}),
			Create("ParticleEmitter", {
				Name = "SunRays",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 140, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 140, 0))
				}),
				Lifetime = NumberRange.new(2),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 3,
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.620646),
					NumberSequenceKeypoint.new(0.1, 0.736179),
					NumberSequenceKeypoint.new(0.2, 0.82372),
					NumberSequenceKeypoint.new(0.3, 0.888865),
					NumberSequenceKeypoint.new(0.4, 0.936713),
					NumberSequenceKeypoint.new(0.5, 0.971397),
					NumberSequenceKeypoint.new(0.6, 0.996091),
					NumberSequenceKeypoint.new(0.7, 1.01317),
					NumberSequenceKeypoint.new(0.8, 1.02442),
					NumberSequenceKeypoint.new(0.9, 1.03117),
					NumberSequenceKeypoint.new(1, 1.03441),
					NumberSequenceKeypoint.new(1, 1.03441)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://16791538193",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.485939, 0.39375),
					NumberSequenceKeypoint.new(1, 1)
				})
			}),
			Create("ParticleEmitter", {
				Name = "SunFlare",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 140, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 140, 0))
				}),
				Lifetime = NumberRange.new(2),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 2,
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1.28358),
					NumberSequenceKeypoint.new(1, 1.28358)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://17027560228",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.497188, 0.8625),
					NumberSequenceKeypoint.new(1, 1)
				})
			}),
			Create("ParticleEmitter", {
				Name = "SunFlare",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 140, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 140, 0))
				}),
				Lifetime = NumberRange.new(2),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 2,
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1.25274),
					NumberSequenceKeypoint.new(1, 1.25274)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://17027547873",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.497188, 0.8625),
					NumberSequenceKeypoint.new(1, 1)
				})
			})
		}
	}),
	Create("ParticleEmitter", {
		Name = "BackgroundSmoke",
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(121, 124, 176)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(121, 124, 176))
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
			NumberSequenceKeypoint.new(0, 0.518021, 0.172674),
			NumberSequenceKeypoint.new(0.1, 0.675509, 0.172674),
			NumberSequenceKeypoint.new(0.2, 0.785575, 0.172674),
			NumberSequenceKeypoint.new(0.3, 0.872091, 0.172674),
			NumberSequenceKeypoint.new(0.4, 0.942113, 0.172674),
			NumberSequenceKeypoint.new(0.5, 0.998838, 0.172674),
			NumberSequenceKeypoint.new(0.6, 1.04397, 0.172674),
			NumberSequenceKeypoint.new(0.7, 1.07847, 0.172674),
			NumberSequenceKeypoint.new(0.8, 1.10289, 0.172674),
			NumberSequenceKeypoint.new(0.9, 1.1175, 0.172674),
			NumberSequenceKeypoint.new(1, 1.12238, 0.172674),
			NumberSequenceKeypoint.new(1, 1.12238, 0.172674)
		}),
		Speed = NumberRange.new(0.0431684, 0.215842),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://11881355186",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.497028, 0.46875, 0.1125),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -3
	}),
	Create("ParticleEmitter", {
		Name = "ErodeSmoke",
		Acceleration = Vector3.new(0, -0.117440306, 0),
		Brightness = 1.9,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(160, 188, 241)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(160, 188, 241))
		}),
		Drag = 3,
		EmissionDirection = Enum.NormalId.Bottom,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		Lifetime = NumberRange.new(4, 5),
		LightEmission = 0.1,
		LockedToPart = true,
		Rate = 22,
		RotSpeed = NumberRange.new(-33, 33),
		Rotation = NumberRange.new(-360, 360),
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.587202, 0.293601),
			NumberSequenceKeypoint.new(0.1, 0.805605, 0.293601),
			NumberSequenceKeypoint.new(0.2, 0.896944, 0.293601),
			NumberSequenceKeypoint.new(0.3, 0.964741, 0.293601),
			NumberSequenceKeypoint.new(0.4, 1.0192, 0.293601),
			NumberSequenceKeypoint.new(0.5, 1.06409, 0.293601),
			NumberSequenceKeypoint.new(0.6, 1.10111, 0.293601),
			NumberSequenceKeypoint.new(0.7, 1.13099, 0.293601),
			NumberSequenceKeypoint.new(0.8, 1.15375, 0.293601),
			NumberSequenceKeypoint.new(0.9, 1.16876, 0.293601),
			NumberSequenceKeypoint.new(1, 1.1744, 0.293601)
		}),
		Speed = NumberRange.new(-0.737545, 0.737545),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://100955035693286",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.022362, 1),
			NumberSequenceKeypoint.new(0.197065, 0),
			NumberSequenceKeypoint.new(1, 0)
		}),
		ZOffset = -0.5
	}),
	Create("ParticleEmitter", {
		Name = "Rain",
		Brightness = 12,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(162, 210, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(162, 210, 255))
		}),
		Lifetime = NumberRange.new(0.5),
		LockedToPart = true,
		Orientation = Enum.ParticleOrientation.VelocityParallel,
		Rate = 33,
		Rotation = NumberRange.new(90),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.198, 0.19821, 0.079284),
			NumberSequenceKeypoint.new(1, 0.19821, 0.079284)
		}),
		Speed = NumberRange.new(-17.4425, -5.54988),
		Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 4), NumberSequenceKeypoint.new(1, 4) }),
		Texture = "rbxassetid://14459029571",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.1, 0.296542),
			NumberSequenceKeypoint.new(0.2, 0.476953),
			NumberSequenceKeypoint.new(0.3, 0.611331),
			NumberSequenceKeypoint.new(0.4, 0.717268),
			NumberSequenceKeypoint.new(0.5, 0.802282),
			NumberSequenceKeypoint.new(0.6, 0.870233),
			NumberSequenceKeypoint.new(0.7, 0.923229),
			NumberSequenceKeypoint.new(0.8, 0.962361),
			NumberSequenceKeypoint.new(0.9, 0.988016),
			NumberSequenceKeypoint.new(1, 1)
		})
	}),
	Create("ParticleEmitter", {
		Name = "Rain_Front",
		Brightness = 3,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(162, 210, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(162, 210, 255))
		}),
		Lifetime = NumberRange.new(0.5),
		LockedToPart = true,
		Orientation = Enum.ParticleOrientation.VelocityParallel,
		Rate = 33,
		Rotation = NumberRange.new(90),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.1, 0.648147, 0.324074),
			NumberSequenceKeypoint.new(1, 0.202546, 0.0810184)
		}),
		Speed = NumberRange.new(-12.1528, -8.10184),
		Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 1) }),
		Texture = "rbxassetid://14470618505",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.7),
			NumberSequenceKeypoint.new(0.499, 0.7),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = 1
	})
}