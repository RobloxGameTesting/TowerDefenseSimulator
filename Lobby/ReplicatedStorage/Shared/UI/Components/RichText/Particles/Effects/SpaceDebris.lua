local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local parent = Create("Folder", { Name = "SpaceDebris" })
local create = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 0.5843137502670288, 0)),
		ColorSequenceKeypoint.new(1, Color3.new(1, 0.20000000298023224, 0))
	}),
	Drag = 2,
	FlipbookFramerate = NumberRange.new(0, 0),
	FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
	FlipbookStartRandom = true,
	Lifetime = NumberRange.new(1, 2),
	LightEmission = 1,
	Name = "Stars",
	Rate = 4,
	RotSpeed = NumberRange.new(-222, 222),
	Rotation = NumberRange.new(-360, 360),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0, 0),
		NumberSequenceKeypoint.new(0.5, 0.33213645219802856, 0.1265842616558075),
		NumberSequenceKeypoint.new(1, 0, 0)
	}),
	Speed = NumberRange.new(1, 2),
	SpreadAngle = Vector2.new(-360, 360),
	Texture = "rbxassetid://18292946526"
})

create:SetAttribute("EmitCount", 35)
local create2 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 0.5843137502670288, 0)),
		ColorSequenceKeypoint.new(0.49480971693992615, Color3.new(1, 0.9137254953384399, 0.5764706134796143)),
		ColorSequenceKeypoint.new(1, Color3.new(1, 0.5843137502670288, 0))
	}),
	Drag = 6,
	FlipbookFramerate = NumberRange.new(0, 0),
	FlipbookStartRandom = true,
	Lifetime = NumberRange.new(2, 4),
	LightEmission = 1,
	LightInfluence = 1,
	Name = "TinyDots",
	Rate = 4,
	RotSpeed = NumberRange.new(-222, 222),
	Rotation = NumberRange.new(-360, 360),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0, 0),
		NumberSequenceKeypoint.new(0.5, 0.6642729043960571, 0.253168523311615),
		NumberSequenceKeypoint.new(1, 0, 0)
	}),
	Speed = NumberRange.new(0, 2),
	SpreadAngle = Vector2.new(-360, 360),
	Texture = "rbxassetid://11800717040",
	ZOffset = 1
})

create2:SetAttribute("EmitCount", 35)
local parent2 = Create("Attachment", { Name = "Attachment" })

local create3 = Create("ParticleEmitter", {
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

local create4 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.6509804129600525, 0.4000000059604645, 1)),
		ColorSequenceKeypoint.new(1, Color3.new(0.6509804129600525, 0.4000000059604645, 1))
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

create4:SetAttribute("EmitCount", 33)
local create5 = Create("ParticleEmitter", {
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
		NumberSequenceKeypoint.new(0, 1.1539136171340942, 0),
		NumberSequenceKeypoint.new(0.10000000149011612, 1.2850122451782227, 0),
		NumberSequenceKeypoint.new(0.20000000298023224, 1.3793001174926758, 0),
		NumberSequenceKeypoint.new(0.30000001192092896, 1.4560188055038452, 0),
		NumberSequenceKeypoint.new(0.4000000059604645, 1.5206246376037598, 0),
		NumberSequenceKeypoint.new(0.5, 1.5755136013031006, 0),
		NumberSequenceKeypoint.new(0.6000000238418579, 1.6219100952148438, 0),
		NumberSequenceKeypoint.new(0.699999988079071, 1.6604560613632202, 0),
		NumberSequenceKeypoint.new(0.800000011920929, 1.6914514303207397, 0),
		NumberSequenceKeypoint.new(0.8999999761581421, 1.7149618864059448, 0),
		NumberSequenceKeypoint.new(1, 1.7308703660964966, 0),
		NumberSequenceKeypoint.new(1, 1.7308703660964966, 0)
	}),
	Speed = NumberRange.new(0, 0),
	Texture = "rbxassetid://78124206074593",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.49925705790519714, 0.7749999761581421, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -1
})

local create6 = Create("ParticleEmitter", {
	Brightness = 2,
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
		NumberSequenceKeypoint.new(0, 0.8013553023338318, 0),
		NumberSequenceKeypoint.new(0.10000000149011612, 0.89239901304245, 0),
		NumberSequenceKeypoint.new(0.20000000298023224, 0.957878828048706, 0),
		NumberSequenceKeypoint.new(0.30000001192092896, 1.011157512664795, 0),
		NumberSequenceKeypoint.new(0.4000000059604645, 1.0560240745544434, 0),
		NumberSequenceKeypoint.new(0.5, 1.0941426753997803, 0),
		NumberSequenceKeypoint.new(0.6000000238418579, 1.1263635158538818, 0),
		NumberSequenceKeypoint.new(0.699999988079071, 1.153132438659668, 0),
		NumberSequenceKeypoint.new(0.800000011920929, 1.1746577024459839, 0),
		NumberSequenceKeypoint.new(0.8999999761581421, 1.1909849643707275, 0),
		NumberSequenceKeypoint.new(1, 1.2020329236984253, 0),
		NumberSequenceKeypoint.new(1, 1.2020329236984253, 0)
	}),
	Speed = NumberRange.new(0, 0),
	Texture = "rbxassetid://119315619459090",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.49925705790519714, 0.7749999761581421, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -1
})

local create7 = Create("ParticleEmitter", {
	Brightness = 5,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.6235294342041016, 0.43529412150382996, 1)),
		ColorSequenceKeypoint.new(1, Color3.new(0.6235294342041016, 0.43529412150382996, 1))
	}),
	Drag = 2,
	FlipbookFramerate = NumberRange.new(0, 0),
	FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
	FlipbookStartRandom = true,
	Lifetime = NumberRange.new(1, 2),
	LightEmission = 0.30000001192092896,
	Name = "Stars2",
	Rate = 4,
	RotSpeed = NumberRange.new(-222, 222),
	Rotation = NumberRange.new(-360, 360),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0, 0),
		NumberSequenceKeypoint.new(0.5, 0.22557128965854645, 0.08597000688314438),
		NumberSequenceKeypoint.new(1, 0, 0)
	}),
	Speed = NumberRange.new(0.6791524291038513, 1.3583048582077026),
	SpreadAngle = Vector2.new(-360, 360),
	Texture = "rbxassetid://92357974729723"
})

create7:SetAttribute("EmitCount", 35)
create.Parent = parent
create2.Parent = parent
parent2.Parent = parent
create3.Parent = parent2
create4.Parent = parent2
create5.Parent = parent2
create6.Parent = parent2
create7.Parent = parent

return parent