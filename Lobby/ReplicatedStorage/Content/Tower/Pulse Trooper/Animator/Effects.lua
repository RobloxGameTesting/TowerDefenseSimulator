local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Client = ReplicatedStorage.Client
local PulseTrooper = ReplicatedStorage.Assets.Effects.Misc.PulseTrooper

local EmitterManager = require(Shared.Modules.EmitterManager)
local TimescaleUtilities = require(Shared.Modules.TimescaleUtilities)
local TweenService = require(Client.Modules.TweenService)

local function getCircularCurveSize(range: number) -- 1 equivalent call inferred from this helper
	return range * 4 / 3
end

local function createScaledEffectModel(p, name: string, p2: number, vector3: Vector3)
	local model = Instance.new("Model")
	model.Name = name
	p.Parent = model

	model:ScaleTo(1 / math.max(p.Size.X, p.Size.Y, p.Size.Z) * p2)

	local pivot = model:GetPivot()
	model:PivotTo(pivot + (vector3 - pivot.Position))

	return model
end

local function getEffectCleanupDelay(folder)
	local maxValue = 0

	for _, effect in folder:GetDescendants() do
		if effect:IsA("Trail") then
			maxValue = math.max(maxValue, effect.Lifetime)
		elseif effect:IsA("ParticleEmitter") then
			maxValue = math.max(maxValue, effect.Lifetime.Max)
		end
	end

	return maxValue
end

local function toggleLaserEffects(clone, flag: boolean) -- 3 equivalent calls inferred from this helper
	EmitterManager.toggle(clone, flag, "ParticleEmitter")
	EmitterManager.toggle(clone, flag, "Trail")
end

local Effects = {}

function Effects.emitPulse(data)
	local clone = PulseTrooper.Pulse:Clone()
	local floor = clone.Floor
	local lightningRing = clone.LightningRing
	local _1 = lightningRing:FindFirstChild("1")
	local _2 = lightningRing:FindFirstChild("2")
	local v = data.range * 2
	local v2 = data.range / data.pulseSpeed
	local v3 = data.range / math.max(_1.Position.Magnitude, _2.Position.Magnitude)
	local circularCurveSize = getCircularCurveSize(data.range) -- inferred equivalent call
	local position = _1.Position * v3
	local position2 = _2.Position * v3

	_1.Position = Vector3.new(0, 0, 0)
	_2.Position = Vector3.new(0, 0, 0)
	local v4 = {}

	for _, beam in lightningRing:GetDescendants() do
		if not beam:IsA("Beam") then
			continue
		end

		table.insert(v4, {
			Beam = beam,
			CurveSize0 = math.sign(beam.CurveSize0) * circularCurveSize,
			CurveSize1 = math.sign(beam.CurveSize1) * circularCurveSize
		})

		beam.CurveSize0 = 0
		beam.CurveSize1 = 0
		beam.Enabled = true
	end

	local v5 = data.heightAttachment.WorldPosition + Vector3.new(0, 0.1, 0)
	local scaledEffectModel = createScaledEffectModel(floor, "PulseFloor", v, v5)
	local scaledEffectModel2 = createScaledEffectModel(
		PulseTrooper.ImpactBlue:Clone(),
		"PulseImpact",
		data.impactSize,
		data.heightAttachment.WorldPosition
	)

	lightningRing.Position = v5 + Vector3.new(0, 1, 0)
	TweenService:Create(lightningRing, TweenInfo.new(v2 + 0.15, Enum.EasingStyle.Linear), {
		Orientation = Vector3.new(0, 360, 0)
	}):Play()

	clone.Parent = data.parent
	scaledEffectModel.Parent = data.parent
	scaledEffectModel2.Parent = data.parent
	data.maid:Mark(clone)
	data.maid:Mark(scaledEffectModel)
	data.maid:Mark(scaledEffectModel2)

	EmitterManager.manualEmit(scaledEffectModel, "ParticleEmitter")
	EmitterManager.manualEmit(scaledEffectModel2, "ParticleEmitter")

	local tweenInfo = TweenInfo.new(v2, Enum.EasingStyle.Linear)

	local tweenInfo2 = TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
	TweenService:Create(_1, tweenInfo, { Position = position }):Play()
	TweenService:Create(_2, tweenInfo, { Position = position2 }):Play()

	for _, v6 in v4 do
		TweenService:Create(v6.Beam, tweenInfo, {
			CurveSize0 = v6.CurveSize0,
			CurveSize1 = v6.CurveSize1
		}):Play()
	end

	TimescaleUtilities.Delay(v2, function()
		if not clone.Parent then
			return
		end

		for _, v6 in v4 do
			TweenService:Create(v6.Beam, tweenInfo2, { Width0 = 0.1, Width1 = 0.1 }):Play()
		end

		TimescaleUtilities.Delay(0.15, function()
			for _, v6 in v4 do
				v6.Beam.Enabled = false
			end

			data.maid:Unmark(clone)
			data.maid:Unmark(scaledEffectModel)
			data.maid:Unmark(scaledEffectModel2)
			clone:Destroy()
			scaledEffectModel:Destroy()
			scaledEffectModel2:Destroy()
		end)
	end)
end

function Effects.createLaserBeamHandler(data)
	local clone = PulseTrooper.Sweep:Clone()
	local start = clone.Start
	local v = clone.End

	local effectCleanupDelay = getEffectCleanupDelay(clone)

	start.Anchored = true
	v.Anchored = true
	local v2 = {}
	local descendants = {}
	local max = 0

	for _, descendant in clone:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Transparency = 1

			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
		elseif descendant:IsA("ParticleEmitter") then
			table.insert(descendants, descendant)
			max = math.max(max, descendant.Lifetime.Max)
		end

		if not descendant:IsA("Beam") then
			continue
		end

		table.insert(v2, {
			Beam = descendant,
			Width0 = descendant.Width0,
			Width1 = descendant.Width1
		})

		descendant.Width0 = 0
		descendant.Width1 = 0
		descendant.Enabled = true
	end

	toggleLaserEffects(clone, false) -- inferred equivalent call
	local cframe = CFrame.new(0, 0, -data.length)

	local tweenInfo = TweenInfo.new(data.openTime, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)

	local tweenInfo2 = TweenInfo.new(data.closeTime, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
	local flag = false

	local function update() -- 1 equivalent call inferred from this helper
		local worldCFrame = data.attachment.WorldCFrame
		start.CFrame = worldCFrame
		v.CFrame = worldCFrame * cframe
	end

	local function open()
		toggleLaserEffects(clone, true) -- inferred equivalent call

		for _, v3 in v2 do
			TweenService:Create(v3.Beam, tweenInfo, { Width0 = v3.Width0, Width1 = v3.Width1 }):Play()
		end
	end

	local function close()
		for _, v3 in v2 do
			TweenService:Create(v3.Beam, tweenInfo2, { Width0 = 0, Width1 = 0 }):Play()
		end
	end

	local function disableParticles() -- 1 equivalent call inferred from this helper
		for _, v3 in descendants do
			v3.Enabled = false
		end
	end

	local function finish()
		disableParticles() -- inferred equivalent call
		EmitterManager.toggle(clone, false, "Trail")

		return effectCleanupDelay
	end

	local function destroy()
		if flag then
			return
		end

		flag = true
		toggleLaserEffects(clone, false) -- inferred equivalent call
		clone:Destroy()
	end

	update() -- inferred equivalent call
	clone.Parent = data.parent

	return {
		update = update,
		open = open,
		close = close,
		disableParticles = disableParticles,
		particleLifetime = max,
		finish = finish,
		destroy = destroy
	}
end

return Effects