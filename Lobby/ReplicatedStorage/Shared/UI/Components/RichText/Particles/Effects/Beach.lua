local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return {
	Create("Attachment", {
		Name = "WavesSlow0",
		CFrame = CFrame.new(-1.70074463, 0.0385780334, 0, -1, 0, 0, 0, -1, 0, 0, 0, 1),
		[Children] = { Create("Beam", {
				Name = "Waves",
				Brightness = 1.5,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 38, 154)),
					ColorSequenceKeypoint.new(0.499, Color3.fromRGB(0, 58, 145)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 38, 154))
				}),
				FaceCamera = true,
				LightEmission = 0.2,
				Texture = "rbxassetid://75873826465064",
				TextureLength = 3.5,
				TextureMode = Enum.TextureMode.Static,
				TextureSpeed = 0.6,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.506, 0),
					NumberSequenceKeypoint.new(0.947, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Width0 = 1.5,
				Width1 = 1.5,
				ZOffset = -1.1
			}) }
	}),
	Create("Attachment", {
		Name = "WavesSlow1",
		CFrame = CFrame.new(1.74017334, 0.0385780334, 0, -1, 0, 0, 0, -1, 0, 0, 0, 1)
	}),
	Create("Attachment", {
		Name = "WavesFast0",
		CFrame = CFrame.new(-1.70074463, 0.340256214, 0, -1, 0, 0, 0, -1, 0, 0, 0, 1),
		[Children] = { Create("Beam", {
				Name = "Waves",
				Brightness = 1.5,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 112, 234)),
					ColorSequenceKeypoint.new(0.499, Color3.fromRGB(0, 140, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 112, 234))
				}),
				FaceCamera = true,
				LightEmission = 0.2,
				Texture = "rbxassetid://75873826465064",
				TextureLength = 3,
				TextureMode = Enum.TextureMode.Static,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.506, 0),
					NumberSequenceKeypoint.new(0.947, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Width0 = 1.25,
				Width1 = 1.25,
				ZOffset = -1
			}) }
	}),
	Create("Attachment", {
		Name = "WavesFast1",
		CFrame = CFrame.new(1.74017334, 0.340256214, 0, -1, 0, 0, 0, -1, 0, 0, 0, 1)
	}),
	Create("Attachment", {
		Name = "Sand0",
		CFrame = CFrame.new(-1.5982666, -0.26558733, 0, -1, 0, 0, 0, -1, 0, 0, 0, 1),
		[Children] = { Create("Beam", {
				Name = "Sand",
				Brightness = 2,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(234, 193, 166)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(234, 193, 166))
				}),
				FaceCamera = true,
				Texture = "rbxassetid://116064072797305",
				TextureSpeed = 0,
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0) }),
				Width0 = 0.8,
				Width1 = 0.8,
				ZOffset = -0.8
			}) }
	}),
	Create("Attachment", {
		Name = "Sand1",
		CFrame = CFrame.new(1.63769531, -0.26558733, 0, -1, 0, 0, 0, -1, 0, 0, 0, 1)
	}),
	Create("Attachment", {
		Name = "Dark0",
		CFrame = CFrame.new(1.74017334, -0.025595665, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
		[Children] = { Create("Beam", {
				Name = "DarkPixels",
				Brightness = 1.5,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(8, 28, 52)),
					ColorSequenceKeypoint.new(0.482, Color3.fromRGB(162, 206, 234)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(7, 16, 39))
				}),
				FaceCamera = true,
				LightEmission = 0.8,
				Texture = "rbxassetid://140439908944576",
				TextureLength = 9,
				TextureMode = Enum.TextureMode.Static,
				TextureSpeed = 0.1,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.506, 0),
					NumberSequenceKeypoint.new(0.947, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = -0.9
			}) }
	}),
	Create("Attachment", {
		Name = "Dark1",
		CFrame = CFrame.new(-1.70074463, -0.025595665, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
	}),
	Create("Attachment", {
		Name = "Sun",
		CFrame = CFrame.new(-1.05096436, 0.615302086, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
		[Children] = { Create("ParticleEmitter", {
				Name = "ParticleEmitter",
				Brightness = 2,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 246, 144)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 246, 144))
				}),
				Lifetime = NumberRange.new(2),
				LightEmission = 0.3,
				LockedToPart = true,
				Rate = 2,
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.66), NumberSequenceKeypoint.new(1, 0.66) }),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://82514940894525",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.496, 0.0575),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = 1
			}) }
	}),
	Create("ParticleEmitter", {
		Name = "Spark",
		Brightness = 2.5,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(249, 158, 130)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(249, 158, 130))
		}),
		Drag = 4,
		FlipbookFramerate = NumberRange.new(0),
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
		FlipbookStartRandom = true,
		Lifetime = NumberRange.new(2, 3),
		LockedToPart = true,
		Rate = 2,
		RotSpeed = NumberRange.new(-33, 33),
		Rotation = NumberRange.new(-360, 360),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.499, 0.281, 0.0669),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(0),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://138328151143120",
		ZOffset = 2
	}),
	Create("Attachment", {
		Name = "Center",
		WorldCFrame = CFrame.new(-575.692261, 7.10001421, 77.4998779, 1, 0, 0, 0, 1, 0, 0, 0, 1),
		[Children] = { Create("ParticleEmitter", {
				Name = "Glow",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 89, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 89, 255))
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
					NumberSequenceKeypoint.new(0.498, 0.881),
					NumberSequenceKeypoint.new(1, 1)
				})
			}) }
	})
}