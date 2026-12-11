local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BubbleConfig = {}

local v = { "Slow", "Fast" }

BubbleConfig.ATTRIBUTES = table.freeze({
	PeriodSeconds = "number",
	RiseSeconds = "number",
	SpreadRunSeconds = "number",
	SpreadFlash = "number",
	SpreadSpinDeg = "number",
	ColSpinDeg = "number",
	WaveDelaySeconds = "number",
	WaveDescentSeconds = "number",
	WaveSigmaDeg = "number",
	WaveSmallRSigmaDeg = "number",
	WaveThetaStartDeg = "number",
	WaveThetaEndDeg = "number",
	WaveBaseEmissive = "number",
	WaveSmallRBaseScale = "number",
	WavePeakEmissive = "number",
	WaveSmallRGain = "number",
	WaveSmallRUpperBaseScale = "number",
	WaveSmallRLowGain = "number",
	WavePeakTransparency = "number",
	WavePeakColor = "Color3",
	WavePeakTint = "Color3",
	WavePeakColorMix = "number",
	NearFadeStuds = "number",
	NearFadeMin = "number",
	UpperLift = "number",
	UpperTint = "Color3",
	UpperTintMix = "number",
	MidDim = "number",
	MidClear = "number",
	LargeTint = "Color3?"
})

local frozen = table.freeze({
	["Ground/ClockRing"] = "ParticleEmitter",
	["Ground/ContactRing"] = "ParticleEmitter",
	["Ground/PulseRing"] = "ParticleEmitter",
	["Ground/ClockTicksMinor"] = "ParticleEmitter?",
	["Generator/RiseRing"] = "ParticleEmitter",
	["Generator/LensFlare"] = "ParticleEmitter?",
	["Generator/HotCore"] = "ParticleEmitter?",
	["ApexFlare/ImpactFlash"] = "ParticleEmitter?",
	["ApexFlare/SplashFlare"] = "ParticleEmitter?",
	["WispVolume/Wisps"] = "ParticleEmitter",
	["Spread/Streak"] = "Beam",
	["Spread@Count"] = "number",
	["Spread@Width0At8"] = "number",
	["Spread@WidthMidAt8"] = "number",
	["Spread@Width1At8"] = "number",
	["Spread@MidFraction"] = "number?",
	["Hex@ZoneColor"] = "Color3?"
})

local frozen2 = table.freeze({
	BaseTransparency = "number?",
	ClockRingTexture = "string?",
	ContactRingTexture = "string?"
})

local frozen3 = table.freeze({
	"ColorMapContent",
	"MetalnessMapContent",
	"NormalMapContent",
	"RoughnessMapContent",
	"EmissiveMaskContent",
	"AlphaMode",
	"ResampleMode"
})

local frozen4 = table.freeze({
	ParticleEmitter = {
		RateScale = "string?",
		RateReferenceRadius = "number?",
		RateExponent = "number?",
		BaseRate = "number?",
		SizeScale = "string?",
		EmitCount = "number?",
		EmitDelay = "number?",
		EmitDuration = "number?"
	},
	Beam = {
		Attachment0 = "string?",
		Attachment1 = "string?",
		SegmentTransparency = "NumberSequence?"
	}
})

local v2 = {}
local v3 = nil
local v4 = false

local function isContainer(instance) -- 2 equivalent calls inferred from this helper
	return instance:IsA("Folder") or instance:IsA("Configuration")
end

local function fits(instance, value: string) -- 5 equivalent calls inferred from this helper
	local v5, v6 = string.gsub(value, "%?$", "")

	if instance == nil then
		return v6 > 0
	end

	if typeof(instance) == "Instance" then
		return instance:IsA(v5)
	end

	return typeof(instance) == v5
end

local function overlay(clone, instance)
	for k, v5 in instance:GetAttributes() do
		if k ~= "Remove" then
			clone:SetAttribute(k, v5)
		end
	end

	for _, child in instance:GetChildren() do
		local v5 = clone:FindFirstChild(child.Name)

		if child:GetAttribute("Remove") == true then
			if v5 then
				v5:Destroy()
			end
		elseif isContainer(child) then -- inferred equivalent call
			if v5 and not isContainer(v5) then -- inferred equivalent call
				v5:Destroy()
				v5 = nil
			end

			if not v5 then
				v5 = Instance.new(child.ClassName)
				v5.Name = child.Name
				v5.Parent = clone
			end

			overlay(v5, child)
		else
			if v5 then
				v5:Destroy()
			end

			local clone2 = child:Clone()
			clone2:SetAttribute("Remove", nil)
			clone2.Parent = clone
		end
	end
end

function BubbleConfig.merge(instance, p)
	local clone = instance:Clone()

	if p then
		overlay(clone, p)
	end

	return clone
end

