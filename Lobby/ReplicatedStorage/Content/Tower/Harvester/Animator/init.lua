local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BulletProjectile = require(ReplicatedStorage.Client.Modules.VisualEffects.BulletProjectile)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local HarvesterPlacementCursor = require(script.HarvesterPlacementCursor)
local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)

local SharedControllerFunctions = require(ReplicatedStorage.Client.Modules.SharedControllerFunctions)
local Sounds = require(script.Sounds)
local ThornsAnimator = require(script.ThornsAnimator)

local random = Random.new()

local Animator = {}
Animator.__index = Animator

function Animator:stopTrack(p: string)
	local lastAnimation = self._lastAnimations[p]
	self._lastAnimations[p] = nil

	if lastAnimation then
		lastAnimation:Stop()
	end
end

function Animator:_playAnimation(p: string, ...)
	local v = self:Animate(p, ...)
	self._lastAnimations[p] = v
	return v
end

function Animator:showArrow(flag: boolean)
	local weapon = self.Model:FindFirstChild("Weapon")
	local bow = weapon and weapon:FindFirstChild("Bow")
	local arrow = bow and bow:FindFirstChild("Arrow")

	if arrow and arrow:IsA("BasePart") then
		arrow.Transparency = flag and 0 or 1
	end
end

function Animator:playSound(p: string)
	local sound = self._sounds[p]

	if not sound then
		return
	end

	sound:SetAttribute("PlaybackSpeed", random:NextNumber(0.9, 1.1))
	sound.TimePosition = 0
	sound:Play()
end

local function getWeaponConfig(model) -- 3 equivalent calls inferred from this helper
	local weapon = model:FindFirstChild("Weapon")
	local bow = weapon and weapon:FindFirstChild("Bow")
	return bow and bow:FindFirstChildOfClass("Configuration")
end

function Animator:_getWeaponConfigValue(childName: string)
	local weaponConfig = getWeaponConfig(self.Model) -- inferred equivalent call
	local objectValue = weaponConfig and weaponConfig:FindFirstChild(childName)
	return objectValue and objectValue:IsA("ObjectValue") and objectValue.Value or nil
end

function Animator:_getProjectile()
	local weaponConfig = getWeaponConfig(self.Model) -- inferred equivalent call
	local projectile = weaponConfig and weaponConfig:GetAttribute("Projectile")
	local projectile2 = ReplicatedStorage.Assets.Effects.Projectile
	local v

	if type(projectile) == "string" and projectile ~= "" then
		v = projectile2:FindFirstChild(projectile)
	else
		v = false
	end

	local v2 = self:GetLevel() >= 5 and "HarvesterDefaultMaxArrow" or "HarvesterDefaultBaseArrow"

	return v or projectile2:FindFirstChild(v2)
end

function Animator:_initializeSounds()
	self._sounds = {}
	local primaryPart = self.Model.PrimaryPart

	if not primaryPart then
		return
	end

	for k, sound in Sounds do
		local id = sound[self.Model.Name] or sound.Default

		if not id then
			continue
		end

		local v = EasySound.Create({
			id = id,
			volume = 1.5,
			parent = primaryPart,
			audioGroup = "Towers",
			timeScaled = true
		})

		self._sounds[k] = v
		self.Maid:Mark(function()
			v:Stop()
			EasySound.Destroy(v)
		end)
	end
end

function Animator:_createThorns(p: string, p2: number, p3, p4: number, createdAt: number?)
	if createdAt and createdAt <= (self._thornsRemovedAt[p] or -1e999) then
		return
	end

	local thorn = self._thorns[p]

	if thorn then
		if createdAt and thorn.createdAt and createdAt < thorn.createdAt then
			return
		end

		thorn.animator:Destroy()
	end

	local animator = ThornsAnimator.new(self, p2, p3, p4)
	local v = { animator = animator, createdAt = createdAt }
	self._thorns[p] = v
	animator.OnDestroy:Once(function()
		if self._thorns[p] == v then
			self._thorns[p] = nil
		end
	end)
	animator:Play()
end

function Animator:_removeThorns(p: string, p2: number?, flag: boolean?)
	if p2 then
		self._thornsRemovedAt[p] = math.max(self._thornsRemovedAt[p] or -1e999, p2)
	end

	local thorn = self._thorns[p]

	if not thorn or p2 and thorn.createdAt and p2 < thorn.createdAt then
		return
	end

	if flag then
		thorn.animator:Destroy()
	else
		thorn.animator:Remove()
	end
end

