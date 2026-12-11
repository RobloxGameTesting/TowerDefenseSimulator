local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return {
	Create("Attachment", {
		Name = "2",
		Axis = Vector3.new(-1, 0, 0),
		CFrame = CFrame.Angles(0, 3.141592653589793, 0) * CFrame.new(2.19999695, 0.995732307, 0)
	}),
	Create("Attachment", {
		Name = "1",
		Axis = Vector3.new(-1, 0, 0),
		CFrame = CFrame.Angles(0, 3.141592653589793, 0) * CFrame.new(-2.19999695, 0.995732307, 0),
		SecondaryAxis = Vector3.new(0, -1, 0),
		[Children] = { Create("Beam", {
				Name = "Beam",
				FaceCamera = true,
				Segments = 12,
				Texture = "rbxassetid://107706234440515",
				TextureSpeed = 0,
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0) }),
				Width0 = 4.5,
				Width1 = 4.5,
				ZOffset = -1.2
			}) }
	}),
	Create("Attachment", {
		Name = "Attachment",
		CFrame = CFrame.new(0, -0.517131805, 0),
		[Children] = {
			Create("ParticleEmitter", {
				Name = "Glow",
				Brightness = 3,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 62, 62)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 62, 62))
				}),
				Lifetime = NumberRange.new(2),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 2,
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(1, 0.8) }),
				Speed = NumberRange.new(0),
				Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, -0.2), NumberSequenceKeypoint.new(1, -0.2) }),
				Texture = "rbxassetid://120456349828727",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.499, 0.775),
					NumberSequenceKeypoint.new(1, 1)
				})
			}),
			Create("ParticleEmitter", {
				Name = "Glow",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
				}),
				Lifetime = NumberRange.new(1),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 3,
				Rotation = NumberRange.new(-360, 360),
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.512, 0.256),
					NumberSequenceKeypoint.new(0.1, 0.687, 0.256),
					NumberSequenceKeypoint.new(0.2, 0.812, 0.256),
					NumberSequenceKeypoint.new(0.3, 0.914, 0.256),
					NumberSequenceKeypoint.new(0.4, 1, 0.256),
					NumberSequenceKeypoint.new(0.5, 1.07, 0.256),
					NumberSequenceKeypoint.new(0.6, 1.13, 0.256),
					NumberSequenceKeypoint.new(0.7, 1.19, 0.256),
					NumberSequenceKeypoint.new(0.8, 1.23, 0.256),
					NumberSequenceKeypoint.new(0.9, 1.26, 0.256),
					NumberSequenceKeypoint.new(1, 1.28, 0.256),
					NumberSequenceKeypoint.new(1, 1.28, 0.256)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://17241618949",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.499, 0.775),
					NumberSequenceKeypoint.new(1, 1)
				})
			})
		}
	})
}