local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Cooldown = require(ReplicatedStorage.Client.Modules.Cooldown)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

local SharedControllerFunctions = require(ReplicatedStorage.Client.Modules.SharedControllerFunctions)
local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)

local Animator = {}
Animator.__index = Animator

local function adjustFireLvl(level: number) -- 1 equivalent call inferred from this helper
	return if level <= 2 then 0 else level
end

function Animator:_playAttackAnimation(childName: string)
	local animations = self.Model:FindFirstChild("Animations")
	local fire = animations and animations:FindFirstChild("Fire")

	if not fire then
		return
	end

	local v = adjustFireLvl(self:GetLevel()) -- inferred equivalent call
	local v2 = fire:FindFirstChild((tostring(v)))

	if not v2 then
		local v3 = nil
		local v4 = nil

		for _, child in fire:GetChildren() do
			local name = tonumber(child.Name)

			if not name then
				continue
			end

			v3 = name <= v and (not v3 or v3.level < name) and { level = name, folder = child } or v3

			if not v4 or v4.level < name then
				v4 = { level = name, folder = child }
			end
		end

		local v5 = v3 or v4
		v2 = v5 and v5.folder
	end

	local child = v2 and v2:FindFirstChild(childName)

	if not child then
		return
	end

	self._attackAnimations = self._attackAnimations or {}
	local v3 = self._attackAnimations[childName]

	if not v3 or v3.track ~= child then
		v3 = {
			track = child,
			animation = Animation.new({ Track = child, Target = self.Model.AnimationController })
		}

		self._attackAnimations[childName] = v3
	end

	v3.animation:Play()
end

function Animator._playAnimation(object, p: string, value)
	return object:Animate(p, nil, { value or 0.1 })
end

function Animator:_aimAt(instance)
	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return
	end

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

	if self.Model:FindFirstChild("Torso") then
		SharedControllerFunctions.AimArmsAt(self, position)
		SharedControllerFunctions.AimHeadAt(self, v)
	end
end

function Animator:Fire(instance)
	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return
	end

	local torso = instance:FindFirstChild("Torso")
	local position = torso and torso.Position or primaryPart.Position

	if self._skinEffects and self._skinEffects.fire then
		self._skinEffects.fire(self)
		return
	end

	local weapon = self:getWeapon()

	if not (weapon or self._warnedMissingWeapon) then
		self._warnedMissingWeapon = true
		warn(`[Crook Boss] {self.Model.Name} has no Weapon.Weapon or Weapon.Gun; its shot effects may be missing`)
	end

	local weaponConfig = self:getWeaponConfig()
	local handle = weapon and weapon:FindFirstChild("Handle") or self.Model.PrimaryPart:FindFirstChild("Handle", true)
	local value = weaponConfig and weaponConfig.Start.Value
		or handle and (handle:FindFirstChild(`Start{self.Upgrade}`) or handle:FindFirstChild("Start"))
	local value2 = weaponConfig and weaponConfig.Fire.Value
		or handle and (handle:FindFirstChild(`Fire{self:GetLevel()}`, true) or handle:FindFirstChild("Fire", true))

	if value then
		local v = {}
		v.Start = value.WorldPosition
		v.End = position
		v.Spread = 50
		v.Speed = 140
		local bullet

		if weaponConfig then
			bullet = weaponConfig:GetAttribute("Bullet") or nil
		end

		v.Bullet = bullet
		local reversed

		if weaponConfig then
			reversed = weaponConfig:GetAttribute("Reversed") or nil
		end

		v.Reversed = reversed
		v.NoColor = weaponConfig and weaponConfig:GetAttribute("NoColor") or nil
		v.Color = weapon and weapon:GetAttribute("BulletColor") or nil
		self:Bullet(v)

		EmitterManager.manualEmit(value)
	end

	if value2 then
		if SoundService:FindFirstChild("Towers") then
			value2.SoundGroup = SoundService.Towers
		end

		self._soundPools = self._soundPools or {}
		local v = self._soundPools[value2]

		if not v then
			local v2 = string.match(value2.SoundId or "", "%d+")
			local id = v2 and tonumber(v2)

			if id then
				local parent = handle or self.Model.PrimaryPart:FindFirstChildWhichIsA("Bone")

				v = SoundPool.new({
					id = id,
					parent = parent,
					volume = value2.Volume,
					size = 4,
					audioGroup = "Towers"
				})

				self._soundPools[value2] = v
			end
		end

		if v then
			v:play({
				playbackSpeed = Random.new():NextNumber(value2.PlaybackSpeed * 0.9, value2.PlaybackSpeed * 1.2),
				volume = value2.Volume
			})
		end
	end

	self:_playAttackAnimation("Fire")
end

function Animator:Initialize()
	self._callingBackup = false

	function self:getWeapon()
		local weapon = self.Model:FindFirstChild("Weapon")
		return weapon and (weapon:FindFirstChild("Weapon") or weapon:FindFirstChild("Gun"))
	end

	function self:getWeaponConfig()
		local weapon = self:getWeapon()
		return weapon and weapon:FindFirstChild("Configuration")
	end

	local torso = self.Model:FindFirstChild("Torso")

	if not self.FBXModel and torso then
		SharedControllerFunctions.RegisterJoints(self, {
			self.Model.Torso["Left Shoulder"],
			self.Model.Torso["Right Shoulder"],
			self.Model.HumanoidRootPart:FindFirstChild("Neck")
		})
	end

	local child = script.SkinOverrides:FindFirstChild(self.Model.Name:gsub(" ", "") .. "Override")
	self.skinOverride = child and require(child)

	if self.skinOverride and self.skinOverride.init then
		self.skinOverride.init(self)
	end

	self:Thread(function()
		if self._callingBackup then
			local v = self.Stats.Attributes.BackupCallTime * GameState.TimeScale

			local v2 = Cooldown.new(v)

			while v2:isActive() do
				self:Wait()
			end

			v2:Destroy()

			self._callingBackup = false
		else
			local target = self:FindTarget()

			if target then
				self:_aimAt(target)

				if self.skinOverride and self.skinOverride.fire then
					self.skinOverride.fire(self, target)
				else
					self:Fire(target)
				end

				self:Delay(self.State.Cooldown)
			elseif self.skinOverride and self.skinOverride.idle then
				self.skinOverride.idle(self)
			end
		end
	end)

	self.Executables = {
		PiggyBank = function()
			if self.skinOverride and self.skinOverride.piggyBank then
				self.skinOverride.piggyBank(self)
			end
		end,
		CallBackup = function()
			self._callingBackup = true

			if self.skinOverride and self.skinOverride.backup then
				self.skinOverride.backup(self)
			else
				self:_playAttackAnimation("Summon")
			end
		end
	}

	self.Maid:Mark(function()
		if self._soundPools then
			for _, soundPool in self._soundPools do
				soundPool:destroy()
			end

			self._soundPools = nil
		end
	end)

	self.OnUpgrade:Connect(function()
		if self._soundPools then
			for _, soundPool in self._soundPools do
				soundPool:destroy()
			end

			for k in self._soundPools do
				self._soundPools[k] = nil
			end
		end
	end)
end

return Animator