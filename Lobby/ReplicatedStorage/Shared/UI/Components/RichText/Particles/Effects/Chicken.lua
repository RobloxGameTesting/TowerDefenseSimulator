local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return {
	Create("Attachment", {
		Name = "1",
		Axis = Vector3.new(-1, 0, 0),
		CFrame = CFrame.new(-1.0993, 0.785806, 0, -1, 0, 0, 0, -1, 0, 0, 0, 1),
		SecondaryAxis = Vector3.new(0, -1, 0),
		WorldAxis = Vector3.new(-1, 0, 0),
		WorldSecondaryAxis = Vector3.new(0, -1, 0),
		[Children] = { Create("Beam", {
				Name = "Snow",
				Brightness = 2.1,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(192, 193, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(192, 193, 255))
				}),
				FaceCamera = true,
				LightEmission = 0.1,
				Segments = 25,
				Texture = "rbxassetid://85768366480039",
				TextureSpeed = 0,
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0) }),
				Width0 = 2,
				Width1 = 2,
				ZOffset = 0.12
			}) }
	}),
	Create("Attachment", {
		Name = "2",
		Axis = Vector3.new(-1, 0, 0),
		CFrame = CFrame.new(1.21136, 0.785806, 0, -1, 0, 0, 0, -1, 0, 0, 0, 1),
		SecondaryAxis = Vector3.new(0, -1, 0),
		WorldAxis = Vector3.new(-1, 0, 0),
		WorldSecondaryAxis = Vector3.new(0, -1, 0)
	}),
	Create("Beam", {
		Name = "Snow",
		Brightness = 2.1,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(192, 193, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(192, 193, 255))
		}),
		FaceCamera = true,
		LightEmission = 0.1,
		Segments = 25,
		Texture = "rbxassetid://85768366480039",
		TextureSpeed = 0,
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0) }),
		Width0 = 2,
		Width1 = 2,
		ZOffset = 0.12
	}),
	Create("ParticleEmitter", {
		Name = "BaseSmoke",
		Acceleration = Vector3.new(0, -0.6667986, 0),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(91, 79, 59)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(91, 79, 59))
		}),
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		Lifetime = NumberRange.new(2),
		LightEmission = 0.1,
		LockedToPart = true,
		Rate = 22,
		RotSpeed = NumberRange.new(-33, 33),
		Rotation = NumberRange.new(-360, 360),
		Shape = Enum.ParticleEmitterShape.Sphere,
		ShapePartial = 0.4,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.753445, 0.376722),
			NumberSequenceKeypoint.new(0.1, 0.784343, 0.376722),
			NumberSequenceKeypoint.new(0.2, 0.813482, 0.376722),
			NumberSequenceKeypoint.new(0.3, 0.842667, 0.376722),
			NumberSequenceKeypoint.new(0.4, 0.872828, 0.376722),
			NumberSequenceKeypoint.new(0.5, 0.904688, 0.376722),
			NumberSequenceKeypoint.new(0.6, 0.938997, 0.376722),
			NumberSequenceKeypoint.new(0.7, 0.976699, 0.376722),
			NumberSequenceKeypoint.new(0.8, 1.01917, 0.376722),
			NumberSequenceKeypoint.new(0.9, 1.06874, 0.376722),
			NumberSequenceKeypoint.new(1, 1.13017, 0.376722),
			NumberSequenceKeypoint.new(1, 1.13017, 0.376722)
		}),
		Speed = NumberRange.new(0),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://138210092362719",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.498514, 0.11875, 0.06875),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -0.4
	}),
	Create("ParticleEmitter", {
		Name = "Bubblews",
		Acceleration = Vector3.new(0, -1.19, 0),
		Brightness = 2,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 219, 175)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 219, 175))
		}),
		Drag = 6,
		FlipbookFramerate = NumberRange.new(12),
		FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(1.6, 2.4),
		LightEmission = 0.2,
		LockedToPart = true,
		Rate = 2,
		Shape = Enum.ParticleEmitterShape.Sphere,
		ShapePartial = 0.5,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.0464789, 0.329219),
			NumberSequenceKeypoint.new(1, 0.317266)
		}),
		Speed = NumberRange.new(0),
		SpreadAngle = Vector2.new(-360, 360),
		Squash = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.194514, -0.0867052, 0.034682),
			NumberSequenceKeypoint.new(0.352868, 0.0693641, 0.0284006),
			NumberSequenceKeypoint.new(0.435162, -0.0520229, 0.024557),
			NumberSequenceKeypoint.new(0.497506, -0.0782611, 0.0215286),
			NumberSequenceKeypoint.new(0.917706, -0.0867052, 0.0187944),
			NumberSequenceKeypoint.new(1, -0.225434)
		}),
		Texture = "rbxassetid://105480225802566",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.39972, 0),
			NumberSequenceKeypoint.new(0.699511, 0.109005),
			NumberSequenceKeypoint.new(0.798043, 0.236967),
			NumberSequenceKeypoint.new(0.860238, 0.364929),
			NumberSequenceKeypoint.new(0.901012, 0.50625),
			NumberSequenceKeypoint.new(0.958071, 0.758294),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = 1.2
	}),
	Create("ParticleEmitter", {
		Name = "ComicLinesORange",
		Brightness = 3,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
			ColorSequenceKeypoint.new(0.583045, Color3.fromRGB(255, 180, 180)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
		}),
		Drag = 9,
		EmissionDirection = Enum.NormalId.Front,
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		Lifetime = NumberRange.new(0.2, 0.6),
		Rate = 4,
		Rotation = NumberRange.new(-90, 90),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.335902, 0.167951),
			NumberSequenceKeypoint.new(0.1, 0.458159, 0.167951),
			NumberSequenceKeypoint.new(0.2, 0.517378, 0.167951),
			NumberSequenceKeypoint.new(0.3, 0.559391, 0.167951),
			NumberSequenceKeypoint.new(0.4, 0.591614, 0.167951),
			NumberSequenceKeypoint.new(0.5, 0.61695, 0.167951),
			NumberSequenceKeypoint.new(0.6, 0.636829, 0.167951),
			NumberSequenceKeypoint.new(0.7, 0.652012, 0.167951),
			NumberSequenceKeypoint.new(0.8, 0.662872, 0.167951),
			NumberSequenceKeypoint.new(0.9, 0.669516, 0.167951),
			NumberSequenceKeypoint.new(1, 0.671805, 0.167951),
			NumberSequenceKeypoint.new(1, 0.671805, 0.167951)
		}),
		Speed = NumberRange.new(0.097194, 0.48597),
		SpreadAngle = Vector2.new(66, 66),
		Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0.5) }),
		Texture = "rbxassetid://116341679538854"
	}),
	Create("ParticleEmitter", {
		Name = "Feathers",
		Acceleration = Vector3.new(0, -9.409, 0),
		Brightness = 2,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 224)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 213, 0))
		}),
		Drag = 12,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(0.5, 2),
		LightEmission = 0.4,
		LockedToPart = true,
		Rate = 12,
		RotSpeed = NumberRange.new(-123, 123),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.334512, 0.133805),
			NumberSequenceKeypoint.new(0.1, 0.245168, 0.133805),
			NumberSequenceKeypoint.new(0.2, 0.184292, 0.133805),
			NumberSequenceKeypoint.new(0.3, 0.137564, 0.133805),
			NumberSequenceKeypoint.new(0.4, 0.100156, 0.100156),
			NumberSequenceKeypoint.new(0.5, 0.0698158, 0.0698158),
			NumberSequenceKeypoint.new(0.6, 0.0453642, 0.0453642),
			NumberSequenceKeypoint.new(0.7, 0.0261955, 0.0261955),
			NumberSequenceKeypoint.new(0.8, 0.012093, 0.012093),
			NumberSequenceKeypoint.new(0.9, 0.00318279, 0.00318279),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(2.00707, 4.01414),
		SpreadAngle = Vector2.new(11, 11),
		Texture = "rbxassetid://121541848086154",
		ZOffset = 0.2
	}),
	Create("ParticleEmitter", {
		Name = "Feathers",
		Acceleration = Vector3.new(0, -9.409, 0),
		Brightness = 2,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 224)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 213, 0))
		}),
		Drag = 12,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(0.5, 2),
		LightEmission = 0.4,
		LockedToPart = true,
		Rate = 12,
		RotSpeed = NumberRange.new(-123, 123),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.334512, 0.133805),
			NumberSequenceKeypoint.new(0.1, 0.245168, 0.133805),
			NumberSequenceKeypoint.new(0.2, 0.184292, 0.133805),
			NumberSequenceKeypoint.new(0.3, 0.137564, 0.133805),
			NumberSequenceKeypoint.new(0.4, 0.100156, 0.100156),
			NumberSequenceKeypoint.new(0.5, 0.0698158, 0.0698158),
			NumberSequenceKeypoint.new(0.6, 0.0453642, 0.0453642),
			NumberSequenceKeypoint.new(0.7, 0.0261955, 0.0261955),
			NumberSequenceKeypoint.new(0.8, 0.012093, 0.012093),
			NumberSequenceKeypoint.new(0.9, 0.00318279, 0.00318279),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(2.00707, 4.01414),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://130872890911522",
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 0.7) }),
		ZOffset = 0.2
	}),
	Create("ParticleEmitter", {
		Name = "Smoke",
		Acceleration = Vector3.new(0, 6.3475, 0),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 251, 197)),
			ColorSequenceKeypoint.new(0.544983, Color3.fromRGB(109, 106, 135)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(11, 0, 0))
		}),
		Drag = 8,
		EmissionDirection = Enum.NormalId.Front,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		Lifetime = NumberRange.new(0.75, 1.55),
		Rate = 15,
		RotSpeed = NumberRange.new(-66, 66),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.569531, 0.284766),
			NumberSequenceKeypoint.new(0.1, 0.761685, 0.284766),
			NumberSequenceKeypoint.new(0.2, 0.852309, 0.284766),
			NumberSequenceKeypoint.new(0.3, 0.92191, 0.284766),
			NumberSequenceKeypoint.new(0.4, 0.978818, 0.284766),
			NumberSequenceKeypoint.new(0.5, 1.02606, 0.284766),
			NumberSequenceKeypoint.new(0.6, 1.06496, 0.284766),
			NumberSequenceKeypoint.new(0.7, 1.09599, 0.284766),
			NumberSequenceKeypoint.new(0.8, 1.11912, 0.284766),
			NumberSequenceKeypoint.new(0.9, 1.13382, 0.284766),
			NumberSequenceKeypoint.new(1, 1.13906, 0.284766),
			NumberSequenceKeypoint.new(1, 1.13906, 0.284766)
		}),
		Speed = NumberRange.new(2.187, 5.832),
		Texture = "rbxassetid://100955035693286",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.236897, 0),
			NumberSequenceKeypoint.new(1, 0)
		}),
		ZOffset = 1.4
	})
}