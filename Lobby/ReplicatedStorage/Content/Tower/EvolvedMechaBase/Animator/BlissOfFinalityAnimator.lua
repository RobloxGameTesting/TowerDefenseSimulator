local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Client = ReplicatedStorage.Client
local Modules = Client.Modules

local modules = ReplicatedStorage.Shared.Modules
local Shared = script.Parent.Parent.Shared
local Projectile = ReplicatedStorage.Assets.Effects.Projectile

local BSpline = require(modules.BSpline)
local CustomProjectile = require(modules.CustomProjectile)
local EasySound = require(modules.EasySound)
local EmitterManager = require(modules.EmitterManager)
local FractalitySpring = require(ReplicatedStorage.Packages.FractalitySpring)
local GameState = require(modules.GameState)
local Maid = require(modules.Maid)
local MapManager = require(modules.MapManager)
local MechaBaseUtils = require(Shared.MechaBaseUtils)
local ServerTicks = require(modules.ServerTicks)
local Shaker = require(Modules.Shaker)
local Sounds = require(script.Parent.Sounds)
local TimescaleUtilities = require(modules.TimescaleUtilities)
local TooltipStore = require(Client.Interfaces.Stores.Shared.TooltipStore)
local spr = require(modules.spr)

local BulletProjectile = require(Modules.VisualEffects.BulletProjectile)
local TweenService = require(Modules.TweenService)

local random = Random.new()

local function getConfigValue(instance, childName: string) -- 8 equivalent calls inferred from this helper
	local objectValue = instance:FindFirstChild(childName)

	if objectValue and objectValue:IsA("ObjectValue") then
		return objectValue.Value
	end

	return nil
end

local function createPortal(cframe: CFrame, name: string)
	local v = Maid.new()
	local clone = MechaBaseUtils.getMechaBaseAsset("SpaceWarpPortal", name):Clone()
	local scale = clone:GetScale()
	v:Mark(clone)
	clone:PivotTo(cframe)
	clone:ScaleTo(0.001)
	clone.Parent = workspace:FindFirstChild("Trash") or workspace
	local tween = TweenService:Create(clone, TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
		Scale = 0.001
	})

	v:Mark(tween.Completed:Once(function()
		v:Sweep()
	end))
	v:Mark(function()
		spr.stop(clone, "Scale")
		tween:Cancel()
	end)
	local function open()
		if clone.Parent then
			spr.target(clone, 0.6, 1, { Scale = scale }, { timeScale = true })
		end
	end
	local function close()
		if clone.Parent then
			spr.stop(clone, "Scale")
			tween:Play()
		end
	end
	local function destroy()
		v:Sweep()
	end
	return open, close, destroy
end

local function prepareLaserModel(radius: number, name: string)
	local blissOfFinalityLaser = MechaBaseUtils.getMechaBaseAsset("Laser", name):Clone()
	blissOfFinalityLaser.Name = "BlissOfFinalityLaser"
	local start = blissOfFinalityLaser.Start
	local goal = blissOfFinalityLaser.Goal
	EmitterManager.toggle(blissOfFinalityLaser, false, "ParticleEmitter")
	EmitterManager.toggle(start, false, "Beam")

	local result = {}

	for _, beam in start:GetDescendants() do
		if not beam:IsA("Beam") then
			continue
		end

		result[beam] = { beam.Width0, beam.Width1 }
		beam.Width0 = 0
		beam.Width1 = 0
	end

	blissOfFinalityLaser.PrimaryPart = start

	local primaryPart = goal.PrimaryPart
	goal:ScaleTo(radius / (primaryPart and math.max(primaryPart.Size.X, primaryPart.Size.Z) / 2 or 6) * 0.5)

	for _, part in blissOfFinalityLaser:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end

		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
		part.Transparency = 1
	end

	return blissOfFinalityLaser, start, goal, result
end

local BlissOfFinalityAnimator = {}
BlissOfFinalityAnimator.__index = BlissOfFinalityAnimator

