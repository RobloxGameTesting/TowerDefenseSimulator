local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return {
	Create("Attachment", {
		Name = "WindStart",
		Axis = Vector3.new(0.974, -0.227, 0),
		CFrame = CFrame.new(
			1.70800781,
			1.84730768,
			0,
			0.973796427,
			0.227421433,
			-0,
			-0.227421433,
			0.973796427,
			0,
			0,
			0,
			1
		),
		SecondaryAxis = Vector3.new(0.227, 0.974, 0),
		[Children] = { Create("Beam", {
				Name = "Wind",
				Brightness = 3,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(203, 250, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 136, 255))
				}),
				CurveSize0 = 1,
				CurveSize1 = 1,
				LightEmission = 1,
				Texture = "rbxassetid://114208817139118",
				TextureLength = 0.15,
				TextureSpeed = 0.5,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.499, 0.719),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Width0 = 2.2,
				Width1 = 1.2
			}) }
	}),
	Create("Attachment", {
		Name = "WindEnd",
		Axis = Vector3.new(0.988, -0.154, 0),
		CFrame = CFrame.new(
			-1.85662842,
			0.756128788,
			0,
			0.988094747,
			0.153846607,
			-0,
			-0.153846607,
			0.988094747,
			0,
			0,
			0,
			1
		),
		SecondaryAxis = Vector3.new(0.154, 0.988, 0)
	}),
	Create("ParticleEmitter", {
		Name = "Flakes",
		Acceleration = Vector3.new(5, -8.1, 0),
		Brightness = 11,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(153, 214, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 60, 255))
		}),
		Drag = 9,
		FlipbookFramerate = NumberRange.new(0),
		Lifetime = NumberRange.new(1.8, 2.2),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 9,
		RotSpeed = NumberRange.new(-66, 66),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.192, 0),
			NumberSequenceKeypoint.new(0.2, 0.147, 0.0696),
			NumberSequenceKeypoint.new(0.3, 0.134, 0.0696),
			NumberSequenceKeypoint.new(0.4, 0.12, 0.0696),
			NumberSequenceKeypoint.new(0.5, 0.106, 0.0696),
			NumberSequenceKeypoint.new(0.6, 0.0902, 0.0696),
			NumberSequenceKeypoint.new(0.7, 0.0728, 0.0696),
			NumberSequenceKeypoint.new(0.8, 0.0529, 0.0529),
			NumberSequenceKeypoint.new(0.9, 0.0296, 0.0296),
			NumberSequenceKeypoint.new(1, 1.93e-17, 1.93e-17),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(11, 22),
		SpreadAngle = Vector2.new(11, 11),
		Texture = "rbxassetid://72734747209082",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.191, 1),
			NumberSequenceKeypoint.new(0.464, 0),
			NumberSequenceKeypoint.new(1, 0)
		})
	}),
	Create("Attachment", {
		Name = "6",
		CFrame = CFrame.new(-1.75097656, 1.14929342, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
	}),
	Create("Attachment", {
		Name = "5",
		CFrame = CFrame.new(-0.171813965, 1.14929342, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
		[Children] = { Create("Beam", {
				Name = "Snowman",
				Brightness = 2.1,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(212, 229, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(212, 229, 255))
				}),
				FaceCamera = true,
				LightEmission = 0.1,
				Segments = 25,
				Texture = "rbxassetid://120975604352473",
				TextureSpeed = 0,
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0) }),
				Width0 = 1.5,
				Width1 = 1.5,
				ZOffset = -0.2
			}) }
	}),
	Create("Attachment", {
		Name = "4",
		CFrame = CFrame.new(-1.75097656, -0.0998668671, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
	}),
	Create("Attachment", {
		Name = "3",
		CFrame = CFrame.new(1.75061035, -0.0998668671, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
		[Children] = { Create("Beam", {
				Name = "Water",
				Brightness = 11,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(147, 154, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(147, 154, 255))
				}),
				FaceCamera = true,
				Segments = 25,
				Texture = "rbxassetid://110113895765232",
				TextureSpeed = 0,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.4),
					NumberSequenceKeypoint.new(1, 0.4)
				}),
				Width0 = 3.5,
				Width1 = 3.5,
				ZOffset = -0.2
			}) }
	}),
	Create("Attachment", {
		Name = "2",
		CFrame = CFrame.new(-1.75097656, -0.147412777, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
	}),
	Create("Attachment", {
		Name = "1",
		CFrame = CFrame.new(1.75061035, -0.147412777, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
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
				Texture = "rbxassetid://138197736187439",
				TextureSpeed = 0,
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0) }),
				Width0 = 3.5,
				Width1 = 3.5,
				ZOffset = 0.12
			}) }
	})
}