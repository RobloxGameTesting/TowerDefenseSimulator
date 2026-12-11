local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage.Shared
local Client = ReplicatedStorage.Client

local EasySound = require(Shared.Modules.EasySound)
local EmitterManager = require(Shared.Modules.EmitterManager)
local GameState = require(Shared.Modules.GameState)
local ServerTicks = require(Shared.Modules.ServerTicks)
local TweenService = require(Client.Modules.TweenService)

local Effects = require(script.Effects)
local Sounds = require(script.Sounds)

local Animator = {}
Animator.__index = Animator

local function getWeaponConfig(model) -- 1 equivalent call inferred from this helper
	local weapon = model:FindFirstChild("Weapon")
	return weapon and weapon:FindFirstChildWhichIsA("Configuration", true)
end

local function getSweeperProgress(p: number, sweeperDuration: number) -- 1 equivalent call inferred from this helper
	return TweenService:GetValue(p / sweeperDuration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut) * 6.283185307179586
end

function Animator:Initialize()
	self._crystal = nil
	self._sweeperLaserBeams = nil
	self._sweeperLaserBeamsClosing = false
	self._sweeperBone = nil
	self._sweeperSpinConnection = nil
	self._sweeperTrack = nil

	self:_initSounds()
	self:_playSound("Idle")
	self:_updateCrystalVFX()

	self.Maid:Mark(self.OnUpgrade:Connect(function()
		self:_updateCrystalVFX()
	end))

	self.Maid:Mark(function()
		self._sweeperLaserBeams = nil
		self._sweeperLaserBeamsClosing = false

		if self._sweeperTrack then
			self._sweeperTrack:Stop()
		end

		if self._sweeperBone then
			self._sweeperBone.Transform = CFrame.identity
		end
	end)

	self.Executables = {
		Pulse = function()
			self:_playPulse()
		end,
		ActivateSweeper = function(p: number)
			if p <= ServerTicks.getTime() then
				return
			end

			self:_playSweeper()
		end
	}
end

function Animator:_updateCrystalVFX()
	local weaponConfigValue = self:_getWeaponConfigValue("CrystalVFX", true)

	if self._crystal == weaponConfigValue then
		return
	end

	if self._crystal then
		EmitterManager.toggle(self._crystal, false)
	end

	self._crystal = weaponConfigValue
	EmitterManager.toggle(self._crystal, true)
end

function Animator:_startSweeperSpin(sweeperBone, items)
	local sweeperDuration = self.Stats.Attributes.SweeperDuration
	local v = 0
	local preSimulationConnection = RunService.PreSimulation:Connect(function(dt: number)
		v = math.min(v + dt * GameState.TimeScale, sweeperDuration)
		sweeperBone.Transform = CFrame.Angles(0, getSweeperProgress(v, sweeperDuration), 0) -- inferred equivalent call

		for _, item in items do
			item.update()
		end
	end)

	self._sweeperBone = sweeperBone
	self._sweeperSpinConnection = preSimulationConnection
	self.Maid:Mark(preSimulationConnection)
end

function Animator:_stopSweeperSpin()
	local sweeperSpinConnection = self._sweeperSpinConnection
	self._sweeperSpinConnection = nil

	if sweeperSpinConnection then
		self.Maid:Unmark(sweeperSpinConnection)
		sweeperSpinConnection:Disconnect()
	end

	if self._sweeperBone then
		self._sweeperBone.Transform = CFrame.identity
		self._sweeperBone = nil
	end
end

function Animator:_closeSweeperLaserBeams(items)
	if self._sweeperLaserBeams ~= items or self._sweeperLaserBeamsClosing then
		return
	end

	self._sweeperLaserBeamsClosing = true

	for _, item in items do
		item.close()
	end
end