function BlissOfFinalityAnimator.new(data)
	local object = setmetatable({}, BlissOfFinalityAnimator)
	local time = ServerTicks.getTime()
	object.id = data.state.id
	object._tower = data.tower
	object._state = data.state
	object._destroyed = false
	object._departing = false
	object._arriving = not data.skipIntro and time < data.state.arrivesAt
	object._roll = 0
	object._rocketSoundIndex = 0
	object._fireSoundEndsAt = 0
	object._boneTransforms = {}
	object._laserPosition = Vector3.new(0, 0, 0)
	object._laserBeams = {}
	object._laserAimSpring = FractalitySpring.new(1, 1, CFrame.identity, CFrame.identity)
	object._laserOpened = false
	object._laserClosing = false
	object._laserFading = false
	object._laserParticlesStopped = false
	object._laserRaycastParams = RaycastParams.new()
	object._laserRaycastParams.IgnoreWater = true
	object._laserPositionSpring = FractalitySpring.new(
		1,
		data.tower.Stats.Attributes.BOF_LaserMoveSpeed,
		Vector3.new(0, 0, 0),
		Vector3.new(0, 0, 0)
	)

	object._maid = Maid.new()
	object._laserMaid = Maid.new()
	object._laserTweenMaid = Maid.new()
	object._laserShakeMaid = Maid.new()
	object._motionMaid = Maid.new()
	object._arrivalMaid = Maid.new()
	object._projectileMaid = Maid.new()
	object._maid:Mark(object._laserTweenMaid)
	object._maid:Mark(object._laserShakeMaid)
	object._maid:Mark(object._laserMaid)
	object._maid:Mark(object._motionMaid)
	object._motionMaid:Mark(object._arrivalMaid)

	local clone = MechaBaseUtils.getMechaBaseAsset("BlissOfFinality", data.tower.Model.Name):Clone()
	object._maid:Mark(clone)
	object._motionMaid:Mark(TooltipStore.registerModel(clone, function()
		local attributes = object._tower.Stats.Attributes
		return {
			tooltipType = "Health",
			tooltipValue = {
				Name = `{object._tower.OwnerName}'s Bliss of Finality`,
				Model = clone,
				IsEnemy = false,
				Health = 8000000,
				MaxHealth = 8000000,
				Stats = {
					{ Icon = "Damage", Value = attributes.BOF_GatlingDamage },
					{ Icon = "ExplosionDamage", Value = attributes.BOF_MissileDamage },
					{ Icon = "BlissOfFinality", Value = attributes.BOF_LaserDamage }
				}
			}
		}
	end))

	local vfx = clone:FindFirstChild("VFX")

	for _, descendant in clone:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = not (vfx and descendant:IsDescendantOf(vfx))
			descendant.CanCollide = false
			descendant.CanTouch = false
			local canQuery

			if descendant.Transparency < 1 then
				canQuery = not (vfx and descendant:IsDescendantOf(vfx))
			else
				canQuery = false
			end

			descendant.CanQuery = canQuery

			descendant.CastShadow = false
		elseif descendant:IsA("Bone") then
			object._boneTransforms[descendant] = descendant.Transform
		end
	end

	local orbitCFrame = object:_getOrbitCFrame(time)
	local v = orbitCFrame.Position - orbitCFrame.LookVector * 300
	local v2

	if object._arriving then
		v2 = CFrame.new(v) * orbitCFrame.Rotation
	else
		v2 = orbitCFrame
	end

	clone:PivotTo(v2)

	if not object._arriving then
		clone.Parent = workspace:FindFirstChild("Trash") or workspace
	end

	object._model = clone
	object._config = clone:FindFirstChild("Config")
	object._sounds = {}
	local v3 = Sounds.BOF[data.tower.Model.Name] or Sounds.BOF.Default

	for k, v4 in v3 do
		if k ~= "SpawnIntro" and k ~= "Outro" then
			object:_createSound(k, v4.id, v4.emitter, k == "RocketFire" and 4 or 1)
		end
	end

	object._maid:Mark(function()
		for _, sound in object._sounds do
			EasySound.Destroy(sound)
		end

		table.clear(object._sounds)
	end)
	object:_playSound("FlyLoop")

	if object._arriving then
		local attributes = data.tower.Stats.Attributes
		local v4 = math.min(attributes.BOF_ArrivalDuration, data.state.arrivesAt - time)
		local v5 = math.max(data.state.arrivesAt - time - v4, 0)

		local portal, close, destroy = createPortal(CFrame.new(v) * orbitCFrame.Rotation, data.tower.Model.Name)
		portal()
		local v6 = TimescaleUtilities.Delay(data.state.arrivesAt - time + 2, close)
		object._maid:Mark(function()
			if coroutine.status(v6) == "suspended" then
				task.cancel(v6)
			end

			destroy()
		end)
		local spawnIntro = v3.SpawnIntro
		EasySound.Play({
			id = spawnIntro.id,
			volume = spawnIntro.volume,
			emitter = spawnIntro.emitter,
			position = orbitCFrame.Position,
			startTime = math.max(
				time - (data.state.arrivesAt - attributes.BOF_ArrivalDelay - attributes.BOF_ArrivalDuration),
				0
			),
			audioGroup = "Towers",
			destroyOnEnd = true
		})

		local tween = TweenService:Create(
			clone,
			TweenInfo.new(v4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out, 0, false, v5),
			{ CFrame = orbitCFrame }
		)

		object._arrivalMaid:Mark(function()
			tween:Cancel()
		end)
		tween:Play()
	end

	object._motionMaid:Mark(RunService.RenderStepped:Connect(function(dt: number)
		object:_stepMotion(dt)
	end))
	object:_stepMotion(0)
	object:updateState(data.state)

	return object
