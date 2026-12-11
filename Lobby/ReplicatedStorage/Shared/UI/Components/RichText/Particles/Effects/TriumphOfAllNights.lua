local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local parent = Create("Folder", { Name = "TriumphOfAllNights" })
local parent2 = Create("Attachment", {
	CFrame = CFrame.new(-0.107421875, 1.1024131774902344, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
	Name = "Attachment"
})

local create = Create("ParticleEmitter", {
	Brightness = 2,
	Lifetime = NumberRange.new(1.2999999523162842, 1.2999999523162842),
	LockedToPart = true,
	Name = "SunBG",
	Rate = 5,
	Rotation = NumberRange.new(-2, 2),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5031785368919373, 0),
		NumberSequenceKeypoint.new(1, 0.5031785368919373, 0)
	}),
	Speed = NumberRange.new(0.00008386310219066218, 0.00008386310219066218),
	Texture = "rbxassetid://104123247212141",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.49864986538887024, 0, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -0.5
})

local create2 = Create("ParticleEmitter", {
	Lifetime = NumberRange.new(1.2999999523162842, 1.2999999523162842),
	LightEmission = 1,
	LockedToPart = true,
	Name = "BgGlow",
	Rate = 5,
	Rotation = NumberRange.new(-2, 2),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1.1751198768615723, 0),
		NumberSequenceKeypoint.new(1, 1.1751198768615723, 0)
	}),
	Speed = NumberRange.new(0.00019585333939176053, 0.00019585333939176053),
	Texture = "rbxassetid://97824088615249",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.49864986538887024, 0.6284153461456299, 0.03278690576553345),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -0.5099999904632568
})

local create3 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 0.6823529601097107, 0.45490196347236633)),
		ColorSequenceKeypoint.new(1, Color3.new(1, 0.6823529601097107, 0.45490196347236633))
	}),
	Lifetime = NumberRange.new(1, 1),
	LightEmission = 1,
	LockedToPart = true,
	Name = "EclipseShine",
	Rate = 4,
	Rotation = NumberRange.new(55, 55),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1.1800527572631836, 0),
		NumberSequenceKeypoint.new(1, 1.1800527572631836, 0)
	}),
	Speed = NumberRange.new(0.00023059097293298692, 0.00023059097293298692),
	Texture = "rbxassetid://108254473146619",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.49864986538887024, 0.507614254951477, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -0.47999998927116394
})

local create4 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.4941176474094391, 0.33725491166114807, 0.2078431397676468)),
		ColorSequenceKeypoint.new(1, Color3.new(0.4941176474094391, 0.33725491166114807, 0.2078431397676468))
	}),
	FlipbookFramerate = NumberRange.new(14, 16),
	FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
	FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
	Lifetime = NumberRange.new(1.5, 1.5),
	LightEmission = 1,
	LockedToPart = true,
	Name = "BorderDark",
	Rate = 1.5,
	Rotation = NumberRange.new(-360, 360),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.48966526985168457, 0),
		NumberSequenceKeypoint.new(1, 0.48966526985168457, 0)
	}),
	Speed = NumberRange.new(0.00009969106031348929, 0.00009969106031348929),
	Texture = "rbxassetid://111098929714114",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.4982578456401825, 0.6975806951522827, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -0.30000001192092896
})

create4:SetAttribute("EmitCount", 1)
local create5 = Create("ParticleEmitter", {
	Brightness = 3,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 0.4274509847164154, 0.2862745225429535)),
		ColorSequenceKeypoint.new(1, Color3.new(1, 0.4274509847164154, 0.2862745225429535))
	}),
	Lifetime = NumberRange.new(1, 1),
	LightEmission = 0.20000000298023224,
	LockedToPart = true,
	Name = "EdgeGlow",
	Rate = 4,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.6664770245552063, 0),
		NumberSequenceKeypoint.new(1, 0.6664770245552063, 0)
	}),
	Speed = NumberRange.new(0.0001302345044678077, 0.0001302345044678077),
	Texture = "rbxassetid://75326219582663",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.4982529580593109, 0.21052628755569458, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -0.49000000953674316
})

