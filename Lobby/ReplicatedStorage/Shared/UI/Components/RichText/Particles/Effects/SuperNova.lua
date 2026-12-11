local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local parent = Create("Folder", { Name = "SuperNova" })
local create = Create("ParticleEmitter", {
	Acceleration = Vector3.new(0, 0.057194833, 0),
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.18750658631324768, 0, 0.21176470816135406)),
		ColorSequenceKeypoint.new(1, Color3.new(0.02998119406402111, 0, 0.06666667014360428))
	}),
	Drag = 3,
	FlipbookFramerate = NumberRange.new(0, 0),
	FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
	FlipbookStartRandom = true,
	Lifetime = NumberRange.new(2, 3),
	LightEmission = 0.10000000149011612,
	LockedToPart = true,
	Name = "BackgroundSmoke",
	Rate = 6,
	RotSpeed = NumberRange.new(-33, 33),
	Rotation = NumberRange.new(-360, 360),
	Shape = Enum.ParticleEmitterShape.Sphere,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5719482898712158, 0),
		NumberSequenceKeypoint.new(0.10000000149011612, 0.8790019750595093, 0),
		NumberSequenceKeypoint.new(0.20000000298023224, 1.0694810152053833, 0),
		NumberSequenceKeypoint.new(0.30000001192092896, 1.2165600061416626, 0),
		NumberSequenceKeypoint.new(0.4000000059604645, 1.3369054794311523, 0),
		NumberSequenceKeypoint.new(0.5, 1.4374090433120728, 0),
		NumberSequenceKeypoint.new(0.6000000238418579, 1.5214979648590088, 0),
		NumberSequenceKeypoint.new(0.699999988079071, 1.5909423828125, 0),
		NumberSequenceKeypoint.new(0.800000011920929, 1.6465322971343994, 0),
		NumberSequenceKeypoint.new(0.8999999761581421, 1.6883492469787598, 0),
		NumberSequenceKeypoint.new(1, 1.715844988822937, 0),
		NumberSequenceKeypoint.new(1, 1.715844988822937, 0)
	}),
	Speed = NumberRange.new(0, 0.5719482898712158),
	Texture = "rbxassetid://11881355186",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.4994376003742218, 0.2437499761581421, 0.11250001192092896),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -1
})

create:SetAttribute("EmitCount", 25)
local create2 = Create("ParticleEmitter", {
	Acceleration = Vector3.new(0, 0.26893464, 0),
	Brightness = 12,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.13502298295497894, 0, 0.18431372940540314)),
		ColorSequenceKeypoint.new(0.3512110710144043, Color3.new(0.18431372940540314, 0, 0.15517310798168182)),
		ColorSequenceKeypoint.new(1, Color3.new(0.08235294371843338, 0, 0.07392173260450363))
	}),
	Drag = 8,
	EmissionDirection = Enum.NormalId.Bottom,
	FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
	FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
	Lifetime = NumberRange.new(2, 4),
	LightEmission = 1,
	LockedToPart = true,
	Name = "DarkFlip",
	Rate = 5,
	RotSpeed = NumberRange.new(-66, 66),
	Rotation = NumberRange.new(-360, 360),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.8068038821220398, 0.5378692746162415),
		NumberSequenceKeypoint.new(0.10000000149011612, 1.2585692405700684, 0.5378692746162415),
		NumberSequenceKeypoint.new(0.20000000298023224, 1.4981777667999268, 0.5378692746162415),
		NumberSequenceKeypoint.new(0.30000001192092896, 1.6716676950454712, 0.5378692746162415),
		NumberSequenceKeypoint.new(0.4000000059604645, 1.8047635555267334, 0.5378692746162415),
		NumberSequenceKeypoint.new(0.5, 1.9087154865264893, 0.5378692746162415),
		NumberSequenceKeypoint.new(0.6000000238418579, 1.989846110343933, 0.5378692746162415),
		NumberSequenceKeypoint.new(0.699999988079071, 2.0522100925445557, 0.5378692746162415),
		NumberSequenceKeypoint.new(0.800000011920929, 2.098630666732788, 0.5378692746162415),
		NumberSequenceKeypoint.new(0.8999999761581421, 2.1311872005462646, 0.5378692746162415),
		NumberSequenceKeypoint.new(1, 2.151477098464966, 0.5378692746162415)
	}),
	Speed = NumberRange.new(1.3446731567382812, 4.034019470214844),
	SpreadAngle = Vector2.new(90, 90),
	Texture = "rbxassetid://15908869753",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.50104820728302, 0.6872037649154663, 0.04265403747558594),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -1.5
})