end

function BlissOfFinalityAnimator:_createSound(p: string, id, emitter, p2: number)
	local model = self._model

	if not model then
		return
	end

	local v = (Sounds.BOF[self._tower.Model.Name] or Sounds.BOF.Default)[p]

	for i = 1, p2 do
		local parent = model.PrimaryPart
		local name

		if p2 > 1 then
			name = `{p}{i}`
			local attachment = Instance.new("Attachment")
			attachment.Name = name
			attachment.Parent = parent
			parent = attachment
		else
			name = p
		end

		local v2 = EasySound.Create({
			id = id,
			volume = v and v.volume,
			looped = v and v.looped,
			emitter = emitter,
			parent = parent,
			audioGroup = "Towers"
		})

		if p2 > 1 then
			v2.Volume = v and v.volume or 1
		end

		self._sounds[name] = v2
	end
end

function BlissOfFinalityAnimator:_playSound(p: string)
	local sound = self._sounds[p]

	if sound and not (sound.Looping and sound.IsPlaying) then
		sound.TimePosition = 0
		sound:Play()
	end
end

function BlissOfFinalityAnimator:_getOrbitCFrame(p: number)
	local state = self._state
	local v = state.radius + 20
	local v2 = state.angle + math.max(p - state.arrivesAt, 0) * state.angularSpeed
	local v3 = state.center + Vector3.new(math.cos(v2), 0, (math.sin(v2))) * v
	local v4 = v2 + state.angularSpeed * (1 / 15)
	local v5 = state.center + Vector3.new(math.cos(v4), 0, (math.sin(v4))) * v

	return CFrame.lookAt(v3, v5), (v5 - v3) / (1 / 15)
end

function BlissOfFinalityAnimator:_stepMotion(p: number)
	if self._destroyed or self._departing then
		return
	end

	local time = ServerTicks.getTime()

	if self._sounds.Fire.IsPlaying and self._fireSoundEndsAt <= time then
		self._sounds.Fire:Stop()
	end

	local model = self._model

	if not model then
		return
	end

	if self._state.expiresAt <= time then
		self:depart()
		return
	end

	if self._arriving then
		if not model.Parent and self._state.arrivesAt - self._tower.Stats.Attributes.BOF_ArrivalDuration <= time then
			model.Parent = workspace:FindFirstChild("Trash") or workspace
			Shaker:ShakePreset("Bump", 0.1, 0.4, {
				position = self:_getOrbitCFrame(time).Position,
				radius = 300
			})
		end

		if time < self._state.arrivesAt then
			return
		end

		self._arrivalMaid:Sweep()
		self._arriving = false
	end

	local orbitCFrame, v = self:_getOrbitCFrame(time)
	local v2 = -math.sign(self._state.angularSpeed) * math.min(v.Magnitude * 0.017453292519943295, 0.13962634015954636)
	self._roll += (v2 - self._roll) * (1 - math.exp(p * -6 * GameState.TimeScale))

	model:PivotTo(orbitCFrame * CFrame.Angles(0, 0, self._roll))
