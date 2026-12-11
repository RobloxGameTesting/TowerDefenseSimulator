local Debris = game:GetService("Debris")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Packages = ReplicatedStorage.Packages
local Modules = ReplicatedStorage.Client.Modules
local Game = ReplicatedStorage.Client.Interfaces.Stores.Game
local modules = ReplicatedStorage.Shared.Modules
local Projectile = ReplicatedStorage.Assets.Effects.Projectile

local Animation = require(modules.Animation)
local AreaIndicatorStore = require(Game.AreaIndicatorStore)
local BSpline = require(modules.BSpline)
local Bezier = require(modules.Bezier)
local BulletProjectile = require(Modules.VisualEffects.BulletProjectile)
local CustomProjectile = require(modules.CustomProjectile)
local EasySound = require(modules.EasySound)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(modules.EmitterManager)
local FractalitySpring = require(Packages.FractalitySpring)
local GameState = require(modules.GameState)
local Raycast = require(modules.Raycast)
local ServerTicks = require(modules.ServerTicks)
local Shaker = require(Modules.Shaker)
local Sounds = require(script.Sounds)
local TweenService = require(Modules.TweenService)
local UpgradesStore = require(Game.UpgradesStore)

local v = {
	Idle = Enum.AnimationPriority.Core,
	Walk = Enum.AnimationPriority.Movement,
	Fire = Enum.AnimationPriority.Action,
	Spawn = Enum.AnimationPriority.Action4,
	Death = Enum.AnimationPriority.Action4,
	ShieldBashWindup = Enum.AnimationPriority.Action,
	ShieldBashFollowThrough = Enum.AnimationPriority.Action,
	GrenadeThrowWindup = Enum.AnimationPriority.Action,
	GrenadeThrowFollowThrough = Enum.AnimationPriority.Action
}

local random = Random.new()

local function getMechaBaseAsset(childName: string, _: string) -- 4 equivalent calls inferred from this helper
	return ReplicatedStorage.Assets.Effects.Misc.EvolvedMechaBase:FindFirstChild(childName)
end

local function coinFlip(): number -- 2 equivalent calls inferred from this helper
	return if random:NextInteger(0, 1) == 1 then -1 else 1
end

local function createMissilePath(vector3: Vector3, vector3_2: Vector3, p: number)
	local v2 = p * 0.25 + 1
	local number = random:NextNumber(0, 6.283185307179586)
	local v3 = random:NextNumber(4, 8) * v2
	local v4 = vector3:Lerp(vector3_2, 0.4) + Vector3.new(math.cos(number) * v3, 0, math.sin(number) * v3)
	local vector3_3 = Vector3.new(v4.X, math.max(vector3.Y, vector3_2.Y) + random:NextNumber(3, 6) * v2, v4.Z)

	local v5 = {
		vector3,
		vector3_3,
		vector3_2 + Vector3.new(
			coinFlip() * random:NextNumber(2, 4) * v2, -- inferred equivalent call
			(vector3_3.Y - vector3_2.Y) * 0.8,
			coinFlip() * random:NextNumber(2, 4) * v2 -- inferred equivalent call
		),
		vector3_2
	}
	return BSpline.new(v5, 3)
end

local function playLandingImpact(position: Vector3, _: string)
	local clone = getMechaBaseAsset("LandingImpact"):Clone() -- inferred equivalent call
	EmitterManager.toggle(clone, false)
	clone.Position = position
	clone.Parent = workspace.Trash
	EmitterManager.manualEmit(clone)
	Debris:AddItem(clone, 3)
end

