local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return {
	Create("Attachment", {
		Name = "1",
		CFrame = CFrame.new(1.68255615, 1.92811584, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
		[Children] = { Create("Beam", {
				Name = "Sand",
				Brightness = 1.6,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 241, 212)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 241, 212))
				}),
				FaceCamera = true,
				Segments = 25,
				Texture = "rbxassetid://71525256650623",
				TextureSpeed = 0,
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0) }),
				Width0 = 3.5,
				Width1 = 3.5,
				ZOffset = 0.12
			}) }
	}),
	Create("Attachment", {
		Name = "2",
		CFrame = CFrame.new(-1.79156494, 1.92811584, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
	}),
	Create("Attachment", {
		Name = "3",
		Axis = Vector3.new(1, -0.0127, 0),
		CFrame = CFrame.new(
			1.20385742,
			1.38435888,
			0,
			0.999919534,
			0.012685935,
			-0,
			-0.012685935,
			0.999919534,
			0,
			0,
			0,
			1
		),
		SecondaryAxis = Vector3.new(0.0127, 1, 0),
		[Children] = { Create("Beam", {
				Name = "Castle",
				Brightness = 1.5,
				FaceCamera = true,
				Segments = 25,
				Texture = "rbxassetid://104873849093388",
				TextureSpeed = 0,
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0) }),
				Width0 = 2,
				Width1 = 2,
				ZOffset = -1
			}) }
	}),
	Create("Attachment", {
		Name = "4",
		Axis = Vector3.new(1, -0.0127, 0),
		CFrame = CFrame.new(
			-0.969543457,
			1.3567853,
			0,
			0.999919534,
			0.012685935,
			-0,
			-0.012685935,
			0.999919534,
			0,
			0,
			0,
			1
		),
		SecondaryAxis = Vector3.new(0.0127, 1, 0)
	}),
	Create("ParticleEmitter", {
		Name = "StarCluster",
		Acceleration = Vector3.new(0, -0.116, 0),
		Brightness = 8,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 229, 124)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 229, 124))
		}),
		Drag = 3,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(1, 2),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 12,
		RotSpeed = NumberRange.new(-5, 5),
		Rotation = NumberRange.new(-360, 360),
		Shape = Enum.ParticleEmitterShape.Sphere,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.347, 0.116),
			NumberSequenceKeypoint.new(0.1, 0.36, 0.116),
			NumberSequenceKeypoint.new(0.2, 0.373, 0.116),
			NumberSequenceKeypoint.new(0.3, 0.387, 0.116),
			NumberSequenceKeypoint.new(0.4, 0.4, 0.116),
			NumberSequenceKeypoint.new(0.5, 0.415, 0.116),
			NumberSequenceKeypoint.new(0.6, 0.43, 0.116),
			NumberSequenceKeypoint.new(0.7, 0.448, 0.116),
			NumberSequenceKeypoint.new(0.8, 0.467, 0.116),
			NumberSequenceKeypoint.new(0.9, 0.491, 0.116),
			NumberSequenceKeypoint.new(1, 0.52, 0.116),
			NumberSequenceKeypoint.new(1, 0.52, 0.116)
		}),
		Speed = NumberRange.new(0.0578, 0.289),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://17696603161",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.497, 0.469, 0.113),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -0.05
	}),
	Create("ParticleEmitter", {
		Name = "Spark",
		Brightness = 2.5,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(249, 158, 130)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(249, 158, 130))
		}),
		Drag = 4,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(2, 3),
		LockedToPart = true,
		Rate = 2,
		RotSpeed = NumberRange.new(-33, 33),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.499, 0.281, 0.0669),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(0),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://138328151143120",
		ZOffset = 2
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
			NumberSequenceKeypoint.new(0.346, 0.107, 0.0197),
			NumberSequenceKeypoint.new(0.5, 0.0355),
			NumberSequenceKeypoint.new(0.647, 0.0986, 0.0197),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(0),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://16845939768",
		ZOffset = 2
	})
}