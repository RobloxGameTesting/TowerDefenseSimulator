local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Projectile = require(ReplicatedStorage.Shared.Modules.Projectile)
local Skins = require(script.Skins)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local random = Random.new()

local v = {}
local impactEffectSet = {}

local function resolveSkin(name: string) -- 1 equivalent call inferred from this helper
	local default = Skins.Default
	local v2 = Skins[name] or default
	return {
		PaintColor = v2.PaintColor or default.PaintColor,
		FireSoundId = v2.FireSoundId or default.FireSoundId,
		SplatSoundId = v2.SplatSoundId or default.SplatSoundId
	}
end

local function getPaintTemplate(p: string, color: Color3?)
	local paint = ReplicatedStorage.Assets.Effects.Projectile:WaitForChild("Paint")

	if not color then
		return paint
	end

	local v2 = v[p]

	if not v2 then
		v2 = paint:Clone()
		v2.Color = color
		v[p] = v2
	end

	return v2
end

local function tintEmitters(folder, color: Color3)
	for _, emitter in folder:GetDescendants() do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		local colorSequenceKeypoints = {}

		for _, keypoint in emitter.Color.Keypoints do
			local value = keypoint.Value
			table.insert(
				colorSequenceKeypoints,
				ColorSequenceKeypoint.new(
					keypoint.Time,
					Color3.new(value.R * color.R, value.G * color.G, value.B * color.B)
				)
			)
		end

		emitter.Color = ColorSequence.new(colorSequenceKeypoints)
	end
end

local function getImpactEffect(p: string, name: string, color: Color3)
	local impactEffect = `{p}/{name}`

	if impactEffectSet[impactEffect] then
		return impactEffect
	end

	local v2 = ReplicatedStorage.Assets.Effects.SingleEmit[p]
	local clones = {}

	for _, attachment in v2:GetChildren() do
		if not attachment:IsA("Attachment") then
			continue
		end

		local clone = attachment:Clone()
		tintEmitters(clone, color)
		table.insert(clones, clone)
	end

	EmitterManager.register(impactEffect, clones, v2)
	impactEffectSet[impactEffect] = true
	return impactEffect
end

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self._skin = resolveSkin(self.Model.Name) -- inferred equivalent call

	self.Executables = {
		Projectile = function(vector3: Vector3, _: number?)
			self:_fire(vector3)
		end
	}
end

function Animator:_getStart()
	return self.Model.Weapon.Handle.Configuration.Start.Value
end

function Animator:_fire(vector3: Vector3)
	self:Face(vector3)
	self:Animate("Fire")

	local start = self:_getStart()
	local name = self.Model.Name
	local paintColor = self._skin.PaintColor
	local paint = ReplicatedStorage.Assets.Effects.Projectile:WaitForChild("Paint")
	local part

	if paintColor then
		part = v[name]

		if not part then
			part = paint:Clone()
			part.Color = paintColor
			v[name] = part
		end
	else
		part = paint
	end

	if not start:GetAttribute("PaintTinted") then
		tintEmitters(start, part.Color)
		start:SetAttribute("PaintTinted", true)
	end

	EasySound.Play({
		id = self._skin.FireSoundId,
		parent = start.Parent,
		audioGroup = "Towers",
		destroyOnEnd = true,
		timeScaled = true,
		playbackSpeed = random:NextNumber(0.9, 1.1)
	})

	EmitterManager.manualEmit(start, "ParticleEmitter")

	local v2 = {
		Part = part,
		Speed = 150,
		Gravity = 4,
		Type = "Linear",
		Start = start.WorldCFrame,
		End = vector3,
		Turn = 0
	}

	local calcDuration = Projectile:CalcDuration(v2)
	Projectile:Throw(v2)

	TimescaleUtilities.Delay(calcDuration, function()
		self:_splat(vector3, part.Color)
	end)
end

function Animator:_splat(position: Vector3, color: Color3)
	local v2 = self:GetLevel() >= 5 and "PaintballerImpactMax" or "PaintballerImpact"

	EmitterManager.Emit(getImpactEffect(v2, self.Model.Name, color), CFrame.new(position))

	EasySound.Play({
		id = self._skin.SplatSoundId,
		position = position,
		audioGroup = "Towers",
		playbackSpeed = random:NextNumber(0.9, 1.1)
	})
end

return Animator