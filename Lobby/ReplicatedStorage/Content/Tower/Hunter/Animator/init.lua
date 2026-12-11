local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local HunterSkinConfigs = require(script.HunterSkinConfigs)
local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)
local Sounds = require(script.Sounds)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local Animator = {}
Animator.__index = Animator

local random = Random.new()

function Animator:resolveWeaponConfig()
	local weapon = self.Model:FindFirstChild("Weapon")

	if not weapon then
		return
	end

	local gun = weapon:FindFirstChild("Gun")
	local handle = gun and gun:FindFirstChild("Handle")
	local configuration = gun and gun:FindFirstChildOfClass("Configuration")
		or handle and handle:FindFirstChildOfClass("Configuration")
		or weapon:FindFirstChildOfClass("Configuration")

	if configuration and configuration:IsA("Configuration") then
		return configuration
	end

	return nil
end

local function resolveReference(instance, childName: string, childName2: string) -- 1 equivalent call inferred from this helper
	local child = instance and instance:FindFirstChild(childName)
	local objectValue = child and child:FindFirstChild(childName2)

	if objectValue and objectValue:IsA("ObjectValue") then
		return objectValue.Value
	end

	return nil
end

function Animator:resolveAttachment(childName: string)
	local reference = resolveReference(self:resolveWeaponConfig(), "Attachments", childName) -- inferred equivalent call

	if reference and reference:IsA("Attachment") then
		return reference
	end

	return nil
end

function Animator:resolveSoundId(p: string)
	local sound = Sounds[p]
	return sound and (sound[self.Model.Name] or sound.Default)
end

function Animator:PlaySound(p: string, value: number?)
	local soundId = self:resolveSoundId(p)

	if not soundId then
		return
	end

	EasySound.Play({
		id = soundId,
		parent = self.Model.PrimaryPart,
		audioGroup = "Towers",
		playbackSpeed = value or 1,
		volume = 0.5,
		destroyOnEnd = true,
		timeScaled = true
	})
end

function Animator:resolveAnimation(p: string)
	local animation = self:GetAnimation(p)

	if animation then
		return animation
	end

	local animation2 = self.Animations[p]
	return animation2 and animation2[p]
end

local function isPlaying(p): boolean -- 5 equivalent calls inferred from this helper
	return p.Controller ~= nil and p.Controller.IsPlaying == true
end

local function getLength(fireAnim) -- 1 equivalent call inferred from this helper
	return fireAnim and fireAnim.Controller and fireAnim.Controller.Length or 0
end

function Animator:getShotTiming(p: string, p2: number)
	local selected = self.skinConfig and self.skinConfig[p]

	if type(selected) == "number" and selected >= 0 then
		return selected
	end

	return p2
end

function Animator:GetShotInterval()
	local cooldown = self.State.Cooldown or 0

	if self.shotInterval then
		cooldown = math.min(cooldown, self.shotInterval)
	end

	return cooldown
end

function Animator:StartIntro()
	if self.stanceOutro then
		self.stanceOutro:Stop(0.15)
	end

	if self.stanceIntro then
		self.stancePhase = "Intro"
		self.stanceIntro:Play(0.15)
	else
		self.stancePhase = "Loop"
		self.stanceAnim:Play(0.15)
	end
end

function Animator:UpdateStance(flag: boolean)
	local stancePhase = self.stancePhase
	local v = flag or self.chargeElapsed ~= nil

	if self.stanceDestroyed then
		return
	end

	if v then
		if stancePhase == "Idle" or stancePhase == "Outro" then
			self:SetStanceSpeed(1)
			self:StartIntro()
		elseif stancePhase == "Intro" and not isPlaying(self.stanceIntro) then -- inferred equivalent call
			self.stancePhase = "Loop"
			self.stanceAnim:Play(0.15)
		elseif stancePhase == "Loop" and not isPlaying(self.stanceAnim) then -- inferred equivalent call
			self.stanceAnim:Play(0.15)
		elseif stancePhase == "Fire" and not isPlaying(self.fireAnim) then -- inferred equivalent call
			self.stancePhase = "Loop"
		end
	elseif stancePhase == "Idle" or stancePhase == "Outro" then
		if stancePhase == "Outro" and not isPlaying(self.stanceOutro) then -- inferred equivalent call
			self.stancePhase = "Idle"
		end
	else
		self:SetStanceSpeed(1)
		self.fireAnim:Stop(0.15)

		if self.stanceIntro then
			self.stanceIntro:Stop(0.15)
		end

		self.stanceAnim:Stop(0.15)

		if not self.stanceOutro then
			self.stancePhase = "Idle"
			return
		end

		self.stancePhase = "Outro"
		self.stanceOutro:Play(0.15)
	end
end

function Animator:SetStanceSpeed(p: number)
	for _, v in { Intro = self.stanceIntro, Outro = self.stanceOutro, Fire = self.fireAnim } do
		if v.Speed ~= p then
			v:AdjustSpeed(p)
		end
	end
end

