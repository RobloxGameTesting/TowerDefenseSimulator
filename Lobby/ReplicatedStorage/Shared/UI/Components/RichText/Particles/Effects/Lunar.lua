local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return {
	Create("ParticleEmitter", {
		Name = "DarkBits",
		Acceleration = Vector3.new(0, -2, 1),
		Brightness = 2,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(58, 58, 58))
		}),
		Drag = 6,
		EmissionDirection = Enum.NormalId.Front,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(1, 2),
		LockedToPart = true,
		Rate = 12,
		RotSpeed = NumberRange.new(-222, 222),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.1, 0.336),
			NumberSequenceKeypoint.new(0.2, 0.256),
			NumberSequenceKeypoint.new(0.3, 0.193),
			NumberSequenceKeypoint.new(0.4, 0.14),
			NumberSequenceKeypoint.new(0.5, 0.0973),
			NumberSequenceKeypoint.new(0.6, 0.0625),
			NumberSequenceKeypoint.new(0.7, 0.0354),
			NumberSequenceKeypoint.new(0.8, 0.0159),
			NumberSequenceKeypoint.new(0.9, 0.00403),
			NumberSequenceKeypoint.new(1, 0),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(-5, 5),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://88026868689452",
		ZOffset = -0.15
	}),
	Create("ParticleEmitter", {
		Name = "Bobux",
		Acceleration = Vector3.new(0, -12.7, 0),
		Brightness = 3,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 157, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 157, 0))
		}),
		Drag = 5,
		FlipbookFramerate = NumberRange.new(88),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid8x8,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(0.5, 1.4),
		LightEmission = 0.1,
		LockedToPart = true,
		Rate = 9,
		RotSpeed = NumberRange.new(-222, 222),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.187, 0.0934),
			NumberSequenceKeypoint.new(0.1, 0.182, 0.0934),
			NumberSequenceKeypoint.new(0.2, 0.167, 0.0934),
			NumberSequenceKeypoint.new(0.3, 0.144, 0.0934),
			NumberSequenceKeypoint.new(0.4, 0.116, 0.0934),
			NumberSequenceKeypoint.new(0.5, 0.0855, 0.0855),
			NumberSequenceKeypoint.new(0.6, 0.0569, 0.0569),
			NumberSequenceKeypoint.new(0.7, 0.0326, 0.0326),
			NumberSequenceKeypoint.new(0.8, 0.0146, 0.0146),
			NumberSequenceKeypoint.new(0.9, 0.00362, 0.00362),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(0, 4.53),
		SpreadAngle = Vector2.new(44, 44),
		Texture = "rbxassetid://90118611513324",
		ZOffset = -0.13
	}),
	Create("ParticleEmitter", {
		Name = "Spark",
		Brightness = 4,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(249, 116, 0)),
			ColorSequenceKeypoint.new(0.484, Color3.fromRGB(249, 218, 63)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(249, 116, 0))
		}),
		Drag = 4,
		Lifetime = NumberRange.new(0.6, 1.2),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 8,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.346, 0.203, 0.0375),
			NumberSequenceKeypoint.new(0.5, 0.0676),
			NumberSequenceKeypoint.new(0.647, 0.188, 0.0375),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(0),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://96080136077173",
		ZOffset = 2
	}),
	Create("Attachment", {
		Name = "1",
		CFrame = CFrame.new(-2, 0, 0),
		[Children] = {
			Create("Beam", {
				Name = "Detail",
				Brightness = 4,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 189, 76)),
					ColorSequenceKeypoint.new(0.464, Color3.fromRGB(255, 200, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 189, 76))
				}),
				FaceCamera = true,
				LightEmission = 1,
				Texture = "rbxassetid://100112521729057",
				TextureSpeed = 0.15,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.103, 0),
					NumberSequenceKeypoint.new(0.898, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = -0.11
			}),
			Create("Beam", {
				Name = "SmokeBase",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(152, 0, 0)),
					ColorSequenceKeypoint.new(0.45, Color3.fromRGB(255, 0, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(152, 0, 0))
				}),
				FaceCamera = true,
				Texture = "rbxassetid://127081737176866",
				TextureSpeed = 0.15,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.103, 0),
					NumberSequenceKeypoint.new(0.898, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = -0.12
			})
		}
	}),
	Create("Attachment", { Name = "2", CFrame = CFrame.new(2, 0, 0) })
}