local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

local SharedControllerFunctions = require(ReplicatedStorage.Client.Modules.SharedControllerFunctions)

local Animator = {}
Animator.__index = Animator

local function lerp(p, p2, p3) -- 2 equivalent calls inferred from this helper
	return (1 - p3) * p + p3 * p2
end

function Animator:_refreshLoopSound(flag: boolean?)
	if self._loopPlayer then
		EasySound.Destroy(self._loopPlayer)
		self._loopPlayer = nil
	end

	local handle = self.Model.Weapon.Gun:FindFirstChild("Handle")

	if not handle then
		return
	end

	local v = { `Fire{self:GetLevel()}`, "FireMax", "Fire" }
	local v2 = nil

	for _, childName in ipairs(v) do
		local sound = handle:FindFirstChild(childName)

		if sound and sound:IsA("Sound") then
			v2 = sound
			break
		end
	end

	if not v2 then
		return
	end

	local v3 = string.match(v2.SoundId or "", "%d+")
	local id = v3 and tonumber(v3) or v2.SoundId
	self._loopPlayer = EasySound.Create({
		id = id,
		parent = handle,
		looped = true,
		volume = flag and (self.currentSFXVolume or 0.5) or 0,
		audioGroup = "Towers"
	})

	self._loopPlayer:Play()
end

function Animator:FireSound(p)
	if p then
		self.goalSFXVolume = 0
		return
	end

	if not self._loopPlayer then
		self:_refreshLoopSound(true)
	end

	self.currentSFXVolume = 0.5
	self.goalSFXVolume = 0.5
end

function Animator:Fire(instance)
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
	SharedControllerFunctions.AimArmsAt(self, position)
	SharedControllerFunctions.AimHeadAt(self, v)

	self:FireSound(false)

	self:SetStanceAnimation(self:GetLevel() >= 3 and 3 or 0, "Fire")
	self:Delay(0.05)
end

function Animator:EmitBeam()
	local beamStart = self._beamStart

	if not beamStart then
		return
	end

	for _, emitter in pairs(beamStart:GetChildren()) do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		local emitCount = emitter:GetAttribute("EmitCount") or 1
		local canAdjust = emitter:GetAttribute("CanAdjust")

		if not emitCount then
			continue
		end

		if canAdjust then
			local max = emitter.Speed.Max
			local v = self.regionLength / max
			emitter.Lifetime = NumberRange.new(v, v)

			local v2 = math.deg((math.atan2(self.Stats.Attributes.Width / 2, self.regionLength)))
			emitter.SpreadAngle = Vector2.new(v2, v2)
		end

		emitter:Emit(emitCount)
	end
end

function Animator:UpdateLoopSoundVolume(p: number)
	self.currentSFXVolume = lerp(self.currentSFXVolume, self.goalSFXVolume, p * 10 * GameState.TimeScale) -- inferred equivalent call

	if self._loopPlayer then
		self._loopPlayer.Volume = self.currentSFXVolume
	end
end

function Animator:SetStanceAnimation(p, currentStance, p2)
	local timePosition = 0
	local currentAnimation

	if p and currentStance and currentStance ~= "" then
		currentAnimation = self.animationStances[p][currentStance]

		if currentAnimation then
			if self.currentAnimation == currentAnimation then
				return
			end

			currentAnimation:Play()

			if p2 then
				if currentAnimation.Looped then
					p2 = math.clamp(p2 - 0.1, 0, 1e999)
				end

				currentAnimation:AdjustSpeed(p2)
			end
		end
	end

	for _, animationStance in pairs(self.animationStances) do
		for k, v in pairs(animationStance) do
			if v.IsPlaying and k == currentStance then
				local v2 = v.TimePosition / v.Length

				timePosition = currentAnimation.Length * v2
			end

			if currentAnimation == "" or v ~= currentAnimation then
				v:Stop()
			end
		end
	end

	if currentAnimation then
		currentAnimation.TimePosition = timePosition
		self.currentAnimation = currentAnimation
	end

	self.currentStance = currentStance
end

function Animator:Initialize()
	local animationController = self.Model:WaitForChild("AnimationController")
	local handle = self.Model.Weapon:WaitForChild("Gun"):WaitForChild("Handle")

	self.firing = false
	self.reloading = false
	self.regionLength = 0
	self._beamStart = handle:WaitForChild("Start")

	self.currentSFXVolume = 0
	self.goalSFXVolume = 0

	SharedControllerFunctions.RegisterJoints(self, {
		self.Model.Torso["Left Shoulder"],
		self.Model.Torso["Right Shoulder"]
	})

	self.currentStance = ""
	self.currentAnimation = nil
	self.animationStances = {}

	for _, child in pairs(self.Model.Animations:WaitForChild("Fire"):GetChildren()) do
		local name = tonumber(child.Name)
		self.animationStances[name] = {}

		for _, animation in pairs(child:GetChildren()) do
			self.animationStances[name][animation.Name] = animationController:LoadAnimation(animation)
		end
	end

	self.Maid:Mark(function()
		if self._loopPlayer then
			EasySound.Destroy(self._loopPlayer)
			self._loopPlayer = nil
		end
	end)
	self.Maid:Mark(RunService.RenderStepped:Connect(function(dt: number)
		self:UpdateLoopSoundVolume(dt)

		if self.firing then
			self:EmitBeam()
		end
	end))

	function self.OnStepFunction(p: number)
		if not self.firing then
			self.regionLength = 0

			return
		end

		local range = self:GetRange()
		local hitboxSpeed = self.Stats.Attributes.HitboxSpeed
		self.regionLength = lerp(self.regionLength, range, p * hitboxSpeed * GameState.TimeScale) -- inferred equivalent call
	end

	self.Executables = {
		Reload = function(p)
			self.reloading = true
			local handle2 = self.Model.Weapon.Gun:FindFirstChild("Handle")
			self:SetStanceAnimation(self:GetLevel() >= 3 and 3 or 0, "Reload")

			handle2.Reload:Play()

			self:Delay(p)
			self.reloading = false
		end
	}

	self:Thread(function()
		local target = self:FindTarget()

		if self.reloading or not target then
			self.firing = false
			self:FireSound(true)

			if not self.reloading then
				self:SetStanceAnimation(nil, "")
			end
		else
			self.firing = true
			self:Fire(target)
		end
	end)

	if self.OnUpgrade then
		self.OnUpgrade:Connect(function()
			self:_refreshLoopSound(self.firing)
		end)
	end
end

return Animator