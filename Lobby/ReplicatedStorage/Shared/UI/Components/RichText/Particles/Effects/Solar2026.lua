local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local parent = Create("Folder", { Name = "Solar2026" })
local create = Create("ParticleEmitter", {
	Acceleration = Vector3.new(0, 3.75, 0),
	Brightness = 4,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 0.45098039507865906, 0)),
		ColorSequenceKeypoint.new(1, Color3.new(1, 0.250980406999588, 0))
	}),
	Drag = 6,
	FlipbookFramerate = NumberRange.new(0, 0),
	FlipbookStartRandom = true,
	Lifetime = NumberRange.new(0.5, 1.5),
	LightEmission = 1,
	Name = "TinyDots",
	Rate = 9,
	RotSpeed = NumberRange.new(-222, 222),
	Rotation = NumberRange.new(-360, 360),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0, 0),
		NumberSequenceKeypoint.new(0.5, 0.16606822609901428, 0.06329213082790375),
		NumberSequenceKeypoint.new(1, 0, 0)
	}),
	Speed = NumberRange.new(0, 0.5),
	SpreadAngle = Vector2.new(-360, 360),
	Texture = "rbxassetid://11800717040",
	ZOffset = 1
})

create:SetAttribute("EmitCount", 35)
local parent2 = Create("Attachment", { Name = "Attachment" })

local create2 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 0.5843137502670288, 0)),
		ColorSequenceKeypoint.new(1, Color3.new(1, 0.11764705926179886, 0))
	}),
	Lifetime = NumberRange.new(2, 2),
	LightEmission = 1,
	LockedToPart = true,
	Name = "Glow",
	Rate = 2,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.10000000149011612, 1.113612174987793, 0),
		NumberSequenceKeypoint.new(0.20000000298023224, 1.1953235864639282, 0),
		NumberSequenceKeypoint.new(0.30000001192092896, 1.261809229850769, 0),
		NumberSequenceKeypoint.new(0.4000000059604645, 1.3177976608276367, 0),
		NumberSequenceKeypoint.new(0.5, 1.3653653860092163, 0),
		NumberSequenceKeypoint.new(0.6000000238418579, 1.4055732488632202, 0),
		NumberSequenceKeypoint.new(0.699999988079071, 1.438977837562561, 0),
		NumberSequenceKeypoint.new(0.800000011920929, 1.46583890914917, 0),
		NumberSequenceKeypoint.new(0.8999999761581421, 1.4862134456634521, 0),
		NumberSequenceKeypoint.new(1, 1.5, 0),
		NumberSequenceKeypoint.new(1, 1.5, 0)
	}),
	Speed = NumberRange.new(0, 0),
	Texture = "rbxassetid://16788448905",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.49925705790519714, 0.7749999761581421, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -1
})

local create3 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 0.5490196347236633, 0)),
		ColorSequenceKeypoint.new(1, Color3.new(1, 0.5490196347236633, 0))
	}),
	Lifetime = NumberRange.new(1, 2),
	LightEmission = 1,
	LightInfluence = 1,
	LockedToPart = true,
	Name = "GlowLines",
	Rate = 5,
	Rotation = NumberRange.new(-360, 360),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.570264458656311, 0.35539209842681885),
		NumberSequenceKeypoint.new(1, 1.8329936265945435, 0.4656860828399658)
	}),
	Speed = NumberRange.new(0, 0),
	Squash = NumberSequence.new({
		NumberSequenceKeypoint.new(0, -0.8249998092651367, 0),
		NumberSequenceKeypoint.new(1, 0.75, 0)
	}),
	Texture = "rbxassetid://17104026826",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.4994232952594757, 0.625, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -3
})

create3:SetAttribute("EmitCount", 33)
local create4 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 0.8509804010391235, 0)),
		ColorSequenceKeypoint.new(0.36505192518234253, Color3.new(1, 0.812612771987915, 0)),
		ColorSequenceKeypoint.new(1, Color3.new(1, 0.2823529541492462, 0))
	}),
	Lifetime = NumberRange.new(1, 1),
	LightEmission = 1,
	LockedToPart = true,
	Name = "Glow",
	Rate = 3,
	Rotation = NumberRange.new(-360, 360),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0.5),
		NumberSequenceKeypoint.new(0.10000000149011612, 1.340836524963379, 0.5),
		NumberSequenceKeypoint.new(0.20000000298023224, 1.5859708786010742, 0.5),
		NumberSequenceKeypoint.new(0.30000001192092896, 1.7854278087615967, 0.5),
		NumberSequenceKeypoint.new(0.4000000059604645, 1.9533928632736206, 0.5),
		NumberSequenceKeypoint.new(0.5, 2.0960962772369385, 0.5),
		NumberSequenceKeypoint.new(0.6000000238418579, 2.216719627380371, 0.5),
		NumberSequenceKeypoint.new(0.699999988079071, 2.3169333934783936, 0.5),
		NumberSequenceKeypoint.new(0.800000011920929, 2.3975167274475098, 0.5),
		NumberSequenceKeypoint.new(0.8999999761581421, 2.4586400985717773, 0.5),
		NumberSequenceKeypoint.new(1, 2.5, 0.5),
		NumberSequenceKeypoint.new(1, 2.5, 0.5)
	}),
	Speed = NumberRange.new(0, 0),
	Texture = "rbxassetid://17241618949",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.49925705790519714, 0.7749999761581421, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -1
})

