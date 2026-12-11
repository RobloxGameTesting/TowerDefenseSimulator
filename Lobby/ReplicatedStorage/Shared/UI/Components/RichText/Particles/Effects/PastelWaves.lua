local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return {
	Create("Attachment", {
		Name = "Waves0",
		Axis = Vector3.new(-1, 0, 0),
		CFrame = CFrame.new(2.00097656, -0.43250227, 0, -1, 0, 0, 0, -1, 0, 0, 0, 1),
		SecondaryAxis = Vector3.new(0, -1, 0),
		[Children] = { Create("Beam", {
				Name = "Beam",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(169, 215, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(169, 215, 255))
				}),
				Segments = 25,
				Texture = "rbxassetid://17103466366",
				TextureLength = 0.5,
				TextureSpeed = 0.2,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.0996, 0),
					NumberSequenceKeypoint.new(0.9, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Width0 = 1.5,
				Width1 = 1.5,
				ZOffset = -0.5
			}) }
	}),
	Create("Attachment", {
		Name = "Waves1",
		Axis = Vector3.new(-1, 0, 0),
		CFrame = CFrame.new(-2.00061035, -0.43250227, 0, -1, 0, 0, 0, -1, 0, 0, 0, 1),
		SecondaryAxis = Vector3.new(0, -1, 0)
	}),
	Create("Attachment", {
		Name = "Waves2",
		Axis = Vector3.new(-1, 0, 0),
		CFrame = CFrame.new(2.00097656, -0.410000324, 0, -1, 0, 0, 0, -1, 0, 0, 0, 1),
		SecondaryAxis = Vector3.new(0, -1, 0),
		[Children] = { Create("Beam", {
				Name = "Beam",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(198, 176, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(198, 176, 255))
				}),
				Segments = 25,
				Texture = "rbxassetid://17103466366",
				TextureLength = 0.32,
				TextureSpeed = -0.112,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.0996, 0),
					NumberSequenceKeypoint.new(0.9, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Width0 = 1.5,
				Width1 = 1.5,
				ZOffset = -0.6
			}) }
	}),
	Create("Attachment", {
		Name = "Waves3",
		Axis = Vector3.new(-1, 0, 0),
		CFrame = CFrame.new(-2.00061035, -0.410000324, 0, -1, 0, 0, 0, -1, 0, 0, 0, 1),
		SecondaryAxis = Vector3.new(0, -1, 0)
	}),
	Create("Attachment", {
		Name = "Waves4",
		Axis = Vector3.new(-1, 0, 0),
		CFrame = CFrame.new(2.00097656, -0.208989143, 0, -1, 0, 0, 0, -1, 0, 0, 0, 1),
		SecondaryAxis = Vector3.new(0, -1, 0),
		[Children] = { Create("Beam", {
				Name = "Beam",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 156, 199)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 156, 199))
				}),
				Segments = 25,
				Texture = "rbxassetid://17103466366",
				TextureLength = 0.4,
				TextureSpeed = 0.125,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.0996, 0),
					NumberSequenceKeypoint.new(0.9, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Width0 = 1.6,
				Width1 = 1.6,
				ZOffset = -0.7
			}) }
	}),
	Create("Attachment", {
		Name = "Waves5",
		Axis = Vector3.new(-1, 0, 0),
		CFrame = CFrame.new(-2.00061035, -0.208989143, 0, -1, 0, 0, 0, -1, 0, 0, 0, 1),
		SecondaryAxis = Vector3.new(0, -1, 0)
	}),
	Create("Attachment", {
		Name = "Waves6",
		Axis = Vector3.new(-1, 0, 0),
		CFrame = CFrame.new(2.00097656, -0.14093399, 0, -1, 0, 0, 0, -1, 0, 0, 0, 1),
		SecondaryAxis = Vector3.new(0, -1, 0),
		[Children] = { Create("Beam", {
				Name = "Beam",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(158, 164, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(158, 164, 255))
				}),
				Segments = 25,
				Texture = "rbxassetid://17103466366",
				TextureLength = 0.64,
				TextureSpeed = 0.125,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.0996, 0),
					NumberSequenceKeypoint.new(0.9, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Width0 = 1.5,
				Width1 = 1.5,
				ZOffset = -0.8
			}) }
	}),
	Create("Attachment", {
		Name = "Waves7",
		Axis = Vector3.new(-1, 0, 0),
		CFrame = CFrame.new(-2.00061035, -0.14093399, 0, -1, 0, 0, 0, -1, 0, 0, 0, 1),
		SecondaryAxis = Vector3.new(0, -1, 0)
	})
}