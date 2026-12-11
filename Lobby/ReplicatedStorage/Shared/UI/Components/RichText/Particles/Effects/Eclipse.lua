local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local parent = Create("Folder", { Name = "Eclipse" })
local create = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.11372549086809158, 0.019607843831181526, 0)),
		ColorSequenceKeypoint.new(1, Color3.new(0.11372549086809158, 0.019607843831181526, 0))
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
		NumberSequenceKeypoint.new(0, 0.6453522443771362, 0.2151174247264862),
		NumberSequenceKeypoint.new(0.10000000149011612, 0.8415505290031433, 0.2151174247264862),
		NumberSequenceKeypoint.new(0.20000000298023224, 0.9786719679832458, 0.2151174247264862),
		NumberSequenceKeypoint.new(0.30000001192092896, 1.086452841758728, 0.2151174247264862),
		NumberSequenceKeypoint.new(0.4000000059604645, 1.17368745803833, 0.2151174247264862),
		NumberSequenceKeypoint.new(0.5, 1.2443557977676392, 0.2151174247264862),
		NumberSequenceKeypoint.new(0.6000000238418579, 1.3005784749984741, 0.2151174247264862),
		NumberSequenceKeypoint.new(0.699999988079071, 1.3435609340667725, 0.2151174247264862),
		NumberSequenceKeypoint.new(0.800000011920929, 1.3739830255508423, 0.2151174247264862),
		NumberSequenceKeypoint.new(0.8999999761581421, 1.3921847343444824, 0.2151174247264862),
		NumberSequenceKeypoint.new(1, 1.3982630968093872, 0.2151174247264862),
		NumberSequenceKeypoint.new(1, 1.3982630968093872, 0.2151174247264862)
	}),
	Speed = NumberRange.new(0.05377935618162155, 0.26889678835868835),
	SpreadAngle = Vector2.new(-360, 360),
	Texture = "rbxassetid://11881355186",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.4970282316207886, 0.46875, 0.11250001192092896),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -3
})

create:SetAttribute("EmitCount", 25)
local parent2 = Create("Attachment", {
	CFrame = CFrame.new(0.0513916015625, 0.6513261795043945, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
	Name = "Attachment"
})

local create2 = Create("ParticleEmitter", {
	Brightness = 2,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 0.46666666865348816, 0)),
		ColorSequenceKeypoint.new(1, Color3.new(1, 0.08235294371843338, 0))
	}),
	Lifetime = NumberRange.new(2, 2),
	LightEmission = 1,
	LockedToPart = true,
	Name = "Glow",
	Rate = 2,
	Rotation = NumberRange.new(-360, 360),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1.1539136171340942, 0),
		NumberSequenceKeypoint.new(0.10000000149011612, 1.3927417993545532, 0),
		NumberSequenceKeypoint.new(0.20000000298023224, 1.596997618675232, 0),
		NumberSequenceKeypoint.new(0.30000001192092896, 1.7712522745132446, 0),
		NumberSequenceKeypoint.new(0.4000000059604645, 1.9183306694030762, 0),
		NumberSequenceKeypoint.new(0.5, 2.0401432514190674, 0),
		NumberSequenceKeypoint.new(0.6000000238418579, 2.1380577087402344, 0),
		NumberSequenceKeypoint.new(0.699999988079071, 2.2130908966064453, 0),
		NumberSequenceKeypoint.new(0.800000011920929, 2.2660179138183594, 0),
		NumberSequenceKeypoint.new(0.8999999761581421, 2.2974398136138916, 0),
		NumberSequenceKeypoint.new(1, 2.3078272342681885, 0),
		NumberSequenceKeypoint.new(1, 2.3078272342681885, 0)
	}),
	Speed = NumberRange.new(0, 0),
	Texture = "rbxassetid://129509420312780",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.49554234743118286, 0.47499996423721313, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -1.100000023841858
})

local create3 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.1882352977991104, 0.11764705926179886, 0.11764705926179886)),
		ColorSequenceKeypoint.new(1, Color3.new(0.1882352977991104, 0.11764705926179886, 0.11764705926179886))
	}),
	Lifetime = NumberRange.new(1, 1),
	LockedToPart = true,
	Name = "SunBG",
	Rate = 5,
	Rotation = NumberRange.new(-360, 360),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.7605234980583191, 0),
		NumberSequenceKeypoint.new(1, 0.7605234980583191, 0)
	}),
	Speed = NumberRange.new(0.000126753919175826, 0.000126753919175826),
	Texture = "rbxassetid://16846101754",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.503484308719635, 0.22580647468566895, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -0.5
})

