local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local parent = Create("Folder", { Name = "Comet" })

parent:SetAttribute("AttachmentReferenceWidth", 3.5999999046325684)
local create = Create("ParticleEmitter", {
	Acceleration = Vector3.new(0, 0.032544553, 0),
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.1411764770746231, 0.09803921729326248, 0.21176470816135406)),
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
	Rate = 12,
	RotSpeed = NumberRange.new(-33, 33),
	Rotation = NumberRange.new(-360, 360),
	Shape = Enum.ParticleEmitterShape.Sphere,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.3254455029964447, 0),
		NumberSequenceKeypoint.new(0.10000000149011612, 0.5001627802848816, 0),
		NumberSequenceKeypoint.new(0.20000000298023224, 0.6085476875305176, 0),
		NumberSequenceKeypoint.new(0.30000001192092896, 0.692237377166748, 0),
		NumberSequenceKeypoint.new(0.4000000059604645, 0.7607154250144958, 0),
		NumberSequenceKeypoint.new(0.5, 0.8179031610488892, 0),
		NumberSequenceKeypoint.new(0.6000000238418579, 0.865750789642334, 0),
		NumberSequenceKeypoint.new(0.699999988079071, 0.9052655100822449, 0),
		NumberSequenceKeypoint.new(0.800000011920929, 0.9368968605995178, 0),
		NumberSequenceKeypoint.new(0.8999999761581421, 0.9606911540031433, 0),
		NumberSequenceKeypoint.new(1, 0.9763365387916565, 0),
		NumberSequenceKeypoint.new(1, 0.9763365387916565, 0)
	}),
	Speed = NumberRange.new(0, 0.3254455029964447),
	Texture = "rbxassetid://133355140520916",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.49738675355911255, 0.14516133069992065, 0.11250001192092896),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -1
})

create:SetAttribute("EmitCount", 25)
local create2 = Create("ParticleEmitter", {
	Acceleration = Vector3.new(0, 1.126, 0),
	Brightness = 12,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.30588236451148987, 0.2235294133424759, 0.364705890417099)),
		ColorSequenceKeypoint.new(1, Color3.new(0.18039216101169586, 0.07450980693101883, 0.2666666805744171))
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
		NumberSequenceKeypoint.new(0, 0.37674376368522644, 0.25116249918937683),
		NumberSequenceKeypoint.new(0.10000000149011612, 0.587699294090271, 0.25116249918937683),
		NumberSequenceKeypoint.new(0.20000000298023224, 0.6995865106582642, 0.25116249918937683),
		NumberSequenceKeypoint.new(0.30000001192092896, 0.780599057674408, 0.25116249918937683),
		NumberSequenceKeypoint.new(0.4000000059604645, 0.842749297618866, 0.25116249918937683),
		NumberSequenceKeypoint.new(0.5, 0.8912904858589172, 0.25116249918937683),
		NumberSequenceKeypoint.new(0.6000000238418579, 0.929175078868866, 0.25116249918937683),
		NumberSequenceKeypoint.new(0.699999988079071, 0.9582964777946472, 0.25116249918937683),
		NumberSequenceKeypoint.new(0.800000011920929, 0.9799729585647583, 0.25116249918937683),
		NumberSequenceKeypoint.new(0.8999999761581421, 0.9951754808425903, 0.25116249918937683),
		NumberSequenceKeypoint.new(1, 1.0046499967575073, 0.25116249918937683)
	}),
	Speed = NumberRange.new(0.6279062628746033, 1.883718729019165),
	SpreadAngle = Vector2.new(90, 90),
	Texture = "rbxassetid://15908869753",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.5, 0.875, 0.04265403747558594),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = 0.20999999344348907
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

local attachment = Create("Attachment", {
	CFrame = CFrame.new(
		-1.923095703125,
		1.571455955505371,
		0.92437744140625,
		-0.9872592687606812,
		0.11566132307052612,
		0.1092781350016594,
		-0.1149592325091362,
		-0.9932887554168701,
		0.012724652886390686,
		0.11001648008823395,
		7.619319619678322e-10,
		0.993929922580719
	),
	Name = "NebEnd2"
})