function Animator:_playSweeper()
	if self._sweeperLaserBeams then
		return
	end

	local sweeperDuration = self.Stats.Attributes.SweeperDuration
	local weaponConfigValue = self:_getWeaponConfigValue("BarrelBone", true)
	local left = weaponConfigValue:FindFirstChild("Left")
	local right = weaponConfigValue:FindFirstChild("Right")
	local path = GameState.getPath(self.Team, 1)
	local scalar = path:GetScalar(0)
	local length = (path:GetScalar(path.PathDistance) - scalar).Magnitude + 10

	local function createLaserBeamHandler(attachment, length2: number)
		local laserBeamHandler = Effects.createLaserBeamHandler({
			attachment = attachment,
			length = length2,
			openTime = 1,
			closeTime = 1,
			parent = workspace.Trash
		})

		self.Maid:Mark(laserBeamHandler)
		laserBeamHandler.open()

		return laserBeamHandler
	end

	local sweeperLaserBeams = { createLaserBeamHandler(left, -length), createLaserBeamHandler(right, length) }

	self._sweeperLaserBeams = sweeperLaserBeams
	self._sweeperLaserBeamsClosing = false
	self._sweeperTrack = self:_playAnimation("Sweep", Enum.AnimationPriority.Action)
	self:_startSweeperSpin(weaponConfigValue, sweeperLaserBeams)
	self:_playSound("Sweeper")

	for _, v in sweeperLaserBeams do
		self:Delay(math.max(0, sweeperDuration - v.particleLifetime), function()
			if self._sweeperLaserBeams == sweeperLaserBeams then
				v.disableParticles()
			end
		end)
	end

	self:Delay(sweeperDuration - 1, function()
		self:_closeSweeperLaserBeams(sweeperLaserBeams)
		self:_fadeOutSound("Sweeper", 1)
	end)
	self:Delay(sweeperDuration, function()
		if self._sweeperLaserBeams == sweeperLaserBeams then
			self:_stopSweeper()
		end
	end)
end

function Animator:_stopSweeper()
	local sweeperLaserBeams = self._sweeperLaserBeams

	if self._sweeperTrack then
		self._sweeperTrack:Stop()
		self._sweeperTrack = nil
	end

	if not sweeperLaserBeams then
		self:_stopSweeperSpin()
		return
	end

	self:_closeSweeperLaserBeams(sweeperLaserBeams)
	self:_stopSweeperSpin()
	self:_stopSound("Sweeper")
	local maxValue = 0

	for _, sweeperLaserBeam in sweeperLaserBeams do
		maxValue = math.max(maxValue, sweeperLaserBeam.finish())
	end

	task.delay(maxValue, function()
		if self._sweeperLaserBeams ~= sweeperLaserBeams then
			return
		end

		for _, sweeperLaserBeam in sweeperLaserBeams do
			self.Maid:Unmark(sweeperLaserBeam)
			sweeperLaserBeam.destroy()
		end

		self._sweeperLaserBeams = nil
		self._sweeperLaserBeamsClosing = false
	end)
end

function Animator:_playPulse()
	self:_playAnimation("Attack", Enum.AnimationPriority.Action)
	self:_playSound("Pulse")

	local weaponConfigValue = self:_getWeaponConfigValue("CrystalVFX", true)
	local heightOffset = self.Model.PrimaryPart:FindFirstChild("HeightOffset")
	local range = self:GetRange()

	Effects.emitPulse({
		range = range,
		pulseSpeed = self.Stats.Attributes.PulseSpeed * (math.max(self:GetBuffCount("Cooldown"), -90) / 100 + 1),
		impactSize = 5,
		crystalAttachment = weaponConfigValue,
		heightAttachment = heightOffset,
		parent = workspace.Trash,
		maid = self.Maid
	})
end

function Animator:_playSound(p: string)
	local sound = self._sounds[p]

	if not sound then
		return
	end

	local number = Random.new():NextNumber(0.85, 1.15)
	sound:SetAttribute("PlaybackSpeed", number)
	sound.PlaybackSpeed = number * GameState.TimeScale
	sound.Volume = 1
	sound.TimePosition = 0
	sound:Play()
end

function Animator:_fadeOutSound(p: string, duration: number)
	local sound = self._sounds[p]

	if not sound then
		return
	end

	TweenService:Create(sound, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		Volume = 0
	}):Play()
end

function Animator:_stopSound(p: string)
	local sound = self._sounds[p]

	if sound then
		sound:Stop()
	end
end

function Animator:_initSounds()
	local primaryPart = self.Model.PrimaryPart
	local name = self.Model.Name

	self._sounds = {}

	for k, sound in Sounds do
		local id = sound[name] or sound.Default

		if not id then
			continue
		end

		local v = EasySound.Create({
			id = id,
			parent = primaryPart,
			name = k,
			volume = 1,
			looped = k == "Idle" or k == "Sweeper",
			soundGroupName = "Towers",
			timeScaled = true
		})

		if v then
			self._sounds[k] = v
		end
	end

	self.Maid:Mark(function()
		for _, sound in self._sounds do
			EasySound.Destroy(sound)
		end
	end)
end

function Animator:_playAnimation(p: string, priority)
	local v = self:Animate(p)

	if v and priority then
		v.Priority = priority
	end

	return v
end

function Animator:_getWeaponConfigValue(childName: string, flag: boolean?)
	local weaponConfig = getWeaponConfig(self.Model) -- inferred equivalent call

	if not weaponConfig then
		return nil
	end

	local child = weaponConfig:FindFirstChild(childName, flag == true)

	return child and child.Value
end

return Animator