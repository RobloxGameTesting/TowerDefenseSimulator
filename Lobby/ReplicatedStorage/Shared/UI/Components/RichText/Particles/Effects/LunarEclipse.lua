local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local parent = Create("Folder", { Name = "LunarEclipse" })
local attachment = Create("Attachment", {
	CFrame = CFrame.new(3.36151123046875, 0.19999980926513672, 0, -1, 0, 0, 0, -1, 0, 0, 0, 1),
	Name = "2"
})

local v = Create("Attachment", {
	CFrame = CFrame.new(-2.265331268310547, 0.19999980926513672, 0, -1, 0, 0, 0, -1, 0, 0, 0, 1),
	Name = "1"
})

local create = Create("Beam", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0, 0.007843137718737125, 0.1725490242242813)),
		ColorSequenceKeypoint.new(1, Color3.new(0, 0.007843137718737125, 0.1725490242242813))
	}),
	FaceCamera = true,
	Name = "Cloud1",
	Segments = 22,
	Texture = "rbxassetid://14448663843",
	TextureSpeed = 0.02500000037252903,
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.07399576902389526, 0.699999988079071, 0),
		NumberSequenceKeypoint.new(0.19926004111766815, 0.25624996423721313, 0),
		NumberSequenceKeypoint.new(0.29862579703330994, 0, 0),
		NumberSequenceKeypoint.new(0.4994714558124542, 0, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	Width0 = 3,
	Width1 = 3,
	ZOffset = -0.5
})

local create2 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.7921568751335144, 0.8705882430076599, 1)),
		ColorSequenceKeypoint.new(1, Color3.new(0.7921568751335144, 0.8705882430076599, 1))
	}),
	Drag = 1,
	EmissionDirection = Enum.NormalId.Right,
	FlipbookFramerate = NumberRange.new(0, 0),
	FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
	FlipbookStartRandom = true,
	Lifetime = NumberRange.new(2, 4),
	LockedToPart = true,
	Name = "Clouds",
	Rate = 12,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.6918770670890808, 0),
		NumberSequenceKeypoint.new(1, 0.6918770670890808, 0)
	}),
	Speed = NumberRange.new(0.2185308188199997, 0.2185308188199997),
	Squash = NumberSequence.new({
		NumberSequenceKeypoint.new(0, -0.30000001192092896, 0),
		NumberSequenceKeypoint.new(1, -0.30000001192092896, 0)
	}),
	Texture = "rbxassetid://91895293755944",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.39673104882240295, 0.08749997615814209, 0.025000035762786865),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -0.25
})

local create3 = Create("ParticleEmitter", {
	Acceleration = Vector3.new(0, -1, 0),
	Brightness = 3,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.32156863808631897, 0.5254902243614197, 1)),
		ColorSequenceKeypoint.new(1, Color3.new(0.32156863808631897, 0.5254902243614197, 1))
	}),
	Drag = 2,
	EmissionDirection = Enum.NormalId.Front,
	FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
	FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
	Lifetime = NumberRange.new(2, 3),
	LightEmission = 1,
	LockedToPart = true,
	Name = "Glow",
	Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
	Rate = 1.5,
	Rotation = NumberRange.new(-11, -11),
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
	Squash = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5, 0), NumberSequenceKeypoint.new(1, 0.5, 0) }),
	Texture = "rbxassetid://135936580107933",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.4965357780456543, 0.4702380895614624, 0.1547619104385376),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = 1.5
})

local parent2 = Create("Attachment", {
	CFrame = CFrame.new(0, -1.0847927331924438, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
	Name = "Attachment"
})

local parent3 = Create("Attachment", {
	CFrame = CFrame.new(0, 2.0063705444335938, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
	Name = "Attachment"
})

local create4 = Create("ParticleEmitter", {
	Brightness = 2.5,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.4588235318660736, 0.4588235318660736, 0.9058823585510254)),
		ColorSequenceKeypoint.new(1, Color3.new(0.4588235318660736, 0.4588235318660736, 0.9058823585510254))
	}),
	FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
	FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
	Lifetime = NumberRange.new(1.5, 2),
	LightEmission = 1,
	LockedToPart = true,
	Name = "PortalWaves",
	Rate = 2,
	RotSpeed = NumberRange.new(22, 55),
	Rotation = NumberRange.new(-360, 360),
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.6075426340103149, 0.12150852382183075),
		NumberSequenceKeypoint.new(0.10000000149011612, 0.828529417514801, 0.12150852382183075),
		NumberSequenceKeypoint.new(0.20000000298023224, 0.9235066771507263, 0.12150852382183075),
		NumberSequenceKeypoint.new(0.30000001192092896, 0.9951105713844299, 0.12150852382183075),
		NumberSequenceKeypoint.new(0.4000000059604645, 1.0530240535736084, 0.12150852382183075),
		NumberSequenceKeypoint.new(0.5, 1.1008002758026123, 0.12150852382183075),
		NumberSequenceKeypoint.new(0.6000000238418579, 1.1400172710418701, 0.12150852382183075),
		NumberSequenceKeypoint.new(0.699999988079071, 1.1713107824325562, 0.12150852382183075),
		NumberSequenceKeypoint.new(0.800000011920929, 1.1947059631347656, 0.12150852382183075),
		NumberSequenceKeypoint.new(0.8999999761581421, 1.2096859216690063, 0.12150852382183075),
		NumberSequenceKeypoint.new(1, 1.2150852680206299, 0.12150852382183075),
		NumberSequenceKeypoint.new(1, 1.2150852680206299, 0.12150852382183075)
	}),
	Speed = NumberRange.new(0.0006075426354072988, 0.0006075426354072988),
	Texture = "rbxassetid://75978428195931",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.49966147541999817, 0.8576512336730957, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -1.100000023841858
})