local attachment2 = Create("Attachment", {
	CFrame = CFrame.new(
		-0.427001953125,
		0.8336305618286133,
		0.76934814453125,
		-0.9872592687606812,
		0.11566132307052612,
		0.1092781350016594,
		-0.1149592325091362,
		-0.9932887554168701,
		0.012724652886390686,
		0.11001648008823395,
		7.712671057369391e-10,
		0.993929922580719
	),
	Name = "NebEnd"
})

local v = Create("Attachment", {
	CFrame = CFrame.new(
		1.937255859375,
		-0.35471343994140625,
		0.524658203125,
		-0.9872592687606812,
		0.11566132307052612,
		0.1092781350016594,
		-0.1149592325091362,
		-0.9932887554168701,
		0.012724652886390686,
		0.11001648008823395,
		7.712671057369391e-10,
		0.993929922580719
	),
	Name = "NebBotStart"
})

local create7 = Create("Beam", {
	Brightness = 12,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.8392156958580017, 0.46666666865348816, 1)),
		ColorSequenceKeypoint.new(1, Color3.new(0.2823529541492462, 0, 1))
	}),
	FaceCamera = true,
	Name = "Beam2",
	Texture = "rbxassetid://16814944895",
	TextureLength = 0.5,
	TextureSpeed = 3,
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.030487805604934692, 0.028225839138031006, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	Width0 = 0.10971864312887192,
	Width1 = 0,
	ZOffset = -0.4000000059604645
})

local create8 = Create("Beam", {
	Brightness = 8,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.8392156958580017, 0.46666666865348816, 1)),
		ColorSequenceKeypoint.new(1, Color3.new(0.2823529541492462, 0, 1))
	}),
	FaceCamera = true,
	LightEmission = 0.20000000298023224,
	Name = "OtherBeam",
	Texture = "rbxassetid://17000356431",
	TextureLength = 0.5,
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.0374564453959465, 0.04435485601425171, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	Width0 = 0.8784204721450806,
	Width1 = 0,
	ZOffset = -0.38999998569488525
})

local create9 = Create("Beam", {
	Brightness = 12,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.8392156958580017, 0.46666666865348816, 1)),
		ColorSequenceKeypoint.new(1, Color3.new(0.2823529541492462, 0, 1))
	}),
	FaceCamera = true,
	Name = "Beam1",
	Texture = "rbxassetid://16807287897",
	TextureLength = 0.5,
	TextureSpeed = 3,
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.08449477702379227, 0.03225809335708618, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	Width0 = 0.43887457251548767,
	Width1 = 0,
	ZOffset = -0.5
})

local create10 = Create("Beam", {
	Brightness = 3,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.8392156958580017, 0.46666666865348816, 1)),
		ColorSequenceKeypoint.new(1, Color3.new(0.2823529541492462, 0, 1))
	}),
	FaceCamera = true,
	Name = "OtherBeam",
	Texture = "rbxassetid://17230268660",
	TextureLength = 0.5,
	TextureSpeed = 0.30000001192092896,
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.02177700400352478, 0.04435485601425171, 0),
		NumberSequenceKeypoint.new(0.6953937411308289, 1, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	Width0 = 1.3166236877441406,
	Width1 = 0.32915592193603516,
	ZOffset = -0.5099999904632568
})

local create11 = Create("Beam", {
	Brightness = 12,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.8392156958580017, 0.46666666865348816, 1)),
		ColorSequenceKeypoint.new(1, Color3.new(0.2823529541492462, 0, 1))
	}),
	FaceCamera = true,
	Name = "Beam2",
	Texture = "rbxassetid://16816084324",
	TextureLength = 0.5,
	TextureSpeed = 2.5,
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.020034844055771828, 0.03629034757614136, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	Width0 = 0.8777491450309753,
	Width1 = 0.21943728625774384,
	ZOffset = -0.4099999964237213
})