end

function BlissOfFinalityAnimator:depart()
	if self._destroyed or self._departing then
		return
	end

	self._departing = true
	self._arriving = false
	self._sounds.Fire:Stop()
	self:_clearLaser()
	self._motionMaid:Sweep()

	local model = self._model

	if not model then
		self:Destroy()
		return
	end

	local pivot = model:GetPivot()
	local outro = (Sounds.BOF[self._tower.Model.Name] or Sounds.BOF.Default).Outro
	EasySound.Play({
		id = outro.id,
		volume = outro.volume,
		emitter = outro.emitter,
		position = pivot.Position,
		audioGroup = "Towers",
		destroyOnEnd = true
	})

	local cframe = CFrame.lookAt(pivot.Position, pivot.Position + pivot.LookVector)
	local cframe2 = cframe + pivot.LookVector * 30
	local cframe3 = cframe + pivot.LookVector * 300
	local portal, v = createPortal(cframe3, self._tower.Model.Name)
	portal()
	TimescaleUtilities.Delay(3.7, v)
	local tween = TweenService:Create(model, TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {
		CFrame = cframe2
	})

	self._motionMaid:Mark(function()
		tween:Cancel()
	end)
	self._motionMaid:Mark(tween.Completed:Connect(function()
		if self._destroyed then
			return
		end

		Shaker:ShakePreset("Bump", 0.1, 0.4, { position = model:GetPivot().Position, radius = 300 })

		local tween2 = TweenService:Create(
			model,
			TweenInfo.new(0.7, Enum.EasingStyle.Exponential, Enum.EasingDirection.In),
			{ CFrame = cframe3 }
		)

		self._motionMaid:Mark(function()
			tween2:Cancel()
		end)
		self._motionMaid:Mark(tween2.Completed:Connect(function()
			self:Destroy()
		end))
		tween2:Play()
	end))
	tween:Play()
end

function BlissOfFinalityAnimator:_getPosition()
	local model = self._model
	local primaryPart = model and model.PrimaryPart

	if primaryPart then
		return primaryPart.Position
	end

	return self._state.cframe.Position
end

function BlissOfFinalityAnimator:_getConfig(childName: string, p: number?)
	local config = self._config
	local child = config and config:FindFirstChild(childName)

	if p and child then
		return (child:FindFirstChild((tostring(p))))
	end

	return child
end

function BlissOfFinalityAnimator:_getWeaponPosition(p: string, p2: number?)
	local attachment = self:_getConfig(p, p2)

	if attachment then
		attachment = getConfigValue(attachment, "StartAtt") -- inferred equivalent call
	end

	if attachment and attachment:IsA("Attachment") then
		return attachment.WorldPosition
	end

	return (self:_getPosition())
end

function BlissOfFinalityAnimator:_aimWeapon(p: string, vector3: Vector3, p2: number?)
	local config = self:_getConfig(p, p2)

	if not config then
		return
	end

	local configValue = getConfigValue(config, "BaseBone") -- inferred equivalent call
	local configValue2 = getConfigValue(config, "SwivelBone") -- inferred equivalent call

	if not (configValue and configValue:IsA("Bone") and configValue2 and configValue2:IsA("Bone")) then
		return
	end

	local boneTransform = self._boneTransforms[configValue]
	local boneTransform2 = self._boneTransforms[configValue2]

	if not (boneTransform and boneTransform2) then
		return
	end

	configValue.Transform = boneTransform

	local pointToObjectSpace = configValue.TransformedWorldCFrame:PointToObjectSpace(vector3)
	local v = math.atan2(-pointToObjectSpace.X, -pointToObjectSpace.Z)

	configValue.Transform = boneTransform * CFrame.Angles(0, v, 0)
	configValue2.Transform = boneTransform2

	local transformedWorldCFrame = configValue2.TransformedWorldCFrame
	local pointToObjectSpace2 = transformedWorldCFrame:PointToObjectSpace(vector3)
	local v2 = math.sqrt(pointToObjectSpace2.Y * pointToObjectSpace2.Y + pointToObjectSpace2.Z * pointToObjectSpace2.Z)

	if v2 <= 0.001 then
		return
	end

	local v3 = math.atan2(pointToObjectSpace2.Y, -pointToObjectSpace2.Z)
	local startAttachment = configValue2:FindFirstChild("StartAttachment")

	if startAttachment and startAttachment:IsA("Attachment") then
		v3 -= math.asin((math.clamp(
			transformedWorldCFrame:PointToObjectSpace(startAttachment.WorldPosition).Y / v2,
			-1,
			1
		)))
	end

	configValue2.Transform = boneTransform2 * CFrame.Angles(v3, 0, 0)
