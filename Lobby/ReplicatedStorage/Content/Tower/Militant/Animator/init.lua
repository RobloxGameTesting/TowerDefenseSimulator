local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local MilitantSkinConfig = require(script.MilitantSkinConfig)
local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)

local SharedControllerFunctions = require(ReplicatedStorage.Client.Modules.SharedControllerFunctions)

local Animator = {}
Animator.__index = Animator

local random = Random.new()

local function extractNumericId(value)
	if typeof(value) == "number" then
		return value
	end

	local v = tostring(value)
	local v2 = tonumber(v:match("(%d+)$"))
	assert(v2, "Animator: could not extract numeric sound id from " .. v)
	return v2
end

local function getWeapon(instance) -- 4 equivalent calls inferred from this helper
	local weapon = instance:FindFirstChild("Weapon")
	assert(weapon, `Militant animator: {instance.Name} is missing Weapon`)
	return weapon
end

local function getWeaponReference(instance, childName: string)
	local gun = instance:FindFirstChild("Gun")
	local configuration = gun and gun:FindFirstChild("Configuration")
	local objectValue = configuration and configuration:FindFirstChild(childName)
	assert(
		objectValue and objectValue:IsA("ObjectValue") and objectValue.Value,
		`Militant animator: missing weapon {childName} reference`
	)

	return objectValue.Value
end

local function getWeaponHandle(instance, flag: boolean?, p: number)
	local part
	local weapon = getWeapon(instance) -- inferred equivalent call

	if flag then
		local gun = weapon:FindFirstChild("Gun")
		local configuration = gun and gun:FindFirstChild("Configuration")
		local handle = configuration and configuration:FindFirstChild("Handle")
		assert(
			handle and handle:IsA("ObjectValue") and handle.Value,
			"Militant animator: missing weapon Handle reference"
		)

		part = handle.Value
	elseif instance.Name == "Arsenal" and not weapon:FindFirstChild("Gun") then
		local upgrades = instance:FindFirstChild("Upgrades")
		local _4 = upgrades and upgrades:FindFirstChild("4")

		if p >= 4 then
			part = _4 and _4:FindFirstChild("Handle2")
		else
			part = weapon:FindFirstChild("Handle")
		end
	else
		local gun = weapon:FindFirstChild("Gun")
		part = gun and gun:FindFirstChild("Handle")
	end

	assert(part and part:IsA("BasePart"), `Militant animator: {instance.Name} is missing a handle`)
	return part
end

local function getWeaponStart(model, fbxModel: boolean?, level: number)
	local attachment

	if fbxModel then
		local gun = getWeapon(model):FindFirstChild("Gun") -- inferred equivalent call
		local configuration = gun and gun:FindFirstChild("Configuration")
		local start = configuration and configuration:FindFirstChild("Start")
		assert(start and start:IsA("ObjectValue") and start.Value, "Militant animator: missing weapon Start reference")

		attachment = start.Value
	else
		attachment = getWeaponHandle(model, fbxModel, level):FindFirstChild("Start")
	end

	assert(attachment and attachment:IsA("Attachment"), `Militant animator: {model.Name} is missing a muzzle`)
	return attachment
end

function Animator:Fire(instance)
	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return
	end

	local weaponHandle = getWeaponHandle(self.Model, self.FBXModel, self:GetLevel())

	local torso = instance:FindFirstChild("Torso")
	local head = instance:FindFirstChild("Head")
	local position = torso and torso.Position or primaryPart.Position
	local v

	if head then
		v = head.Position or position
	else
		v = position
	end

	self:Face(position)

	if not self.FBXModel then
		SharedControllerFunctions.AimArmsAt(self, position)
		SharedControllerFunctions.AimHeadAt(self, v)
	end

	if self.FireAnim then
		self.FireAnim:Play()
	end

	if self.Stance then
		self.Stance:Play()
	end

	local weaponStart = getWeaponStart(self.Model, self.FBXModel, self:GetLevel())

	if self.skinConfig and self.skinConfig.onFire then
		self.skinConfig.onFire(self, weaponStart.WorldPosition, position)
	else
		local sound = weaponHandle:FindFirstChild(`Fire{self:GetLevel()}`) or weaponHandle:FindFirstChild("Fire")

		if sound and sound:IsA("Sound") then
			if not self._firePool then
				self:_initFireSoundPool(sound, weaponHandle)
			end

			local number = random:NextNumber(0.9, 1.1)
			self._firePool:play({ playbackSpeed = number, volume = sound.Volume })
		end

		EmitterManager.manualEmit(weaponStart)

		self:Bullet({
			["Start"] = weaponStart.WorldPosition,
			End = position,
			Spread = 50,
			Speed = 100
		})
	end

	self:Delay(self:GetCooldown())

	self.LastStance = tick()
