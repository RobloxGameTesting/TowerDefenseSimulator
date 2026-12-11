local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return {
	Create("Attachment", {
		Name = "1",
		CFrame = CFrame.new(-2.00057983, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
		[Children] = {
			Create("Beam", {
				Name = "Beam",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 53, 174)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(84, 255, 65))
				}),
				LightEmission = 1,
				Segments = 25,
				Texture = "rbxassetid://80767134413815",
				TextureLength = 0.5,
				TextureSpeed = 0.2,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.502, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = -0.5
			}),
			Create("Beam", {
				Name = "Beam",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 53, 174)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(84, 255, 65))
				}),
				LightEmission = 1,
				Segments = 25,
				Texture = "rbxassetid://120746873590589",
				TextureLength = 0.5,
				TextureSpeed = 0.2,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.502, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = -0.5
			})
		}
	}),
	Create("Attachment", {
		Name = "2",
		CFrame = CFrame.new(2.00099993, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
	}),
	Create("ParticleEmitter", {
		Name = "Circle",
		Brightness = 4,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(249, 0, 133)),
			ColorSequenceKeypoint.new(0.336, Color3.fromRGB(249, 0, 133)),
			ColorSequenceKeypoint.new(0.585, Color3.fromRGB(87, 180, 37)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(25, 249, 0))
		}),
		Drag = 4,
		Lifetime = NumberRange.new(0.6, 1.2),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 2,
		Shape = Enum.ParticleEmitterShape.Sphere,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.5, 0.25, 0.15),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(0),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://16880774135",
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 0.9) }),
		ZOffset = 2
	}),
	Create("ParticleEmitter", {
		Name = "GreenDots",
		Brightness = 3,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(115, 255, 0)),
			ColorSequenceKeypoint.new(0.138, Color3.fromRGB(255, 230, 0)),
			ColorSequenceKeypoint.new(0.317, Color3.fromRGB(255, 0, 0)),
			ColorSequenceKeypoint.new(0.458, Color3.fromRGB(255, 0, 234)),
			ColorSequenceKeypoint.new(0.621, Color3.fromRGB(0, 34, 255)),
			ColorSequenceKeypoint.new(0.817, Color3.fromRGB(0, 208, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 255, 17))
		}),
		Drag = 2,
		Lifetime = NumberRange.new(0.5, 2),
		LightEmission = 1,
		LockedToPart = true,
		Rate = 7,
		RotSpeed = NumberRange.new(-222, 222),
		Rotation = NumberRange.new(-360, 360),
		Shape = Enum.ParticleEmitterShape.Sphere,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.501, 0.26, 0.107),
			NumberSequenceKeypoint.new(1, 0)
		}),
		Speed = NumberRange.new(0, 1.29),
		SpreadAngle = Vector2.new(-360, 360),
		Texture = "rbxassetid://75257337824466",
		ZOffset = 1
	}),
	Create("ParticleEmitter", {
		Name = "Smoke",
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(80, 239, 90)),
			ColorSequenceKeypoint.new(0.303, Color3.fromRGB(91, 227, 97)),
			ColorSequenceKeypoint.new(0.438, Color3.fromRGB(231, 75, 182)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(239, 66, 187))
		}),
		Drag = 6,
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		Lifetime = NumberRange.new(2, 4),
		LockedToPart = true,
		Rate = 12,
		RotSpeed = NumberRange.new(-22, 22),
		Rotation = NumberRange.new(-360, 360),
		Shape = Enum.ParticleEmitterShape.Sphere,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.254),
			NumberSequenceKeypoint.new(0.1, 0.423),
			NumberSequenceKeypoint.new(0.2, 0.54),
			NumberSequenceKeypoint.new(0.3, 0.632),
			NumberSequenceKeypoint.new(0.4, 0.705),
			NumberSequenceKeypoint.new(0.5, 0.764),
			NumberSequenceKeypoint.new(0.6, 0.811),
			NumberSequenceKeypoint.new(0.7, 0.846),
			NumberSequenceKeypoint.new(0.8, 0.87),
			NumberSequenceKeypoint.new(0.9, 0.885),
			NumberSequenceKeypoint.new(1, 0.89),
			NumberSequenceKeypoint.new(1, 0.89)
		}),
		Speed = NumberRange.new(-0.254, 0.254),
		Texture = "rbxassetid://138210092362719",
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.137, 0.131, 0.1),
			NumberSequenceKeypoint.new(1, 1)
		}),
		ZOffset = -1
	})
}