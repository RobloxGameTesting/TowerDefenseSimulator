local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local random = Random.new()

local v = { Beam = true, ParticleEmitter = true, Sound = true, Trail = true }

local function getNumberAttribute(instance, attributeName: string, p: number) -- 19 equivalent calls inferred from this helper
	local attribute = instance:GetAttribute(attributeName)
	return if typeof(attribute) == "number" then attribute else p
end

local function getBooleanAttribute(instance, attributeName: string, flag: boolean) -- 2 equivalent calls inferred from this helper
	local attribute = instance:GetAttribute(attributeName)
	return if typeof(attribute) == "boolean" then attribute else flag
end

local function getStringAttribute(instance, attributeName: string, p: string) -- 1 equivalent call inferred from this helper
	local attribute = instance:GetAttribute(attributeName)
	return if typeof(attribute) == "string" then attribute else p
end

local function getNumberRangeAttribute(instance, attributeName: string, range: NumberRange) -- 2 equivalent calls inferred from this helper
	local attribute = instance:GetAttribute(attributeName)

	if typeof(attribute) == "NumberRange" then
		return attribute
	end

	return range
end

local function randomFromRange(numberRangeAttribute: NumberRange)
	if numberRangeAttribute.Min == numberRangeAttribute.Max then
		return numberRangeAttribute.Min
	end

	return random:NextNumber(numberRangeAttribute.Min, numberRangeAttribute.Max)
end

local function getSoundEmitDelay(instance) -- 1 equivalent call inferred from this helper
	local emitDelay = instance:GetAttribute("EmitDelay")

	if typeof(emitDelay) == "number" then
		return emitDelay
	end

	return getNumberAttribute(instance, "Delay", 0) -- inferred equivalent call
end