local function ejectEscapePod(vector3: Vector3, p: number, p2: number, data, p3: string)
	local number = random:NextNumber(0, 6.283185307179586)

	local vector3_2 = Vector3.new(vector3.X + math.cos(number) * 50, p, vector3.Z + math.sin(number) * 50)

	local groundPosition = Raycast.GetGroundPosition(vector3_2, p2)

	local clone = getMechaBaseAsset("EscapePod"):Clone() -- inferred equivalent call
	clone.Anchored = true
	clone.CanCollide = false
	clone.CanTouch = false
	clone.CanQuery = false

	local v2 = groundPosition + Vector3.new(0, 1, 0) * (clone.Size.Y * 0.5 - 1.5)

	local v3 = (v2 - vector3).Magnitude / 30
	local v4 = Bezier.new(vector3, vector3:Lerp(v2, 0.5) + Vector3.new(0, 1, 0) * v3 * 30, v2)

	clone:PivotTo(CFrame.lookAt(vector3, v4:Get(0.01)) * CFrame.Angles(-1.5707963267948966, number, 0))
	clone.Parent = workspace.Trash

	local inverse = clone.PivotOffset:Inverse()

	CustomProjectile:ThrowProjectile(vector3, v2, v3, clone, function(data2)
		if not clone.Parent then
			return data2.lastCFrame
		end

		local v5 = v4:Get(data2.alpha)
		local v6 = math.min(data2.alpha + 0.01, 1)
		local v7 = v4:Get(v6) - v4:Get(v6 - 0.01)
		local v8 = number + math.min(data2.elapsedTime, v3) * 3.141592653589793 * 2

		return CFrame.lookAlong(v5, v7) * CFrame.Angles(-1.5707963267948966, v8, 0) * inverse
	end, function()
		if not clone.Parent then
			return
		end

		local position = groundPosition + Vector3.new(0, 0.1, 0)
		playLandingImpact(position, p3)
		EffectsController.GroundSmash(CFrame.new(position), 10)
		Shaker:Shake({ 0.5, 4, 0.05 }, 0.1, 0.25, { position = position, radius = 80 })

		if data then
			EasySound.Play({
				id = data.id,
				volume = data.volume,
				emitter = data.emitter,
				position = position,
				audioGroup = "Towers",
				destroyOnEnd = true
			})
		end

		local tween = TweenService:Create(
			clone,
			TweenInfo.new(2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 4),
			{ Transparency = 1 }
		)

		tween.Completed:Once(function()
			clone:Destroy()
		end)
		tween:Play()
	end, { lastCFrame = clone.CFrame })
end

local EvolvedMechAnimator = {}
EvolvedMechAnimator.__index = EvolvedMechAnimator