end

function BlissOfFinalityAnimator:_aimLaser(vector3: Vector3, p: number)
	local bone = self:_getConfig("Laser")
	local bone2

	if bone then
		bone2 = getConfigValue(bone, "BaseBone") -- inferred equivalent call
	else
		bone2 = bone
	end

	if bone then
		bone = getConfigValue(bone, "SwivelBone") -- inferred equivalent call
	end

	if not (bone2 and bone2:IsA("Bone") and bone and bone:IsA("Bone")) then
		return
	end

	local boneTransform = self._boneTransforms[bone2]
	local boneTransform2 = self._boneTransforms[bone]

	if not (boneTransform and boneTransform2) then
		return
	end

	self:_aimWeapon("Laser", vector3)
	local v = boneTransform:Inverse() * bone2.Transform * boneTransform2:Inverse() * bone.Transform
	local laserAimSpring = self._laserAimSpring
	laserAimSpring:setGoal(v)
	local v2 = laserAimSpring:step(p)
	local v3 = math.atan2(-v2.RightVector.Z, v2.RightVector.X)
	local v4 = math.atan2(v2.LookVector.Y, v2.UpVector.Y)
	bone2.Transform = boneTransform * CFrame.Angles(0, v3, 0)
	bone.Transform = boneTransform2 * CFrame.Angles(v4, 0, 0)
end

function BlissOfFinalityAnimator:_clearLaser()
	self._sounds.LaserCharge:Stop()
	self._sounds.LaserLoop:Stop()
	self._laserShakeMaid:Sweep()
	self._laserTweenMaid:Sweep()
	self._laserMaid:Sweep()
	self._laser = nil
	self._laserState = nil
	self._laserStart = nil
	self._laserImpact = nil
	self._laserClosing = false
	self._laserFading = false
	self._laserParticlesStopped = false
	table.clear(self._laserBeams)
	self._laserAimSpring:setGoal(self._laserAimSpring:getPosition())
	self._laserAimSpring:setVelocity((table.create(6, 0)))
	self._laserOpened = false
end

function BlissOfFinalityAnimator:_openLaser(p: number)
	local laserState = self._laserState
	local laserStart = self._laserStart
	local laserImpact = self._laserImpact

	if self._laserOpened or not (laserState and laserStart and laserImpact) then
		return
	end

	self._laserOpened = true
	self._sounds.LaserCharge:Stop()
	self._laserShakeMaid:Sweep()

	if p < laserState.firesAt + 0.25 then
		Shaker:ShakePreset("Thump", 0.1, 0.35, { position = laserStart.Position, radius = 250 })
	end

	local shake = Shaker:Shake({ 0.5, 10, 0.15 }, nil, 0.2, {
		part = laserImpact.PrimaryPart or laserImpact:FindFirstChildWhichIsA("BasePart", true),
		position = laserImpact:GetPivot().Position,
		radius = 160
	})

	self._laserShakeMaid:Mark(function()
		shake:Stop(0.2)
	end)
	local v = laserState.endsAt - 1

	if p < v then
		local v2 = Sounds.BOF[self._tower.Model.Name] or Sounds.BOF.Default
		self._sounds.LaserLoop.Volume = v2.LaserLoop.volume or 1
		self:_playSound("LaserShoot")
		self:_playSound("LaserLoop")
	end

	EmitterManager.toggle(laserStart, false, "ParticleEmitter")
	EmitterManager.toggle(laserImpact, not self._laserParticlesStopped, "ParticleEmitter")
	EmitterManager.toggle(laserStart, true, "Beam")
	local v2

	if v <= p then
		v2 = 1 - math.clamp((p - v) / 1.5, 0, 1)
	else
		v2 = math.clamp((p - laserState.firesAt) / 0.25, 0, 1)
	end

	for instance, laserBeam in self._laserBeams do
		instance.Width0 = laserBeam[1] * v2
		instance.Width1 = laserBeam[2] * v2

		if not (p < v and v2 < 1) then
			continue
		end

		local tween = TweenService:Create(instance, TweenInfo.new((1 - v2) * 0.25, Enum.EasingStyle.Linear), {
			Width0 = laserBeam[1],
			Width1 = laserBeam[2]
		})

		self._laserTweenMaid:Mark(function()
			tween:Cancel()
		end)
		tween:Play()
	end
