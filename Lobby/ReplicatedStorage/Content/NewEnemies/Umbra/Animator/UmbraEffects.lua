local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local Sounds = require(script.Parent.Sounds)

local Umbra = ReplicatedStorage.Assets.Effects.Mob.Umbra
local emitter = {
	RollOffMaxDistance = 300,
	RollOffMinDistance = 20,
	RollOffMode = Enum.RollOffMode.Linear
}

local v = {}
local v2 = {}
local v3 = 0

local UmbraEffects = {}

function UmbraEffects.getTemplate(childName: string, childName2: string)
	local child = Umbra:FindFirstChild(childName)
	return child and child:FindFirstChild(childName2)
end

function UmbraEffects.getGroundPosition(data)
	if data.ForcePosition then
		return data.ForcePosition
	end

	local v4

	if data.IntroPath and not data.IntroDone then
		v4 = data.IntroPath
	else
		v4 = data.Path
	end

	if v4 then
		local success, scalar = pcall(v4.GetScalar, v4, data.PathDistance, data.PathOffset)

		if success and typeof(scalar) == "Vector3" then
			return scalar
		end
	end

	return data.Model:GetPivot().Position
end

function UmbraEffects.clone(p: string, p2: string)
	local template = UmbraEffects.getTemplate(p, p2)

	if not template then
		return nil
	end

	local clone = template:Clone()

	for _, part in { clone, unpack(clone:GetDescendants()) } do
		if not part:IsA("BasePart") then
			continue
		end

		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
	end

	return clone
end

function UmbraEffects.recolorColor(color: Color3, color2: Color3)
	local hsv = color2:ToHSV()
	local _, v4, v5 = color:ToHSV()
	return Color3.fromHSV(hsv, v4, v5)
end

function UmbraEffects.recolor(sequence, color: Color3)
	local colorSequenceKeypoints = {}

	for k, keypoint in sequence.Keypoints do
		colorSequenceKeypoints[k] = ColorSequenceKeypoint.new(
			keypoint.Time,
			UmbraEffects.recolorColor(keypoint.Value, color)
		)
	end

	return ColorSequence.new(colorSequenceKeypoints)
end

function UmbraEffects.recolorDescendants(folder, color: Color3)
	for _, instance in { folder, unpack(folder:GetDescendants()) } do
		if instance:IsA("ParticleEmitter") or instance:IsA("Beam") or instance:IsA("Trail") then
			instance.Color = UmbraEffects.recolor(instance.Color, color)
		elseif instance:IsA("Light") or instance:IsA("BasePart") then
			instance.Color = UmbraEffects.recolorColor(instance.Color, color)
		end
	end
end

function UmbraEffects.addOrbTrails(parent, p: number, color: Color3)
	local trails = {}
	local template = UmbraEffects.getTemplate("MoonFlurry", "Orb")
	local core = template and template:FindFirstChild("Core")
	local top = core and core:FindFirstChild("Top")
	local bot = core and core:FindFirstChild("Bot")

	if not (top and bot) then
		return trails
	end

	local clone = top:Clone()
	local clone2 = bot:Clone()

	for _, child in clone2:GetChildren() do
		child:Destroy()
	end

	clone.Position *= p
	clone2.Position *= p
	clone.Parent = parent
	clone2.Parent = parent

	for _, trail in clone:GetDescendants() do
		if not trail:IsA("Trail") then
			continue
		end

		trail.Attachment0 = clone
		trail.Attachment1 = clone2
		trail.Color = UmbraEffects.recolor(trail.Color, color)
		trail.Enabled = false
		table.insert(trails, trail)
	end

	return trails
end

function UmbraEffects.fadeEmitters(items, p: number)
	for _, item in items do
		local numberSequenceKeypoints = {}

		for k, keypoint in item.transparency.Keypoints do
			local v4 = keypoint.Value + (1 - keypoint.Value) * p
			numberSequenceKeypoints[k] = NumberSequenceKeypoint.new(
				keypoint.Time,
				v4,
				(math.min(keypoint.Envelope, 1 - v4))
			)
		end

		item.emitter.Transparency = NumberSequence.new(numberSequenceKeypoints)
	end
end

local function getSoundAnchor(instance)
	if typeof(instance) == "Vector3" then
		return nil, instance
	end

	if instance:IsA("BasePart") or instance:IsA("Attachment") then
		return instance, nil
	end

	if instance:IsA("Model") and instance.PrimaryPart then
		return instance.PrimaryPart, nil
	end

	local basePart = instance:FindFirstChildWhichIsA("BasePart", true)

	if basePart then
		return basePart, nil
	end

	local v4 = nil

	if instance:IsA("PVInstance") then
		return v4, instance:GetPivot().Position
	end

	return v4, nil
end

function UmbraEffects.playSound(name: string, p, p2: number?)
	local sound = Sounds[name]

	if not sound then
		return nil
	end

	local soundAnchor, position = getSoundAnchor(p)
	local v4 = EasySound.Play({
		id = sound.SoundId,
		name = name,
		volume = sound.Volume or 1,
		looped = sound.Looped,
		parent = soundAnchor,
		position = position,
		emitter = emitter,
		destroyOnEnd = not sound.Looped,
		soundGroupName = "Enemies"
	}, p2)

	v2[v4] = true
	v4.Ended:Once(function()
		v2[v4] = nil
	end)

	return v4
end

function UmbraEffects.holdSounds()
	v3 += 1

	if v3 == 1 then
		for _, sound in Sounds do
			local umbraSoundPreload = Instance.new("AudioPlayer")
			umbraSoundPreload.Name = "UmbraSoundPreload"
			umbraSoundPreload.Archivable = false
			umbraSoundPreload.Asset = `rbxassetid://{sound.SoundId}`
			umbraSoundPreload.Parent = SoundService
			table.insert(v, umbraSoundPreload)
		end
	end

	local flag = false
	return function()
		if flag then
			return
		end

		flag = true
		v3 -= 1

		if v3 == 0 then
			for _, v4 in v do
				v4:Destroy()
			end

			table.clear(v)
		end
	end
end

function UmbraEffects.stopSound(p)
	if p and v2[p] then
		v2[p] = nil
		EasySound.Destroy(p)
	end
end

function UmbraEffects.stopAllSounds()
	for k in v2 do
		EasySound.Destroy(k)
	end

	table.clear(v2)
end

return UmbraEffects