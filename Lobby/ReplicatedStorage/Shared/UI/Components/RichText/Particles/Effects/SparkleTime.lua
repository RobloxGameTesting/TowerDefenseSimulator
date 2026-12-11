local ReplicatedStorage = game:GetService("ReplicatedStorage")
return { require(ReplicatedStorage.Shared.Modules.Standalone.Create)("ParticleEmitter", {
		Name = "Sparkles",
		Lifetime = NumberRange.new(0.4, 0.6),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 10,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.5, 0.125, 0.0625),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(0),
		Texture = "http://www.roblox.com/asset/?id=298984512"
	}) }