end

function BlissOfFinalityAnimator:_closeLaser(p: number)
	local laserState = self._laserState
	local laserImpact = self._laserImpact

	if self._laserClosing or not (laserState and laserImpact) then
		return
	end

	self._laserClosing = true
	self:_playSound("LaserOutro")
	self._laserTweenMaid:Sweep()
	local v = laserState.endsAt - 1 + 1.5 - p
	local tween = TweenService:Create(
		self._sounds.LaserLoop,
		TweenInfo.new(math.max(v, 0.001), Enum.EasingStyle.Linear),
		{ Volume = 0 }
	)

	self._laserTweenMaid:Mark(function()
		tween:Cancel()
	end)
	tween:Play()

	for instance in self._laserBeams do
		local tween2 = TweenService:Create(instance, TweenInfo.new(math.max(v, 0.001), Enum.EasingStyle.Linear), {
			Width0 = 0,
			Width1 = 0
		})

		self._laserTweenMaid:Mark(function()
			tween2:Cancel()
		end)
		tween2:Play()
	end
end

function BlissOfFinalityAnimator:_getLaserGroundPosition(origin: Vector3)
	local loadedMapRaw = MapManager.GetLoadedMapRaw()
	local ground = workspace:FindFirstChild("Ground") or loadedMapRaw and loadedMapRaw:FindFirstChild("Ground")

	if not ground then
		return origin
	end

	local laserRaycastParams = self._laserRaycastParams
	laserRaycastParams.IncludeInstances = { ground }
	local raycastResult = workspace:Raycast(origin, -Vector3.new(0, 2000, 0), laserRaycastParams)
	return if raycastResult then raycastResult.Position else origin
end

function BlissOfFinalityAnimator:_stepLaser(p: number)
	if self._destroyed then
		return
	end

	local laserState = self._laserState
	local laser = self._laser
	local time = ServerTicks.getTime()

	if not laserState or laserState.endsAt - 1 + 1.5 + 1 <= time then
		self:_clearLaser()
		return
	end

	local laserStart = self._laserStart
	local laserImpact = self._laserImpact

	if not (laser and laserStart and laserImpact) then
		return
	end

	local v = laserState.endsAt - 1 + 1.5

	if v <= time then
		if not self._laserFading then
			self._laserFading = true
			self._sounds.LaserCharge:Stop()
			self._sounds.LaserLoop:Stop()
			self._laserShakeMaid:Sweep()
			self._laserTweenMaid:Sweep()
			self._laserParticlesStopped = true
			EmitterManager.toggle(laserImpact, false, "ParticleEmitter")
			EmitterManager.toggle(laserStart, false, "ParticleEmitter")
			EmitterManager.toggle(laserStart, false, "Beam")

			for k in self._laserBeams do
				k.Width0 = 0
				k.Width1 = 0
			end
		end
	else
		local v2 = p * GameState.TimeScale
		local v3 = laserState.goal - self._laserPosition
		local magnitude = v3.Magnitude
		local v4 = v2 * self._tower.Stats.Attributes.BOF_LaserMoveSpeed

		if time < laserState.startedAt then
			self._laserPosition = laserState.goal
			self._laserPositionSpring:setPosition(self._laserPosition)
			self._laserPositionSpring:setVelocity((table.create(3, 0)))
		elseif magnitude > 0 and time < laserState.endsAt then
			self._laserPosition += v3 * (math.min(v4, magnitude) / magnitude)
		end

		self._laserPositionSpring:setGoal(self._laserPosition)
		local laserGroundPosition = self:_getLaserGroundPosition((self._laserPositionSpring:step(v2)))
		self:_aimLaser(laserGroundPosition, v2)
		local attachment = self:_getConfig("Laser")

		if attachment then
			attachment = getConfigValue(attachment, "StartAtt") -- inferred equivalent call
		end

		local cframe

		if attachment and attachment:IsA("Attachment") then
			cframe = attachment.WorldCFrame
		else
			cframe = CFrame.new(self:_getPosition())
		end

		local position = cframe.Position
		local v5 = laserState.startedAt - laserState.firesAt
		local lerped = position:Lerp(
			laserGroundPosition,
			time < laserState.firesAt and 0 or not (v5 > 0) and 1 or math.clamp((time - laserState.firesAt) / v5, 0, 1)
		)
		laserStart.CFrame = cframe
		laserImpact:PivotTo(CFrame.new(lerped))

		if laserState.firesAt <= time then
			self:_openLaser(time)
		end

		if laserState.endsAt - 1 <= time then
			self:_closeLaser(time)
		end

		if not self._laserParticlesStopped and v - 0.5 <= time then
			self._laserParticlesStopped = true
			EmitterManager.toggle(laserImpact, false, "ParticleEmitter")
			EmitterManager.toggle(laserStart, false, "ParticleEmitter")
		end
	end