end

function Animator:_initFireSoundPool(p, parent)
	local id = p.SoundId

	if typeof(id) ~= "number" then
		local v = tostring(id)
		id = tonumber(v:match("(%d+)$"))
		assert(id, "Animator: could not extract numeric sound id from " .. v)
	end

	self._firePool = SoundPool.new({
		id = id,
		parent = parent,
		volume = p.Volume,
		size = 4,
		audioGroup = "Towers",
		timeScaled = true
	})

	self.Maid:Mark(function()
		if self._firePool then
			self._firePool:destroy()
			self._firePool = nil
		end
	end)
end

function Animator:_updateWeaponVFX()
	local gun = getWeapon(self.Model):FindFirstChild("Gun") -- inferred equivalent call
	local configuration = gun and gun:FindFirstChild("Configuration")
	local vfx = configuration and configuration:FindFirstChild("VFX")

	if not (vfx and vfx:IsA("ObjectValue")) then
		return
	end

	local weaponVFX = vfx.Value

	if self._weaponVFX == weaponVFX then
		return
	end

	if self._weaponVFX then
		EmitterManager.toggle(self._weaponVFX, false)
	end

	if weaponVFX then
		self._weaponVFX = weaponVFX
		EmitterManager.toggle(weaponVFX, true)
	end
end

function Animator:Initialize()
	self.LastStance = tick()
	self.skinConfig = MilitantSkinConfig[self.Model.Name]

	self:_updateWeaponVFX()
	self.Maid:Mark(function()
		if self._weaponVFX then
			EmitterManager.toggle(self._weaponVFX, false)
			self._weaponVFX = nil
		end
	end)

	local v = not (self.skinConfig and self.skinConfig.dontLoadAnimations)
	local v2
	local weapon = getWeapon(self.Model) -- inferred equivalent call

	if self.Model.Name == "Arsenal" then
		v2 = not weapon:FindFirstChild("Gun")
	else
		v2 = false
	end

	if v then
		self.FireAnim = Animation.new({
			Track = self.Model.Animations.Fire[0].Fire,
			Target = self.Model.AnimationController,
			Preload = true
		})

		if not v2 then
			self.Stance = Animation.new({
				Track = self.Model.Animations.Stance[0],
				Target = self.Model.AnimationController,
				IgnorePriority = true,
				Preload = true
			})
		end
	end

	if not self.FBXModel then
		local handles = { self.Model.Torso["Left Shoulder"], self.Model.Torso["Right Shoulder"] }

		if not v2 then
			table.insert(handles, self.Model.PrimaryPart.Handle)
		end

		SharedControllerFunctions.RegisterJoints(self, handles)
	end

	local outro = v and self.Model.Animations.Fire[0]:FindFirstChild("Outro")

	if outro then
		self._outroAnimation = Animation.new({
			Track = outro,
			Target = self.Model.AnimationController,
			Preload = true
		})
	end

	local weaponHandle = getWeaponHandle(self.Model, self.FBXModel, self:GetLevel())
	local fire = weaponHandle:FindFirstChild("Fire")

	if fire and fire:IsA("Sound") then
		self:_initFireSoundPool(fire, weaponHandle)
	end

	self.OnUpgrade:Connect(function()
		self:_updateWeaponVFX()
		local weaponHandle2 = getWeaponHandle(self.Model, self.FBXModel, self:GetLevel())
		local fire2 = weaponHandle2:FindFirstChild("Fire")

		if self._firePool then
			self._firePool:destroy()
			self._firePool = nil
		end

		if fire2 and fire2:IsA("Sound") then
			self:_initFireSoundPool(fire2, weaponHandle2)
		end
	end)

	self:Thread(function()
		local target = self:FindTarget()

		if target then
			self:Fire(target)
		elseif self.skinConfig and self.skinConfig.onIdle then
			self.skinConfig.onIdle(self)
		elseif
			self.Stance
			and self.Stance.Controller.IsPlaying == true
			and (tick() - self.LastStance) * GameState.TimeScale >= 5
		then
			if self._outroAnimation then
				self._outroAnimation:Play()
				self.Stance:Stop()
			else
				self.Stance:Stop(0.8)
			end
		end
	end)

	if self.skinConfig and self.skinConfig.onInit then
		self.skinConfig.onInit(self)
	end
end

return Animator