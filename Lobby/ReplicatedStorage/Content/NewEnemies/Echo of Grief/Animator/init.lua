local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Client = ReplicatedStorage.Client
local Modules = Client.Modules
local modules = ReplicatedStorage.Shared.Modules
local Stores = Client.Interfaces.Stores
local Packages = ReplicatedStorage.Packages

local Animation = require(modules.Animation)
local EOGEffects = require(script.EOGEffects)
local EasySound = require(modules.EasySound)
local GameState = require(modules.GameState)
local Maid = require(modules.Maid)
local Shaker = require(Modules.Shaker)
local Sift = require(Packages.Sift)
local Sounds = require(script.Sounds)
local StateManager = require(Modules.StateManager)
local TweenService = require(Modules.TweenService)

require(Stores.Game.AreaIndicatorStore)
require(modules.Enum)
require(modules.EmitterManager)
require(modules.TimescaleUtilities)

local Animator = {}
Animator.__index = Animator

function Animator:_onEnragedSpinEnter(p)
	warn("[Echo of Grief]: Entering Enraged Spin state", p)
end

function Animator:_onEnragedSpinWindup(position: Vector3)
	warn("[Echo of Grief]: Enraged Spin AOE windup", position)

	local enragedSpin = self.Stats.AttackInfo.EnragedSpin
	local radius = enragedSpin.Radius
	local cframe = CFrame.new(position)

	self:CreateAreaIndicator({
		angle = 360,
		radius = radius,
		openTime = enragedSpin.Windup,
		cframe = cframe,
		color3 = Color3.fromRGB(255, 255, 255)
	})
end

function Animator:_onEnragedSpinAttack(position: Vector3)
	warn("[Echo of Grief]: Enraged Spin AOE attack", position)

	local cframe = CFrame.new(position)

	local v = EOGEffects.emitEnragedSpin(cframe)
	self.Maid:Mark(v.cleanup)

	self._animations.EnragedSpin:Play()

	self:Wait(0.5)

	self:playSound("EnragedSpin")

	v.emit()
end

function Animator:_onClawMarksEnter(vector3: Vector3)
	warn("[Echo of Grief]: Entering Claw Marks state")
	self:Face(vector3, TweenInfo.new(0.5))
	self._animations.ClawMarks:Play()
end

function Animator:_onClawMarksAOE(p: number, items, p2: number)
	if self._clawMarksMaid then
		self._clawMarksMaid:Sweep()
	end

	local clawMarksMaid = Maid.new()
	self._clawMarksMaid = clawMarksMaid
	self.Maid:Mark(clawMarksMaid)

	self:playSound("ClawMarks")

	for _, item in items do
		local v = EOGEffects.emitClawMark(p, item.startPosition, item.endPosition, p2)
		clawMarksMaid:Mark(v.cleanup)

		self.Maid:Mark(task.spawn(v.emit))
	end
end

function Animator:_onCelestialPairsEnter()
	warn("[Echo of Grief]: Entering Celestial Pairs state")

	self._animations.CelestialPairs:Play()
	self:playSound("CelestialPairs_Attack")
end

function Animator:_onEnemyPortal(p: string, p2: number)
	local scalar = self.Path:GetScalar(p2)
	local cframe = CFrame.new(scalar)

	local v = EOGEffects.emitSolarSpotlight(self._solarSpotlightMap[p], cframe)
	self.Maid:Mark(v.cleanup)
	self.Maid:Mark(task.spawn(function()
		self:Wait(0.2)
		self:playSound("CelestialPairs_PortalVFX")
	end))

	v.emit()
end

function Animator:_onEnemySpawn()
	self:playSound("CelestialPairs_EnemySummon")
end

function Animator:_onDeathEnter()
	warn("[Echo of Grief]: Entering Death state")
	self.WalkTrack:Stop(0)
	self._animations.Death:Play()

	if self._clawMarksMaid then
		self._clawMarksMaid:Sweep()
		self._clawMarksMaid = nil
	end
end

function Animator:playSound(p: string, value: number?)
	local sound = self._sounds[p]

	if not sound then
		return
	end

	local number = Random.new():NextNumber(0.95, 1.05)
	sound:SetAttribute("PlaybackSpeed", number)
	sound.PlaybackSpeed = number * GameState.TimeScale
	sound.Volume = value or 1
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

	self._sounds = {}

	for k, sound in Sounds do
		if not sound then
			continue
		end

		local v = EasySound.Create({
			id = sound,
			parent = primaryPart,
			name = k,
			volume = 1,
			looped = false,
			soundGroupName = "Enemies",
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

function Animator:Initialize()
	self._stateManager = StateManager.new()
	self:_initSounds()

	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	self._animations = {}

	for _, child in animations:GetChildren() do
		if child.Name ~= "Walk" then
			self._animations[child.Name] = Animation.new({
				Track = child,
				Target = animationController,
				Preload = true,
				Entity = self
			})
		end
	end

	task.defer(function()
		self.Maid:Mark(self.WalkTrack:GetMarkerReachedSignal("Stomp"):Connect(function()
			self:playSound("Footsteps", 0.25)
			Shaker:Shake({ 0.1, 12, 0.1, 1 }, 0.2, 1)
		end))
	end)

	local keys = Sift.Dictionary.keys(self.Stats.AttackInfo.CelestialPairs.Spawns)
	self._solarSpotlightMap = { [keys[1]] = 1, [keys[2]] = 2 }

	self._stateManager:addStates({
		{ name = "Walking" },
		{
			name = "EnragedSpin",
			onEnter = function(...)
				self:_onEnragedSpinEnter(...)
			end
		},
		{
			name = "ClawMarks",
			onEnter = function(...)
				self:_onClawMarksEnter(...)
			end
		},
		{
			name = "CelestialPairs",
			onEnter = function(...)
				self:_onCelestialPairsEnter(...)
			end
		},
		{
			name = "Death",
			onEnter = function()
				self:_onDeathEnter()
				return {}
			end
		}
	})

	self.Executables = {
		ChangeState = function(p: string, ...)
			self._stateManager:changeState(p, ...)
		end,
		EnragedSpinWindup = function(...)
			self:_onEnragedSpinWindup(...)
		end,
		EnragedSpinAttack = function(...)
			self:_onEnragedSpinAttack(...)
		end,
		EnemyPortal = function(...)
			self:_onEnemyPortal(...)
		end,
		EnemySpawn = function(...)
			self:_onEnemySpawn(...)
		end,
		ClawMarksAOE = function(...)
			self:_onClawMarksAOE(...)
		end
	}
end

return Animator