create2:SetAttribute("EmitCount", 22)
create2:SetAttribute("EmitDelay", 0)
local create3 = Create("ParticleEmitter", {
	Brightness = 4,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.8484959602355957, 0.615686297416687, 1)),
		ColorSequenceKeypoint.new(1, Color3.new(0.8484959602355957, 0.615686297416687, 1))
	}),
	Drag = 1,
	FlipbookFramerate = NumberRange.new(0, 0),
	FlipbookStartRandom = true,
	Lifetime = NumberRange.new(1, 2),
	LockedToPart = true,
	Name = "StarCluster",
	Rate = 8,
	RotSpeed = NumberRange.new(-3, 3),
	Rotation = NumberRange.new(-360, 360),
	Shape = Enum.ParticleEmitterShape.Sphere,
	ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5010132193565369, 0.18218663334846497),
		NumberSequenceKeypoint.new(0.10000000149011612, 0.53603595495224, 0.18218663334846497),
		NumberSequenceKeypoint.new(0.20000000298023224, 0.5616601705551147, 0.18218663334846497),
		NumberSequenceKeypoint.new(0.30000001192092896, 0.581344485282898, 0.18218663334846497),
		NumberSequenceKeypoint.new(0.4000000059604645, 0.5967825055122375, 0.18218663334846497),
		NumberSequenceKeypoint.new(0.5, 0.6089587807655334, 0.18218663334846497),
		NumberSequenceKeypoint.new(0.6000000238418579, 0.6185079216957092, 0.18218663334846497),
		NumberSequenceKeypoint.new(0.699999988079071, 0.6258689761161804, 0.18218663334846497),
		NumberSequenceKeypoint.new(0.800000011920929, 0.6313612461090088, 0.18218663334846497),
		NumberSequenceKeypoint.new(0.8999999761581421, 0.6352266073226929, 0.18218663334846497),
		NumberSequenceKeypoint.new(1, 0.6376532316207886, 0.18218663334846497),
		NumberSequenceKeypoint.new(1, 0.6376532316207886, 0.18218663334846497)
	}),
	Speed = NumberRange.new(0.11438966542482376, 0.22877933084964752),
	Texture = "rbxassetid://17696603161",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.4970282316207886, 0.46875, 0.11250001192092896),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = 2.5
})

create3:SetAttribute("EmitCount", 25)
local create4 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 0.0235294122248888, 0.7454081177711487)),
		ColorSequenceKeypoint.new(0.5008319616317749, Color3.new(0.1476079523563385, 0.125490203499794, 1)),
		ColorSequenceKeypoint.new(0.5074875354766846, Color3.new(1, 0.10854138433933258, 0)),
		ColorSequenceKeypoint.new(1, Color3.new(0.9597030282020569, 1, 0.09019608050584793))
	}),
	Drag = 12,
	Lifetime = NumberRange.new(2, 4),
	LightEmission = 1,
	LightInfluence = 1,
	LockedToPart = true,
	Name = "Stars2",
	Rate = 3,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0, 0),
		NumberSequenceKeypoint.new(0.30000001192092896, 0, 0),
		NumberSequenceKeypoint.new(0.4000000059604645, 0.2859741449356079, 0.14298707246780396),
		NumberSequenceKeypoint.new(0.5, 0, 0),
		NumberSequenceKeypoint.new(0.699999988079071, 0, 0),
		NumberSequenceKeypoint.new(0.800000011920929, 0.14298707246780396, 0.08579225093126297),
		NumberSequenceKeypoint.new(0.8999999761581421, 0, 0),
		NumberSequenceKeypoint.new(1, 0, 0)
	}),
	Speed = NumberRange.new(1.715844988822937, 4.575586318969727),
	SpreadAngle = Vector2.new(-360, 360),
	Texture = "rbxassetid://16815709936",
	ZOffset = 1.5
})

