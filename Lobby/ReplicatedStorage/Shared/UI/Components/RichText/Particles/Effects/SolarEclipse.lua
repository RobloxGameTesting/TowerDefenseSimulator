local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

return {
	Create("Attachment", {
		Name = "Attachment",
		[Create.Children] = {
			Create("ParticleEmitter", {
				Name = "Core",
				Brightness = 0,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 162, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 162, 0))
				}),
				Lifetime = NumberRange.new(2),
				LockedToPart = true,
				Rate = 2,
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 0.55) }),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://17033171277",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.501, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = -1
			}),
			Create("ParticleEmitter", {
				Name = "Glow",
				Brightness = 2,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 115)),
					ColorSequenceKeypoint.new(0.265, Color3.fromRGB(255, 34, 78)),
					ColorSequenceKeypoint.new(0.529, Color3.fromRGB(255, 94, 13)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 106, 0))
				}),
				Lifetime = NumberRange.new(2),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 2,
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 2),
					NumberSequenceKeypoint.new(0.1, 1.99),
					NumberSequenceKeypoint.new(0.2, 1.97),
					NumberSequenceKeypoint.new(0.3, 1.93),
					NumberSequenceKeypoint.new(0.4, 1.89),
					NumberSequenceKeypoint.new(0.5, 1.83),
					NumberSequenceKeypoint.new(0.6, 1.75),
					NumberSequenceKeypoint.new(0.7, 1.66),
					NumberSequenceKeypoint.new(0.8, 1.55),
					NumberSequenceKeypoint.new(0.9, 1.4),
					NumberSequenceKeypoint.new(1, 1),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://129509420312780",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.496, 0.475),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = -1.1
			}),
			Create("ParticleEmitter", {
				Name = "Star",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 162, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 162, 0))
				}),
				Lifetime = NumberRange.new(2),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 2,
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 3), NumberSequenceKeypoint.new(1, 3) }),
				Speed = NumberRange.new(0),
				Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, -1), NumberSequenceKeypoint.new(1, -1) }),
				Texture = "rbxassetid://16797040962",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.501, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = -1.15
			}),
			Create("ParticleEmitter", {
				Name = "Border",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 162, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 162, 0))
				}),
				Lifetime = NumberRange.new(2),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 2,
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.66), NumberSequenceKeypoint.new(1, 0.66) }),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://17033171277",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.501, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = -1.1
			})
		}
	}),
	Create("ParticleEmitter", {
		Name = "BackgroundSmoke",
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(9, 3, 29)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(9, 3, 29))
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
		Name = "BlueDots",
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 213, 0)),
			ColorSequenceKeypoint.new(0.478, Color3.fromRGB(255, 0, 98)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(247, 0, 255))
		}),
		Drag = 6,
		Lifetime = NumberRange.new(3, 5),
		LightEmission = 1,
		LightInfluence = 1,
		LockedToPart = true,
		Rate = 4,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.344, 0.0473, 0.0248),
			NumberSequenceKeypoint.new(0.352, 0.207, 0.0728),
			NumberSequenceKeypoint.new(0.362, 0.0592, 0.0261),
			NumberSequenceKeypoint.new(0.5, 0.072, 0.036),
			NumberSequenceKeypoint.new(0.8, 0.0355, 0.0144),
			NumberSequenceKeypoint.new(0.825, 0.0947, 0.0481),
			NumberSequenceKeypoint.new(0.853, 0.0178, 0.0106),
			NumberSequenceKeypoint.new(0.899, 0.0178, 0.00727),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(-1.5, 1.5),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://11104003043",
		ZOffset = -0.6
	}),
	Create("ParticleEmitter", {
		Name = "ShootingStar",
		Acceleration = Vector3.new(0, -0.746, 0),
		Brightness = 12,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(239, 160, 255)),
			ColorSequenceKeypoint.new(0.242, Color3.fromRGB(228, 0, 237)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 4, 25))
		}),
		Drag = 8,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(0.3, 0.5),
		LightEmission = 1,
		Orientation = Enum.ParticleOrientation.VelocityParallel,
		Rate = 2,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.249, 0.124),
			NumberSequenceKeypoint.new(0.1, 0.184, 0.124),
			NumberSequenceKeypoint.new(0.2, 0.139, 0.124),
			NumberSequenceKeypoint.new(0.3, 0.103, 0.103),
			NumberSequenceKeypoint.new(0.4, 0.0742, 0.0742),
			NumberSequenceKeypoint.new(0.5, 0.0508, 0.0508),
			NumberSequenceKeypoint.new(0.6, 0.0323, 0.0323),
			NumberSequenceKeypoint.new(0.7, 0.0181, 0.0181),
			NumberSequenceKeypoint.new(0.8, 0.00802, 0.00802),
			NumberSequenceKeypoint.new(0.9, 0.00201, 0.00201),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(3, 5),
		SpreadAngle = Vector2.new(-360, 360),
		Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, -1), NumberSequenceKeypoint.new(1, -1) }),
		Texture = "rbxassetid://17656701266"
	}),
	Create("ParticleEmitter", {
		Name = "StarCluster",
		Brightness = 4,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 204, 0)),
			ColorSequenceKeypoint.new(0.439, Color3.fromRGB(255, 0, 0)),
			ColorSequenceKeypoint.new(0.557, Color3.fromRGB(255, 6, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 144))
		}),
		Drag = -0.001,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(4, 7),
		LockedToPart = true,
		Rate = 6,
		RotSpeed = NumberRange.new(-5, 5),
		Rotation = NumberRange.new(-360, 360),
		Shape = Enum.ParticleEmitterShape.Sphere,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.684, 0.249),
			NumberSequenceKeypoint.new(0.1, 0.732, 0.249),
			NumberSequenceKeypoint.new(0.2, 0.767, 0.249),
			NumberSequenceKeypoint.new(0.3, 0.793, 0.249),
			NumberSequenceKeypoint.new(0.4, 0.814, 0.249),
			NumberSequenceKeypoint.new(0.5, 0.831, 0.249),
			NumberSequenceKeypoint.new(0.6, 0.844, 0.249),
			NumberSequenceKeypoint.new(0.7, 0.854, 0.249),
			NumberSequenceKeypoint.new(0.8, 0.862, 0.249),
			NumberSequenceKeypoint.new(0.9, 0.867, 0.249),
			NumberSequenceKeypoint.new(1, 0.87, 0.249),
			NumberSequenceKeypoint.new(1, 0.87, 0.249)
		}),
		Speed = NumberRange.new(0.022, 0.15),
		SpreadAngle = Vector2.new(5, 5),
		Texture = "rbxassetid://17696603161",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.104, 0.663, 0.0215),
			NumberSequenceKeypoint.new(0.272, 0.387, 0.0563),
			NumberSequenceKeypoint.new(0.499, 0.262, 0.113),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -1.11
	}),
	Create("ParticleEmitter", {
		Name = "Stars",
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 120, 23)),
			ColorSequenceKeypoint.new(0.501, Color3.fromRGB(32, 166, 255)),
			ColorSequenceKeypoint.new(0.507, Color3.fromRGB(255, 120, 23)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 120, 23))
		}),
		Drag = 6,
		Lifetime = NumberRange.new(2, 3),
		LightEmission = 1,
		LightInfluence = 1,
		LockedToPart = true,
		Rate = 4,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.3, 0),
			NumberSequenceKeypoint.new(0.4, 0.249, 0.124),
			NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(0.7, 0),
			NumberSequenceKeypoint.new(0.8, 0.124, 0.0746),
			NumberSequenceKeypoint.new(0.9, 0),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(1.49, 3.98),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://10736911266"
	})
}