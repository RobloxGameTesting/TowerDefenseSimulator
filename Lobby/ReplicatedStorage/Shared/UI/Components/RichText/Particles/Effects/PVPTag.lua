local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return { Create("Attachment", {
		Name = "1",
		[Children] = {
			Create("Attachment", {
				Name = "2",
				CFrame = CFrame.new(0.10345459, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				[Children] = { Create("ParticleEmitter", {
						Name = "Lightning",
						Brightness = 2.1,
						FlipbookFramerate = NumberRange.new(24),
						FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
						FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
						Lifetime = NumberRange.new(0.5),
						LockedToPart = true,
						Rate = 2.1,
						Size = NumberSequence.new(0.6),
						Speed = NumberRange.new(0),
						Squash = NumberSequence.new(-0.5),
						Texture = "rbxassetid://97847087059912",
						ZOffset = -0.99
					}) }
			}),
			Create("ParticleEmitter", {
				Name = "Base",
				Brightness = 2.3,
				FlipbookFramerate = NumberRange.new(24),
				FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
				FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
				Lifetime = NumberRange.new(0.4, 0.7),
				LockedToPart = true,
				Rate = 1.5,
				Size = NumberSequence.new(1),
				Speed = NumberRange.new(0),
				Squash = NumberSequence.new(-1.5),
				Texture = "rbxassetid://127497052538390",
				ZOffset = -0.98
			}),
			Create("ParticleEmitter", {
				Name = "Base",
				Brightness = 2.1,
				FlipbookFramerate = NumberRange.new(24),
				FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
				FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
				Lifetime = NumberRange.new(0.5),
				LockedToPart = true,
				Rate = 2.1,
				Size = NumberSequence.new(1),
				Speed = NumberRange.new(0),
				Squash = NumberSequence.new(-1.5),
				Texture = "rbxassetid://71319542969553",
				ZOffset = -1
			})
		}
	}) }