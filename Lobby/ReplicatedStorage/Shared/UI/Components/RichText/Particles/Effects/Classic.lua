local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return {
	Create("ParticleEmitter", {
		Name = "Tix",
		Acceleration = Vector3.new(0, -5, 0),
		Drag = 6,
		Lifetime = NumberRange.new(0.4, 0.75),
		LightEmission = 0.5,
		LockedToPart = true,
		Orientation = Enum.ParticleOrientation.VelocityParallel,
		Rate = 15,
		RotSpeed = NumberRange.new(300),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 0.1) }),
		Speed = NumberRange.new(3, 4),
		SpreadAngle = Vector2.new(60, 60),
		Texture = "rbxassetid://8843720132",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.701, 0),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -0.1
	}),
	Create("ParticleEmitter", {
		Name = "Sparkle",
		Acceleration = Vector3.new(0, -5, 0),
		Brightness = 5,
		Drag = 6,
		Lifetime = NumberRange.new(0.4, 0.75),
		LightEmission = 0.5,
		LockedToPart = true,
		Orientation = Enum.ParticleOrientation.VelocityParallel,
		Rate = 15,
		RotSpeed = NumberRange.new(300),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 0.1) }),
		Speed = NumberRange.new(3, 4),
		SpreadAngle = Vector2.new(60, 60),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.701, 0),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -0.1
	}),
	Create("Attachment", {
		Name = "ForcefieldAttachment",
		CFrame = CFrame.new(0, 0, 0),
		[Children] = { Create("ParticleEmitter", {
				Name = "ForceField",
				Enabled = false,
				LockedToPart = true,
				Lifetime = NumberRange.new(8),
				LightEmission = 1,
				Rate = 1,
				Rotation = NumberRange.new(100),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1.5),
					NumberSequenceKeypoint.new(0.25, 1.5, 0.1),
					NumberSequenceKeypoint.new(0.492, 1.41),
					NumberSequenceKeypoint.new(0.75, 1.5, 0.1),
					NumberSequenceKeypoint.new(1, 1.5)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://5775174333",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.702, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = 0.2
			}) }
	})
}