function BubbleConfig.validate(instance, instance2)
	local v5 = {}
	local function need(flag: boolean, p: string) -- 7 equivalent calls inferred from this helper
		if not flag then
			table.insert(v5, p)
		end
	end

	for attributeName, v6 in BubbleConfig.ATTRIBUTES do
		need(fits(instance:GetAttribute(attributeName), v6), `@{attributeName} must be {v6}`) -- inferred equivalent call
	end

	for k, v6 in frozen do
		local v7, v8 = string.match(k, "^(.-)@(.+)$")

		if v7 and v8 then
			local child = instance:FindFirstChild(v7)
			local attribute = child and child:GetAttribute(v8)
			need(fits(attribute, v6), `{k} must be {v6}`) -- inferred equivalent call
		else
			local v9, v10 = string.match(k, "^(.-)/(.+)$")
			local child = instance:FindFirstChild(v9)
			local child2 = child and child:FindFirstChild(v10)
			need(fits(child2, v6), `{k} must be {v6}`) -- inferred equivalent call
		end
	end

	local core = instance2:FindFirstChild("Core")
	local hex = instance:FindFirstChild("Hex")

	for _, child in instance:GetChildren() do
		if child == hex then
			continue
		end

		need(core ~= nil and core:FindFirstChild(child.Name, true) ~= nil, `{child.Name} has no rig anchor`) -- inferred equivalent call

		for _, child2 in child:GetChildren() do
			for attributeName, v6 in frozen4[child2.ClassName] or {} do
				need( -- inferred equivalent call
					fits(child2:GetAttribute(attributeName), v6), -- inferred equivalent call
					`{child.Name}/{child2.Name}@{attributeName} must be {v6}`
				)
			end
		end
	end

	for _, v6 in instance2:QueryDescendants("> #Hex > Model[$UseFromRadius]") do
		local name = v6.Name
		local child = hex and hex:FindFirstChild(name)

		need( -- inferred equivalent call
			child ~= nil and child:FindFirstChildOfClass("SurfaceAppearance") ~= nil,
			`Hex/{name} must hold a SurfaceAppearance`
		)

		for attributeName, v7 in frozen2 do
			local attribute = child and child:GetAttribute(attributeName)
			need(fits(attribute, v7), `Hex/{name}@{attributeName} must be {v7}`) -- inferred equivalent call
		end
	end

	if #v5 > 0 then
		return `{instance.Name}: {table.concat(v5, "; ")}`
	end

	return nil
end

local function preload(items)
	local v5 = {}

	for _, item in items do
		for _, v6 in item:QueryDescendants("MeshPart, SurfaceAppearance, ParticleEmitter, Beam") do
			table.insert(v5, v6)
		end
	end

	task.spawn(pcall, ContentProvider.PreloadAsync, ContentProvider, v5)
end

local function build(rig, default, instance)
	local values = {}

	for _, childName in v do
		local merged = default:FindFirstChild(childName)

		if not merged then
			return { problem = `Default has no {childName}` }
		end

		local child = instance and instance:FindFirstChild(childName)

		if child then
			merged = BubbleConfig.merge(merged, child)
		end

		local problem = BubbleConfig.validate(merged, rig)

		if problem then
			return { problem = problem }
		end

		values[childName] = merged
	end

	for _, v5 in rig:QueryDescendants("> #Hex > Model[$UseFromRadius]") do
		local name = v5.Name
		local surfaceAppearance = values.Slow.Hex[name]:FindFirstChildOfClass("SurfaceAppearance")
		local surfaceAppearance2 = values.Fast.Hex[name]:FindFirstChildOfClass("SurfaceAppearance")

		for _, v6 in frozen3 do
			if surfaceAppearance[v6] ~= surfaceAppearance2[v6] then
				return {
					problem = `Hex/{name} {v6} differs between Slow and Fast`
				}
			end
		end
	end

	preload({ values.Slow, values.Fast })
	return { modes = values }
end

function BubbleConfig.resolve(p: string, instance)
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local effects = assets and assets:FindFirstChild("Effects")
	local misc = effects and effects:FindFirstChild("Misc")
	local timeDilator = misc and misc:FindFirstChild("TimeDilator")
	local rig = timeDilator and timeDilator:FindFirstChild("Rig")
	local default = timeDilator and timeDilator:FindFirstChild("Default")

	if not (rig and rig:FindFirstChild("Core") and default) then
		return nil, nil, "the shared Rig or Default config is missing"
	end

	if not v4 then
		v4 = true
		preload({ rig })
	end

	if not v3 then
		v3 = build(rig, default, nil)
	end

	local v5 = v3
	local v6

	if instance == nil then
		v6 = false
	else
		v6 = instance:FindFirstChild("Slow") ~= nil or instance:FindFirstChild("Fast") ~= nil
	end

	if not v6 or v5.modes == nil then
		return rig, v5.modes, v5.problem
	end

	local v7 = v2[p]

	if not v7 then
		v7 = build(rig, default, instance)
		v2[p] = v7
	end

	if v7.modes == nil then
		return rig, v5.modes, `{p} override rejected, using the shared Default: {v7.problem}`
	end

	return rig, v7.modes, nil
end

function BubbleConfig.invalidate()
	table.clear(v2)
	v3 = nil
end

return BubbleConfig