function EvolvedMechAnimator:Initialize()
	self._sounds = {}
	local v2 = self.Replicator:Get("ModelName"):gsub("^Evolved", "")
	local soundDefinitions = (Sounds[self.Model.Name] or Sounds.Default)[v2] or Sounds.Default[v2]
	self._soundDefinitions = soundDefinitions
	local v3 = { "Fire", "RocketFire", "Footstep" }

	if self:_hasMeleeUnlocked() then
		table.insert(v3, "ShieldBash")
	end

	for _, v4 in v3 do
		local v5 = soundDefinitions[v4]

		if v5 then
			self._sounds[v4] = EasySound.Create({
				id = v5.id,
				volume = v5.volume,
				looped = v5.looped,
				emitter = v5.emitter,
				parent = self.Model.PrimaryPart,
				audioGroup = "Towers"
			})
		end
	end

	self._missileIndex = 0
	self._lastFiredTimestamp = ServerTicks.getTime()
	self._lastBulletFiredTimestamp = -1e999
	self._weaponFiring = false
	self._weaponAngle = 0
	self._gunType = self:getConfigAttribute("GunType") or "Rifle"
	self._madStartedAt = nil
	self._shieldBashEndsAt = nil
	self._shieldBashIndicator = nil
	self._supportGrenadeEndsAt = nil

	self._waistRotSpr = FractalitySpring.new(1, 1, CFrame.identity, CFrame.identity)
	self._pitchRotSpr = FractalitySpring.new(1, 1, CFrame.identity, CFrame.identity)
	self._weaponSpring = FractalitySpring.new(1, self._gunType == "LMG" and 5 or 0.5, 0, 0)

	self._animations = {}

	self.Maid:Mark(function()
		self:_clearShieldBashIndicator()

		for _, sound in self._sounds do
			EasySound.Destroy(sound)
		end

		table.clear(self._sounds)
	end)

	self.Maid:Mark(self.Replicator:GetStateChangedSignal("Speed"):Connect(function()
		self:_updateMovementAnimation()
	end))

	self.Maid:Mark(self.Replicator:GetStateChangedSignal("Stopped"):Connect(function()
		self:_updateMovementAnimation()
	end))

	self.Maid:Mark(self.Replicator:GetStateChangedSignal("Health"):Connect(function(p)
		if p <= 0 then
			self:_stopFiring()

			for _, v4 in { self._waistRotSpr, self._pitchRotSpr } do
				v4:setGoal(CFrame.identity)
				v4:setPosition(CFrame.identity)
				v4:setVelocity((table.create(6, 0)))
			end

			self:playAnimation("Death")
			self:_playSound("Death", self.Model:GetPivot().Position)
		end
	end))

	self.Maid:Mark(self.OnDestroy:Connect(function()
		if self.Health > 0 or self.Stats.Attributes.DeathExplosionDamage then
			return
		end

		local color = self.Model.PrimaryPart.Color

		local clone = ReplicatedStorage.Assets.Effects.Mob.DeathEffect:Clone()
		clone:PivotTo(self.Model:GetPivot())
		clone.Parent = workspace.Trash

		for _, v4 in { "Chunks", "Chunks2" } do
			clone.MainAttachment[v4].Color = ColorSequence.new(color)
		end

		EmitterManager.manualEmit(clone)
		Debris:AddItem(clone, 3)
	end))

	self.Maid:Mark(self.Replicator:GetStateChangedSignal("landingData"):Connect(function(p)
		if not p and self.Health > 0 and not self._madStartedAt then
			local spawn = self._animations.Spawn

			if spawn then
				spawn:Stop(0)
			end

			self:_updateMovementAnimation()
		end
	end))

	task.defer(function()
		if not self:IsAlive() then
			return
		end

		local animations = self.Model:WaitForChild("Animations")
		local animationController = self.Model:WaitForChild("AnimationController")

		if not self:IsAlive() then
			return
		end

		for _, animation in animations:GetChildren() do
			if not animation:IsA("Animation") then
				continue
			end

			local priority = v[animation.Name]
			local v4

			if
				priority == nil
				or priority == Enum.AnimationPriority.Core
				or priority == Enum.AnimationPriority.Movement
			then
				v4 = true
			elseif animation.Name == "Fire" then
				v4 = self._gunType == "Minigun"
			else
				v4 = false
			end

			self._animations[animation.Name] = Animation.new({
				Track = animation,
				Target = animationController,
				IsPersistent = v4,
				Preload = priority ~= nil,
				Speed = animation:GetAttribute("Speed"),
				Properties = priority and { Looped = v4, Priority = priority } or nil,
				Entity = { TimeScaled = true }
			})
		end

		local walk = self._animations.Walk

		if walk and walk.Controller then
			self.Maid:Mark(walk.Controller:GetMarkerReachedSignal("Step"):Connect(function()
				if self:IsAlive() and not (self.Health <= 0 or self.Replicator:Get("Stopped")) then
					self:_playSound("Footstep")
				end
			end))
		end

		local landingData = self.Replicator:Get("landingData")

		if self.Health <= 0 or self._madStartedAt then
			self:playAnimation("Death")
		elseif landingData then
			self:_playSpawnAnimation(landingData)
		else
			self:_updateMovementAnimation()
		end
	end)

	self.Maid:Mark(RunService.PreSimulation:Connect(function(dt: number)
		if
			self._shieldBashIndicator
			and (self.Health <= 0 or UpgradesStore.getState().model ~= self.Replicator:Get("spawningTower"))
		then
			self:_clearShieldBashIndicator()
		end

		local v4 = dt * GameState.TimeScale
		self:_updateWeaponTransforms(v4)
		self:_updateAimTransforms(v4)
	end))

	self:Thread(function()
		if
			self.Health <= 0
			or self._madStartedAt
			or self.Replicator:Get("landingData")
			or self._shieldBashEndsAt and ServerTicks.getTime() < self._shieldBashEndsAt
			or self._supportGrenadeEndsAt and ServerTicks.getTime() < self._supportGrenadeEndsAt
		then
			self:_stopFiring()
			return
		end

		local target = self:FindTarget()

		if not target then
			self:_stopFiring()

			return
		end

		if not self.Replicator:Get("MeleeAttacking") then
			self:_fireAt(target)
			return
		end

		self:_stopFiring()
		self:_aimAt(target:GetPivot().Position)
		self._lastFiredTimestamp = ServerTicks.getTime()
	end)

	self.Executables = {
		FireSupportGrenade = function(p: string, vector3: Vector3, p2: number, p3: number)
			self:_throwSupportGrenade(p, vector3, p2, p3)
		end,
		LandingImpact = function(vector3: Vector3)
			if not self:IsAlive() then
				return
			end

			self:_playLandingImpact(vector3)
		end,
		FireMissile = function(vector3: Vector3, p: number, p2: number)
			self:_fireMissileAt(vector3, p, p2)
		end,
		ShieldBash = function(cframe: CFrame)
			self:_shieldBash(cframe)
		end,
		MAD = function(position2: Vector3)
			if not self:IsAlive() or self._madStartedAt then
				return
			end

			local attributes = self.Stats.Attributes
			self._madStartedAt = ServerTicks.getTime()
			self:_playSound("MAD_Intro", position2)
			local MAD_Explosion = soundDefinitions.MAD_Explosion

			local primaryPart = self.Model.PrimaryPart
			local position

			if self.Replicator:Get("ModelName") == "EvolvedMech5" then
				position = primaryPart.Position
			else
				position = nil
			end

			local y = primaryPart.Node.WorldPosition.Y
			local team = self.Team
			local name = self.Model.Name

			self:Delay(attributes.DeathExplosionDelay, function()
				Shaker:ShakePreset("Explosion", 0.1, 0.6, { position = position2, radius = 160 })
				EffectsController.Explosion({
					Position = position2,
					Radius = attributes.DeathExplosionRadius,
					Sound = MAD_Explosion and MAD_Explosion.id
				})

				if position then
					task.spawn(ejectEscapePod, position, y, team, soundDefinitions.LandingImpact, name)
				end
			end)
		end
	}
