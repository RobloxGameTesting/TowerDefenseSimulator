local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

return {
	Create("ParticleEmitter", {
		Name = "Santa1",
		Acceleration = Vector3.new(0, 0.5, 0),
		Drag = 5,
		EmissionDirection = Enum.NormalId.Bottom,
		Lifetime = NumberRange.new(2, 4),
		LightInfluence = 1,
		LockedToPart = true,
		Rate = 0.5,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.035, 0.2),
			NumberSequenceKeypoint.new(0.0766, 0.125),
			NumberSequenceKeypoint.new(0.131, 0.152),
			NumberSequenceKeypoint.new(0.799, 0.152),
			NumberSequenceKeypoint.new(0.861, 0.179),
			NumberSequenceKeypoint.new(0.947, 0.119, 0.0133),
			NumberSequenceKeypoint.new(1, 0),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(0.4, 0.8),
		SpreadAngle = Vector2.new(360, 360),
		Texture = "rbxassetid://15620566565",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.853, 0),
			NumberSequenceKeypoint.new(1, 1)
		})
	}),
	Create("ParticleEmitter", {
		Name = "Tree1",
		Acceleration = Vector3.new(0, 0.5, 0),
		Drag = 5,
		EmissionDirection = Enum.NormalId.Bottom,
		Lifetime = NumberRange.new(2, 4),
		LightInfluence = 1,
		LockedToPart = true,
		Rate = 0.25,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.035, 0.2),
			NumberSequenceKeypoint.new(0.0766, 0.125),
			NumberSequenceKeypoint.new(0.131, 0.152),
			NumberSequenceKeypoint.new(0.799, 0.152),
			NumberSequenceKeypoint.new(0.861, 0.179),
			NumberSequenceKeypoint.new(0.947, 0.119, 0.0133),
			NumberSequenceKeypoint.new(1, 0),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(0.4, 0.8),
		SpreadAngle = Vector2.new(360, 360),
		Texture = "rbxassetid://15620572014",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.853, 0),
			NumberSequenceKeypoint.new(1, 1)
		})
	}),
	Create("ParticleEmitter", {
		Name = "Present1",
		Acceleration = Vector3.new(0, 0.5, 0),
		Drag = 5,
		EmissionDirection = Enum.NormalId.Bottom,
		Lifetime = NumberRange.new(2, 4),
		LightInfluence = 1,
		LockedToPart = true,
		Rate = 0.35,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.035, 0.2),
			NumberSequenceKeypoint.new(0.0766, 0.125),
			NumberSequenceKeypoint.new(0.131, 0.152),
			NumberSequenceKeypoint.new(0.799, 0.152),
			NumberSequenceKeypoint.new(0.861, 0.179),
			NumberSequenceKeypoint.new(0.947, 0.119, 0.0133),
			NumberSequenceKeypoint.new(1, 0),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(0.4, 0.8),
		SpreadAngle = Vector2.new(360, 360),
		Texture = "rbxassetid://15620575331",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.853, 0),
			NumberSequenceKeypoint.new(1, 1)
		})
	})
}