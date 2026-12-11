local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local parent = Create("Folder", { Name = "Stardust" })
local create = Create("ParticleEmitter", {
	Brightness = 4,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.615686297416687, 0, 1)),
		ColorSequenceKeypoint.new(0.1574394553899765, Color3.new(0.20000000298023224, 0, 1)),
		ColorSequenceKeypoint.new(0.46712803840637207, Color3.new(0.6980392336845398, 0.6431372761726379, 1)),
		ColorSequenceKeypoint.new(0.7854671478271484, Color3.new(1, 0, 0.6000000238418579)),
		ColorSequenceKeypoint.new(1, Color3.new(0.615686297416687, 0, 1))
	}),
	Drag = 3,
	FlipbookFramerate = NumberRange.new(0, 0),
	FlipbookStartRandom = true,
	Lifetime = NumberRange.new(4, 7),
	LockedToPart = true,
	Name = "StarCluster",
	Rate = 4,
	RotSpeed = NumberRange.new(-5, 5),
	Rotation = NumberRange.new(-360, 360),
	Shape = Enum.ParticleEmitterShape.Sphere,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.6837879419326782, 0.2486501783132553),
		NumberSequenceKeypoint.new(0.10000000149011612, 0.7315874099731445, 0.2486501783132553),
		NumberSequenceKeypoint.new(0.20000000298023224, 0.7665595412254333, 0.2486501783132553),
		NumberSequenceKeypoint.new(0.30000001192092896, 0.7934248447418213, 0.2486501783132553),
		NumberSequenceKeypoint.new(0.4000000059604645, 0.8144949078559875, 0.2486501783132553),
		NumberSequenceKeypoint.new(0.5, 0.8311131596565247, 0.2486501783132553),
		NumberSequenceKeypoint.new(0.6000000238418579, 0.8441459536552429, 0.2486501783132553),
		NumberSequenceKeypoint.new(0.699999988079071, 0.8541922569274902, 0.2486501783132553),
		NumberSequenceKeypoint.new(0.800000011920929, 0.8616882562637329, 0.2486501783132553),
		NumberSequenceKeypoint.new(0.8999999761581421, 0.8669637441635132, 0.2486501783132553),
		NumberSequenceKeypoint.new(1, 0.870275616645813, 0.2486501783132553),
		NumberSequenceKeypoint.new(1, 0.870275616645813, 0.2486501783132553)
	}),
	Speed = NumberRange.new(0.06216254457831383, 0.31081274151802063),
	SpreadAngle = Vector2.new(-360, 360),
	Texture = "rbxassetid://17696603161",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.4970282316207886, 0.46875, 0.11250001192092896),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = 2.5
})

create:SetAttribute("EmitCount", 25)
local create2 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0, 0.6509804129600525, 1)),
		ColorSequenceKeypoint.new(0.4792387783527374, Color3.new(0.3176470696926117, 0, 1)),
		ColorSequenceKeypoint.new(1, Color3.new(0.9686274528503418, 0, 1))
	}),
	Drag = 6,
	Lifetime = NumberRange.new(3, 5),
	LightEmission = 1,
	LightInfluence = 1,
	LockedToPart = true,
	Name = "BlueDots",
	Rate = 4,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0, 0),
		NumberSequenceKeypoint.new(0.3440803289413452, 0.04733741283416748, 0.02477378584444523),
		NumberSequenceKeypoint.new(0.3520084619522095, 0.207100510597229, 0.07275813072919846),
		NumberSequenceKeypoint.new(0.36205074191093445, 0.05917161703109741, 0.02606765553355217),
		NumberSequenceKeypoint.new(0.5, 0.07200000435113907, 0.036000002175569534),
		NumberSequenceKeypoint.new(0.7996828556060791, 0.03550291061401367, 0.014422835782170296),
		NumberSequenceKeypoint.new(0.8250528573989868, 0.09467452764511108, 0.048099108040332794),
		NumberSequenceKeypoint.new(0.853065550327301, 0.017751455307006836, 0.010579281486570835),
		NumberSequenceKeypoint.new(0.8990486264228821, 0.017751455307006836, 0.007268499583005905),
		NumberSequenceKeypoint.new(1, 0, 0)
	}),
	Speed = NumberRange.new(-1.5, 1.5),
	SpreadAngle = Vector2.new(-360, 360),
	Texture = "rbxassetid://11104003043",
	ZOffset = -0.6000000238418579
})

