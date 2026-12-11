local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return {
	Create("ParticleEmitter", {
		Name = "Shrimp",
		Brightness = 2.3,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(249, 158, 130)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(249, 158, 130))
		}),
		EmissionDirection = Enum.NormalId.Left,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(2, 3),
		LightEmission = 0.1,
		LockedToPart = true,
		Rate = 1.35,
		RotSpeed = NumberRange.new(-33, 33),
		Rotation = NumberRange.new(-22, 22),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.1, 0.406, 0.181),
			NumberSequenceKeypoint.new(0.899, 0.451, 0.181),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(-0.298, 0.298),
		SpreadAngle = Vector2.new(-5, 5),
		Texture = "rbxassetid://127661153530638",
		ZOffset = 1
	}),
	Create("Attachment", {
		Name = "Center",
		[Children] = { Create("ParticleEmitter", {
				Name = "Glow",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 32, 32)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 32, 32))
				}),
				Lifetime = NumberRange.new(2),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 2,
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.3), NumberSequenceKeypoint.new(1, 1.3) }),
				Speed = NumberRange.new(0),
				Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, -0.9), NumberSequenceKeypoint.new(1, -0.9) }),
				Texture = "rbxassetid://16788448905",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.498, 0.762),
					NumberSequenceKeypoint.new(1, 1)
				})
			}) }
	})
}