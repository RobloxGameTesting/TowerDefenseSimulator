local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local BSpline = require(ReplicatedStorage.Shared.Modules.BSpline)
local CustomProjectile = require(ReplicatedStorage.Shared.Modules.CustomProjectile)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local Sounds = require(script.Parent.Sounds)
local TweenService2 = require(ReplicatedStorage.Client.Modules.TweenService)
local TransientVFX = require(ReplicatedStorage.Client.Modules.TransientVFX)

local v = {
	BeamCharge = {
		Magnitude = 5,
		Roughness = 15,
		FadeIn = 0.05,
		CancelTime = 0.1,
		FadeOut = 1.5,
		Radius = 200
	},
	BeamBlast = {
		Magnitude = 2.5,
		Roughness = 15,
		FadeIn = 0.1,
		FadeOut = 0.25,
		Radius = 200
	},
	MeteorFalling = {
		Magnitude = 1,
		Roughness = 25,
		FadeIn = 0.1,
		FadeOut = 0.25,
		Radius = 50
	},
	MeteorExplosion = {
		Magnitude = 1.2,
		Roughness = 8,
		FadeIn = 0.02,
		CancelTime = 0.15,
		FadeOut = 0.3,
		Radius = 100
	}
}

local cframe = CFrame.new(0, -0.3, 0)

local random = Random.new()

local Effects = {}

local function getAssets() -- 5 equivalent calls inferred from this helper
	return ReplicatedStorage.Assets.Effects.Mob.EchoesOfResentment
end

function Effects.createMoonfallIndicator(object, position: Vector3, p: number, _: number)
	local clone = getAssets().Moonfall.Indicator:Clone() -- inferred equivalent call
	local primaryPart = clone.PrimaryPart
	local v2 = math.max(primaryPart.Size.X, primaryPart.Size.Y, primaryPart.Size.Z)
	clone:ScaleTo(clone:GetScale() * p * 2 / v2)
	clone:PivotTo(CFrame.new(position) * clone:GetPivot().Rotation)
	local size = primaryPart.Size
	local activeUntilImpact = primaryPart["ActiveUntil Impact"]
	EmitterManager.toggle(clone, false)
	clone.Parent = workspace.Trash
	TransientVFX.track(clone, { registerLOD = false })
	EmitterManager.manualEmit(primaryPart["Dots(Emit)"], "ParticleEmitter")
	EmitterManager.toggle(activeUntilImpact, true, "ParticleEmitter")
	primaryPart.Size = Vector3.new(size.X, 0.001, 0.001)

	local tween = TweenService:Create(primaryPart, TweenInfo.new(0.5), { Size = size })
	tween:Play()
	local v3 = Maid.new()
	local flag = false
	local function finish(flag2: boolean?)
		if flag then
			return
		end

		flag = true
		tween:Cancel()
		primaryPart.Size = size
		EmitterManager.toggle(clone, false, "ParticleEmitter")

		if flag2 then
			EmitterManager.manualEmit(primaryPart.HitVFX, "ParticleEmitter")
			local meteorExplosion = v.MeteorExplosion
			Shaker:Shake(
				{ meteorExplosion.Magnitude, meteorExplosion.Roughness, meteorExplosion.FadeIn },
				meteorExplosion.CancelTime,
				meteorExplosion.FadeOut,
				{ position = position, radius = meteorExplosion.Radius }
			)
		end

		local tween2 = TweenService:Create(primaryPart.SurfaceGui.Border, TweenInfo.new(0.25), {
			ImageTransparency = 1
		})
		v3:Mark(function()
			tween2:Cancel()
		end)
		tween2:Play()
		Debris:AddItem(clone, 2)
	end
	clone.Destroying:Once(function()
		flag = true
		tween:Cancel()
		v3:Sweep()
	end)
	object:Mark(finish)
	return finish
end

function Effects.createMeteorAsset()
	return getAssets().Moonfall.Meteor:Clone() -- inferred equivalent call
end

