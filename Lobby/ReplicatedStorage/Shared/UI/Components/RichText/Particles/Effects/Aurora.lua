local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return { Create("Attachment", {
		Name = "Root",
		CFrame = CFrame.new(),
		[Children] = {
			Create("Attachment", {
				Name = "Attachment",
				CFrame = CFrame.new(0, -3.32622981, 0),
				[Children] = { Create("ParticleEmitter", {
						Name = "Glow",
						Brightness = 3,
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(119, 0, 255)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(119, 0, 255))
						}),
						Lifetime = NumberRange.new(2),
						LightEmission = 1,
						LockedToPart = true,
						Rate = 1,
						Rotation = NumberRange.new(-360, 360),
						Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 3), NumberSequenceKeypoint.new(1, 3) }),
						Speed = NumberRange.new(0),
						Texture = "rbxassetid://16788448905",
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.501, 0.556, 0.0562),
							NumberSequenceKeypoint.new(1, 1)
						}),
						ZOffset = -2.2
					}) }
			}),
			Create("Attachment", {
				Name = "1",
				Axis = Vector3.new(0.406, 0.103, 0.908),
				CFrame = CFrame.new(2.21020508, 0.506885529, -2.95019531),
				SecondaryAxis = Vector3.new(-0.0787, 0.994, -0.0777),
				[Children] = { Create("Beam", {
						Name = "Beam",
						Brightness = 3,
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(238, 0, 255)),
							ColorSequenceKeypoint.new(0.285, Color3.fromRGB(0, 114, 220)),
							ColorSequenceKeypoint.new(0.618, Color3.fromRGB(0, 177, 94)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 255, 21))
						}),
						CurveSize0 = 5,
						CurveSize1 = 7,
						LightEmission = 0.3,
						Segments = 55,
						Texture = "rbxassetid://113035313554320",
						TextureSpeed = 0.025,
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.108, 1),
							NumberSequenceKeypoint.new(0.5, 0.125),
							NumberSequenceKeypoint.new(0.938, 1),
							NumberSequenceKeypoint.new(1, 1)
						}),
						Width0 = 4,
						Width1 = 2
					}) }
			}),
			Create("Attachment", {
				Name = "2",
				Axis = Vector3.new(0.717, -0.154, 0.68),
				CFrame = CFrame.new(-0.834899902, -1.36138821, 3.5645752),
				SecondaryAxis = Vector3.new(0.103, 0.988, 0.116)
			}),
			Create("Attachment", {
				Name = "4",
				Axis = Vector3.new(0.613, -0.0918, -0.785),
				CFrame = CFrame.new(2.90618896, -2.73728323, -0.595092773),
				SecondaryAxis = Vector3.new(0.0688, 0.996, -0.0627)
			}),
			Create("Attachment", {
				Name = "3",
				Axis = Vector3.new(0.198, 0.0204, -0.98),
				CFrame = CFrame.new(-2.08294678, -1.81069517, 2.19030762),
				SecondaryAxis = Vector3.new(-0.0255, 1, 0.0156),
				[Children] = { Create("Beam", {
						Name = "Beam",
						Brightness = 3,
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(38, 255, 0)),
							ColorSequenceKeypoint.new(0.161, Color3.fromRGB(0, 229, 255)),
							ColorSequenceKeypoint.new(0.4, Color3.fromRGB(128, 0, 255)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 213, 255))
						}),
						CurveSize0 = 5,
						CurveSize1 = 7,
						LightEmission = 0.3,
						Segments = 55,
						Texture = "rbxassetid://113035313554320",
						TextureSpeed = 0.025,
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.108, 1),
							NumberSequenceKeypoint.new(0.5, 0.125),
							NumberSequenceKeypoint.new(0.938, 1),
							NumberSequenceKeypoint.new(1, 1)
						}),
						Width0 = 4,
						Width1 = 2
					}) }
			}),
			Create("Attachment", {
				Name = "6",
				Axis = Vector3.new(0.881, -0.0918, 0.464),
				CFrame = CFrame.new(-0.0435791016, -6.04295731, 2.36218262),
				SecondaryAxis = Vector3.new(0.0739, 0.996, 0.0566)
			}),
			Create("Attachment", {
				Name = "5",
				Axis = Vector3.new(-0.828, 0.0204, -0.56),
				CFrame = CFrame.new(2.46240234, -2.64719725, -0.537231445),
				SecondaryAxis = Vector3.new(0.00461, 1, 0.0295),
				[Children] = { Create("Beam", {
						Name = "Beam",
						Brightness = 3,
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(38, 255, 0)),
							ColorSequenceKeypoint.new(0.161, Color3.fromRGB(0, 229, 255)),
							ColorSequenceKeypoint.new(0.4, Color3.fromRGB(128, 0, 255)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 213, 255))
						}),
						CurveSize0 = 5,
						CurveSize1 = 7,
						LightEmission = 0.3,
						Segments = 55,
						Texture = "rbxassetid://113035313554320",
						TextureSpeed = 0.025,
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.108, 1),
							NumberSequenceKeypoint.new(0.5, 0.125),
							NumberSequenceKeypoint.new(0.938, 1),
							NumberSequenceKeypoint.new(1, 1)
						}),
						Width0 = 4,
						Width1 = 2
					}) }
			}),
			Create("ParticleEmitter", {
				Name = "CommonSparkle",
				Acceleration = Vector3.new(0, -4.01, 0),
				Brightness = 3,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(118, 218, 249)),
					ColorSequenceKeypoint.new(0.18, Color3.fromRGB(4, 249, 0)),
					ColorSequenceKeypoint.new(0.455, Color3.fromRGB(0, 157, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(199, 0, 249))
				}),
				Drag = 2,
				EmissionDirection = Enum.NormalId.Bottom,
				Lifetime = NumberRange.new(0.6, 1.5),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 12,
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.351, 0.674, 0.113),
					NumberSequenceKeypoint.new(0.498, 0.153, 0.0801),
					NumberSequenceKeypoint.new(0.654, 0.681, 0.133),
					NumberSequenceKeypoint.new(0.8, 0.228, 0.0773),
					NumberSequenceKeypoint.new(0.9, 0.388, 0.0388),
					NumberSequenceKeypoint.new(1, 0)
				}),
				Speed = NumberRange.new(2.4, 7.2),
				Squash = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.5),
					NumberSequenceKeypoint.new(0.1, 0.336),
					NumberSequenceKeypoint.new(0.2, 0.224),
					NumberSequenceKeypoint.new(0.3, 0.149),
					NumberSequenceKeypoint.new(0.4, 0.0981),
					NumberSequenceKeypoint.new(0.5, 0.0619),
					NumberSequenceKeypoint.new(0.6, 0.0364),
					NumberSequenceKeypoint.new(0.7, 0.019),
					NumberSequenceKeypoint.new(0.8, 0.00792),
					NumberSequenceKeypoint.new(0.9, 0.00186),
					NumberSequenceKeypoint.new(1, 0),
					NumberSequenceKeypoint.new(1, 0)
				}),
				Texture = "rbxassetid://103465492177044",
				ZOffset = 2
			})
		}
	}) }