local create5 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 0.03350277617573738, 0)),
		ColorSequenceKeypoint.new(1, Color3.new(1, 0.7511498332023621, 0))
	}),
	Lifetime = NumberRange.new(1, 1),
	LightEmission = 0.30000001192092896,
	LockedToPart = true,
	Name = "Glow",
	Rate = 5,
	Rotation = NumberRange.new(-360, 360),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0, 0),
		NumberSequenceKeypoint.new(0.5007042288780212, 1.3436602354049683, 0.33591505885124207),
		NumberSequenceKeypoint.new(1, 0, 0)
	}),
	Speed = NumberRange.new(0, 0),
	Texture = "rbxassetid://74789878804652",
	Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0, 0), NumberSequenceKeypoint.new(1, 1, 0) }),
	ZOffset = -0.5
})

local create6 = Create("ParticleEmitter", {
	Brightness = 3,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 0.7568627595901489, 0.3333333432674408)),
		ColorSequenceKeypoint.new(1, Color3.new(1, 0.7568627595901489, 0.3333333432674408))
	}),
	Lifetime = NumberRange.new(0.5, 0.5),
	LightEmission = 1,
	LockedToPart = true,
	Name = "Sunlight",
	Rate = 7,
	Rotation = NumberRange.new(-360, 360),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 2.0322659015655518, 0),
		NumberSequenceKeypoint.new(1, 2.0322659015655518, 0)
	}),
	Speed = NumberRange.new(0.00010161329555558041, 0.00010161329555558041),
	Texture = "rbxassetid://16791780645",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.49889785051345825, 0.9473684430122375, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = 0.004999999888241291
})

local create7 = Create("ParticleEmitter", {
	Brightness = 2,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 0.29160958528518677, 0.054901961237192154)),
		ColorSequenceKeypoint.new(1, Color3.new(1, 0.29160958528518677, 0.054901961237192154))
	}),
	Lifetime = NumberRange.new(1, 1),
	LightEmission = 1,
	LockedToPart = true,
	Name = "GlowRays",
	Rate = 5,
	Rotation = NumberRange.new(-360, 360),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1.8131296634674072, 0),
		NumberSequenceKeypoint.new(1, 1.8131296634674072, 0)
	}),
	Speed = NumberRange.new(0, 0),
	Texture = "rbxassetid://84530991055853",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.5003848671913147, 0, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -0.4000000059604645
})

local create8 = Create("ParticleEmitter", {
	Brightness = 0.30000001192092896,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.4479285478591919, 0.41806668043136597, 0.25119131803512573)),
		ColorSequenceKeypoint.new(1, Color3.new(0.4479285478591919, 0.41806668043136597, 0.25119131803512573))
	}),
	Lifetime = NumberRange.new(0.6000000238418579, 0.6000000238418579),
	LightEmission = 1,
	LockedToPart = true,
	Name = "RunRing",
	Rate = 12,
	Rotation = NumberRange.new(-360, 360),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 2.029742956161499, 0),
		NumberSequenceKeypoint.new(1, 2.029742956161499, 0)
	}),
	Speed = NumberRange.new(0, 0),
	Texture = "rbxassetid://17027547873",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.2471131533384323, 1, 0),
		NumberSequenceKeypoint.new(0.4996150732040405, 0.25136613845825195, 0.19067367911338806),
		NumberSequenceKeypoint.new(0.4996150732040405, 0.7322404384613037, 0.19125676155090332),
		NumberSequenceKeypoint.new(0.5989222526550293, 1, 0),
		NumberSequenceKeypoint.new(0.7297921180725098, 1, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	})
})

local create9 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.11372549086809158, 0.01568627543747425, 0.0117647061124444)),
		ColorSequenceKeypoint.new(1, Color3.new(0.11372549086809158, 0.01568627543747425, 0.0117647061124444))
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
		NumberSequenceKeypoint.new(0, 0.45494991540908813, 0.15164998173713684),
		NumberSequenceKeypoint.new(0.10000000149011612, 0.5932626128196716, 0.15164998173713684),
		NumberSequenceKeypoint.new(0.20000000298023224, 0.6899282336235046, 0.15164998173713684),
		NumberSequenceKeypoint.new(0.30000001192092896, 0.7659099102020264, 0.15164998173713684),
		NumberSequenceKeypoint.new(0.4000000059604645, 0.8274071216583252, 0.15164998173713684),
		NumberSequenceKeypoint.new(0.5, 0.8772256970405579, 0.15164998173713684),
		NumberSequenceKeypoint.new(0.6000000238418579, 0.9168606996536255, 0.15164998173713684),
		NumberSequenceKeypoint.new(0.699999988079071, 0.9471617341041565, 0.15164998173713684),
		NumberSequenceKeypoint.new(0.800000011920929, 0.9686082005500793, 0.15164998173713684),
		NumberSequenceKeypoint.new(0.8999999761581421, 0.9814397692680359, 0.15164998173713684),
		NumberSequenceKeypoint.new(1, 0.9857248067855835, 0.15164998173713684),
		NumberSequenceKeypoint.new(1, 0.9857248067855835, 0.15164998173713684)
	}),
	Speed = NumberRange.new(0.03791249543428421, 0.18956248462200165),
	SpreadAngle = Vector2.new(-360, 360),
	Texture = "rbxassetid://11881355186",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.4970282316207886, 0.46875, 0.11250001192092896),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -3.0999999046325684
})

create9:SetAttribute("EmitCount", 25)
create.Parent = parent
parent2.Parent = parent
create2.Parent = parent2
create3.Parent = parent2
create4.Parent = parent2
create5.Parent = parent2
create6.Parent = parent2
create7.Parent = parent2
create8.Parent = parent2
create9.Parent = parent

return parent