end

function EvolvedMechAnimator:_throwSupportGrenade(p: string, vector3: Vector3, p2: number, p3: number)
	if not self:IsAlive() or self.Health <= 0 then
		return
	end

	local attributes = self.Stats.Attributes
	local grenadeWindupDuration = attributes.GrenadeWindupDuration
	local grenadeFollowThroughDuration = attributes.GrenadeFollowThroughDuration
	local time = ServerTicks.getTime()
	local supportGrenadeEndsAt = time + grenadeWindupDuration + grenadeFollowThroughDuration
	self._supportGrenadeEndsAt = supportGrenadeEndsAt
	self._lastFiredTimestamp = time
	self._lastBulletFiredTimestamp = time
	self._waistRotSpr:setGoal(CFrame.identity)
	self._waistRotSpr:setPosition(CFrame.identity)
	self._pitchRotSpr:setGoal(CFrame.identity)
	self._pitchRotSpr:setPosition(CFrame.identity)
	self:_faceAt(vector3)
	local walk = self._animations.Walk

	if walk then
		walk:Stop()
	end

	self:playAnimation("Idle")
	self:playAnimation("GrenadeThrowWindup", grenadeWindupDuration)
	self:Delay(grenadeWindupDuration, function()
		if not self:IsAlive() or self.Health <= 0 or self._supportGrenadeEndsAt ~= supportGrenadeEndsAt then
			return
		end

		self:playAnimation("GrenadeThrowFollowThrough", grenadeFollowThroughDuration)
		self:_fireSupportGrenadeAt(p, vector3, p2, p3)
	end)
	self:Delay(grenadeWindupDuration + grenadeFollowThroughDuration, function()
		if not self:IsAlive() or self.Health <= 0 then
			return
		end

		if self._supportGrenadeEndsAt == supportGrenadeEndsAt then
			self._supportGrenadeEndsAt = nil
		end

		self:_updateMovementAnimation()
	end)
end

function EvolvedMechAnimator:_hasMeleeUnlocked(): boolean
	local attributes = self.Stats.Attributes
	return (attributes.ShieldBashRange or 0) > 0
		and (attributes.ShieldBashDamage or 0) > 0
		and attributes.ShieldBashCooldown ~= nil
end

function EvolvedMechAnimator:_shieldBash(cframe: CFrame)
	if not self:IsAlive() or self.Health <= 0 then
		return
	end

	local attributes = self.Stats.Attributes
	local shieldBashWindupDuration = attributes.ShieldBashWindupDuration
	local shieldBashFollowThroughDuration = attributes.ShieldBashFollowThroughDuration
	local time = ServerTicks.getTime()
	local shieldBashEndsAt = time + shieldBashWindupDuration + shieldBashFollowThroughDuration
	self._shieldBashEndsAt = shieldBashEndsAt
	self._lastFiredTimestamp = time
	self._waistRotSpr:setGoal(CFrame.identity)
	self._waistRotSpr:setPosition(CFrame.identity)
	self._pitchRotSpr:setGoal(CFrame.identity)
	self._pitchRotSpr:setPosition(CFrame.identity)
	self:_faceAt(cframe.Position + cframe.LookVector * attributes.ShieldBashRange)
	self:playAnimation("ShieldBashWindup", shieldBashWindupDuration)
	self:_showShieldBashIndicator(cframe)
	self:Delay(shieldBashWindupDuration, function()
		if not self:IsAlive() or self.Health <= 0 then
			return
		end

		self:_playSound("ShieldBash")
		self:playAnimation("ShieldBashFollowThrough", shieldBashFollowThroughDuration)
	end)
	self:Delay(shieldBashWindupDuration + shieldBashFollowThroughDuration, function()
		if not self:IsAlive() then
			return
		end

		if self._shieldBashEndsAt == shieldBashEndsAt then
			self._shieldBashEndsAt = nil
		end

		self:_updateMovementAnimation()
	end)
end

function EvolvedMechAnimator:_faceAt(vector3: Vector3)
	local face = self:Face(vector3)
	self.PrevRenderCFrame = face
	self.TargetRenderCFrame = face
	self.LastCFrame = face
end