local create5 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.895919144153595, 0.7215686440467834, 1)),
		ColorSequenceKeypoint.new(1, Color3.new(1, 0, 0.9581252336502075))
	}),
	Drag = 12,
	Lifetime = NumberRange.new(2, 4),
	LightEmission = 1,
	LockedToPart = true,
	Name = "Stars3",
	Rate = 3,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0, 0),
		NumberSequenceKeypoint.new(0.30000001192092896, 0, 0),
		NumberSequenceKeypoint.new(0.4000000059604645, 0.2859741449356079, 0.14298707246780396),
		NumberSequenceKeypoint.new(0.5, 0, 0),
		NumberSequenceKeypoint.new(0.699999988079071, 0, 0),
		NumberSequenceKeypoint.new(0.800000011920929, 0.14298707246780396, 0.08579225093126297),
		NumberSequenceKeypoint.new(0.8999999761581421, 0, 0),
		NumberSequenceKeypoint.new(1, 0, 0)
	}),
	Speed = NumberRange.new(1.715844988822937, 4.575586318969727),
	SpreadAngle = Vector2.new(-360, 360),
	Texture = "rbxassetid://16815709936",
	ZOffset = 1.5
})

local create6 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.8545578718185425, 1, 0.2980392277240753)),
		ColorSequenceKeypoint.new(1, Color3.new(1, 0.9948159456253052, 0))
	}),
	Drag = 6,
	Lifetime = NumberRange.new(3, 5),
	LightEmission = 1,
	LightInfluence = 1,
	LockedToPart = true,
	Name = "TinySparkles",
	Rate = 4,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0, 0),
		NumberSequenceKeypoint.new(0.30000001192092896, 0, 0),
		NumberSequenceKeypoint.new(0.4000000059604645, 0.2859741449356079, 0.07149353623390198),
		NumberSequenceKeypoint.new(0.5, 0, 0),
		NumberSequenceKeypoint.new(0.6010000109672546, 0.08579225093126297, 0.07149353623390198),
		NumberSequenceKeypoint.new(0.699999988079071, 0, 0),
		NumberSequenceKeypoint.new(0.800000011920929, 0.14298707246780396, 0.07149353623390198),
		NumberSequenceKeypoint.new(0.8999999761581421, 0, 0),
		NumberSequenceKeypoint.new(1, 0, 0)
	}),
	Speed = NumberRange.new(1.715844988822937, 4.575586318969727),
	SpreadAngle = Vector2.new(-360, 360),
	Texture = "rbxassetid://10888718050"
})

local parent2 = Create("Attachment", {
	CFrame = CFrame.new(
		-1.26123046875,
		-0.19677114486694336,
		-0.06256103515625,
		0.9659731388092041,
		0.24496906995773315,
		0.08298303186893463,
		-0.25864267349243164,
		0.9149051904678345,
		0.30992332100868225,
		1.4901162970204496e-8,
		-0.3208405077457428,
		0.9471333026885986
	),
	Name = "Attachment"
})