function Animator:Initialize()
	self:_initializeSounds()
	self._lastFired = nil
	self._lastSummoned = nil
	self._arrowRevealPending = false
	self._lastAnimations = {}
	self._thorns = {}
	self._thornsRemovedAt = {}
	self.Maid:Mark(function()
		self._placementCursor = nil
	end)
	self.Maid:Mark(function()
		self:_stopWeaponAnimations()
	end)
	self.Maid:Mark(function()
		for _, thorn in self._thorns do
			thorn.animator:Destroy()
		end
	end)

	self.Maid:Mark(self.OnUpgrade:Connect(function()
		for k, lastAnimation in self._lastAnimations do
			if not lastAnimation.IsPlaying then
				continue
			end

			local timePosition = lastAnimation.TimePosition
			lastAnimation:Stop()

			local v = self:_playAnimation(k)

			if v then
				v.TimePosition = math.min(timePosition, v.Length)
			end
		end
	end))

	self.AbilityCallbacks = {
		Thorns = function()
			local placementCursor = self._placementCursor

			if placementCursor then
				self._placementCursor = nil
				self.Maid:Unmark(placementCursor)
				placementCursor:Destroy()
			end

			local placementCursor2 = HarvesterPlacementCursor.new(self.Stats.Attributes.ThornsRange)
			self._placementCursor = placementCursor2
			self.Maid:Mark(placementCursor2)
			local v, v2 = placementCursor2:Start():await()

			if self._placementCursor == placementCursor2 then
				self._placementCursor = nil
				self.Maid:Unmark(placementCursor2)
			end

			placementCursor2:Destroy()
			return if v then v2 else false
		end
	}

	self.Executables = {
		Hit = function(position: Vector3)
			local weaponConfig = getWeaponConfig(self.Model) -- inferred equivalent call
			local hitEffect = weaponConfig and weaponConfig:GetAttribute("HitEffect")
			EmitterManager.Emit(
				(type(hitEffect) ~= "string" or hitEffect == "") and "HarvesterHit" or hitEffect,
				CFrame.new(position)
			)
		end,
		ThornsHit = function(position: Vector3)
			EmitterManager.Emit("SpikeHit", CFrame.new(position))
		end,
		Fire = function(vector3: Vector3, p: number, vector3_2: Vector3?, p2: number?)
			self:_stopWeaponAnimations()
			self._lastFired = ServerTicks.getTime()
			self._arrowRevealPending = true

			self:showArrow(false)
			self:_fire(vector3)
			self:_projectile(vector3, p, vector3_2, p2)
		end,
		Summon = function(vector3: Vector3)
			self._lastSummoned = ServerTicks.getTime()
			self:_stopWeaponAnimations()
			self:_playAnimation("Summon")
			self:Face(vector3)
		end,
		CreateThorns = function(...)
			self:_createThorns(...)
		end,
		RemoveThorns = function(p: string, p2: number?)
			self:_removeThorns(p, p2)
		end,
		DestroyThorns = function(p: string, p2: number?)
			self:_removeThorns(p, p2, true)
		end
	}

	for _, animation in pairs(self.Animations) do
		for _, v in pairs(animation) do
			v:Load()
		end
	end

	if not self.FBXModel then
		SharedControllerFunctions.RegisterJoints(self, {
			self.Model.Torso:WaitForChild("Right Arm"),
			self.Model.Torso:WaitForChild("Left Arm")
		})
	end

	self:Thread(function()
		local time = ServerTicks.getTime()

		if GameState.TimeScale <= 0 then
			return
		end

		if self._arrowRevealPending and time - self._lastFired >= self.State.Cooldown * 0.5 then
			self._arrowRevealPending = false
			self:showArrow(true)
		end

		local holster = self._lastAnimations.Holster

		if holster and holster.IsPlaying and self._lastFired and time - self._lastFired >= 3 then
			self:stopTrack("Holster")
			self:_playAnimation("Unholster")
		end
	end)
end

function Animator:_stopWeaponAnimations()
	self._arrowRevealPending = false

	for k in self._lastAnimations do
		self:stopTrack(k)
	end
end

function Animator:_aimAt(vector3: Vector3, vector3_2: Vector3)
	self:Face(vector3)

	if not self.FBXModel then
		SharedControllerFunctions.AimArmsAt(self, vector3)
		SharedControllerFunctions.AimHeadAt(self, vector3_2 or vector3)
	end
end

function Animator:_fire(vector3: Vector3)
	self:_aimAt(vector3, vector3 + Vector3.new(0, 1.5, 0))

	self:_playAnimation("Fire")
	self:_playAnimation("Holster")

	local attachment = self:_getWeaponConfigValue("Start")

	if attachment and attachment:IsA("Attachment") then
		EmitterManager.manualEmit(attachment)
	end

	self:playSound(self:GetLevel() >= 5 and "MaxFire" or "BaseFire")
end

function Animator:_projectile(vector3: Vector3, p: number, vector3_2: Vector3?, p2: number?)
	local projectile = self:_getProjectile()
	local attachment = self:_getWeaponConfigValue("Start")

	if not (projectile and attachment and attachment:IsA("Attachment")) then
		return
	end

	local worldPosition = attachment.WorldPosition
	local goal = vector3_2 or vector3
	local magnitude = (goal - worldPosition).Magnitude

	if magnitude <= 0 or not p or p <= 0 then
		return
	end

	local duration = p2 or magnitude / p

	if duration <= 0 then
		return
	end

	BulletProjectile.Fire({
		template = projectile,
		start = worldPosition,
		goal = goal,
		duration = duration,
		maid = self.Maid,
		decay = 1
	})
end

return Animator