function EvolvedMechAnimator:_showShieldBashIndicator(cframe: CFrame)
	self:_clearShieldBashIndicator()
	local spawningTower = self.Replicator:Get("spawningTower")

	if not spawningTower or UpgradesStore.getState().model ~= spawningTower then
		return
	end

	local attributes = self.Stats.Attributes
	local shieldBashWindupDuration = attributes.ShieldBashWindupDuration
	local lifeTime = shieldBashWindupDuration + attributes.ShieldBashHitboxDuration
	local guid = HttpService:GenerateGUID(false)
	self._shieldBashIndicator = guid
	AreaIndicatorStore.create(guid, {
		type = "normal",
		radius = attributes.ShieldBashRange,
		initialAngle = 0,
		desiredAngle = attributes.ShieldBashAngle,
		color3 = Color3.new(1, 1, 1),
		cframe = cframe,
		tweenInfo = TweenInfo.new(shieldBashWindupDuration),
		lifeTime = lifeTime
	})

	self:Delay(lifeTime + 1, function()
		AreaIndicatorStore.remove(guid)

		if self._shieldBashIndicator == guid then
			self._shieldBashIndicator = nil
		end
	end)
end

function EvolvedMechAnimator:_clearShieldBashIndicator()
	if self._shieldBashIndicator then
		AreaIndicatorStore.remove(self._shieldBashIndicator)
		self._shieldBashIndicator = nil
	end
end

function EvolvedMechAnimator:_playSpawnAnimation(p)
	local primaryPart = self.Model.PrimaryPart
	local landingDuration = self.Stats.Attributes.LandingDuration

	if not primaryPart then
		return
	end

	if landingDuration <= ServerTicks.getTime() - p.spawnTime then
		self:_updateMovementAnimation()
		return
	end

	local path = self.Path
	local v2 = path:GetScalar(self.PathDistance, self.PathOffset) + self.PositionHeightOffset
	local v3 = path:GetScalar(self.PathDistance + 0.1, self.PathOffset) - path:GetScalar(self.PathDistance - 0.1, self.PathOffset)

	if self.Reverse then
		v3 = -v3
	end

	local cframe

	if v3.Magnitude > 0.001 then
		cframe = CFrame.lookAt(v2, v2 + v3)
	else
		cframe = CFrame.new(v2)
	end

	self.Rotation = cframe.Rotation
	self.Model:PivotTo(cframe)
	local v4 = self:playAnimation("Spawn", landingDuration)

	if v4 then
		self.Maid:Mark(v4:GetMarkerReachedSignal("Land"):Once(function()
			if not self:IsAlive() then
				return
			end

			self:_playSound("LandingImpact", v2)
		end))
	end
end

function EvolvedMechAnimator:_playLandingImpact(position: Vector3)
	playLandingImpact(position, self.Model.Name)
	Shaker:ShakePreset("Thump", 0.15, 0.25, { position = position, radius = 120 })
end

function EvolvedMechAnimator:_updateMovementAnimation()
	if
		not self:IsAlive()
		or self._madStartedAt
		or self.Replicator:Get("landingData")
		or self._shieldBashEndsAt and ServerTicks.getTime() < self._shieldBashEndsAt
		or self._supportGrenadeEndsAt and ServerTicks.getTime() < self._supportGrenadeEndsAt
	then
		return
	end

	local speed = self.Replicator:Get("Speed") or 0
	local stopped = self.Replicator:Get("Stopped") or speed <= 0
	local v2 = stopped and "Idle" or "Walk"
	local animation = self._animations[stopped and "Walk" or "Idle"]

	if animation and animation.Controller and animation.Controller.IsPlaying then
		animation:Stop()
	end

	local animation2 = self._animations[v2]

	if not animation2 then
		return
	end

	if not (animation2.Controller and animation2.Controller.IsPlaying) then
		self:playAnimation(v2)
	end

	if not stopped then
		local speed2 = self.Stats.Speed
		local v3 = not (speed2 > 0) and 0 or speed / speed2
		animation2:AdjustSpeed((animation2.Track:GetAttribute("Speed") or 1) * v3)
	end
end

function EvolvedMechAnimator:_playSound(p: string, position: Vector3?)
	if position then
		local soundDefinition = self._soundDefinitions[p]

		if soundDefinition then
			EasySound.Play({
				id = soundDefinition.id,
				volume = soundDefinition.volume,
				emitter = soundDefinition.emitter,
				position = position,
				audioGroup = "Towers",
				destroyOnEnd = true
			})
		end
	else
		local sound = self._sounds[p]

		if sound and not (sound.Looping and sound.IsPlaying) then
			sound.TimePosition = 0
			sound:Play()
		end
	end
end