end

function BlissOfFinalityAnimator:updateState(state)
	if self._destroyed or self._departing then
		return
	end

	self._state = state
	local laser = state.laser

	local time = ServerTicks.getTime()

	if laser then
		if laser.endsAt - 1 + 1.5 + 1 <= time then
			self:_clearLaser()
			return
		end

		if self._laserState and self._laserState.startedAt ~= laser.startedAt then
			self:_clearLaser()
		end

		self._laserState = laser

		local laserPositionSpring = self._laserPositionSpring
		laserPositionSpring:setFrequency(self._tower.Stats.Attributes.BOF_LaserMoveSpeed)

		if not self._laser then
			self._laserPosition = laser.position
			laserPositionSpring:setPosition(laser.position)
			laserPositionSpring:setGoal(laser.position)
			laserPositionSpring:setVelocity((table.create(3, 0)))

			local laser2, laserStart, laserImpact, laserBeams = prepareLaserModel(laser.radius, self._tower.Model.Name)
			laser2.Parent = workspace:FindFirstChild("Trash") or workspace
			self._laserMaid:Mark(laser2)
			self._laser = laser2
			self._laserStart = laserStart
			self._laserImpact = laserImpact
			self._laserBeams = laserBeams

			if time < laser.firesAt then
				self:_playSound("LaserCharge")
				local shake = Shaker:Shake({ 0.25, 6, 0.3 }, nil, 0.2, {
					part = self._model and self._model.PrimaryPart,
					position = self:_getPosition(),
					radius = 300
				})

				self._laserShakeMaid:Mark(function()
					shake:Stop(0.2)
				end)
			end

			self._laserParticlesStopped = laser.endsAt - 1 + 1.5 - 0.5 <= time
			EmitterManager.toggle(laserStart, time < laser.firesAt, "ParticleEmitter")
			self:_aimLaser(self:_getLaserGroundPosition(laser.position), (math.max(time - laser.chargeStartedAt, 0)))

			self._laserMaid:Mark(RunService.RenderStepped:Connect(function(dt: number)
				self:_stepLaser(dt)
			end))
		end

		self:_stepLaser(0)
	else
		local laserState = self._laserState

		if not laserState or time < laserState.endsAt - 1 then
			self:_clearLaser()
		end
	end
end

function BlissOfFinalityAnimator:fireBullets(goal: Vector3, p: number)
	if self._destroyed or self._departing or p <= 0 then
		return
	end

	self._fireSoundEndsAt = ServerTicks.getTime() + self._tower.Stats.Attributes.BOF_GatlingCooldown + 1 / 15 * GameState.TimeScale
	self:_playSound("Fire")

	local bulletName = self._config and self._config:GetAttribute("BulletName") or "Mech0-3Bullet"

	local part = Projectile:FindFirstChild(bulletName)

	for i = 1, p do
		self:_aimWeapon("Gatlings", goal, i)

		local attachment = self:_getConfig("Gatlings", i)

		if attachment then
			attachment = getConfigValue(attachment, "StartAtt") -- inferred equivalent call
		end

		if attachment and attachment:IsA("Attachment") then
			EmitterManager.manualEmit(attachment)
		end

		if not (part and part:IsA("BasePart")) then
			continue
		end

		local weaponPosition = self:_getWeaponPosition("Gatlings", i)
		BulletProjectile.Fire({
			template = part,
			start = weaponPosition,
			goal = goal,
			duration = (goal - weaponPosition).Magnitude / 200,
			maid = self._projectileMaid
		})
	end