local create6 = Create("ParticleEmitter", {
	Brightness = 3,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.501960813999176, 0.4156862795352936, 1)),
		ColorSequenceKeypoint.new(1, Color3.new(0.501960813999176, 0.4156862795352936, 1))
	}),
	Lifetime = NumberRange.new(1, 1),
	LightEmission = 0.20000000298023224,
	LockedToPart = true,
	Name = "EdgeGlow",
	Rate = 4,
	Rotation = NumberRange.new(210, 210),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.6664770245552063, 0),
		NumberSequenceKeypoint.new(1, 0.6664770245552063, 0)
	}),
	Speed = NumberRange.new(0.0001302345044678077, 0.0001302345044678077),
	Texture = "rbxassetid://75326219582663",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.4982529580593109, 0.21052628755569458, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -0.48100000619888306
})

local create7 = Create("ParticleEmitter", {
	Lifetime = NumberRange.new(1, 1),
	LightEmission = 1,
	LockedToPart = true,
	Name = "MoonOutline",
	Rate = 4,
	Rotation = NumberRange.new(-1, 1),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.9980167746543884, 0),
		NumberSequenceKeypoint.new(1, 0.9980167746543884, 0)
	}),
	Speed = NumberRange.new(0.0001446401292923838, 0.0001446401292923838),
	Texture = "rbxassetid://137678511424230",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.5013501644134521, 0.6700507402420044, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -0.30000001192092896
})

local create8 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.3137255012989044, 0.239215686917305, 0.239215686917305)),
		ColorSequenceKeypoint.new(1, Color3.new(0.3137255012989044, 0.239215686917305, 0.239215686917305))
	}),
	Lifetime = NumberRange.new(1, 1),
	LockedToPart = true,
	Name = "EdgeGlow",
	Rate = 4,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1.3367276191711426, 0),
		NumberSequenceKeypoint.new(1, 1.3367276191711426, 0)
	}),
	Speed = NumberRange.new(0.0002612064126878977, 0.0002612064126878977),
	Texture = "rbxassetid://119525112018123",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.49864986538887024, 0.3756345510482788, 0.060913681983947754),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -0.5099999904632568
})

local create9 = Create("ParticleEmitter", {
	Brightness = 3,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.8274509906768799, 0.8156862854957581, 1)),
		ColorSequenceKeypoint.new(1, Color3.new(0.8274509906768799, 0.8156862854957581, 1))
	}),
	Lifetime = NumberRange.new(0.5, 0.5),
	LightEmission = 1,
	LockedToPart = true,
	Name = "Sunlight",
	Rate = 7,
	Rotation = NumberRange.new(-360, 360),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1.4837769269943237, 0),
		NumberSequenceKeypoint.new(1, 1.4837769269943237, 0)
	}),
	Speed = NumberRange.new(0.00007418885070364922, 0.00007418885070364922),
	Texture = "rbxassetid://121952935467016",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.5, 0.9596773982048035, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -1
})

local parent3 = Create("Attachment", {
	CFrame = CFrame.new(0, 0.00001049041748046875, 0, 0, -1, 0, 1, 0, 0, 0, 0, 1),
	Name = "Attachment"
})

local create10 = Create("ParticleEmitter", {
	Brightness = 3,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.3490196168422699, 0.43529412150382996, 1)),
		ColorSequenceKeypoint.new(1, Color3.new(0.3490196168422699, 0.43529412150382996, 1))
	}),
	Drag = 14,
	FlipbookFramerate = NumberRange.new(0, 0),
	FlipbookStartRandom = true,
	Lifetime = NumberRange.new(0.30000001192092896, 1.2000000476837158),
	LightEmission = 1,
	LockedToPart = true,
	Name = "Sparkles",
	Rate = 22,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0, 0),
		NumberSequenceKeypoint.new(0.2985915243625641, 0, 0),
		NumberSequenceKeypoint.new(0.3990486264228821, 0.042702287435531616, 0.023045165464282036),
		NumberSequenceKeypoint.new(0.6004227995872498, 0.09608028084039688, 0.029982950538396835),
		NumberSequenceKeypoint.new(1, 0, 0)
	}),
	Speed = NumberRange.new(5.078745365142822, 15.236235618591309),
	SpreadAngle = Vector2.new(5, 80),
	Texture = "rbxassetid://75257337824466",
	ZOffset = 2
})