function EvolvedMechAnimator:playAnimation(p: string, p2: number?)
	if (self.Health <= 0 or self._madStartedAt) and p ~= "Death" then
		return nil
	end

	local animation = self._animations[p]

	if not animation then
		return
	end

	local v2 = animation:Play()

	if p2 and p2 > 0 and v2 and v2.Length > 0 then
		animation:AdjustSpeed(v2.Length / p2)
	end

	return v2
end

function EvolvedMechAnimator:getConfigValue(childName: string)
	local cachedConfigValues = self._cachedConfigValues

	if cachedConfigValues and cachedConfigValues[childName] ~= nil then
		return cachedConfigValues[childName]
	end

	local config = self.Model:FindFirstChild("Config")

	if not config then
		return nil
	end

	local objectValue = config:FindFirstChild(childName)
	local value

	if objectValue and objectValue:IsA("ObjectValue") then
		value = objectValue.Value
	end

	if value then
		if not cachedConfigValues then
			self._cachedConfigValues = {}
		end

		self._cachedConfigValues[childName] = value
	end

	return value
end

function EvolvedMechAnimator:getConfigAttribute(attributeName: string)
	local config = self.Model:FindFirstChild("Config")
	return config and config:GetAttribute(attributeName) or nil
end

function EvolvedMechAnimator:_aimAt(vector3: Vector3)
	local primaryPart = self.Model.PrimaryPart

	if not primaryPart then
		return
	end

	local lookVector = primaryPart.CFrame.LookVector
	local v2 = vector3 - primaryPart.Position
	local vector3_2 = Vector3.new(v2.X, 0, v2.Z)
	local vector3_3 = Vector3.new(lookVector.X, 0, lookVector.Z)

	if vector3_2.Magnitude >= 0.001 and vector3_3.Magnitude >= 0.001 then
		local v3 = math.atan2(vector3_3:Cross(vector3_2).Y, (vector3_3:Dot(vector3_2)))

		local waistRotSpr = self._waistRotSpr
		waistRotSpr:setFrequency(2)
		waistRotSpr:setGoal(CFrame.Angles(0, v3, 0))
	end

	local v3 = vector3 - (primaryPart.Position + Vector3.new(0, 3, 0))

	if v3.Magnitude < 0.001 then
		return
	end

	local magnitude = Vector3.new(v3.X, 0, v3.Z).Magnitude
	local v4 = math.atan2(v3.Y, magnitude)

	local pitchRotSpr = self._pitchRotSpr
	pitchRotSpr:setFrequency(2)
	pitchRotSpr:setGoal(CFrame.Angles(v4, 0, 0))
end

function EvolvedMechAnimator:_fireAt(instance)
	if not self.Model.PrimaryPart then
		self:_stopFiring()
		return
	end

	local position = instance:GetPivot().Position
	local time = ServerTicks.getTime()
	self:_aimAt(position)
	self._lastFiredTimestamp = time

	if time - self._lastBulletFiredTimestamp < self.Cooldown then
		return
	end

	local attachments = {}

	for _, v2 in { "RightStartAtt", "LeftStartAtt" } do
		local attachment = self:getConfigValue(v2)

		if not attachment or not attachment:IsA("Attachment") or table.find(attachments, attachment) then
			continue
		end

		table.insert(attachments, attachment)
	end

	if #attachments == 0 then
		local attachment = self:getConfigValue("StartAtt")

		if attachment and attachment:IsA("Attachment") then
			table.insert(attachments, attachment)
		end
	end

	if #attachments == 0 then
		self:_stopFiring()
		return
	end

	self._lastBulletFiredTimestamp = time
	self:_playSound("Fire")
	local weaponSpring = self._weaponSpring

	if self._gunType == "LMG" then
		weaponSpring:setVelocity((table.create(1, weaponSpring:getVelocity()[1] + 100)))
	elseif self._gunType == "Minigun" then
		if not self._weaponFiring then
			weaponSpring:setPosition(31.41592653589793)
			weaponSpring:setVelocity((table.create(1, 0)))
		end

		weaponSpring:setGoal(31.41592653589793)
		self._weaponFiring = true
	end

	local fire = self._animations.Fire

	if fire and (self._gunType ~= "Minigun" or not (fire.Controller and fire.Controller.IsPlaying)) then
		self:playAnimation("Fire")
	end

	local part = Projectile:FindFirstChild(self:getConfigAttribute("BulletName") or "Mech0-3Bullet")

	for _, v2 in attachments do
		EmitterManager.manualEmit(v2)

		if not (part and part:IsA("BasePart")) then
			continue
		end

		local worldPosition = v2.WorldPosition
		BulletProjectile.Fire({
			template = part,
			start = worldPosition,
			goal = position,
			duration = (position - worldPosition).Magnitude / 200
		})
	end
end