local create7 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 0.2823529541492462, 0)),
		ColorSequenceKeypoint.new(1, Color3.new(1, 0.2823529541492462, 0))
	}),
	Lifetime = NumberRange.new(1, 2),
	LightEmission = 1,
	LockedToPart = true,
	Name = "ParticleEmitter",
	Orientation = Enum.ParticleOrientation.VelocityParallel,
	Rate = 6,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0, 0),
		NumberSequenceKeypoint.new(0.10000000149011612, 0.10070087760686874, 0),
		NumberSequenceKeypoint.new(0.20000000298023224, 0.19733723998069763, 0),
		NumberSequenceKeypoint.new(0.30000001192092896, 0.29495421051979065, 0),
		NumberSequenceKeypoint.new(0.4000000059604645, 0.39649659395217896, 0),
		NumberSequenceKeypoint.new(0.5, 0.50444096326828, 0),
		NumberSequenceKeypoint.new(0.6000000238418579, 0.6214707493782043, 0),
		NumberSequenceKeypoint.new(0.699999988079071, 0.7510607838630676, 0),
		NumberSequenceKeypoint.new(0.800000011920929, 0.8983962535858154, 0),
		NumberSequenceKeypoint.new(0.8999999761581421, 1.072440266609192, 0),
		NumberSequenceKeypoint.new(1, 1.2922823429107666, 0)
	}),
	Speed = NumberRange.new(0.0012922824826091528, 0.0012922824826091528),
	Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.75, 0), NumberSequenceKeypoint.new(1, 0.75, 0) }),
	Texture = "rbxassetid://16796626256",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.2620545029640198, 0, 0),
		NumberSequenceKeypoint.new(0.32914045453071594, 1, 0),
		NumberSequenceKeypoint.new(0.33542975783348083, 0, 0),
		NumberSequenceKeypoint.new(0.35918936133384705, 1, 0),
		NumberSequenceKeypoint.new(0.4360587000846863, 0, 0),
		NumberSequenceKeypoint.new(0.6002795100212097, 0, 0),
		NumberSequenceKeypoint.new(0.6806429028511047, 1, 0),
		NumberSequenceKeypoint.new(0.7176799178123474, 1, 0),
		NumberSequenceKeypoint.new(0.8064290881156921, 0, 0),
		NumberSequenceKeypoint.new(0.903563916683197, 0, 0),
		NumberSequenceKeypoint.new(0.9615653157234192, 1, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = 0.009999999776482582
})

local create8 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.23529411852359772, 0.13333334028720856, 0.40784314274787903)),
		ColorSequenceKeypoint.new(1, Color3.new(0.21960784494876862, 0.5254902243614197, 0.9254902005195618))
	}),
	Lifetime = NumberRange.new(1.600000023841858, 2.4000000953674316),
	LightEmission = 0.5,
	LockedToPart = true,
	Name = "Coscmic1",
	Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
	Rate = 4,
	RotSpeed = NumberRange.new(33, 66),
	Rotation = NumberRange.new(-360, 360),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 3.0230751037597656, 0.10796697437763214),
		NumberSequenceKeypoint.new(0.10000000149011612, 2.377019166946411, 0.10796697437763214),
		NumberSequenceKeypoint.new(0.20000000298023224, 1.9354782104492188, 0.10796697437763214),
		NumberSequenceKeypoint.new(0.30000001192092896, 1.5892326831817627, 0.10796697437763214),
		NumberSequenceKeypoint.new(0.4000000059604645, 1.3047864437103271, 0.10796697437763214),
		NumberSequenceKeypoint.new(0.5, 1.0671414136886597, 0.10796697437763214),
		NumberSequenceKeypoint.new(0.6000000238418579, 0.8687011003494263, 0.10796697437763214),
		NumberSequenceKeypoint.new(0.699999988079071, 0.7057743072509766, 0.10796697437763214),
		NumberSequenceKeypoint.new(0.800000011920929, 0.5773106217384338, 0.10796697437763214),
		NumberSequenceKeypoint.new(0.8999999761581421, 0.4846207797527313, 0.10796697437763214),
		NumberSequenceKeypoint.new(1, 0.43186789751052856, 0.10796697437763214)
	}),
	Speed = NumberRange.new(0.0004318679275456816, 0.0004318679275456816),
	SpreadAngle = Vector2.new(-5, 5),
	Texture = "rbxassetid://16880810210",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.09881129115819931, 1, 0),
		NumberSequenceKeypoint.new(0.4933135211467743, 0, 0),
		NumberSequenceKeypoint.new(0.7971767783164978, 0, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	})
})