local create3 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 0.47058823704719543, 0.09019608050584793)),
		ColorSequenceKeypoint.new(0.5008319616317749, Color3.new(0.125490203499794, 0.6509804129600525, 1)),
		ColorSequenceKeypoint.new(0.5074875354766846, Color3.new(1, 0.47058823704719543, 0.09019608050584793)),
		ColorSequenceKeypoint.new(1, Color3.new(1, 0.47058823704719543, 0.09019608050584793))
	}),
	Drag = 6,
	Lifetime = NumberRange.new(2, 3),
	LightEmission = 1,
	LightInfluence = 1,
	LockedToPart = true,
	Name = "Stars",
	Rate = 4,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0, 0),
		NumberSequenceKeypoint.new(0.30000001192092896, 0, 0),
		NumberSequenceKeypoint.new(0.4000000059604645, 0.2486501783132553, 0.12432508915662766),
		NumberSequenceKeypoint.new(0.5, 0, 0),
		NumberSequenceKeypoint.new(0.699999988079071, 0, 0),
		NumberSequenceKeypoint.new(0.800000011920929, 0.12432508915662766, 0.07459505647420883),
		NumberSequenceKeypoint.new(0.8999999761581421, 0, 0),
		NumberSequenceKeypoint.new(1, 0, 0)
	}),
	Speed = NumberRange.new(1.4919010400772095, 3.978402853012085),
	SpreadAngle = Vector2.new(-360, 360),
	Texture = "rbxassetid://10736911266"
})

local create4 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0, 0.2549019753932953, 0.5686274766921997)),
		ColorSequenceKeypoint.new(1, Color3.new(0, 0.0117647061124444, 0.06666667014360428))
	}),
	Drag = 3,
	FlipbookFramerate = NumberRange.new(0, 0),
	FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
	FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
	FlipbookStartRandom = true,
	Lifetime = NumberRange.new(2, 3),
	LightEmission = 0.10000000149011612,
	LockedToPart = true,
	Name = "BackgroundSmoke",
	Rate = 16,
	RotSpeed = NumberRange.new(-33, 33),
	Rotation = NumberRange.new(-360, 360),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.35973691940307617, 0.11991231143474579),
		NumberSequenceKeypoint.new(0.10000000149011612, 0.4691031873226166, 0.11991231143474579),
		NumberSequenceKeypoint.new(0.20000000298023224, 0.5455384254455566, 0.11991231143474579),
		NumberSequenceKeypoint.new(0.30000001192092896, 0.6056184768676758, 0.11991231143474579),
		NumberSequenceKeypoint.new(0.4000000059604645, 0.6542453765869141, 0.11991231143474579),
		NumberSequenceKeypoint.new(0.5, 0.6936378479003906, 0.11991231143474579),
		NumberSequenceKeypoint.new(0.6000000238418579, 0.724977970123291, 0.11991231143474579),
		NumberSequenceKeypoint.new(0.699999988079071, 0.7489375472068787, 0.11991231143474579),
		NumberSequenceKeypoint.new(0.800000011920929, 0.7658956050872803, 0.11991231143474579),
		NumberSequenceKeypoint.new(0.8999999761581421, 0.7760416865348816, 0.11991231143474579),
		NumberSequenceKeypoint.new(1, 0.7794300317764282, 0.11991231143474579),
		NumberSequenceKeypoint.new(1, 0.7794300317764282, 0.11991231143474579)
	}),
	Speed = NumberRange.new(0.029978077858686447, 0.14989039301872253),
	SpreadAngle = Vector2.new(-360, 360),
	Texture = "rbxassetid://17285277195",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.4970282316207886, 0.46875, 0.11250001192092896),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -1
})

