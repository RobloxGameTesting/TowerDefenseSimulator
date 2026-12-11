local ReplicatedStorage = game:GetService("ReplicatedStorage")
return { require(ReplicatedStorage.Shared.Modules.Standalone.Create)("ParticleEmitter", {
		Name = "Sparkles",
		Lifetime = NumberRange.new(0.4, 0.6),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 10,
		Rotation = NumberRange.new(-360, 360),
		Shape = Enum.ParticleEmitterShape.Disc,
		ShapePartial = 0.25,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.5, 0.09, 0.03),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(0),
		Texture = "rbxassetid://1084970835",
		ZOffset = 0.002
	}) }