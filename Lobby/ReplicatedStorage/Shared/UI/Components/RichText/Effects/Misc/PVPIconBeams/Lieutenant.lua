local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return { Create("Attachment", {
		Name = "Attachment",
		CFrame = CFrame.new(1.56390381, -0.0555119514, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
		[Children] = {
			Create("Attachment", {
				Name = "Beam",
				Axis = Vector3.new(-1, 0, 0),
				CFrame = CFrame.new(-4.1, 0.719357967, 0, -1, 0, 0, 0, -1, 0, 0, 0, 1),
				SecondaryAxis = Vector3.new(0, -1, 0),
				WorldAxis = Vector3.new(-1, 0, 0),
				WorldSecondaryAxis = Vector3.new(0, -1, 0),
				[Children] = { Create("Beam", {
						Name = "Beam",
						FaceCamera = true,
						LightInfluence = 1,
						Texture = "rbxassetid://72396563325602",
						TextureSpeed = 0,
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0),
							NumberSequenceKeypoint.new(1, 0)
						}),
						Width0 = 1.3,
						Width1 = 1.3,
						ZOffset = 0.01
					}) }
			}),
			Create("Attachment", {
				Name = "Up",
				Axis = Vector3.new(-1, 0, 0),
				CFrame = CFrame.new(-4.1, -0.70596838, 0, -1, 0, 0, 0, -1, 0, 0, 0, 1),
				SecondaryAxis = Vector3.new(0, -1, 0),
				WorldAxis = Vector3.new(-1, 0, 0),
				WorldSecondaryAxis = Vector3.new(0, -1, 0)
			}),
			Create("Attachment", {
				Name = "Attachment",
				CFrame = CFrame.new(-4.1, 0.0123000145, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				[Children] = { Create("ParticleEmitter", {
						Name = "RankUp",
						FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
						FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
						Lifetime = NumberRange.new(0.5),
						LightEmission = 0.5,
						LockedToPart = true,
						ZOffset = 0.1,
						Rate = 0.5,
						Size = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0.653),
							NumberSequenceKeypoint.new(1, 0.653)
						}),
						Speed = NumberRange.new(0),
						Squash = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0.05),
							NumberSequenceKeypoint.new(1, 0.05)
						}),
						Texture = "rbxassetid://136735759099574"
					}) }
			})
		}
	}) }