create10:SetAttribute("EmitCount", 33)
create10:SetAttribute("EmitDelay", 0)
local create11 = Create("ParticleEmitter", {
	Brightness = 3,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 0.34117648005485535, 0.0784313753247261)),
		ColorSequenceKeypoint.new(1, Color3.new(1, 0.34117648005485535, 0.0784313753247261))
	}),
	Drag = 14,
	EmissionDirection = Enum.NormalId.Bottom,
	FlipbookFramerate = NumberRange.new(0, 0),
	FlipbookStartRandom = true,
	Lifetime = NumberRange.new(0.30000001192092896, 1.2000000476837158),
	LightEmission = 1,
	LockedToPart = true,
	Name = "Sparkles",
	Rate = 22,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0, 0),
		NumberSequenceKeypoint.new(0.2985915243625641, 0, 0),
		NumberSequenceKeypoint.new(0.3990486264228821, 0.042702287435531616, 0.023045165464282036),
		NumberSequenceKeypoint.new(0.6004227995872498, 0.09608028084039688, 0.029982950538396835),
		NumberSequenceKeypoint.new(1, 0, 0)
	}),
	Speed = NumberRange.new(5.078745365142822, 15.236235618591309),
	SpreadAngle = Vector2.new(5, 80),
	Texture = "rbxassetid://75257337824466",
	ZOffset = 2
})

create11:SetAttribute("EmitCount", 33)
create11:SetAttribute("EmitDelay", 0)
local parent4 = Create("Attachment", {
	CFrame = CFrame.new(0.29595947265625, 0.3289055824279785, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
	Name = "Attachment"
})

local create12 = Create("ParticleEmitter", {
	Brightness = 4,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 0.24705882370471954, 0.11372549086809158)),
		ColorSequenceKeypoint.new(1, Color3.new(1, 0.24705882370471954, 0.11372549086809158))
	}),
	FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
	Lifetime = NumberRange.new(0.30000001192092896, 0.6000000238418579),
	LightEmission = 1,
	LockedToPart = true,
	Name = "Spark",
	Rate = 6,
	Rotation = NumberRange.new(-2, 2),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.3643120229244232, 0),
		NumberSequenceKeypoint.new(0.19999998807907104, 0.37458279728889465, 0),
		NumberSequenceKeypoint.new(0.31126758456230164, 0.3866661787033081, 0.027080388739705086),
		NumberSequenceKeypoint.new(0.3633802831172943, 0.48333266377449036, 0.22307004034519196),
		NumberSequenceKeypoint.new(0.3880281448364258, 0.32624953985214233, 0.1666169911623001),
		NumberSequenceKeypoint.new(0.42816901206970215, 0.3866661787033081, 0.05553193762898445),
		NumberSequenceKeypoint.new(0.4978873133659363, 0.3866661787033081, 0.07250002771615982),
		NumberSequenceKeypoint.new(0.6035211086273193, 0.37458279728889465, 0.0469217412173748),
		NumberSequenceKeypoint.new(0.6971830725669861, 0.5558326840400696, 0.2063986212015152),
		NumberSequenceKeypoint.new(0.7992957234382629, 0.41083282232284546, 0),
		NumberSequenceKeypoint.new(1, 0.40479111671447754, 0)
	}),
	Speed = NumberRange.new(0, 0),
	Texture = "rbxassetid://76260244895493",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.49718788266181946, 0, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = 0.6000000238418579
})

create12:SetAttribute("EmitCount", 33)
create12:SetAttribute("EmitDelay", 0)
local create13 = Create("ParticleEmitter", {
	Brightness = 3,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.07450980693101883, 0.0784313753247261, 0.13333334028720856)),
		ColorSequenceKeypoint.new(1, Color3.new(0.07450980693101883, 0.0784313753247261, 0.13333334028720856))
	}),
	Drag = 2,
	EmissionDirection = Enum.NormalId.Front,
	FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
	FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
	Lifetime = NumberRange.new(2, 3),
	LockedToPart = true,
	Name = "Glow",
	Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
	Rate = 1.5,
	Shape = Enum.ParticleEmitterShape.Sphere,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1.040114164352417, 0),
		NumberSequenceKeypoint.new(0.10000000149011612, 1.28876793384552, 0),
		NumberSequenceKeypoint.new(0.20000000298023224, 1.4492608308792114, 0),
		NumberSequenceKeypoint.new(0.30000001192092896, 1.5816824436187744, 0),
		NumberSequenceKeypoint.new(0.4000000059604645, 1.6963787078857422, 0),
		NumberSequenceKeypoint.new(0.5, 1.797034502029419, 0),
		NumberSequenceKeypoint.new(0.6000000238418579, 1.8849127292633057, 0),
		NumberSequenceKeypoint.new(0.699999988079071, 1.9598509073257446, 0),
		NumberSequenceKeypoint.new(0.800000011920929, 2.020347833633423, 0),
		NumberSequenceKeypoint.new(0.8999999761581421, 2.0629613399505615, 0),
		NumberSequenceKeypoint.new(1, 2.080228328704834, 0),
		NumberSequenceKeypoint.new(1, 2.080228328704834, 0)
	}),
	Speed = NumberRange.new(-0.40129780769348145, 0.40129780769348145),
	Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1, 0), NumberSequenceKeypoint.new(1, 1, 0) }),
	Texture = "rbxassetid://93122605770776",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.5013501644134521, 0.24365484714508057, 0.1547619104385376),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -1
})