local create4 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 0.6823529601097107, 0.45490196347236633)),
		ColorSequenceKeypoint.new(1, Color3.new(1, 0.6823529601097107, 0.45490196347236633))
	}),
	Lifetime = NumberRange.new(1, 1),
	LightEmission = 1,
	LockedToPart = true,
	Name = "EclipseShine",
	Rate = 4,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1.2593356370925903, 0),
		NumberSequenceKeypoint.new(1, 1.2593356370925903, 0)
	}),
	Speed = NumberRange.new(0.0002460834220983088, 0.0002460834220983088),
	Texture = "rbxassetid://120323933372780",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.5024458169937134, 0.7489878535270691, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = 0.23000000417232513
})

local create5 = Create("ParticleEmitter", {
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
		NumberSequenceKeypoint.new(0, 2.521906852722168, 0),
		NumberSequenceKeypoint.new(1, 2.521906852722168, 0)
	}),
	Speed = NumberRange.new(0.00012609534314833581, 0.00012609534314833581),
	Texture = "rbxassetid://16791780645",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.5, 0.9596773982048035, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = 0.004999999888241291
})

local create6 = Create("ParticleEmitter", {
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
		NumberSequenceKeypoint.new(0, 0.8345208764076233, 0),
		NumberSequenceKeypoint.new(1, 0.8345208764076233, 0)
	}),
	Speed = NumberRange.new(0.00016990028962027282, 0.00016990028962027282),
	Texture = "rbxassetid://111098929714114",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.4982578456401825, 0.6975806951522827, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -0.30000001192092896
})

create6:SetAttribute("EmitCount", 1)
local create7 = Create("ParticleEmitter", {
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
		NumberSequenceKeypoint.new(0, 1.0686991214752197, 0),
		NumberSequenceKeypoint.new(1, 1.0686991214752197, 0)
	}),
	Speed = NumberRange.new(0.00020883165416307747, 0.00020883165416307747),
	Texture = "rbxassetid://75326219582663",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.4982529580593109, 0.21052628755569458, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -0.49000000953674316
})

local create8 = Create("ParticleEmitter", {
	Brightness = 3,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 0.45098039507865906, 0)),
		ColorSequenceKeypoint.new(1, Color3.new(1, 0.45098039507865906, 0))
	}),
	Lifetime = NumberRange.new(1, 1),
	LightEmission = 1,
	LockedToPart = true,
	Name = "MoonOutline",
	Rate = 4,
	Rotation = NumberRange.new(-360, 360),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.9027892351150513, 0),
		NumberSequenceKeypoint.new(1, 0.9027892351150513, 0)
	}),
	Speed = NumberRange.new(0.00013083903468213975, 0.00013083903468213975),
	Texture = "rbxassetid://16845729903",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.49718788266181946, 0.7374999523162842, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -0.30000001192092896
})

local create9 = Create("ParticleEmitter", {
	Brightness = 3,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 0.5098039507865906, 0.18039216101169586)),
		ColorSequenceKeypoint.new(1, Color3.new(1, 0.32156863808631897, 0.054901961237192154))
	}),
	Drag = 3,
	FlipbookFramerate = NumberRange.new(0, 0),
	FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
	Lifetime = NumberRange.new(1, 2),
	LightEmission = 1,
	LockedToPart = true,
	Name = "Swirls",
	Rate = 5,
	RotSpeed = NumberRange.new(-33, 33),
	Rotation = NumberRange.new(-360, 360),
	Shape = Enum.ParticleEmitterShape.Sphere,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.4778265058994293, 0.15927551686763763),
		NumberSequenceKeypoint.new(0.10000000149011612, 0.6230940818786621, 0.15927551686763763),
		NumberSequenceKeypoint.new(0.20000000298023224, 0.7246204018592834, 0.15927551686763763),
		NumberSequenceKeypoint.new(0.30000001192092896, 0.8044226765632629, 0.15927551686763763),
		NumberSequenceKeypoint.new(0.4000000059604645, 0.8690122365951538, 0.15927551686763763),
		NumberSequenceKeypoint.new(0.5, 0.9213358759880066, 0.15927551686763763),
		NumberSequenceKeypoint.new(0.6000000238418579, 0.9629638195037842, 0.15927551686763763),
		NumberSequenceKeypoint.new(0.699999988079071, 0.9947885870933533, 0.15927551686763763),
		NumberSequenceKeypoint.new(0.800000011920929, 1.0173134803771973, 0.15927551686763763),
		NumberSequenceKeypoint.new(0.8999999761581421, 1.0307902097702026, 0.15927551686763763),
		NumberSequenceKeypoint.new(1, 1.0352907180786133, 0.15927551686763763),
		NumberSequenceKeypoint.new(1, 1.0352907180786133, 0.15927551686763763)
	}),
	Speed = NumberRange.new(0.03981887921690941, 0.19909439980983734),
	SpreadAngle = Vector2.new(-360, 360),
	Texture = "rbxassetid://115644259322205",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.4982578456401825, 0.7701612710952759, 0.06814515590667725),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = 0.20000000298023224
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