create4:SetAttribute("EmitCount", 25)
local create5 = Create("ParticleEmitter", {
	Acceleration = Vector3.new(0, -0.7459505, 0),
	Brightness = 12,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.9372549057006836, 0.6274510025978088, 1)),
		ColorSequenceKeypoint.new(
			0.24221454560756683,
			Color3.new(0.8932152986526489, 0.0012212498113512993, 0.9297781586647034)
		),
		ColorSequenceKeypoint.new(1, Color3.new(0, 0.01568627543747425, 0.09803921729326248))
	}),
	Drag = 8,
	FlipbookFramerate = NumberRange.new(0, 0),
	FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
	FlipbookStartRandom = true,
	Lifetime = NumberRange.new(0.30000001192092896, 0.5),
	LightEmission = 1,
	Name = "ShootingStar",
	Orientation = Enum.ParticleOrientation.VelocityParallel,
	Rate = 2,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2486501783132553, 0.12432508915662766),
		NumberSequenceKeypoint.new(0.10000000149011612, 0.183855339884758, 0.12432508915662766),
		NumberSequenceKeypoint.new(0.20000000298023224, 0.13857075572013855, 0.12432508915662766),
		NumberSequenceKeypoint.new(0.30000001192092896, 0.10297589749097824, 0.10297589749097824),
		NumberSequenceKeypoint.new(0.4000000059604645, 0.07416654378175735, 0.07416654378175735),
		NumberSequenceKeypoint.new(0.5, 0.050828173756599426, 0.050828173756599426),
		NumberSequenceKeypoint.new(0.6000000238418579, 0.03226051107048988, 0.03226051107048988),
		NumberSequenceKeypoint.new(0.699999988079071, 0.01806548237800598, 0.01806548237800598),
		NumberSequenceKeypoint.new(0.800000011920929, 0.00801856443285942, 0.00801856443285942),
		NumberSequenceKeypoint.new(0.8999999761581421, 0.0020074360072612762, 0.0020074360072612762),
		NumberSequenceKeypoint.new(1, 0, 0)
	}),
	Speed = NumberRange.new(3, 5),
	SpreadAngle = Vector2.new(-360, 360),
	Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, -1, 0), NumberSequenceKeypoint.new(1, -1, 0) }),
	Texture = "rbxassetid://17656701266"
})

local create6 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.01568627543747425, 0.03921568766236305, 0.11372549086809158)),
		ColorSequenceKeypoint.new(1, Color3.new(0.01568627543747425, 0.03921568766236305, 0.11372549086809158))
	}),
	Drag = 3,
	FlipbookFramerate = NumberRange.new(0, 0),
	FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
	FlipbookStartRandom = true,
	Lifetime = NumberRange.new(2, 3),
	LightEmission = 0.10000000149011612,
	LockedToPart = true,
	Name = "BackgroundSmoke",
	Rate = 16,
	RotSpeed = NumberRange.new(-33, 33),
	Rotation = NumberRange.new(-360, 360),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5180211663246155, 0.17267373204231262),
		NumberSequenceKeypoint.new(0.10000000149011612, 0.6755086183547974, 0.17267373204231262),
		NumberSequenceKeypoint.new(0.20000000298023224, 0.7855753302574158, 0.17267373204231262),
		NumberSequenceKeypoint.new(0.30000001192092896, 0.8720905780792236, 0.17267373204231262),
		NumberSequenceKeypoint.new(0.4000000059604645, 0.9421133399009705, 0.17267373204231262),
		NumberSequenceKeypoint.new(0.5, 0.998838484287262, 0.17267373204231262),
		NumberSequenceKeypoint.new(0.6000000238418579, 1.0439682006835938, 0.17267373204231262),
		NumberSequenceKeypoint.new(0.699999988079071, 1.07846999168396, 0.17267373204231262),
		NumberSequenceKeypoint.new(0.800000011920929, 1.1028896570205688, 0.17267373204231262),
		NumberSequenceKeypoint.new(0.8999999761581421, 1.1175000667572021, 0.17267373204231262),
		NumberSequenceKeypoint.new(1, 1.122379183769226, 0.17267373204231262),
		NumberSequenceKeypoint.new(1, 1.122379183769226, 0.17267373204231262)
	}),
	Speed = NumberRange.new(0.043168433010578156, 0.21584217250347137),
	SpreadAngle = Vector2.new(-360, 360),
	Texture = "rbxassetid://11881355186",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.4970282316207886, 0.46875, 0.11250001192092896),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -3
})

create6:SetAttribute("EmitCount", 25)
create.Parent = parent
create2.Parent = parent
create3.Parent = parent
create4.Parent = parent
create5.Parent = parent
create6.Parent = parent

return parent