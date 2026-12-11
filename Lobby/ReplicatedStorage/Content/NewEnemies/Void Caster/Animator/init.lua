local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local VignetteStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.VignetteStore)
local VoidCasterEffects = require(script:WaitForChild("VoidCasterEffects"))
local VoidCasterSounds = require(script:WaitForChild("VoidCasterSounds"))

local Animator = {}
Animator.__index = Animator

function Animator:_showImmunityShield()
	EmitterManager.toggle(self.Model.Shield, true, "ParticleEmitter")
end

function Animator:_hideImmunityShield()
	self:_playSound("ShieldBreak")
	EmitterManager.toggle(self.Model.Shield, false, "ParticleEmitter")
end

function Animator:_applyRageVisuals()
	local rage = self.Model:FindFirstChild("Rage")

	if rage then
		for _, part in rage:GetDescendants() do
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end
	end
end

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	self.sounds = {}

	local soundEmitter = VoidCasterSounds.SoundEmitter

	for k, sound in VoidCasterSounds.Sounds do
		local sound2 = Instance.new("Sound")
		sound2.Name = k
		sound2.SoundId = "rbxassetid://" .. sound.id
		sound2.RollOffMaxDistance = soundEmitter.RollOffMaxDistance
		sound2.RollOffMinDistance = soundEmitter.RollOffMinDistance
		sound2.RollOffMode = soundEmitter.RollOffMode
		sound2.Parent = self.Model.PrimaryPart
		sound2.Looped = sound.looped or false
		sound2.Volume = sound.volume or soundEmitter.Volume or 0.5

		self.sounds[k] = sound2
	end

	function self:_playSound(p: string, flag: boolean)
		if flag then
			local clone = self.sounds[p]:Clone()
			clone.Parent = self.Model.PrimaryPart
			clone:Play()
			TimescaleUtilities.Delay(clone.TimeLength + 1, function()
				clone:Destroy()
			end)
		end

		local sound = self.sounds[p]

		if sound then
			sound:Play()
		end

		return sound
	end

	function self._stopSound(p, p2: string)
		local sound = p.sounds[p2]

		if sound then
			sound:Stop()
		end
	end

	function self._fadeInSound(p, p2: string, duration: number)
		local sound = p.sounds[p2]

		if sound then
			sound.Volume = 0
			sound:Play()
			TweenService:Create(sound, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Volume = soundEmitter.Volume or 0.5
			}):Play()
		end
	end

	function self._fadeOutSound(p, p2: string, duration: number)
		local sound = p.sounds[p2]

		if sound then
			TweenService:Create(sound, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Volume = 0
			}):Play()

			TimescaleUtilities.Delay(duration, function()
				sound:Stop()
			end)
		end
	end

	function self._animateVignette(_, data)
		VignetteStore.setAnimationData({
			transparency = data.transparency,
			tweenInfo = data.tweenInfo,
			color = data.color
		})
	end

	function Animator._shakeCamera(_, data)
		return Shaker:Shake(
			{ data.mag, data.rough, data.fadeIn, data.posInfluence, data.rotInfluence },
			data.cancelTime,
			data.fadeOut
		)
	end

	self._stateManager = StateManager.new()
	self._revivingMaid = Maid.new()
	self.Maid:Mark(self._revivingMaid)
	self._animations = {}

	for _, child in animations:GetChildren() do
		self._animations[child.Name] = Animation.new({
			Track = child,
			Target = animationController,
			Preload = true,
			IgnorePriority = true,
			Entity = { TimeScaled = true }
		})
	end

	local configuration = self.Model:FindFirstChild("Configuration")
	local summonVFX = configuration and configuration:FindFirstChild("SummonVFX")
	self._summonVFXAttachment = summonVFX and summonVFX.Value

	local VoidCasterAnimationStates = require(script:WaitForChild("VoidCasterAnimationStates"))
	self._stateManager:addStates(VoidCasterAnimationStates)

	self.Executables = {
		StateChanged = function(p: string, ...)
			self._stateManager:changeState(p, self, ...)
		end,
		VoidImmunity = function(flag: boolean)
			if flag then
				self:_showImmunityShield()
			else
				self:_hideImmunityShield()
			end
		end,
		SummonPortals = function(items, p: number)
			for _, item in items do
				VoidCasterEffects.summonPortal(self, item, p)
			end
		end
	}

	self._animations.Float:Play()

	self._stateManager:changeState("Walking", self)

	if self.Model:GetAttribute("Raged") then
		self:_applyRageVisuals()
	end

	self.Replicator:GetStateChangedSignal("VoidImmunity"):Connect(function(p)
		if p then
			self:_showImmunityShield()
		else
			self:_hideImmunityShield()
		end
	end)

	if self.Replicator:Get("VoidImmunity") then
		self:_showImmunityShield()
	end
end

return Animator