function EvolvedMechAnimator:_stopFiring()
	local fire = self._sounds.Fire

	if fire and fire.Looping then
		fire:Stop()
	end

	if not self._weaponFiring then
		return
	end

	self._weaponFiring = false
	self._weaponSpring:setGoal(0)
	local fire2 = self._animations.Fire

	if fire2 then
		fire2:Stop()
	end
end

function EvolvedMechAnimator:_updateWeaponTransforms(p: number)
	if self._gunType == "Rifle" then
		return
	end

	local v2 = math.max(self._weaponSpring:step(p), 0)
	local cframe

	if self._gunType == "Minigun" then
		self._weaponAngle = (self._weaponAngle + v2 * p) % 6.283185307179586
		cframe = CFrame.Angles(0, self._weaponAngle, 0)
	else
		cframe = CFrame.new(0, -v2, 0)
	end

	for _, v3 in self._gunType == "Minigun" and { "LeftRotaryBone", "RightRotaryBone" } or { "BoltBone" } do
		local bone = self:getConfigValue(v3)

		if not (bone and bone:IsA("Bone")) then
			continue
		end

		local transform

		if v3 == "RightRotaryBone" then
			transform = cframe:Inverse()
		else
			transform = cframe
		end

		bone.Transform = transform
	end
end

function EvolvedMechAnimator:_fireMissileAt(position: Vector3, p: number, radius: number)
	local primaryPart = self.Model.PrimaryPart

	if not self:IsAlive() or self.Health <= 0 or not primaryPart or p ~= p or p == 1e999 then
		return
	end

	self:_playSound("RocketFire")
	self:_aimAt(position)
	self._lastFiredTimestamp = ServerTicks.getTime()
	self._missileIndex = self._missileIndex % 4 + 1
	local configValue = self:getConfigValue(`MissileStartAtt{self._missileIndex}`)
	local v2

	if configValue then
		v2 = configValue.WorldPosition
	else
		v2 = primaryPart.Position
	end

	if configValue then
		EmitterManager.manualEmit(configValue)
	end

	local v3 = math.max(p, 0)
	local rocketExplosion = self._soundDefinitions.RocketExplosion

	if v3 <= 0 or (position - v2).Magnitude <= 0.001 then
		EffectsController.Explosion({
			Position = position,
			Radius = radius,
			Sound = rocketExplosion and rocketExplosion.id
		})

		return
	end

	local missilePath = createMissilePath(v2, position, v3)
	local _name = self.Model.Name
	local clone = getMechaBaseAsset("Missile"):Clone() -- inferred equivalent call
	clone.Anchored = true
	clone.CanCollide = false
	clone.CanTouch = false
	clone.CanQuery = false
	clone.CastShadow = false
	clone:PivotTo(CFrame.lookAlong(v2, missilePath:SolveUniformTangent(0)))
	clone.Parent = workspace.Trash
	self.Maid:Mark(clone)
	local pivotOffset = clone.PivotOffset
	local inverse = pivotOffset:Inverse()

	CustomProjectile:ThrowProjectile(v2, position, v3, clone, function(p2)
		if not clone.Parent then
			return p2.lastCFrame
		end

		local solveUniformPosition = missilePath:SolveUniformPosition(p2.alpha)
		local solveUniformTangent = missilePath:SolveUniformTangent(p2.alpha)
		local v4

		if solveUniformTangent.Magnitude > 0.001 then
			v4 = CFrame.lookAlong(solveUniformPosition, solveUniformTangent)
		else
			v4 = CFrame.new(solveUniformPosition) * (p2.lastCFrame * pivotOffset).Rotation
		end

		return v4 * inverse
	end, function()
		missilePath:Destroy()

		if self.Maid then
			self.Maid:Unmark(clone)
		end

		if clone.Parent then
			clone.Transparency = 1
			EmitterManager.toggle(clone, false)
			Debris:AddItem(clone, 1)
		end

		EffectsController.Explosion({
			Position = position,
			Radius = radius,
			Sound = rocketExplosion and rocketExplosion.id
		})
	end, { lastCFrame = clone.CFrame })
end