create4:SetAttribute("EmitCount", 1)
create4:SetAttribute("EmitDelay", 0)
local create5 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.027450980618596077, 0, 0.40784314274787903)),
		ColorSequenceKeypoint.new(1, Color3.new(0.027450980618596077, 0, 0.40784314274787903))
	}),
	Lifetime = NumberRange.new(1, 1),
	LockedToPart = true,
	Name = "DarkGlow",
	Rate = 8,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0, 0),
		NumberSequenceKeypoint.new(1, 3.7928853034973145, 0)
	}),
	Speed = NumberRange.new(0, 0),
	Texture = "rbxassetid://91069079826822",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.5019245147705078, 0.32499998807907104, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -1.2000000476837158
})

local create6 = Create("ParticleEmitter", {
	Brightness = 1.7000000476837158,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.5803921818733215, 0.6000000238418579, 1)),
		ColorSequenceKeypoint.new(1, Color3.new(0.5803921818733215, 0.6000000238418579, 1))
	}),
	Lifetime = NumberRange.new(1, 1),
	LightEmission = 0.20000000298023224,
	LockedToPart = true,
	Name = "Moon",
	Rate = 4,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.9480295777320862, 0),
		NumberSequenceKeypoint.new(1, 0.9480295777320862, 0)
	}),
	Speed = NumberRange.new(0, 0),
	Texture = "rbxassetid://85119993356433",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.10020311176776886, 0, 0),
		NumberSequenceKeypoint.new(0.8002707958221436, 0, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -1
})

local create7 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.3843137323856354, 0.3294117748737335, 1)),
		ColorSequenceKeypoint.new(1, Color3.new(0.3843137323856354, 0.3294117748737335, 1))
	}),
	Lifetime = NumberRange.new(1, 1),
	LightEmission = 1,
	LockedToPart = true,
	Name = "Circle",
	Rate = 4,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.7960145473480225, 0),
		NumberSequenceKeypoint.new(1, 0.7960145473480225, 0)
	}),
	Speed = NumberRange.new(0, 0),
	Texture = "rbxassetid://16845729903",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.4989844262599945, 0.6334519386291504, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = -0.8999999761581421
})

local create8 = Create("ParticleEmitter", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0.7921568751335144, 0.8705882430076599, 1)),
		ColorSequenceKeypoint.new(1, Color3.new(0.7921568751335144, 0.8705882430076599, 1))
	}),
	Drag = 1,
	EmissionDirection = Enum.NormalId.Right,
	FlipbookFramerate = NumberRange.new(0, 0),
	FlipbookLayout = Enum.ParticleFlipbookLayout.Grid2x2,
	FlipbookStartRandom = true,
	Lifetime = NumberRange.new(2, 4),
	LightEmission = 1,
	LockedToPart = true,
	Name = "GlowCloud",
	Rate = 2,
	Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.6918770670890808, 0),
		NumberSequenceKeypoint.new(1, 0.6918770670890808, 0)
	}),
	Speed = NumberRange.new(0.2185308188199997, 0.2185308188199997),
	Squash = NumberSequence.new({
		NumberSequenceKeypoint.new(0, -0.30000001192092896, 0),
		NumberSequenceKeypoint.new(1, -0.30000001192092896, 0)
	}),
	Texture = "rbxassetid://91895293755944",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1, 0),
		NumberSequenceKeypoint.new(0.11846689879894257, 1, 0),
		NumberSequenceKeypoint.new(0.5470383167266846, 0.44354838132858276, 0.025000035762786865),
		NumberSequenceKeypoint.new(0.8266550898551941, 1, 0),
		NumberSequenceKeypoint.new(1, 1, 0)
	}),
	ZOffset = 1
})

attachment.Parent = parent
v.Parent = parent
create.Parent = v
create.Attachment0 = v
create.Attachment1 = attachment
create2.Parent = parent
create3.Parent = parent
parent2.Parent = parent
parent3.Parent = parent2
create4.Parent = parent3
create5.Parent = parent3
create6.Parent = parent3
create7.Parent = parent3
create8.Parent = parent

return parent