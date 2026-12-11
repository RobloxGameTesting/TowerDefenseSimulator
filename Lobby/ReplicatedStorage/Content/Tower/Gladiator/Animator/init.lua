local Debris = game:GetService("Debris")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)
local GladiatorSounds = require(script.GladiatorSounds)
local UpgradesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.UpgradesStore)

local getTime = ServerTicks.getTime

local Gladiator = ReplicatedStorage.Assets.Effects.Misc.Gladiator

local tweenInfo = TweenInfo.new(1)

local Animator = {}
Animator.__index = Animator

local v = { Phantom = 2 }

local random = Random.new()

local function getWeaponConfig(model) -- 1 equivalent call inferred from this helper
	local weapon = model:FindFirstChild("Weapon")

	if not weapon then
		return nil
	end

	local sword = weapon:FindFirstChild("Sword")

	if sword then
		return sword:FindFirstChildOfClass("Configuration")
	end

	return nil
end

local function destroySounds(sounds)
	if typeof(sounds) == "AudioPlayer" then
		EasySound.Destroy(sounds)
	elseif typeof(sounds) == "table" then
		for _, item in sounds do
			destroySounds(item)
		end
	end
end

local function fadeAuraVisual(effect)
	if effect:IsA("ParticleEmitter") then
		effect.Enabled = false
	elseif effect:IsA("Beam") then
		TweenService:Create(effect, tweenInfo, { Width0 = 0, Width1 = 0 }):Play()
	end
end

local function fadeWarCryAura(folder)
	fadeAuraVisual(folder)

	for _, descendant in folder:GetDescendants() do
		fadeAuraVisual(descendant)
	end

	task.delay(1, function()
		folder:Destroy()
	end)
end

function Animator:Initialize()
	self._attackNumber = 1
	self._sounds = {}

	self._warCryEndTimestamp = nil
	self._warCryAura = nil
	self._warCryAuraThread = nil
	self._fireAspectReady = self.Replicator:Get("FireAspectReady") == true

	self.Maid:Mark(self.Replicator:GetStateChangedSignal("FireAspectReady"):Connect(function(flag: boolean?)
		self._fireAspectReady = flag == true
	end))

	self.Maid:Mark(function()
		self:_stopWarCryAura()
	end)

	self:_createSounds()
	self.Maid:Mark(function()
		destroySounds(self._sounds)
	end)

	self.Maid:Mark(function()
		local configValue = self:_getConfigValue("FireAspectTrail")

		if configValue then
			EmitterManager.toggle(configValue, false, "Trail")
		end

		local configValue2 = self:_getConfigValue("Trail")

		if configValue2 then
			EmitterManager.toggle(configValue2, false, "Trail")
		end
	end)

	local now = tick()
	self.Executables = {
		WarCry = function(p: number?)
			local v2 = self:_playAnimation("WarCry", Enum.AnimationPriority.Action2)
			local warCryAttackCD = self.Stats.Attributes.WarCryAttackCD

			if v2 and v2.Length > 0 and warCryAttackCD and warCryAttackCD > 0 then
				self:GetAnimation("WarCry"):AdjustSpeed(v2.Length / warCryAttackCD)
			end

			self:_playSound("WarCry", 1, p)

			self:_startWarCryAura()

			local v3 = self:GetRange() * 2 * (self.Stats.Attributes.WarCryRangeMult or 1)
			local clone = Gladiator.WarCryCleanse:Clone()
			clone:ScaleTo(v3)

			local heightOffset = self.Model.PrimaryPart.HeightOffset
			clone:PivotTo((CFrame.new(heightOffset.WorldPosition + Vector3.new(0, 0.1, 0))))
			clone.Parent = workspace.Trash

			EmitterManager.manualEmit(clone)
			Debris:AddItem(clone)
		end,
		Parry = function()
			local v2 = self:_playAnimation("Parry", Enum.AnimationPriority.Action3)
			local parryDuration = self.Stats.Attributes.ParryDuration

			if v2 and v2.Length > 0 and parryDuration and parryDuration > 0 then
				self:GetAnimation("Parry"):AdjustSpeed(v2.Length / parryDuration)
			end

			self:_playSound("Parry", 1)

			EmitterManager.Emit("GladiatorParry", self.Model.PrimaryPart.CFrame)
		end,
		Hit = function(position: Vector3)
			local primaryPart = self.Model.PrimaryPart

			if not primaryPart then
				return
			end

			local v2 = (self.Upgrade or 0) >= 5 and "GladiatorMaxHit" or "GladiatorBaseHit"

			local v3 = position - primaryPart.Position
			local v4

			if v3.Magnitude > 0 then
				v4 = CFrame.lookAlong(position, v3.Unit)
			else
				v4 = CFrame.new(position)
			end

			EmitterManager.Emit(v2, v4)

			self:_playSound("Hit", (random:NextNumber(0.85, 1.15)))

			now = tick()
		end
	}

	self:Thread(function()
		if self.Replicator:Get("CanAttack") == false then
			return
		end

		local target = self:FindTarget()

		if not target then
			return
		end

		self:Face(target:GetPivot().Position)

		local cooldown = self:GetCooldown()
		self:_createAreaIndicator(self:GetRange(), 165, 0.1)
		self:_playNextAttackAnimation(cooldown)

		local fireAspectReady = self._fireAspectReady == true

		if fireAspectReady then
			self._fireAspectReady = false
		end

		local v2 = fireAspectReady and self:_getConfigValue("BloodStrikeTrail") or self:_getConfigValue("Trail")

		if v2 then
			EmitterManager.toggle(v2, true)
		end

		self:Wait(cooldown)

		if v2 then
			EmitterManager.toggle(v2, false)
		end
	end)
