local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return {
	Create("ParticleEmitter", {
		Name = "TriangleFlip",
		Brightness = 4,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 115)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 255, 115))
		}),
		Drag = 12,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(0.5, 1),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 9,
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.127, 0.0633), NumberSequenceKeypoint.new(1, 0) }),
		Speed = NumberRange.new(1.27, 5.7),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://17417997036",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.5, 0.2),
			NumberSequenceKeypoint.new(0.502, 0.494, 0.2),
			NumberSequenceKeypoint.new(0.504, 1),
			NumberSequenceKeypoint.new(0.638, 1),
			NumberSequenceKeypoint.new(0.641, 0.494, 0.2),
			NumberSequenceKeypoint.new(0.67, 0.5, 0.2),
			NumberSequenceKeypoint.new(0.671, 1),
			NumberSequenceKeypoint.new(0.752, 1),
			NumberSequenceKeypoint.new(0.754, 0.731, 0.2),
			NumberSequenceKeypoint.new(0.819, 0.75, 0.2),
			NumberSequenceKeypoint.new(0.823, 1),
			NumberSequenceKeypoint.new(0.885, 1),
			NumberSequenceKeypoint.new(0.892, 0.75, 0.2),
			NumberSequenceKeypoint.new(0.912, 0.756, 0.2),
			NumberSequenceKeypoint.new(0.919, 1),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = 1
	}),
	Create("ParticleEmitter", {
		Name = "TriangleFlip2",
		Brightness = 4,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 140, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 140, 0))
		}),
		Drag = 12,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(0.5, 1),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 9,
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.127, 0.0633), NumberSequenceKeypoint.new(1, 0) }),
		Speed = NumberRange.new(1.27, 5.7),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://17417997036",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.5, 0.2),
			NumberSequenceKeypoint.new(0.502, 0.494, 0.2),
			NumberSequenceKeypoint.new(0.504, 1),
			NumberSequenceKeypoint.new(0.638, 1),
			NumberSequenceKeypoint.new(0.641, 0.494, 0.2),
			NumberSequenceKeypoint.new(0.67, 0.5, 0.2),
			NumberSequenceKeypoint.new(0.671, 1),
			NumberSequenceKeypoint.new(0.752, 1),
			NumberSequenceKeypoint.new(0.754, 0.731, 0.2),
			NumberSequenceKeypoint.new(0.819, 0.75, 0.2),
			NumberSequenceKeypoint.new(0.823, 1),
			NumberSequenceKeypoint.new(0.885, 1),
			NumberSequenceKeypoint.new(0.892, 0.75, 0.2),
			NumberSequenceKeypoint.new(0.912, 0.756, 0.2),
			NumberSequenceKeypoint.new(0.919, 1),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = 1
	}),
	Create("Attachment", {
		Name = "2",
		CFrame = CFrame.new(-2.0803833, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
	}),
	Create("Attachment", {
		Name = "1",
		CFrame = CFrame.new(2.01098633, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
		[Children] = {
			Create("Beam", {
				Name = "BaseColor",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 70, 44)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 70, 44))
				}),
				FaceCamera = true,
				Texture = "rbxassetid://82101317617559",
				TextureLength = 6,
				TextureMode = Enum.TextureMode.Static,
				TextureSpeed = 1.5,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.0996, 0.737),
					NumberSequenceKeypoint.new(0.5, 0.489),
					NumberSequenceKeypoint.new(0.9, 0.742),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = -0.2
			}),
			Create("Beam", {
				Name = "GlowBaseCircuoit",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 193, 87)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 193, 87))
				}),
				FaceCamera = true,
				LightEmission = 1,
				Texture = "rbxassetid://136819026347087",
				TextureLength = 6,
				TextureMode = Enum.TextureMode.Static,
				TextureSpeed = 2.5,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.0996, 0.737),
					NumberSequenceKeypoint.new(0.5, 0.174),
					NumberSequenceKeypoint.new(0.9, 0.742),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Width0 = 1.17,
				Width1 = 1.17,
				ZOffset = -0.5
			}),
			Create("Beam", {
				Name = "DarkBaseCircuit",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 70, 44)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 70, 44))
				}),
				FaceCamera = true,
				Texture = "rbxassetid://89407921440654",
				TextureLength = 6,
				TextureMode = Enum.TextureMode.Static,
				TextureSpeed = 1.5,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.0996, 0.737),
					NumberSequenceKeypoint.new(0.5, 0.174),
					NumberSequenceKeypoint.new(0.9, 0.742),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Width0 = 0.876,
				Width1 = 0.876,
				ZOffset = -0.5
			}),
			Create("Beam", {
				Name = "DarkOrangCircuit",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 64, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 64, 0))
				}),
				FaceCamera = true,
				LightEmission = 1,
				Texture = "rbxassetid://124950043053181",
				TextureLength = 6,
				TextureMode = Enum.TextureMode.Static,
				TextureSpeed = 1.22,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.0416, 0),
					NumberSequenceKeypoint.new(0.201, 0),
					NumberSequenceKeypoint.new(0.303, 1),
					NumberSequenceKeypoint.new(0.7, 1),
					NumberSequenceKeypoint.new(0.798, 0),
					NumberSequenceKeypoint.new(0.961, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Width0 = 0.6,
				Width1 = 0.6
			}),
			Create("Beam", {
				Name = "GreenBaseCircuitStart",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 47, 14)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 47, 14))
				}),
				FaceCamera = true,
				LightEmission = 0.2,
				Texture = "rbxassetid://132662482058269",
				TextureLength = 6,
				TextureMode = Enum.TextureMode.Static,
				TextureSpeed = 0.25,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.0461, 0),
					NumberSequenceKeypoint.new(0.958, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = -0.5
			})
		}
	})
}