local function createMeteorPath(vector3: Vector3, vector3_2: Vector3)
	local number = random:NextNumber(0, 6.283185307179586)
	local vector3_3 = Vector3.new(math.cos(number), 0, (math.sin(number)))
	local number2 = random:NextNumber(10, 25)

	return BSpline.new({ vector3, vector3:Lerp(vector3_2, 0.5) + vector3_3 * number2, vector3_2 }, 2, 24)
end

function Effects.createMeteor(vector3: Vector3, max: number, value: number?)
	local meteorAsset = Effects.createMeteorAsset()
	local number = random:NextNumber(0, 6.283185307179586)
	local number2 = random:NextNumber(10, 25)

	local v2 = vector3 + Vector3.new(math.cos(number) * number2, 100, math.sin(number) * number2)

	local elapsedTime = math.clamp(value or 0, 0, max)
	local meteorPath = createMeteorPath(v2, vector3)
	local v3 = elapsedTime / max
	local solvePosition = meteorPath:SolvePosition(v3)
	local solveTangent = meteorPath:SolveTangent(v3)
	meteorAsset.CFrame = CFrame.lookAt(solvePosition, solvePosition + solveTangent)
	meteorAsset.Parent = workspace.Trash

	local v4 = EasySound.Play({
		id = Sounds.MoonfallProjLoop.SoundId,
		volume = Sounds.MoonfallProjLoop.Volume,
		emitter = Sounds.MoonfallProjLoop.Emitter,
		name = "MoonfallProjLoop",
		parent = meteorAsset,
		looped = true,
		playbackSpeed = random:NextNumber(0.9, 1.15),
		soundGroupName = "Enemies"
	})

	local meteorFalling = v.MeteorFalling
	local shake = Shaker:Shake(
		{ meteorFalling.Magnitude, meteorFalling.Roughness, meteorFalling.FadeIn },
		nil,
		meteorFalling.FadeOut,
		{ part = meteorAsset, radius = meteorFalling.Radius }
	)

	EmitterManager.toggle(meteorAsset, true, "Beam")
	EmitterManager.toggle(meteorAsset, true, "Trail")
	EmitterManager.manualEmit(meteorAsset, "ParticleEmitter")

	local flag = false
	local function finish()
		if flag then
			return
		end

		flag = true
		EasySound.Destroy(v4)
		shake:Stop(meteorFalling.FadeOut)
		meteorAsset.Transparency = 1
		EmitterManager.toggle(meteorAsset, false)

		for _, emitter in meteorAsset:GetDescendants() do
			if emitter:IsA("ParticleEmitter") then
				emitter:Clear()
			end
		end

		Debris:AddItem(meteorAsset, 2)
	end
	meteorAsset.Destroying:Once(finish)

	CustomProjectile:ThrowProjectile(v2, vector3, max, meteorAsset, function(data)
		if flag or not data.part.Parent then
			return data.lastCFrame
		end

		local solvePosition2 = data.path:SolvePosition(data.alpha)
		local solveTangent2 = data.path:SolveTangent(data.alpha)
		return CFrame.lookAt(solvePosition2, solvePosition2 + solveTangent2)
	end, function(p)
		p.path:Destroy()
		finish()
	end, { elapsedTime = elapsedTime, lastCFrame = meteorAsset.CFrame, path = meteorPath })

	return finish
end

function Effects.createCurseCasting(instance)
	local primaryPart = instance.PrimaryPart
	local clone = getAssets().CurseCasting:Clone() -- inferred equivalent call
	local moonlight = clone.BeamBot.Moonlight
	local width0 = moonlight.Width0
	local width1 = moonlight.Width1
	moonlight.Width0 = 0
	moonlight.Width1 = 0
	clone:PivotTo(primaryPart.Node.WorldCFrame + Vector3.new(0, 0.1, 0))
	clone.Anchored = true
	clone.Parent = workspace.Trash
	TransientVFX.track(clone, { registerLOD = false })
	local tween = TweenService:Create(moonlight, TweenInfo.new(1), {
		Width0 = width0,
		Width1 = width1
	})

	tween:Play()
	local v2 = false
	return function()
		if v2 or not clone.Parent then
			return
		end

		v2 = true
		tween:Cancel()
		EmitterManager.toggle(clone, false, "ParticleEmitter")
		TweenService:Create(moonlight, TweenInfo.new(1), { Width0 = 0, Width1 = 0 }):Play()
		Debris:AddItem(clone, 3)
	end