local create14 = Create("ParticleEmitter", {
	Brightness = 4,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.6901960968971252, 0.5372549295425415, 1)),
		ColorSequenceKeypoint.new(1, Color3.new(0.6901960968971252, 0.5372549295425415, 1))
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

create14:SetAttribute("EmitCount", 25)
local create15 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.18525430560112, 0.08783715218305588, 0.30431970953941345)),
		ColorSequenceKeypoint.new(1, Color3.new(0.18525430560112, 0.08783715218305588, 0.30431970953941345))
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

create15:SetAttribute("EmitCount", 25)
local create16 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.3819695711135864, 0.3446749746799469, 0.659246563911438)),
		ColorSequenceKeypoint.new(1, Color3.new(0.3819695711135864, 0.3446749746799469, 0.659246563911438))
	}),
	Drag = 3,
	FlipbookFramerate = NumberRange.new(0, 0),
	FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
	FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
	FlipbookStartRandom = true,
	Lifetime = NumberRange.new(2, 3),
	LightEmission = 0.10000000149011612,
	LockedToPart = true,
	Name = "FgSmoke",
	Rate = 16,
	RotSpeed = NumberRange.new(-33, 33),
	Rotation = NumberRange.new(-360, 360),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5396053791046143, 0.17986845970153809),
		NumberSequenceKeypoint.new(0.10000000149011612, 0.7036547660827637, 0.17986845970153809),
		NumberSequenceKeypoint.new(0.20000000298023224, 0.818307638168335, 0.17986845970153809),
		NumberSequenceKeypoint.new(0.30000001192092896, 0.9084277153015137, 0.17986845970153809),
		NumberSequenceKeypoint.new(0.4000000059604645, 0.9813680648803711, 0.17986845970153809),
		NumberSequenceKeypoint.new(0.5, 1.040456771850586, 0.17986845970153809),
		NumberSequenceKeypoint.new(0.6000000238418579, 1.0874669551849365, 0.17986845970153809),
		NumberSequenceKeypoint.new(0.699999988079071, 1.1234062910079956, 0.17986845970153809),
		NumberSequenceKeypoint.new(0.800000011920929, 1.1488434076309204, 0.17986845970153809),
		NumberSequenceKeypoint.new(0.8999999761581421, 1.1640625, 0.17986845970153809),
		NumberSequenceKeypoint.new(1, 1.169145107269287, 0.17986845970153809),
		NumberSequenceKeypoint.new(1, 1.169145107269287, 0.17986845970153809)
	}),
	Speed = NumberRange.new(0.04496711492538452, 0.2248355895280838),
	SpreadAngle = Vector2.new(-360, 360),
	Texture = "rbxassetid://17285277195",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.4970282316207886, 0.46875, 0.11250001192092896),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -2
})

create16:SetAttribute("EmitCount", 25)
local parent5 = Create("Attachment", {
	CFrame = CFrame.new(
		0.06536865234375,
		1.0046191215515137,
		0,
		-0.42574113607406616,
		0.9048449993133545,
		0,
		0.9048449993133545,
		0.42574113607406616,
		0,
		0,
		0,
		-1
	),
	Name = "SolarSigil"
})

local attachment = Create("Attachment", {
	CFrame = CFrame.new(1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
	Name = "1"
})

local attachment2 = Create("Attachment", {
	CFrame = CFrame.new(-1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
	Name = "2"
})

local create17 = Create("Beam", {
	Brightness = 1.5,
	Name = "Beam",
	Texture = "rbxassetid://82716742098020",
	TextureSpeed = 0,
	Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0, 0), NumberSequenceKeypoint.new(1, 0, 0) }),
	Width0 = 2,
	Width1 = 2
})

