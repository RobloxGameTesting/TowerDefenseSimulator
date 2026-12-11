local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return {
	Create("ParticleEmitter", {
		Name = "BaseSmoke",
		Acceleration = Vector3.new(0, -0.57886964, 0),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(91, 0, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(91, 0, 0))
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
			NumberSequenceKeypoint.new(0, 0.65409, 0.327045),
			NumberSequenceKeypoint.new(0.1, 0.680914, 0.327045),
			NumberSequenceKeypoint.new(0.2, 0.70621, 0.327045),
			NumberSequenceKeypoint.new(0.3, 0.731547, 0.327045),
			NumberSequenceKeypoint.new(0.4, 0.75773, 0.327045),
			NumberSequenceKeypoint.new(0.5, 0.785389, 0.327045),
			NumberSequenceKeypoint.new(0.6, 0.815174, 0.327045),
			NumberSequenceKeypoint.new(0.7, 0.847904, 0.327045),
			NumberSequenceKeypoint.new(0.8, 0.884775, 0.327045),
			NumberSequenceKeypoint.new(0.9, 0.927804, 0.327045),
			NumberSequenceKeypoint.new(1, 0.981135, 0.327045),
			NumberSequenceKeypoint.new(1, 0.981135, 0.327045)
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
		Name = "BigSpecs",
		Acceleration = Vector3.new(0, 2, 0),
		Brightness = 2,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 88, 88)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 88, 88))
		}),
		Drag = 9,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(1, 2),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 4,
		RotSpeed = NumberRange.new(-22, 22),
		Rotation = NumberRange.new(-360, 360),
		ShapePartial = 0.4,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.237187),
			NumberSequenceKeypoint.new(0.1, 0.348454),
			NumberSequenceKeypoint.new(0.2, 0.425435),
			NumberSequenceKeypoint.new(0.3, 0.479242),
			NumberSequenceKeypoint.new(0.4, 0.517598),
			NumberSequenceKeypoint.new(0.5, 0.545132),
			NumberSequenceKeypoint.new(0.6, 0.564703),
			NumberSequenceKeypoint.new(0.7, 0.578171),
			NumberSequenceKeypoint.new(0.8, 0.586807),
			NumberSequenceKeypoint.new(0.9, 0.591516),
			NumberSequenceKeypoint.new(1, 0.592966),
			NumberSequenceKeypoint.new(1, 0.592966)
		}),
		Speed = NumberRange.new(-1, 1),
		SpreadAngle = Vector2.new(88, 88),
		Texture = "rbxassetid://71424211461657",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.208024, 0),
			NumberSequenceKeypoint.new(0.40416, 0.5, 0.05625),
			NumberSequenceKeypoint.new(0.606241, 0.43125, 0.175),
			NumberSequenceKeypoint.new(0.799406, 0.85625, 0.05),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = 2.2
	}),
	Create("ParticleEmitter", {
		Name = "Dots",
		Brightness = 2,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 138, 138)),
			ColorSequenceKeypoint.new(0.482699, Color3.fromRGB(255, 90, 90)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
		}),
		Drag = 4,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(2, 3),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 2,
		RotSpeed = NumberRange.new(-33, 33),
		Rotation = NumberRange.new(-360, 360),
		Shape = Enum.ParticleEmitterShape.Sphere,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.499072, 0.301887, 0.0754714),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(0, 1),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://13460937563",
		ZOffset = 0.01
	}),
	Create("ParticleEmitter", {
		Name = "Goo",
		Brightness = 5,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(249, 170, 171)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(249, 170, 171))
		}),
		Drag = 4,
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		Lifetime = NumberRange.new(2),
		LockedToPart = true,
		Rate = 2.33,
		RotSpeed = NumberRange.new(-321, -123),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.1, 0.353295, 0.25),
			NumberSequenceKeypoint.new(0.2, 0.269351, 0.25),
			NumberSequenceKeypoint.new(0.3, 0.204912, 0.204912),
			NumberSequenceKeypoint.new(0.4, 0.152508, 0.152508),
			NumberSequenceKeypoint.new(0.5, 0.109217, 0.109217),
			NumberSequenceKeypoint.new(0.6, 0.0736422, 0.0736422),
			NumberSequenceKeypoint.new(0.7, 0.0450867, 0.0450867),
			NumberSequenceKeypoint.new(0.8, 0.0232612, 0.0232612),
			NumberSequenceKeypoint.new(0.9, 0.00815715, 0.00815715),
			NumberSequenceKeypoint.new(1, 0),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(0),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://17112236129",
		ZOffset = 2
	}),
	Create("ParticleEmitter", {
		Name = "GooTeal",
		Brightness = 5,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(249, 50, 53)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(249, 50, 53))
		}),
		Drag = 4,
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		Lifetime = NumberRange.new(2),
		LockedToPart = true,
		Rate = 3.33,
		RotSpeed = NumberRange.new(123, 321),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.1, 0.353295, 0.25),
			NumberSequenceKeypoint.new(0.2, 0.269351, 0.25),
			NumberSequenceKeypoint.new(0.3, 0.204912, 0.204912),
			NumberSequenceKeypoint.new(0.4, 0.152508, 0.152508),
			NumberSequenceKeypoint.new(0.5, 0.109217, 0.109217),
			NumberSequenceKeypoint.new(0.6, 0.0736422, 0.0736422),
			NumberSequenceKeypoint.new(0.7, 0.0450867, 0.0450867),
			NumberSequenceKeypoint.new(0.8, 0.0232612, 0.0232612),
			NumberSequenceKeypoint.new(0.9, 0.00815715, 0.00815715),
			NumberSequenceKeypoint.new(1, 0),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(0),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://17112259022",
		ZOffset = 2
	}),
	Create("ParticleEmitter", {
		Name = "Spark",
		Acceleration = Vector3.new(0, -0.2, 0),
		Brightness = 2,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(249, 225, 197)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(249, 225, 197))
		}),
		Drag = 4,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(2, 3),
		LightEmission = 0.05,
		LockedToPart = true,
		Rate = 2,
		RotSpeed = NumberRange.new(-33, 33),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.498943, 0.281125, 0.0669348),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(0),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://137164454860716",
		ZOffset = 1.5
	}),
	Create("ParticleEmitter", {
		Name = "Swirls",
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(226, 0, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(74, 0, 22))
		}),
		Drag = 1,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(0.6, 1.2),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 5,
		RotSpeed = NumberRange.new(-333, 333),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0, 0.2),
			NumberSequenceKeypoint.new(0.1, 0.161417, 0.2),
			NumberSequenceKeypoint.new(0.2, 0.269772, 0.2),
			NumberSequenceKeypoint.new(0.3, 0.34553, 0.2),
			NumberSequenceKeypoint.new(0.4, 0.399297, 0.2),
			NumberSequenceKeypoint.new(0.5, 0.437379, 0.2),
			NumberSequenceKeypoint.new(0.6, 0.463865, 0.2),
			NumberSequenceKeypoint.new(0.7, 0.481575, 0.2),
			NumberSequenceKeypoint.new(0.8, 0.492546, 0.2),
			NumberSequenceKeypoint.new(0.9, 0.498298, 0.2),
			NumberSequenceKeypoint.new(1, 0.5, 0.2)
		}),
		Speed = NumberRange.new(0, 1),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://13862055321",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.24375, 0.14375),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = 0.33
	})
}