end

function Animator:_playNextAttackAnimation(p: number)
	local time = getTime()

	if self._lastAttackTime and time - self._lastAttackTime > 2 then
		self._attackNumber = 1
	end

	self._lastAttackTime = time

	local v2 = p * (v[self.Model.Name] or 1.15)

	local currentAttackTrack = self._currentAttackTrack

	if currentAttackTrack and currentAttackTrack.IsPlaying then
		currentAttackTrack:Stop(0)
	end

	local currentAttackTrack2 = self:_playAnimation("Attack" .. self._attackNumber, Enum.AnimationPriority.Action)

	if currentAttackTrack2 and currentAttackTrack2.Length > 0 and v2 then
		local v3 = currentAttackTrack2.Length / math.max(v2, 0.35)
		self:GetAnimation("Attack" .. self._attackNumber):AdjustSpeed(v3)
	end

	self:_playSound("Swing", (random:NextNumber(0.85, 1.15)))

	self._currentAttackTrack = currentAttackTrack2

	self._attackNumber = self._attackNumber % 3 + 1
end

function Animator:_stopWarCryAura()
	if self._warCryAuraThread then
		task.cancel(self._warCryAuraThread)
		self._warCryAuraThread = nil
	end

	self._warCryEndTimestamp = nil

	if self._warCryAura then
		local warCryAura = self._warCryAura
		self._warCryAura = nil

		fadeWarCryAura(warCryAura)
	end
end

function Animator:_createWarCryAura(): boolean
	if self._warCryAura then
		return true
	end

	local clone = Gladiator.WarCryAura:Clone()
	local rigidConstraint = clone:FindFirstChild("RigidConstraint", true)

	if not (rigidConstraint and rigidConstraint:IsA("RigidConstraint")) then
		clone:Destroy()
		return false
	end

	rigidConstraint.Attachment1 = self.Model.PrimaryPart.HeightOffset
	clone.Parent = workspace.Trash
	self._warCryAura = clone

	return true
end

function Animator:_startWarCryAura()
	local warCryDuration = self.Stats.Attributes.WarCryDuration

	if not (warCryDuration and warCryDuration > 0) then
		self:_stopWarCryAura()
		return
	end

	self._warCryEndTimestamp = getTime() + warCryDuration

	if not self:_createWarCryAura() then
		self:_stopWarCryAura()
		return
	end

	if self._warCryAuraThread then
		return
	end

	self._warCryAuraThread = task.spawn(function()
		while self._warCryEndTimestamp and getTime() < self._warCryEndTimestamp do
			task.wait()
		end

		self._warCryAuraThread = nil
		self:_stopWarCryAura()
	end)
end

function Animator:_playAnimation(p: string, priority)
	local v2 = self:Animate(p)

	if v2 and priority then
		v2.Priority = priority
	end

	return v2
end

function Animator:_createSounds()
	local primaryPart = self.Model.PrimaryPart

	if not primaryPart then
		return
	end

	local name = self.Model.Name

	for k, gladiatorSound in GladiatorSounds do
		local id = gladiatorSound[name] or gladiatorSound.Default

		if not id then
			continue
		end

		if typeof(id) == "table" then
			if #id ~= 0 then
				self._sounds[k] = {}

				for i, id2 in ipairs(id) do
					self._sounds[k][i] = EasySound.Create({
						id = id2,
						parent = primaryPart,
						audioGroup = "Towers",
						timeScaled = true
					})
				end
			end
		else
			self._sounds[k] = EasySound.Create({
				id = id,
				parent = primaryPart,
				audioGroup = "Towers",
				timeScaled = true
			})
		end
	end
end

function Animator:_playSound(p: string, value: number?, p2: number?)
	local v2 = self._sounds[p]

	if not v2 then
		return
	end

	if typeof(v2) == "table" then
		v2 = v2[not p2 and 1 or (math.floor(p2) - 1) % #v2 + 1]

		if not v2 then
			return
		end
	end

	v2.TimePosition = 0

	if p == "Swing" then
		v2.Volume = 0.5
	end

	v2.PlaybackSpeed = value or 1
	v2:Play()
end

function Animator:_getConfigValue(childName: string, flag: boolean?)
	local weaponConfig = getWeaponConfig(self.Model) -- inferred equivalent call

	if not weaponConfig then
		return nil
	end

	local child = weaponConfig:FindFirstChild(childName, flag == true)

	return child and child.Value
end

function Animator:_createAreaIndicator(radius: number, desiredAngle: number, lifeTime: number)
	if UpgradesStore.getState().model ~= self.Model then
		return
	end

	local primaryPart = self.Model.PrimaryPart

	if not primaryPart then
		return
	end

	local heightOffset = primaryPart:FindFirstChild("HeightOffset")
	local v2 = not heightOffset and Vector3.new(0, 0, 0) or heightOffset.Position
	local guid = HttpService:GenerateGUID(false)
	AreaIndicatorStore.create(guid, {
		type = "normal",
		radius = radius,
		initialAngle = 0,
		desiredAngle = desiredAngle,
		color3 = Color3.fromRGB(255, 255, 255),
		cframe = CFrame.new(-v2),
		tweenInfo = TweenInfo.new(0.25),
		lifeTime = lifeTime,
		basePart = primaryPart
	})

	self:Delay(lifeTime + 1, function()
		AreaIndicatorStore.remove(guid)
	end)
end

return Animator