local parent6 = Create("Attachment", {
	CFrame = CFrame.new(0, -0.7861871719360352, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
	Name = "SecondShape"
})

local attachment3 = Create("Attachment", {
	CFrame = CFrame.new(0.5, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
	Name = "1"
})

local attachment4 = Create("Attachment", {
	CFrame = CFrame.new(-0.5, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
	Name = "2"
})

local create18 = Create("Beam", {
	Brightness = 1.1200000047683716,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.772549033164978, 0.7843137383460999, 0.8549019694328308)),
		ColorSequenceKeypoint.new(1, Color3.new(0.772549033164978, 0.7843137383460999, 0.8549019694328308))
	}),
	Name = "Beam",
	Texture = "rbxassetid://120917446778962",
	TextureSpeed = 0,
	Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0, 0), NumberSequenceKeypoint.new(1, 0, 0) })
})

local create19 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.03529411926865578, 0, 0.1568627506494522)),
		ColorSequenceKeypoint.new(1, Color3.new(0.03529411926865578, 0, 0.1568627506494522))
	}),
	Lifetime = NumberRange.new(1, 1),
	LockedToPart = true,
	Name = "BaseGlow",
	Rate = 8,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0, 0),
		NumberSequenceKeypoint.new(1, 2.262648582458496, 0)
	}),
	Speed = NumberRange.new(0, 0),
	Texture = "rbxassetid://91069079826822",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.10007698088884354, 0.48124998807907104, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -1
})

local create20 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.03529411926865578, 0, 0.16470588743686676)),
		ColorSequenceKeypoint.new(1, Color3.new(0.03529411926865578, 0, 0.16470588743686676))
	}),
	EmissionDirection = Enum.NormalId.Front,
	FlipbookFramerate = NumberRange.new(22, 22),
	Lifetime = NumberRange.new(1, 1),
	LockedToPart = true,
	Name = "BorderGlow",
	Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
	Rate = 5,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.21560901403427124, 0),
		NumberSequenceKeypoint.new(1, 0.21560901403427124, 0)
	}),
	Speed = NumberRange.new(0.0010000000474974513, 0.0010000000474974513),
	Texture = "rbxassetid://136720061360058",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.5003848671913147, 0, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -0.009999999776482582
})

local create21 = Create("ParticleEmitter", {
	Brightness = 8,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.545098066329956, 0.3843137323856354, 0.8901960849761963)),
		ColorSequenceKeypoint.new(1, Color3.new(0.545098066329956, 0.3843137323856354, 0.8901960849761963))
	}),
	EmissionDirection = Enum.NormalId.Front,
	FlipbookFramerate = NumberRange.new(14, 16),
	FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
	FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
	Lifetime = NumberRange.new(0.6000000238418579, 0.6000000238418579),
	LightEmission = 0.5,
	LockedToPart = true,
	Name = "PortalEdge",
	Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
	Rate = 2.5,
	Rotation = NumberRange.new(-360, 360),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.1801772117614746, 0),
		NumberSequenceKeypoint.new(1, 0.1801772117614746, 0)
	}),
	Speed = NumberRange.new(0.0009863445302471519, 0.0009863445302471519),
	Texture = "rbxassetid://111098929714114",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.5014858841896057, 0, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -0.0010000000474974513
})

create21:SetAttribute("EmitCount", 0)
local create22 = Create("ParticleEmitter", {
	Brightness = 2,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.6823529601097107, 0.5843137502670288, 1)),
		ColorSequenceKeypoint.new(1, Color3.new(0.6823529601097107, 0.5843137502670288, 1))
	}),
	Lifetime = NumberRange.new(1, 1),
	LightEmission = 1,
	LockedToPart = true,
	Name = "GlowRays",
	Rate = 5,
	Rotation = NumberRange.new(-360, 360),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1.8249551057815552, 0),
		NumberSequenceKeypoint.new(1, 1.8249551057815552, 0)
	}),
	Speed = NumberRange.new(0, 0),
	Texture = "rbxassetid://84530991055853",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.5003848671913147, 0, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -0.2320999950170517
})

local v = Create("Attachment", {
	CFrame = CFrame.new(0.000244140625, 0.9803023338317871, 0, 0, 1, 0, -1, 0, 0, 0, 0, 1),
	Name = "1"
})