end

function Effects.attachCurse(instance)
	local clone = getAssets().Curse:Clone() -- inferred equivalent call

	clone:PivotTo(instance.PrimaryPart.CFrame * cframe)
	clone.Anchored = false
	clone.Massless = true
	local weldConstraint = Instance.new("WeldConstraint")
	weldConstraint.Part0 = instance.PrimaryPart
	weldConstraint.Part1 = clone
	weldConstraint.Parent = clone
	clone.Parent = workspace.Trash
	EmitterManager.toggle(clone, true, "ParticleEmitter")
	local track = TransientVFX.track(clone, { registerLOD = false })
	local flag = false
	return function(flag2: boolean?)
		if flag2 then
			track()
			return
		end

		if flag then
			return
		end

		flag = true
		EmitterManager.toggle(clone, false, "ParticleEmitter")

		local destroyingConnection = instance.Destroying:Once(track)
		clone.Destroying:Once(function()
			destroyingConnection:Disconnect()
		end)
		Debris:AddItem(clone, 5)
	end
end

function Effects.createEclipse(object, vector3: Vector3)
	local clone = getAssets().EyeOfTheEclipse:Clone() -- inferred equivalent call
	local moon = clone.Moon
	local moon2 = moon.Moon
	local v2 = clone.End
	moon:PivotTo(CFrame.new(vector3 + Vector3.new(0, 18, 0)) * moon:GetPivot().Rotation)
	v2.Transparency = 1
	local start = moon2.Start
	local attachment = v2.Attachment

	local transparency = moon2.Transparency
	moon2.Transparency = 1
	local v3 = {}

	for _, beam in clone:GetDescendants() do
		if not beam:IsA("Beam") then
			continue
		end

		v3[beam] = { beam.Width0, beam.Width1 }
		beam.Width0 = 0
		beam.Width1 = 0
	end

	EmitterManager.toggle(clone, false)
	local particleEmitter = start.ParticleEmitter
	particleEmitter.Rate = 0
	particleEmitter.Lifetime = NumberRange.new(1e999)
	particleEmitter.Transparency = NumberSequence.new(0)
	particleEmitter:SetAttribute("EmitCount", 0)
	EmitterManager.toggle(moon, true, "ParticleEmitter")
	particleEmitter.Enabled = false
	clone.Parent = workspace.Trash

	particleEmitter:Emit(1)
	EmitterManager.manualEmit(moon, "ParticleEmitter")
	EasySound.Play({
		id = Sounds.MoonSpawn.SoundId,
		volume = Sounds.MoonSpawn.Volume,
		emitter = Sounds.MoonSpawn.Emitter,
		name = "MoonSpawn",
		parent = moon2,
		destroyOnEnd = true,
		soundGroupName = "Enemies"
	})

	local v4 = Maid.new()
	local v5 = Maid.new()
	local tween = TweenService2:Create(moon2, TweenInfo.new(0.5), { Transparency = transparency })

	v4:Mark(function()
		tween:Cancel()
	end)
	tween:Play()
	local beamCharge = v.BeamCharge
	local beamBlast = v.BeamBlast

	local shake = Shaker:Shake(
		{ beamCharge.Magnitude, beamCharge.Roughness, beamCharge.FadeIn },
		beamCharge.CancelTime,
		beamCharge.FadeOut,
		{ part = moon2, radius = beamCharge.Radius }
	)

	local v6 = nil
	local v7 = nil
	local flag = false
	local flag2 = false

	local function updateTarget(vector3_2: Vector3)
		if flag2 then
			return
		end

		local worldPosition = start.WorldPosition
		local v8 = vector3_2 - worldPosition
		local map = workspace:FindFirstChild("Map")
		local ground = map and map:FindFirstChild("Ground")

		if ground and v8.Magnitude > 0 then
			local raycastParams = RaycastParams.new()
			raycastParams.FilterType = Enum.RaycastFilterType.Include
			raycastParams.FilterDescendantsInstances = { ground }
			local raycastResult = workspace:Raycast(worldPosition, v8.Unit * (v8.Magnitude + 100), raycastParams)

			if raycastResult then
				vector3_2 = raycastResult.Position
			end
		end

		v2.CFrame = CFrame.new(vector3_2 - attachment.Position)
	end

	local function open()
		if flag2 or flag then
			return
		end

		flag = true
		shake:Stop(beamCharge.FadeOut)
		v6 = Shaker:Shake({ beamBlast.Magnitude, beamBlast.Roughness, beamBlast.FadeIn }, nil, beamBlast.FadeOut, {
			part = v2,
			radius = beamBlast.Radius
		})

		local beamStart = Sounds.BeamStart
		local v8 = EasySound.Play({
			id = beamStart.SoundId,
			volume = beamStart.Volume,
			emitter = beamStart.Emitter,
			name = "BeamStart",
			parent = v2,
			soundGroupName = "Enemies"
		})

		v4:Mark(function()
			EasySound.Destroy(v8)
		end)
		v7 = EasySound.Play({
			id = Sounds.BeamLoop.SoundId,
			volume = Sounds.BeamLoop.Volume,
			emitter = Sounds.BeamLoop.Emitter,
			name = "BeamLoop",
			parent = v2,
			looped = true,
			soundGroupName = "Enemies"
		})

		EmitterManager.toggle(v2, true, "ParticleEmitter")
		EmitterManager.manualEmit(v2, "ParticleEmitter")

		for instance, v9 in v3 do
			instance.Enabled = true
			local tween2 = TweenService2:Create(instance, TweenInfo.new(0.25), {
				Width0 = v9[1],
				Width1 = v9[2]
			})

			v4:Mark(function()
				tween2:Cancel()
			end)
			tween2:Play()
		end
	end

	local function close()
		if flag2 then
			return
		end

		flag2 = true

		if not flag then
			shake:Stop(beamCharge.FadeOut)
		end

		if v6 then
			v6:Stop(beamBlast.FadeOut)
		end

		if v7 then
			EasySound.Destroy(v7)
			v7 = nil
		end

		v4:Sweep()

		if flag then
			EasySound.Play({
				id = Sounds.BeamEnd.SoundId,
				volume = Sounds.BeamEnd.Volume,
				emitter = Sounds.BeamEnd.Emitter,
				name = "BeamEnd",
				parent = v2,
				destroyOnEnd = true,
				soundGroupName = "Enemies"
			})
		end

		EmitterManager.toggle(clone, false, "ParticleEmitter")
		particleEmitter:Clear()

		for instance in v3 do
			local tween2 = TweenService2:Create(instance, TweenInfo.new(0.25), {
				Width0 = 0,
				Width1 = 0
			})
			v5:Mark(function()
				tween2:Cancel()
			end)
			tween2:Play()
		end

		local tween2 = TweenService2:Create(moon2, TweenInfo.new(2), { Transparency = 1 })
		v5:Mark(function()
			tween2:Cancel()
		end)
		tween2:Play()
		Debris:AddItem(clone, 7)
	end
	clone.Destroying:Once(function()
		v4:Sweep()
		v5:Sweep()

		if v7 then
			EasySound.Destroy(v7)
			v7 = nil
		end

		if not flag2 then
			flag2 = true

			if not flag then
				shake:Stop(beamCharge.FadeOut)
			end

			if v6 then
				v6:Stop(beamBlast.FadeOut)
			end
		end
	end)
	object:Mark(close)
	return { updateTarget = updateTarget, open = open, close = close }
end

return Effects