function EvolvedMechAnimator:_fireSupportGrenadeAt(p: string, vector3: Vector3, p2: number, p3: number)
	local primaryPart = self.Model.PrimaryPart

	if not self:IsAlive() or self.Health <= 0 or not primaryPart then
		return
	end

	local time = ServerTicks.getTime()
	self._lastFiredTimestamp = time
	self._lastBulletFiredTimestamp = time
	local attachment = self:getConfigValue("GrenadeAtt")
	local v2

	if attachment and attachment:IsA("Attachment") then
		v2 = attachment.WorldPosition
	else
		v2 = primaryPart.Position
	end

	self:_playSound("ThrowGrenade", v2)
	local v3 = math.max(p2, 0)

	if v3 <= 0 then
		self:_playSupportGrenadeImpact(p, vector3, p3)
		return
	end

	local v4 = p == "Heal" and "HealGrenade" or "WeaknessGrenade"
	local _name = self.Model.Name
	local clone = getMechaBaseAsset(v4):Clone() -- inferred equivalent call
	clone.Anchored = true
	clone.CastShadow = false
	clone.CanCollide = false
	clone.CanTouch = false
	clone.CanQuery = false
	clone:PivotTo(CFrame.new(v2))
	clone.Parent = workspace.Trash
	self.Maid:Mark(clone)
	local inverse = clone.PivotOffset:Inverse()
	CustomProjectile:ThrowProjectile(v2, vector3, v3, clone, function(data)
		if not self:IsAlive() or self.Health <= 0 or not clone.Parent then
			return data.lastCFrame
		end

		local alpha = data.alpha
		local v5 = data.start:Lerp(data.goal, alpha) + Vector3.new(0, 1, 0) * (4 * data.arcHeight * alpha * (1 - alpha))
		return CFrame.new(v5) * CFrame.Angles(
			data.elapsedTime * 3.141592653589793,
			data.elapsedTime * 3.141592653589793 * 2,
			0
		) * inverse
	end, function()
		if self.Maid then
			self.Maid:Unmark(clone)
		end

		clone:Destroy()

		if self:IsAlive() and self.Health > 0 then
			self:_playSupportGrenadeImpact(p, vector3, p3)
		end
	end, {
		arcHeight = workspace.Gravity * v3 ^ 2 / 8,
		lastCFrame = clone.CFrame
	})
end

function EvolvedMechAnimator:_playSupportGrenadeImpact(p: string, position: Vector3, p2: number)
	self:_playSound("SupportGrenadeExplosion", position)
	local v2

	if p == "Weakness" then
		v2 = self:getConfigAttribute("WeaknessExplosionName") or "MechWeaknessExplosion"
	else
		v2 = self:getConfigAttribute("HealExplosionName") or "MechHealExplosion"
	end

	EmitterManager.Emit(v2, CFrame.new(position), p2 * 2)
end

function EvolvedMechAnimator:_updateAimTransforms(p: number)
	if not self:IsAlive() or self.Health <= 0 or self._madStartedAt or self.Replicator:Get("landingData") then
		return
	end

	local time = ServerTicks.getTime()

	if
		self._shieldBashEndsAt and time < self._shieldBashEndsAt
		or self._supportGrenadeEndsAt and time < self._supportGrenadeEndsAt
	then
		return
	end

	if time - self._lastFiredTimestamp >= self.Stats.Attributes.TargetingSlowdownDuration then
		self._waistRotSpr:setGoal(CFrame.identity)
		self._waistRotSpr:setFrequency(0.5)
		self._pitchRotSpr:setGoal(CFrame.identity)
		self._pitchRotSpr:setFrequency(0.5)
	end

	self._waistRotSpr:step(p)
	self._pitchRotSpr:step(p)

	local waistRotSpr = self._waistRotSpr

	local bone = self:getConfigValue("UpperTorsoBone")
	local primaryPart = self.Model.PrimaryPart

	if bone and bone:IsA("Bone") and primaryPart then
		local rotation = bone.CFrame.Rotation
		local rotation2 = waistRotSpr:getPosition().Rotation
		local eulerAnglesYXZ = primaryPart.CFrame:ToObjectSpace(bone.TransformedWorldCFrame):ToEulerAnglesYXZ()
		local _, v2 = rotation2:ToEulerAnglesYXZ()
		local v3 = math.clamp(math.abs(v2) / 1.5707963267948966, 0, 1)
		local cframe = CFrame.Angles(-eulerAnglesYXZ * v3, 0, 0)

		bone.Transform *= rotation:Inverse() * cframe * rotation2 * rotation
	end

	local eulerAnglesXYZ = self._pitchRotSpr:getPosition():ToEulerAnglesXYZ()
	local cframe = CFrame.Angles(math.clamp(eulerAnglesXYZ, -3.141592653589793, 3.141592653589793), 0, 0)

	for _, v2 in self._gunType == "Minigun" and { "PilotHeadBone", "RightArmBone", "LeftArmBone" } or {
		"PilotHeadBone",
		"RightArmBone"
	} do
		local bone2 = self:getConfigValue(v2)

		if not (bone2 and bone2:IsA("Bone")) then
			continue
		end

		local rotation = bone2.CFrame.Rotation
		bone2.Transform *= rotation:Inverse() * cframe * rotation
	end
end

return EvolvedMechAnimator