local create9 = Create("ParticleEmitter", {
	Brightness = 2,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.40784314274787903, 0.2705882489681244, 0.054901961237192154)),
		ColorSequenceKeypoint.new(1, Color3.new(1, 0.6549019813537598, 0.13333334028720856))
	}),
	Lifetime = NumberRange.new(1.600000023841858, 2.4000000953674316),
	LightEmission = 1,
	LockedToPart = true,
	Name = "Coscmic1",
	Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
	Rate = 4,
	RotSpeed = NumberRange.new(33, 66),
	Rotation = NumberRange.new(-360, 360),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1.717332363128662, 0.061333298683166504),
		NumberSequenceKeypoint.new(0.10000000149011612, 1.350324273109436, 0.061333298683166504),
		NumberSequenceKeypoint.new(0.20000000298023224, 1.0994961261749268, 0.061333298683166504),
		NumberSequenceKeypoint.new(0.30000001192092896, 0.9028027653694153, 0.061333298683166504),
		NumberSequenceKeypoint.new(0.4000000059604645, 0.7412160634994507, 0.061333298683166504),
		NumberSequenceKeypoint.new(0.5, 0.6062159538269043, 0.061333298683166504),
		NumberSequenceKeypoint.new(0.6000000238418579, 0.49348703026771545, 0.061333298683166504),
		NumberSequenceKeypoint.new(0.699999988079071, 0.40093252062797546, 0.061333298683166504),
		NumberSequenceKeypoint.new(0.800000011920929, 0.3279555141925812, 0.061333298683166504),
		NumberSequenceKeypoint.new(0.8999999761581421, 0.2753007709980011, 0.061333298683166504),
		NumberSequenceKeypoint.new(1, 0.24533319473266602, 0.061333298683166504)
	}),
	Speed = NumberRange.new(0.0002453332126606256, 0.0002453332126606256),
	SpreadAngle = Vector2.new(-5, 5),
	Texture = "rbxassetid://18250152695",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.09881129115819931, 1, 0),
		NumberSequenceKeypoint.new(0.4933135211467743, 0, 0),
		NumberSequenceKeypoint.new(0.7971767783164978, 0, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -0.10000000149011612
})

local create10 = Create("ParticleEmitter", {
	Acceleration = Vector3.new(0, 0.14870656, 0),
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0, 1, 0.46666666865348816)),
		ColorSequenceKeypoint.new(0.30968859791755676, Color3.new(0.5058823823928833, 0, 0.9215686321258545)),
		ColorSequenceKeypoint.new(
			0.5709342956542969,
			Color3.new(0.23529411852359772, 0.10980392247438431, 0.9490196108818054)
		),
		ColorSequenceKeypoint.new(0.8044983148574829, Color3.new(0, 0.9411764740943909, 0.9411764740943909)),
		ColorSequenceKeypoint.new(1, Color3.new(0, 0.05098039284348488, 1))
	}),
	Drag = 6,
	FlipbookFramerate = NumberRange.new(0, 0),
	FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
	FlipbookStartRandom = true,
	Lifetime = NumberRange.new(1, 2),
	LightEmission = 1,
	LightInfluence = 1,
	LockedToPart = true,
	Name = "HugeColorFlecks(4)",
	Rate = 3,
	RotSpeed = NumberRange.new(-111, 111),
	Rotation = NumberRange.new(-360, 360),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5719482898712158, 0.2859741449356079),
		NumberSequenceKeypoint.new(1, 0.8579224944114685, 0.2859741449356079)
	}),
	Speed = NumberRange.new(2.859741687774658, 4.289612293243408),
	SpreadAngle = Vector2.new(-360, 360),
	Texture = "rbxassetid://11800451658",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.151162788271904, 1, 0),
		NumberSequenceKeypoint.new(0.30163446068763733, 0.9624999761581421, 0.03750002384185791),
		NumberSequenceKeypoint.new(0.48365527391433716, 0.96875, 0.03125),
		NumberSequenceKeypoint.new(0.6047548055648804, 1, 0),
		NumberSequenceKeypoint.new(0.7243685126304626, 0.9624999761581421, 0.03750002384185791),
		NumberSequenceKeypoint.new(0.8380386233329773, 1, 0),
		NumberSequenceKeypoint.new(0.9175475835800171, 0.9437500238418579, 0.024745415896177292),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = 2.109999895095825
})

create10:SetAttribute("EmitCount", 4)
create.Parent = parent
create2.Parent = parent
create3.Parent = parent
create4.Parent = parent
create5.Parent = parent
create6.Parent = parent
parent2.Parent = parent
create7.Parent = parent2
create8.Parent = parent2
create9.Parent = parent2
create10.Parent = parent2

return parent