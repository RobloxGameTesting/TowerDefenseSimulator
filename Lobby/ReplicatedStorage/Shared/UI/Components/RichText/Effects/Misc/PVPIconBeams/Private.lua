local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return { Create("Attachment", {
		Name = "Attachment",
		CFrame = CFrame.new(1.56390381, -0.0753259659, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
		[Children] = {
			Create("Attachment", {
				Name = "Attachment",
				CFrame = CFrame.new(-4.1, 0.0123000145, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
				[Children] = { Create("ParticleEmitter", {
						Name = "RankUp",
						FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
						FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
						Lifetime = NumberRange.new(0.5),
						LightInfluence = 1,
						LockedToPart = true,
						Rate = 1,
						ZOffset = 0.1,
						Speed = NumberRange.new(0),
						Texture = "rbxassetid://124366459969448"
					}) }
			}),
			Create("Attachment", {
				Name = "Beam",
				Axis = Vector3.new(-4.1, 0, 0),
				CFrame = CFrame.new(-4.1, 0.670518875, 0, -1, 0, 0, 0, -1, 0, 0, 0, 1),
				SecondaryAxis = Vector3.new(0, -1, 0),
				WorldAxis = Vector3.new(-1, 0, 0),
				WorldSecondaryAxis = Vector3.new(0, -1, 0),
				[Children] = { Create("Beam", {
						Name = "Beam",
						FaceCamera = true,
						LightInfluence = 1,
						Texture = "rbxassetid://118572289381269",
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
				CFrame = CFrame.new(-4.1, -0.657129288, 0, -1, 0, 0, 0, -1, 0, 0, 0, 1),
				SecondaryAxis = Vector3.new(0, -1, 0),
				WorldAxis = Vector3.new(-1, 0, 0),
				WorldSecondaryAxis = Vector3.new(0, -1, 0)
			})
		}
	}) }