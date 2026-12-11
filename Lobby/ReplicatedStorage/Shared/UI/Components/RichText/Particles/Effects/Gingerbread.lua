local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return {
	Create("ParticleEmitter", {
		Name = "Crumbs",
		Acceleration = Vector3.new(0, -32.2, 0),
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(1, 1.5),
		LockedToPart = true,
		Rate = 22,
		RotSpeed = NumberRange.new(-234, 234),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.1, 0.386, 0.25),
			NumberSequenceKeypoint.new(0.117, 0.627, 0.25),
			NumberSequenceKeypoint.new(0.134, 0.178, 0.178),
			NumberSequenceKeypoint.new(0.15, 0.343, 0.25),
			NumberSequenceKeypoint.new(0.2, 0.299, 0.25),
			NumberSequenceKeypoint.new(0.3, 0.226, 0.226),
			NumberSequenceKeypoint.new(0.4, 0.166, 0.166),
			NumberSequenceKeypoint.new(0.5, 0.115, 0.115),
			NumberSequenceKeypoint.new(0.6, 0.0741, 0.0741),
			NumberSequenceKeypoint.new(0.7, 0.042, 0.042),
			NumberSequenceKeypoint.new(0.8, 0.0189, 0.0189),
			NumberSequenceKeypoint.new(0.9, 0.00478, 0.00478),
			NumberSequenceKeypoint.new(1, 0),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(4, 12),
		SpreadAngle = Vector2.new(22, 22),
		Texture = "rbxassetid://132890680773983",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.302, 0),
			NumberSequenceKeypoint.new(0.897, 0),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -1
	}),
	Create("ParticleEmitter", {
		Name = "Biots",
		Acceleration = Vector3.new(0, -32.2, 0),
		Brightness = 3,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(1, 1.5),
		LockedToPart = true,
		Rate = 22,
		RotSpeed = NumberRange.new(-234, 234),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.1, 0.386, 0.25),
			NumberSequenceKeypoint.new(0.117, 0.627, 0.25),
			NumberSequenceKeypoint.new(0.134, 0.178, 0.178),
			NumberSequenceKeypoint.new(0.15, 0.343, 0.25),
			NumberSequenceKeypoint.new(0.2, 0.299, 0.25),
			NumberSequenceKeypoint.new(0.3, 0.226, 0.226),
			NumberSequenceKeypoint.new(0.4, 0.166, 0.166),
			NumberSequenceKeypoint.new(0.5, 0.115, 0.115),
			NumberSequenceKeypoint.new(0.6, 0.0741, 0.0741),
			NumberSequenceKeypoint.new(0.7, 0.042, 0.042),
			NumberSequenceKeypoint.new(0.8, 0.0189, 0.0189),
			NumberSequenceKeypoint.new(0.9, 0.00478, 0.00478),
			NumberSequenceKeypoint.new(1, 0),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(4, 12),
		SpreadAngle = Vector2.new(22, 22),
		Texture = "rbxassetid://131924142292493",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.302, 0),
			NumberSequenceKeypoint.new(0.897, 0),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -1
	}),
	Create("ParticleEmitter", {
		Name = "Biots",
		Acceleration = Vector3.new(0, -32.2, 0),
		FlipbookFramerate = NumberRange.new(0),
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(1, 1.5),
		LockedToPart = true,
		Rate = 12,
		RotSpeed = NumberRange.new(-234, 234),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.1, 0.386, 0.25),
			NumberSequenceKeypoint.new(0.117, 0.627, 0.25),
			NumberSequenceKeypoint.new(0.134, 0.178, 0.178),
			NumberSequenceKeypoint.new(0.15, 0.343, 0.25),
			NumberSequenceKeypoint.new(0.2, 0.299, 0.25),
			NumberSequenceKeypoint.new(0.3, 0.226, 0.226),
			NumberSequenceKeypoint.new(0.4, 0.166, 0.166),
			NumberSequenceKeypoint.new(0.5, 0.115, 0.115),
			NumberSequenceKeypoint.new(0.6, 0.0741, 0.0741),
			NumberSequenceKeypoint.new(0.7, 0.042, 0.042),
			NumberSequenceKeypoint.new(0.8, 0.0189, 0.0189),
			NumberSequenceKeypoint.new(0.9, 0.00478, 0.00478),
			NumberSequenceKeypoint.new(1, 0),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(4, 12),
		SpreadAngle = Vector2.new(22, 22),
		Texture = "rbxassetid://138682504072498",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.302, 0),
			NumberSequenceKeypoint.new(0.897, 0),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -1
	})
}