local function selectSoundFromPool(object)
	local stringAttribute = getStringAttribute(object, "SoundPoolTag", "") -- inferred equivalent call

	if stringAttribute == "" then
		return object
	end

	local tagged = CollectionService:GetTagged(stringAttribute)
	local sounds = {}
	local v2 = {}
	local total = 0

	for _, sound in tagged do
		if not sound:IsA("Sound") then
			continue
		end

		local v3 = math.max(getNumberAttribute(sound, "SoundPoolWeight", 1), 0) -- inferred equivalent call
		table.insert(sounds, sound)
		table.insert(v2, v3)
		total += v3
	end

	if #sounds == 0 then
		return object
	end

	if total > 0 then
		local v3 = random:NextNumber() * total
		local total2 = 0

		for k, v4 in v2 do
			total2 += v4

			if v3 <= total2 then
				return sounds[k]
			end
		end
	end

	return sounds[random:NextInteger(1, #sounds)]
end

local function getSoundParent(instance) -- 1 equivalent call inferred from this helper
	return instance:FindFirstAncestorWhichIsA("BasePart") or workspace.Terrain
end

local function tweenSoundNumber(clone, p: string, p2: number, duration: number)
	local v2 = clone[p]

	if duration <= 0 or v2 == p2 then
		return
	end

	TweenService:Create(clone, TweenInfo.new(duration), { [p] = p2 }):Play()
end

local function cleanupSound(clone) -- 2 equivalent calls inferred from this helper
	if clone.Parent then
		clone:Destroy()
	end
end

local function playSingleSound(instance, instance2, instance3, duration: number)
	if instance2.SoundId == "" then
		return
	end

	local clone = instance2:Clone()

	for _, tag in clone:GetTags() do
		clone:RemoveTag(tag)
	end

	clone.Volume = getNumberAttribute(instance3, "Volume_Start", clone.Volume) -- inferred equivalent call
	clone.PlaybackSpeed = getNumberAttribute(instance3, "Speed_Start", clone.PlaybackSpeed) -- inferred equivalent call

	clone.RollOffMinDistance = getNumberAttribute(instance3, "RollOff_Start", clone.RollOffMinDistance) -- inferred equivalent call
	clone.Parent = getSoundParent(instance) -- inferred equivalent call

	tweenSoundNumber(
		clone,
		"Volume",
		getNumberAttribute(instance3, "Volume_End", clone.Volume), -- inferred equivalent call
		getNumberAttribute(instance3, "Volume_Duration", clone.TimeLength) -- inferred equivalent call
	)

	tweenSoundNumber(
		clone,
		"PlaybackSpeed",
		getNumberAttribute(instance3, "Speed_End", clone.PlaybackSpeed), -- inferred equivalent call
		getNumberAttribute(instance3, "Speed_Duration", clone.TimeLength) -- inferred equivalent call
	)

	tweenSoundNumber(
		clone,
		"RollOffMinDistance",
		getNumberAttribute(instance3, "RollOff_End", clone.RollOffMinDistance), -- inferred equivalent call
		getNumberAttribute(instance3, "RollOff_Duration", clone.TimeLength) -- inferred equivalent call
	)

	if clone.PlayOnRemove then
		clone:Destroy()
		return
	end

	clone:Play()

	if duration > 0 then
		task.delay(duration, function()
			if clone.Parent then
				clone:Stop()
				cleanupSound(clone) -- inferred equivalent call
			end
		end)
		return
	end

	clone.Ended:Once(function()
		cleanupSound(clone) -- inferred equivalent call
	end)

	local v2 = math.max(clone.PlaybackSpeed, 0.001)
	Debris:AddItem(clone, math.max(clone.TimeLength / v2, 0.1) + 1)
end

local function emitSound(instance)
	if instance.Playing then
		instance:Stop()
	end

	local booleanAttribute = getBooleanAttribute(instance, "SoundPoolIsSource", false) -- inferred equivalent call
	local booleanAttribute2 = getBooleanAttribute(instance, "SoundPoolInheritAttributes", false) -- inferred equivalent call
	local v2 = instance

	v2 = booleanAttribute2 and not booleanAttribute and selectSoundFromPool(instance) or v2
	local soundEmitDelay = getSoundEmitDelay(v2) -- inferred equivalent call
	local numberAttribute = getNumberAttribute(v2, "EmitDuration", 0) -- inferred equivalent call
	local v3 = math.floor(getNumberAttribute(v2, "EmitCount", 1)) -- inferred equivalent call
	local numberRangeAttribute = getNumberRangeAttribute(v2, "EmitInterval", NumberRange.new(0, 0)) -- inferred equivalent call
	local v4 = math.floor(getNumberAttribute(v2, "RepeatCount", 1)) -- inferred equivalent call

	local numberRangeAttribute2 = getNumberRangeAttribute(v2, "RepeatInterval", NumberRange.new(0, 0)) -- inferred equivalent call

	if v3 <= 0 or v4 <= 0 then
		return
	end

	local function runSoundSchedule()
		for i = 1, v3 do
			local v5 = v2

			if not (booleanAttribute2 or booleanAttribute) then
				v5 = selectSoundFromPool(instance) or instance
			end

			local v6 = if booleanAttribute2 then v5 else instance

			for j = 1, v4 do
				task.spawn(playSingleSound, instance, v5, v6, numberAttribute)

				if j < v4 and numberRangeAttribute2.Max > 0 then
					task.wait(randomFromRange(numberRangeAttribute2))
				end
			end

			if i < v3 and numberRangeAttribute.Max > 0 then
				task.wait(randomFromRange(numberRangeAttribute))
			end
		end
	end

	if soundEmitDelay > 0 then
		task.delay(soundEmitDelay, runSoundSchedule)
	else
		task.spawn(runSoundSchedule)
	end
end

local function emitParticle(instance)
	local emitCount = instance:GetAttribute("EmitCount")

	if typeof(emitCount) ~= "number" then
		emitCount = nil
	end

	local numberAttribute = getNumberAttribute(instance, "EmitDuration", 0) -- inferred equivalent call

	if (not emitCount or emitCount <= 0) and numberAttribute <= 0 then
		return
	end

	local function runParticle()
		if instance.Enabled then
			instance.Enabled = false
		end

		if numberAttribute > 0 then
			instance.Enabled = true
		end

		if emitCount and emitCount > 0 then
			instance:Emit((math.round(emitCount)))
		end

		if numberAttribute > 0 then
			task.delay(numberAttribute, function()
				if instance.Parent then
					instance.Enabled = false
				end
			end)
		end
	end

	local numberAttribute2 = getNumberAttribute(instance, "EmitDelay", 0) -- inferred equivalent call

	if numberAttribute2 > 0 then
		task.delay(numberAttribute2, runParticle)
	else
		runParticle()
	end
end

local function emitBeamOrTrail(beam)
	local numberAttribute = getNumberAttribute(beam, "EmitDelay", 0) -- inferred equivalent call
	local numberAttribute2 = getNumberAttribute(beam, "EmitDuration", 0) -- inferred equivalent call

	if numberAttribute2 <= 0 and beam:IsA("Beam") then
		numberAttribute2 = getNumberAttribute(beam, "Duration", 1) -- inferred equivalent call
	end

	local function runBeamOrTrail() -- 1 equivalent call inferred from this helper
		beam.Enabled = true

		if numberAttribute2 > 0 then
			task.delay(numberAttribute2, function()
				if beam.Parent then
					beam.Enabled = false
				end
			end)
		end
	end

	if numberAttribute > 0 then
		task.delay(numberAttribute, runBeamOrTrail)
	else
		runBeamOrTrail() -- inferred equivalent call
	end
end

return table.freeze({
	EmitVFX = function(folder)
		local descendants = { folder }

		for _, descendant in folder:GetDescendants() do
			if v[descendant.ClassName] then
				table.insert(descendants, descendant)
			end
		end

		for _, instance in descendants do
			if instance:IsA("ParticleEmitter") then
				emitParticle(instance)
			elseif instance:IsA("Sound") then
				emitSound(instance)
			elseif instance:IsA("Beam") or instance:IsA("Trail") then
				emitBeamOrTrail(instance)
			end
		end
	end
})