local create23 = Create("Beam", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.7333333492279053, 0.7803921699523926, 0.8509804010391235)),
		ColorSequenceKeypoint.new(1, Color3.new(0.7333333492279053, 0.7803921699523926, 0.8509804010391235))
	}),
	FaceCamera = true,
	Name = "Frame",
	Texture = "rbxassetid://104979013384448",
	TextureSpeed = 0,
	Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0, 0), NumberSequenceKeypoint.new(1, 0, 0) }),
	Width0 = 4,
	Width1 = 4,
	ZOffset = 0.10000000149011612
})

local attachment5 = Create("Attachment", {
	CFrame = CFrame.new(0.000244140625, -1.1326251029968262, 0, 0, 1, 0, -1, 0, 0, 0, 0, 1),
	Name = "2"
})

local attachment6 = Create("Attachment", {
	CFrame = CFrame.new(0.000244140625, -1.0628700256347656, 0, 0, 1, 0, -1, 0, 0, 0, 0, 1),
	Name = "4"
})

local v2 = Create("Attachment", {
	CFrame = CFrame.new(0.000244140625, 1.0500574111938477, 0, 0, 1, 0, -1, 0, 0, 0, 0, 1),
	Name = "3"
})

local create24 = Create("Beam", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.7333333492279053, 0.7803921699523926, 0.8509804010391235)),
		ColorSequenceKeypoint.new(1, Color3.new(0.7333333492279053, 0.7803921699523926, 0.8509804010391235))
	}),
	FaceCamera = true,
	Name = "Frame",
	Texture = "rbxassetid://101064823218303",
	TextureSpeed = 0,
	Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0, 0), NumberSequenceKeypoint.new(1, 0, 0) }),
	Width0 = 4.209162712097168,
	Width1 = 4.209162712097168,
	ZOffset = -0.5099999904632568
})

local create25 = Create("ParticleEmitter", {
	Brightness = 3,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 0.8235294222831726, 0.5764706134796143)),
		ColorSequenceKeypoint.new(1, Color3.new(1, 0.8235294222831726, 0.5764706134796143))
	}),
	Drag = 2,
	Lifetime = NumberRange.new(0.5, 2),
	LightEmission = 1,
	LockedToPart = true,
	Name = "Dots",
	Rate = 6,
	RotSpeed = NumberRange.new(-222, 222),
	Rotation = NumberRange.new(-360, 360),
	ShapePartial = 0,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0, 0),
		NumberSequenceKeypoint.new(0.1057513952255249, 0, 0),
		NumberSequenceKeypoint.new(0.30055660009384155, 0.26415079832077026, 0.09995351731777191),
		NumberSequenceKeypoint.new(0.4990723729133606, 0.07547169923782349, 0.018867850303649902),
		NumberSequenceKeypoint.new(0.6994434595108032, 0.22641509771347046, 0.10566025972366333),
		NumberSequenceKeypoint.new(0.9090909361839294, 0, 0),
		NumberSequenceKeypoint.new(1, 0, 0)
	}),
	Speed = NumberRange.new(0.20000000298023224, 0.30000001192092896),
	SpreadAngle = Vector2.new(-360, 360),
	Texture = "rbxassetid://16907520299",
	ZOffset = 2
})

create25:SetAttribute("EmitCount", 33)
parent2.Parent = parent
create.Parent = parent2
create2.Parent = parent2
create3.Parent = parent2
create4.Parent = parent2
create5.Parent = parent2
create6.Parent = parent2
create7.Parent = parent2
create8.Parent = parent2
create9.Parent = parent2
parent3.Parent = parent2
create10.Parent = parent3
create11.Parent = parent3
parent4.Parent = parent2
create12.Parent = parent4
create13.Parent = parent
create14.Parent = parent
create15.Parent = parent
create16.Parent = parent
parent5.Parent = parent
attachment.Parent = parent5
attachment2.Parent = parent5
create17.Parent = parent5
create17.Attachment0 = attachment
create17.Attachment1 = attachment2
parent6.Parent = parent
attachment3.Parent = parent6
attachment4.Parent = parent6
create18.Parent = parent6
create18.Attachment0 = attachment3
create18.Attachment1 = attachment4
create19.Parent = parent6
create20.Parent = parent6
create21.Parent = parent6
create22.Parent = parent6
v.Parent = parent
create23.Parent = v
create23.Attachment0 = v
create23.Attachment1 = attachment5
attachment5.Parent = parent
attachment6.Parent = parent
v2.Parent = parent
create24.Parent = v2
create24.Attachment0 = v2
create24.Attachment1 = attachment6
create25.Parent = parent

return parent