end

function BlissOfFinalityAnimator:fireMissile(position: Vector3, p: number, p2: number, value: number?)
	if self._destroyed or self._departing then
		return
	end

	self:_aimWeapon("Cannons", position, value or 1)

	if p ~= p or p == 1e999 then
		return
	end

	self._rocketSoundIndex = self._rocketSoundIndex % 4 + 1
	self:_playSound(`RocketFire{self._rocketSoundIndex}`)

	local attachment = self:_getConfig("Cannons", value or 1)

	if attachment then
		attachment = getConfigValue(attachment, "StartAtt") -- inferred equivalent call
	end

	if attachment and attachment:IsA("Attachment") then
		EmitterManager.manualEmit(attachment)
	end

	local weaponPosition = self:_getWeaponPosition("Cannons", value or 1)
	local magnitude = (position - weaponPosition).Magnitude

	if p <= 0 or magnitude <= 0.001 then
		EmitterManager.Emit("CyanExplosion", CFrame.new(position), p2 * 2)
		return
	end

	local function coinFlip(): number -- 2 equivalent calls inferred from this helper
		return if random:NextInteger(0, 1) == 1 then -1 else 1
	end

	local number = random:NextNumber(0, 6.283185307179586)
	local unit = Vector3.new(math.cos(number), 0.5, (math.sin(number))).Unit
	local v = weaponPosition:Lerp(position, 0.4) + unit * (random:NextNumber(15, 30) * p)

	local v2 = {
		weaponPosition,
		v,
		position + Vector3.new(
			coinFlip() * random:NextNumber(2, 4) * p, -- inferred equivalent call
			math.abs(v.Y - position.Y) * 0.8,
			coinFlip() * random:NextNumber(2, 4) * p -- inferred equivalent call
		),
		position
	}
	local v3 = BSpline.new(v2, 3)

	local clone = MechaBaseUtils.getMechaBaseAsset("BOF_Missile", self._tower.Model.Name):Clone()
	clone.Anchored = true
	clone.CanCollide = false
	clone.CanTouch = false
	clone.CanQuery = false
	clone.CastShadow = false

	if not ((v - weaponPosition).Magnitude > 0.001) then
		v = position
	end

	clone:PivotTo(CFrame.lookAt(weaponPosition, v))

	clone.Parent = workspace:FindFirstChild("Trash") or workspace
	local pivotOffset = clone.PivotOffset
	local inverse = pivotOffset:Inverse()

	CustomProjectile:ThrowProjectile(weaponPosition, position, p, clone, function(p3)
		local solveUniformPosition = v3:SolveUniformPosition(p3.alpha)
		local solveUniformTangent = v3:SolveUniformTangent(p3.alpha)
		local v4

		if solveUniformTangent.Magnitude > 0.001 then
			v4 = CFrame.lookAlong(solveUniformPosition, solveUniformTangent)
		else
			v4 = CFrame.new(solveUniformPosition) * (p3.lastCFrame * pivotOffset).Rotation
		end

		return v4 * inverse
	end, function()
		v3:Destroy()
		clone.Transparency = 1
		EmitterManager.toggle(clone, false)
		Debris:AddItem(clone, 1)
		EmitterManager.Emit("CyanExplosion", CFrame.new(position), p2 * 2)
	end, { lastCFrame = clone.CFrame })
end

function BlissOfFinalityAnimator:Destroy()
	if self._destroyed then
		return
	end

	self._destroyed = true
	self:_clearLaser()

	if self._model then
		for _, emitter in self._model:GetDescendants() do
			if emitter:IsA("ParticleEmitter") then
				emitter:Clear()
			end
		end
	end

	self._maid:Sweep()

	self._laser = nil
	self._model = nil
	self._config = nil
	table.clear(self._boneTransforms)
end

return BlissOfFinalityAnimator