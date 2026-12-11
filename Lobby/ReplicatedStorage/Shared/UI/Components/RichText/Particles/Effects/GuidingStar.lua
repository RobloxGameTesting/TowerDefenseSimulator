local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return {
	Create("Attachment", {
		Name = "1",
		Axis = Vector3.new(0.323, 0.354, 0.877),
		CFrame = CFrame.new(
			-3.1050415,
			-2.01860714,
			2.42602539,
			0.323311776,
			0.0829157755,
			-0.942652941,
			0.354462951,
			0.913016617,
			0.201882929,
			0.87739706,
			-0.399406642,
			0.26579845
		),
		SecondaryAxis = Vector3.new(0.0829, 0.913, -0.399),
		[Children] = { Create("Beam", {
				Name = "aurora",
				Brightness = 5,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(128, 0, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 242, 255))
				}),
				CurveSize0 = 1.85,
				CurveSize1 = 2.01,
				LightEmission = 1,
				Segments = 44,
				Texture = "rbxassetid://113929761496028",
				TextureLength = 99,
				TextureMode = Enum.TextureMode.Static,
				TextureSpeed = 0.1,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.495, 0.731),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Width0 = 2.01,
				Width1 = 2.01
			}) }
	}),
	Create("Attachment", {
		Name = "2",
		Axis = Vector3.new(0.565, 0.146, 0.812),
		CFrame = CFrame.new(
			2.2795105,
			1.11505365,
			-0.840576172,
			0.56532383,
			-0.427554637,
			-0.70541203,
			0.14622651,
			0.893581212,
			-0.424417883,
			0.811804712,
			0.136783585,
			0.567682624
		),
		SecondaryAxis = Vector3.new(-0.428, 0.894, 0.137)
	}),
	Create("Attachment", {
		Name = "3",
		Axis = Vector3.new(0.296, 0.354, -0.887),
		CFrame = CFrame.new(
			2.67570496,
			-2.12378764,
			4.13525391,
			0.296440154,
			-0.314487755,
			0.901787519,
			0.354462922,
			0.913016617,
			0.201882899,
			-0.886836648,
			0.25980404,
			0.382129043
		),
		SecondaryAxis = Vector3.new(-0.314, 0.913, 0.26),
		[Children] = { Create("Beam", {
				Name = "aurora",
				Brightness = 5,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 213, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 255, 115))
				}),
				CurveSize0 = 1.85,
				CurveSize1 = 2.01,
				LightEmission = 1,
				Segments = 44,
				Texture = "rbxassetid://113929761496028",
				TextureLength = 78,
				TextureMode = Enum.TextureMode.Static,
				TextureSpeed = 0.05,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.495, 0.731),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Width0 = 2.01,
				Width1 = 2.01
			}) }
	}),
	Create("Attachment", {
		Name = "4",
		Axis = Vector3.new(0.201, -0.193, -0.96),
		CFrame = CFrame.new(
			-2.5534668,
			1.17084217,
			-0.190307617,
			0.201219559,
			2.99840508e-9,
			0.979546249,
			-0.192903921,
			0.980417192,
			0.0396265537,
			-0.960363925,
			-0.196931943,
			0.197279111
		),
		SecondaryAxis = Vector3.new(3e-9, 0.98, -0.197)
	}),
	Create("Attachment", {
		Name = "5",
		Axis = Vector3.new(0.799, 0, 0.602),
		CFrame = CFrame.new(
			-0.376434326,
			-1.21691465,
			-2.20877719,
			0.798792005,
			0,
			-0.601607323,
			0,
			1,
			0,
			0.601607323,
			0,
			0.798792005
		),
		[Children] = { Create("Beam", {
				Name = "aurora",
				Brightness = 5,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 170, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(162, 0, 255))
				}),
				CurveSize0 = 1.85,
				CurveSize1 = 2.01,
				LightEmission = 1,
				Segments = 44,
				Texture = "rbxassetid://113929761496028",
				TextureLength = 123,
				TextureMode = Enum.TextureMode.Static,
				TextureSpeed = 0.087,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.495, 0.731),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Width0 = 2.01,
				Width1 = 2.01
			}) }
	}),
	Create("Attachment", {
		Name = "Attachment",
		CFrame = CFrame.new(0, 1.04296398, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
		[Children] = {
			Create("ParticleEmitter", {
				Name = "Star",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 119, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 119, 0))
				}),
				Lifetime = NumberRange.new(2),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 2,
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.96), NumberSequenceKeypoint.new(1, 0.96) }),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://91799157309882",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.499, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = 1
			}),
			Create("ParticleEmitter", {
				Name = "BaseSmoke",
				Acceleration = Vector3.new(0, -6.36, 0),
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 13, 31)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(43, 0, 81))
				}),
				Drag = 5,
				FlipbookFramerate = NumberRange.new(0),
				FlipbookStartRandom = true,
				Lifetime = NumberRange.new(2),
				LockedToPart = true,
				Rate = 6,
				RotSpeed = NumberRange.new(-33, 33),
				Rotation = NumberRange.new(-360, 360),
				ShapePartial = 0.4,
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1.92),
					NumberSequenceKeypoint.new(0.1, 2.34),
					NumberSequenceKeypoint.new(0.2, 2.63),
					NumberSequenceKeypoint.new(0.3, 2.82),
					NumberSequenceKeypoint.new(0.4, 2.95),
					NumberSequenceKeypoint.new(0.5, 3.04),
					NumberSequenceKeypoint.new(0.6, 3.11),
					NumberSequenceKeypoint.new(0.7, 3.15),
					NumberSequenceKeypoint.new(0.8, 3.18),
					NumberSequenceKeypoint.new(0.9, 3.2),
					NumberSequenceKeypoint.new(1, 3.2),
					NumberSequenceKeypoint.new(1, 3.2)
				}),
				Speed = NumberRange.new(0),
				SpreadAngle = Vector2.new(-360, 360),
				Texture = "rbxassetid://111406574946592",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.531, 0.575),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = -2.5
			}),
			Create("Beam", {
				Name = "Beam1",
				Brightness = 5,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 136, 0)),
					ColorSequenceKeypoint.new(0.471, Color3.fromRGB(255, 106, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 136, 0))
				}),
				FaceCamera = true,
				LightEmission = 1,
				Texture = "rbxassetid://118490352865235",
				TextureLength = 0.1,
				TextureSpeed = 0.1,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.0966, 0),
					NumberSequenceKeypoint.new(0.203, 0),
					NumberSequenceKeypoint.new(0.507, 0.875),
					NumberSequenceKeypoint.new(0.804, 0),
					NumberSequenceKeypoint.new(0.9, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Width0 = 0.64,
				Width1 = 0.64
			}),
			Create("Beam", {
				Name = "Beam2",
				Brightness = 5,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 136, 0)),
					ColorSequenceKeypoint.new(0.471, Color3.fromRGB(255, 106, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 136, 0))
				}),
				FaceCamera = true,
				LightEmission = 1,
				Texture = "rbxassetid://118490352865235",
				TextureLength = 0.1,
				TextureSpeed = 0.1,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.0966, 0),
					NumberSequenceKeypoint.new(0.203, 0),
					NumberSequenceKeypoint.new(0.507, 0.875),
					NumberSequenceKeypoint.new(0.804, 0),
					NumberSequenceKeypoint.new(0.9, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Width0 = 0.64,
				Width1 = 0.64
			})
		}
	}),
	Create("Attachment", {
		Name = "Star1",
		CFrame = CFrame.new(-1.86424255, -0.526779652, -0.587890625, 1, 0, 0, 0, 1, 0, 0, 0, 1),
		[Children] = { Create("ParticleEmitter", {
				Name = "Star",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 119, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 119, 0))
				}),
				Lifetime = NumberRange.new(1),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 4,
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.41),
					NumberSequenceKeypoint.new(0.499, 0.422, 0.121),
					NumberSequenceKeypoint.new(1, 0.41)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://96080136077173",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.499, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = 1
			}) }
	}),
	Create("Attachment", {
		Name = "Star2",
		CFrame = CFrame.new(0.70501709, -0.10255146, -1.66987324, 1, 0, 0, 0, 1, 0, 0, 0, 1),
		[Children] = {
			Create("ParticleEmitter", {
				Name = "Star",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 119, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 119, 0))
				}),
				Lifetime = NumberRange.new(1),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 4,
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.544),
					NumberSequenceKeypoint.new(0.499, 0.56, 0.16),
					NumberSequenceKeypoint.new(1, 0.544)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://96080136077173",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.499, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = 1
			}),
			Create("Beam", {
				Name = "Beam",
				Brightness = 5,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 136, 0)),
					ColorSequenceKeypoint.new(0.471, Color3.fromRGB(255, 106, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 136, 0))
				}),
				FaceCamera = true,
				LightEmission = 1,
				Texture = "rbxassetid://118490352865235",
				TextureLength = 0.1,
				TextureSpeed = 0.1,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.0966, 0),
					NumberSequenceKeypoint.new(0.203, 0),
					NumberSequenceKeypoint.new(0.507, 0.875),
					NumberSequenceKeypoint.new(0.804, 0),
					NumberSequenceKeypoint.new(0.9, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Width0 = 0.64,
				Width1 = 0.64
			})
		}
	}),
	Create("Attachment", {
		Name = "Star3",
		CFrame = CFrame.new(1.65997314, -0.424964428, -0.91558075, 1, 0, 0, 0, 1, 0, 0, 0, 1),
		[Children] = {
			Create("ParticleEmitter", {
				Name = "Star",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 119, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 119, 0))
				}),
				Lifetime = NumberRange.new(1),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 4,
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.544),
					NumberSequenceKeypoint.new(0.499, 0.56, 0.16),
					NumberSequenceKeypoint.new(1, 0.544)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://125076037702902",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.499, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = 1
			}),
			Create("Beam", {
				Name = "Beam1",
				Brightness = 5,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 136, 0)),
					ColorSequenceKeypoint.new(0.471, Color3.fromRGB(255, 106, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 136, 0))
				}),
				FaceCamera = true,
				LightEmission = 1,
				Texture = "rbxassetid://118490352865235",
				TextureLength = 0.1,
				TextureSpeed = 0.1,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.0966, 0),
					NumberSequenceKeypoint.new(0.203, 0),
					NumberSequenceKeypoint.new(0.507, 0.875),
					NumberSequenceKeypoint.new(0.804, 0),
					NumberSequenceKeypoint.new(0.9, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Width0 = 0.64,
				Width1 = 0.64
			}),
			Create("Beam", {
				Name = "Beam2",
				Brightness = 5,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 136, 0)),
					ColorSequenceKeypoint.new(0.471, Color3.fromRGB(255, 106, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 136, 0))
				}),
				FaceCamera = true,
				LightEmission = 1,
				Texture = "rbxassetid://118490352865235",
				TextureLength = 0.1,
				TextureSpeed = 0.1,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.0966, 0),
					NumberSequenceKeypoint.new(0.203, 0),
					NumberSequenceKeypoint.new(0.507, 0.875),
					NumberSequenceKeypoint.new(0.804, 0),
					NumberSequenceKeypoint.new(0.9, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Width0 = 0.64,
				Width1 = 0.64
			})
		}
	}),
	Create("Attachment", {
		Name = "Star4",
		CFrame = CFrame.new(-0.0578613281, -0.59332037, 1.42102051, 1, 0, 0, 0, 1, 0, 0, 0, 1),
		[Children] = {
			Create("ParticleEmitter", {
				Name = "Star",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 119, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 119, 0))
				}),
				Lifetime = NumberRange.new(1),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 4,
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.783),
					NumberSequenceKeypoint.new(0.499, 0.807, 0.231),
					NumberSequenceKeypoint.new(1, 0.783)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://125076037702902",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.499, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = 1
			}),
			Create("Beam", {
				Name = "Beam",
				Brightness = 5,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 136, 0)),
					ColorSequenceKeypoint.new(0.471, Color3.fromRGB(255, 106, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 136, 0))
				}),
				FaceCamera = true,
				LightEmission = 1,
				Texture = "rbxassetid://118490352865235",
				TextureLength = 0.1,
				TextureSpeed = 0.1,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.0966, 0),
					NumberSequenceKeypoint.new(0.203, 0),
					NumberSequenceKeypoint.new(0.507, 0.875),
					NumberSequenceKeypoint.new(0.804, 0),
					NumberSequenceKeypoint.new(0.9, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Width0 = 0.64,
				Width1 = 0.64
			})
		}
	}),
	Create("Attachment", {
		Name = "Star5",
		CFrame = CFrame.new(-1.19338989, 0.920497417, -0.314941406, 1, 0, 0, 0, 1, 0, 0, 0, 1),
		[Children] = { Create("ParticleEmitter", {
				Name = "Star",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 119, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 119, 0))
				}),
				Lifetime = NumberRange.new(1),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 4,
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.262),
					NumberSequenceKeypoint.new(0.499, 0.27, 0.0772),
					NumberSequenceKeypoint.new(1, 0.262)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://96080136077173",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.499, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = 1
			}) }
	}),
	Create("Attachment", {
		Name = "Star6",
		Axis = Vector3.new(0.601, 0, 0.799),
		CFrame = CFrame.new(1.1, 1.5, 1.89941406, 0.60118109, 0, -0.799112797, 0, 1, 0, 0.799112797, 0, 0.60118109),
		[Children] = { Create("ParticleEmitter", {
				Name = "Star",
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 119, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 119, 0))
				}),
				Lifetime = NumberRange.new(1),
				LightEmission = 1,
				LockedToPart = true,
				Rate = 4,
				Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.544),
					NumberSequenceKeypoint.new(0.499, 0.56, 0.16),
					NumberSequenceKeypoint.new(1, 0.544)
				}),
				Speed = NumberRange.new(0),
				Texture = "rbxassetid://96080136077173",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.499, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				ZOffset = 1
			}) }
	})
}