local create12 = Create("Beam", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.03529411926865578, 0, 0.12941177189350128)),
		ColorSequenceKeypoint.new(1, Color3.new(0.03529411926865578, 0, 0.12941177189350128))
	}),
	FaceCamera = true,
	Name = "OtherBeam",
	Texture = "rbxassetid://17208967978",
	TextureLength = 0.5,
	TextureSpeed = 0.30000001192092896,
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.027003483846783638, 0.048387110233306885, 0),
		NumberSequenceKeypoint.new(0.6953937411308289, 1, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	Width0 = 1.3166236877441406,
	Width1 = 0.32915592193603516,
	ZOffset = -0.550000011920929
})

local parent2 = Create("Attachment", {
	CFrame = CFrame.new(
		0.130126953125,
		0.1216888427734375,
		0,
		1,
		-8.908753595937569e-11,
		-3.511908704810678e-20,
		8.908753595937569e-11,
		1,
		3.942087767327962e-10,
		0,
		-3.942087767327962e-10,
		1
	),
	Name = "Attachment"
})

local create13 = Create("ParticleEmitter", {
	Brightness = 4,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.7686274647712708, 0.501960813999176, 1)),
		ColorSequenceKeypoint.new(1, Color3.new(0.4470588266849518, 0.0784313753247261, 1))
	}),
	FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
	Lifetime = NumberRange.new(0.30000001192092896, 0.6000000238418579),
	LightEmission = 1,
	LockedToPart = true,
	Name = "Spark",
	Rate = 6,
	Rotation = NumberRange.new(-2, 2),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1.25619637966156, 0),
		NumberSequenceKeypoint.new(0.19999998807907104, 1.2916113138198853, 0),
		NumberSequenceKeypoint.new(0.31126758456230164, 1.3332765102386475, 0.09337678551673889),
		NumberSequenceKeypoint.new(0.3633802831172943, 1.6665953397750854, 0.7691752314567566),
		NumberSequenceKeypoint.new(0.3880281448364258, 1.1249518394470215, 0.5745176076889038),
		NumberSequenceKeypoint.new(0.42816901206970215, 1.3332765102386475, 0.19148151576519012),
		NumberSequenceKeypoint.new(0.4978873133659363, 1.3332765102386475, 0.24998974800109863),
		NumberSequenceKeypoint.new(0.6035211086273193, 1.2916113138198853, 0.16179241240024567),
		NumberSequenceKeypoint.new(0.6971830725669861, 1.916585087776184, 0.7116898894309998),
		NumberSequenceKeypoint.new(0.7992957234382629, 1.4166061878204346, 0),
		NumberSequenceKeypoint.new(1, 1.3957736492156982, 0)
	}),
	Speed = NumberRange.new(0, 0),
	Texture = "rbxassetid://16797040962",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.49718788266181946, 0, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -0.30000001192092896
})

create13:SetAttribute("EmitCount", 33)
create13:SetAttribute("EmitDelay", 0)
local create14 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.2798754870891571, 0.1697610318660736, 1)),
		ColorSequenceKeypoint.new(1, Color3.new(0.2798754870891571, 0.1697610318660736, 1))
	}),
	Lifetime = NumberRange.new(1, 1),
	LightEmission = 1,
	LockedToPart = true,
	Name = "BrightGlow",
	Rate = 3,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.3177300691604614, 0),
		NumberSequenceKeypoint.new(0.10000000149011612, 0.986183226108551, 0),
		NumberSequenceKeypoint.new(0.20000000298023224, 1.2407543659210205, 0),
		NumberSequenceKeypoint.new(0.30000001192092896, 1.418677806854248, 0),
		NumberSequenceKeypoint.new(0.4000000059604645, 1.554839015007019, 0),
		NumberSequenceKeypoint.new(0.5, 1.6624534130096436, 0),
		NumberSequenceKeypoint.new(0.6000000238418579, 1.7479056119918823, 0),
		NumberSequenceKeypoint.new(0.699999988079071, 1.8144668340682983, 0),
		NumberSequenceKeypoint.new(0.800000011920929, 1.8635289669036865, 0),
		NumberSequenceKeypoint.new(0.8999999761581421, 1.8949025869369507, 0),
		NumberSequenceKeypoint.new(1, 1.906380534172058, 0),
		NumberSequenceKeypoint.new(1, 1.906380534172058, 0)
	}),
	Speed = NumberRange.new(0, 0),
	Texture = "rbxassetid://74789878804652",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.4985141158103943, 0.7182539701461792, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = 0.5
})