function Animator:StartShotCycle()
	if self.chargeElapsed then
		self.shotInterval = self.chargeElapsed
	end

	self.chargeElapsed = 0
	self.shotCycleHold = self:getShotTiming("ShotCycleHold", 0.15)
	self.shotGrace = self:getShotTiming("ShotGrace", 0.35)

	local v = math.max(self:GetShotInterval() - self.shotCycleHold, 0.1)
	self:SetStanceSpeed((math.max(1, getLength(self.fireAnim) / v))) -- inferred equivalent call

	if self.stanceIntro then
		self.stanceIntro:Stop(0.05)
	end

	if self.stanceOutro then
		self.stanceOutro:Stop(0.05)
	end

	if not isPlaying(self.stanceAnim) then -- inferred equivalent call
		self.stanceAnim:Play(0.05)
	end

	self.stancePhase = "Fire"
	self.fireAnim:Play(0.05)
end

function Animator:Fire(instance)
	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return
	end

	local torso = instance:FindFirstChild("Torso") or instance:FindFirstChild("UpperTorso")
	local position = torso and torso.Position or primaryPart.Position

	self:Face(position)

	local fireAnim = assert(self:resolveAnimation("Fire"), "Hunter is missing a Fire animation")

	if fireAnim ~= self.fireAnim then
		self.fireAnim:Stop(0)
		self.fireAnim = fireAnim
	end

	self:StartShotCycle()

	if self.skinConfig and self.skinConfig.onFire then
		self.skinConfig.onFire(self)
	end

	self:PlaySound("Fire", random:NextNumber(0.9, 1.2))
	self.shotId += 1

	if not self.reloadMarkerTracks[self.fireAnim] then
		local shotId = self.shotId
		TimescaleUtilities.Delay(0.5, function()
			self:PlayReload(shotId)
		end)
	end

	local attachment = self:resolveAttachment("Start")

	if attachment then
		EmitterManager.manualEmit(attachment)
		self:Bullet({
			["Start"] = attachment.WorldPosition,
			End = position,
			Spread = 30,
			Speed = 180
		})
	end

	self:Delay(self.State.Cooldown)
end

function Animator:PlayReload(reloadedShotId: number)
	if self.stanceDestroyed or self.reloadedShotId == reloadedShotId then
		return
	end

	self.reloadedShotId = reloadedShotId
	self:PlaySound("Reload")
end

function Animator:Initialize()
	local primaryPart = self.Model.PrimaryPart

	local v = ServerTicks.getTime()

	self.skinConfig = HunterSkinConfigs[self.Model.Name]

	local animation = self:resolveAnimation("Idle")

	if animation then
		animation.Properties.Priority = Enum.AnimationPriority.Core
		animation.Properties.Looped = true
	end

	self.stanceAnim = assert(self:resolveAnimation("Stance"), "Hunter is missing a Stance animation")
	self.stanceIntro = self:resolveAnimation("StanceIntro")
	self.stanceOutro = self:resolveAnimation("StanceOutro")
	local v2 = { Intro = self.stanceIntro, Loop = self.stanceAnim, Outro = self.stanceOutro }

	for _, v3 in v2 do
		v3:Load()
		v3.Properties.Priority = Enum.AnimationPriority.Idle
		v3.Properties.Looped = v3 == self.stanceAnim
	end

	self.stancePhase = "Idle"
	self.fireAnim = assert(self:resolveAnimation("Fire"), "Hunter is missing a Fire animation")
	self.shotId = 0

	self.reloadMarkerTracks = {}

	for _, v3 in self.Animations.Fire do
		v3.Properties.Priority = Enum.AnimationPriority.Action2
		v3.Properties.Looped = false
		v3:Load()
		local v4 = assert(v3.Controller, "Hunter Fire animation failed to load")
		self.Maid:Mark(v4:GetMarkerReachedSignal("Reload"):Connect(function()
			self.reloadMarkerTracks[v3] = true
			self:PlayReload(self.shotId)
		end))
		local connection = v4:GetMarkerReachedSignal("Sound"):Connect(function(p)
			local head = self.Model:FindFirstChild("Head")
			local soundId = self:resolveSoundId(p)

			if soundId then
				EasySound.Play({
					id = soundId,
					parent = head or primaryPart,
					audioGroup = "Towers",
					playbackSpeed = GameState.TimeScale,
					destroyOnEnd = true,
					timeScaled = true
				})
			end
		end)
		self.Maid:Mark(connection)
	end

	self.Maid:Mark(function()
		self.stanceDestroyed = true

		for _, v3 in v2 do
			v3:Stop(0)
		end

		for _, v3 in self.Animations.Fire do
			v3:Stop(0)
		end
	end)

	self:Thread(function()
		local target = self:FindTarget()
		local v3 = target ~= nil
		local time = ServerTicks.getTime()
		local v4 = time - v
		v = time

		local primaryPart2 = target and target.PrimaryPart

		if primaryPart2 then
			local face = self:Face(primaryPart2.Position, nil, false)
			primaryPart.CFrame = primaryPart.CFrame:Lerp(face, (math.clamp(v4 * 4, 0, 1)))
		end

		if self.chargeElapsed then
			self.chargeElapsed += v4

			if not v3 and self.chargeElapsed > self:GetShotInterval() + self.shotGrace then
				self.chargeElapsed = nil
				self.shotInterval = nil
			end
		end

		self:UpdateStance(v3)
	end)

	self.Executables = {
		Fire = function(p)
			self:Fire(p)
		end
	}

	if self.skinConfig and self.skinConfig.onInit then
		self.skinConfig.onInit(self)
	end
end

return Animator