local create15 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.18039216101169586, 0.0117647061124444, 0.3843137323856354)),
		ColorSequenceKeypoint.new(1, Color3.new(0.18039216101169586, 0.0117647061124444, 0.3843137323856354))
	}),
	Lifetime = NumberRange.new(0.4000000059604645, 0.6000000238418579),
	LockedToPart = true,
	Name = "DarkBG_GLow",
	Rate = 6,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.27621883153915405, 0),
		NumberSequenceKeypoint.new(0.10000000149011612, 0.8573389053344727, 0),
		NumberSequenceKeypoint.new(0.20000000298023224, 1.0786505937576294, 0),
		NumberSequenceKeypoint.new(0.30000001192092896, 1.2333284616470337, 0),
		NumberSequenceKeypoint.new(0.4000000059604645, 1.3517001867294312, 0),
		NumberSequenceKeypoint.new(0.5, 1.4452548027038574, 0),
		NumberSequenceKeypoint.new(0.6000000238418579, 1.5195426940917969, 0),
		NumberSequenceKeypoint.new(0.699999988079071, 1.5774078369140625, 0),
		NumberSequenceKeypoint.new(0.800000011920929, 1.6200599670410156, 0),
		NumberSequenceKeypoint.new(0.8999999761581421, 1.6473346948623657, 0),
		NumberSequenceKeypoint.new(1, 1.6573128700256348, 0),
		NumberSequenceKeypoint.new(1, 1.6573128700256348, 0)
	}),
	Speed = NumberRange.new(0, 0),
	Texture = "rbxassetid://74789878804652",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.4996150732040405, 0, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -0.6000000238418579
})

local create16 = Create("ParticleEmitter", {
	Brightness = 12,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.8745098114013672, 0, 0.9529411792755127)),
		ColorSequenceKeypoint.new(1, Color3.new(0.8745098114013672, 0, 0.9529411792755127))
	}),
	Lifetime = NumberRange.new(1, 1),
	LightEmission = 1,
	LockedToPart = true,
	Name = "FlatSparkle",
	Rate = 6,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0, 0),
		NumberSequenceKeypoint.new(0.5005285143852234, 0.9867667555809021, 0.07365834712982178),
		NumberSequenceKeypoint.new(1, 0, 0)
	}),
	Speed = NumberRange.new(0, 0),
	Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, -1, 0), NumberSequenceKeypoint.new(1, -1, 0) }),
	Texture = "rbxassetid://109733407049038"
})

create.Parent = parent
create2.Parent = parent
create3.Parent = parent
create4.Parent = parent
create5.Parent = parent
create6.Parent = parent
attachment.Parent = parent
attachment2.Parent = parent
v.Parent = parent
create7.Parent = v
create7.Attachment0 = v
create7.Attachment1 = attachment2
create8.Parent = v
create8.Attachment0 = v
create8.Attachment1 = attachment
create9.Parent = v
create9.Attachment0 = v
create9.Attachment1 = attachment2
create10.Parent = v
create10.Attachment0 = v
create10.Attachment1 = attachment
create11.Parent = v
create11.Attachment0 = v
create11.Attachment1 = attachment2
create12.Parent = v
create12.Attachment0 = v
create12.Attachment1 = attachment
parent2.Parent = v
create13.Parent = parent2
create14.Parent = parent2
create15.Parent = parent2
create16.Parent = parent2

return parent