local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)
local TimeField = require(ReplicatedStorage.Shared.Modules.TimeField)

local SharedControllerFunctions = require(ReplicatedStorage.Client.Modules.SharedControllerFunctions)

local Sounds = require(script.Parent.Sounds)

local Animator = {}
Animator.__index = Animator

function Animator:_getAnimKey(list)
	local level = self:GetLevel()

	local v = self.Path == 1 and "a" or self.Path == 2 and "b" or ""

	local animKey = list[1]

	for _, item in ipairs(list) do
		local v2 = tonumber(item:match("^(%d+)"))
		local v3 = item:match("^%d+(.*)$") or ""

		if v2 and v2 <= level and (v3 == "" or v3 == v) then
			animKey = item
		end
	end

	return animKey
end

function Animator:_setFireStance(p, currentStance, p2)
	local fireStance = self._fireStances[p]

	if not fireStance then
		return
	end

	local currentFireTrack = fireStance[currentStance]

	if not (currentFireTrack and self._currentFireTrack ~= currentFireTrack) then
		return
	end

	local timePosition = 0
	currentFireTrack:Play()

	if p2 then
		if currentFireTrack.Looped then
			p2 = math.clamp(p2 - 0.1, 0, 1e999)
		end

		currentFireTrack:AdjustSpeed(p2)
	end

	for _, fireStance2 in pairs(self._fireStances) do
		for k, v in pairs(fireStance2) do
			if v.IsPlaying and k == currentStance and currentFireTrack then
				local v2 = v.TimePosition / v.Length
				timePosition = currentFireTrack.Length * v2 * GameState.TimeScale
			end

			if v ~= currentFireTrack then
				v:Stop()
			end
		end
	end

	if currentFireTrack then
		currentFireTrack.TimePosition = timePosition
	end

	self._currentFireTrack = currentFireTrack
	self._currentStance = currentStance
end

function Animator:_stopAllFireStances()
	for _, fireStance in pairs(self._fireStances) do
		for _, v in pairs(fireStance) do
			if v.IsPlaying then
				v:Stop()
			end
		end
	end

	self._currentFireTrack = nil
end

function Animator:_getWeaponConfig()
	if self._weaponConfig then
		return self._weaponConfig
	end

	local weapon = self.Model:FindFirstChild("Weapon")

	if weapon then
		self._weaponConfig = weapon:FindFirstChild("Configuration")
	end

	return self._weaponConfig
end

function Animator:_getSoundParent()
	local weapon = self.Model:FindFirstChild("Weapon")

	return weapon and weapon:FindFirstChild("Handle") or self.Model.PrimaryPart
end

function Animator:_getStartAttachment()
	local weaponConfig = self:_getWeaponConfig()

	if not weaponConfig then
		return nil
	end

	local starts = weaponConfig.Attachments.Starts
	local level = self:GetLevel()

	local v = self.Path == 1 and "a" or self.Path == 2 and "b" or ""

	local v2 = starts:FindFirstChild("Start")

	for i = 0, level do
		local child = starts:FindFirstChild("Start" .. i .. v)
		local child2 = starts:FindFirstChild("Start" .. i)

		if v == "" or not child then
			if child2 then
				v2 = child2
			end
		else
			v2 = child
		end
	end

	local v3

	if v2 then
		v3 = v2.Value or nil
	end

	return v3, v2
end

function Animator:_getBulletType(instance)
	local bullets = ReplicatedStorage.Assets.Effects.Misc.Bullets
	local customBullet = instance and instance:GetAttribute("CustomBullet")

	if typeof(customBullet) == "string" and customBullet ~= "" and bullets:FindFirstChild(customBullet) then
		return customBullet, true
	end

	local v = self.Path == 1 and "Juggernaut_A" or self.Path == 2 and "Juggernaut_B" or "Juggernaut"

	if bullets:FindFirstChild(v) then
		return v, true
	end

	return "Normal", false
end

function Animator:_getSounds()
	return Sounds[self.Model.Name] or Sounds.Default
end

function Animator:_getFireSoundId()
	local sounds = self:_getSounds()
	local level = self:GetLevel()

	if self.Path == 1 and level >= 4 then
		if level >= 6 then
			return sounds.M240[3]
		end

		return if level >= 4 then sounds.M240[2] else sounds.M240[1]
	end

	if self.Path == 2 and level >= 7 then
		return sounds.Minigun[5]
	end

	if self.Path == 2 and level >= 6 then
		return sounds.Minigun[4]
	end

	if self.Path == 2 and level >= 4 then
		return sounds.Minigun[3]
	end

	return if level >= 3 then sounds.Minigun[2] else sounds.Minigun[1]
end

function Animator:_playFireShot()
	local firePool = self._firePool

	if not firePool then
		return
	end

	firePool:play({
		playbackSpeed = math.random(95, 105) / 100 * GameState.TimeScale
	})
end

function Animator:_startSpinLoop()
	if self._spinPlayer or self.Path == 1 and self:GetLevel() >= 4 then
		return
	end

	local sounds = self:_getSounds()
	local soundParent = self:_getSoundParent()

	self._spinIntroPlayer = EasySound.Play({
		id = sounds.SpinIntro,
		parent = soundParent,
		looped = false,
		volume = 0.2,
		audioGroup = "Towers"
	})

	self:Delay(self._spinIntroPlayer and self._spinIntroPlayer.TimeLength or 0, function()
		if self._spinIntroPlayer then
			EasySound.Destroy(self._spinIntroPlayer)
			self._spinIntroPlayer = nil
		end

		if self._spinStopping then
			return
		end

		self._spinPlayer = EasySound.Play({
			id = sounds.SpinLoop,
			parent = soundParent,
			looped = true,
			volume = 0.2,
			audioGroup = "Towers"
		})
	end)
end

function Animator:_stopSpinLoop()
	if self.Path == 1 and self:GetLevel() >= 4 then
		return
	end

	self._spinStopping = true

	if self._spinIntroPlayer then
		self._spinIntroPlayer:Stop()
		EasySound.Destroy(self._spinIntroPlayer)
		self._spinIntroPlayer = nil
	end

	if self._spinPlayer then
		self._spinPlayer:Stop()
		EasySound.Destroy(self._spinPlayer)
		self._spinPlayer = nil
	end

	local sounds = self:_getSounds()
	local soundParent = self:_getSoundParent()

	if self._spinOutroPlayer then
		local spinOutroPlayer = self._spinOutroPlayer
		self._spinOutroPlayer = nil
		spinOutroPlayer:Stop()
		EasySound.Destroy(spinOutroPlayer)
	end

	local spinOutroPlayer = EasySound.Play({
		id = sounds.SpinOutro,
		parent = soundParent,
		looped = false,
		volume = 0.2,
		audioGroup = "Towers",
		destroyOnEnd = true
	})

	self._spinOutroPlayer = spinOutroPlayer
	spinOutroPlayer.Ended:Once(function()
		if self._spinOutroPlayer == spinOutroPlayer then
			self._spinOutroPlayer = nil
		end
	end)

	self._spinStopping = false
end

function Animator:_updateSpinPlaybackSpeeds()
	local playbackSpeed = GameState.TimeScale * TimeField.scaleFor(self.Model)

	if self._spinPlayer then
		self._spinPlayer.PlaybackSpeed = playbackSpeed
	end

	if self._spinIntroPlayer then
		self._spinIntroPlayer.PlaybackSpeed = playbackSpeed
	end

	if self._spinOutroPlayer then
		self._spinOutroPlayer.PlaybackSpeed = playbackSpeed
	end
end

function Animator:Fire(instance)
	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return
	end

	local v = 0.1 / self.State.Cooldown
	self:_setFireStance(self:_getAnimKey(self._fireAnimKeys), "Loop", v)

	self:_playFireShot()

	local torso = instance:FindFirstChild("Torso")
	local head = instance:FindFirstChild("Head")
	local position = torso and torso.Position or primaryPart.Position
	local v2

	if head then
		v2 = head.Position or position
	else
		v2 = position
	end

	self:Face(position)
	SharedControllerFunctions.AimArmsAt(self, position)
	SharedControllerFunctions.AimHeadAt(self, v2)

	local startAttachment, v3 = self:_getStartAttachment()

	if startAttachment then
		EmitterManager.manualEmit(startAttachment)
	end

	local bulletType, noColor = self:_getBulletType(v3)
	self:Bullet({
		Start = startAttachment and startAttachment.WorldPosition or primaryPart.Position,
		End = position,
		Spread = 50,
		Speed = 140,
		Bullet = bulletType,
		NoColor = noColor
	})
end

function Animator:Initialize()
	local animationController = self.Model:WaitForChild("AnimationController")

	local flag = true
	local v = tick()
	local v2 = tick()

	self.currentStance = ""
	self._currentFireTrack = nil
	self._currentStance = ""
	self._adsTrack = nil
	self._fireStances = {}
	self._fireAnimKeys = {}
	self._adsAnimations = {}
	self._adsAnimKeys = {}
	self._spinPlayer = nil
	self._spinIntroPlayer = nil
	self._spinOutroPlayer = nil
	self._spinStopping = false
	self._firePool = nil

	local fireSoundId = self:_getFireSoundId()
	self._firePool = SoundPool.new({
		id = fireSoundId,
		parent = self:_getSoundParent(),
		volume = 1,
		size = 4,
		audioGroup = "Towers",
		timeScaled = true
	})

	self.Maid:Mark(function()
		if self._firePool then
			self._firePool:destroy()
			self._firePool = nil
		end

		if self._spinIntroPlayer then
			self._spinIntroPlayer:Stop()
			EasySound.Destroy(self._spinIntroPlayer)
			self._spinIntroPlayer = nil
		end

		if self._spinPlayer then
			self._spinPlayer:Stop()
			EasySound.Destroy(self._spinPlayer)
			self._spinPlayer = nil
		end

		if self._spinOutroPlayer then
			self._spinOutroPlayer:Stop()
			EasySound.Destroy(self._spinOutroPlayer)
			self._spinOutroPlayer = nil
		end
	end)

	self.OnUpgrade:Connect(function()
		local fireSoundId2 = self:_getFireSoundId()

		if self._firePool then
			self._firePool:destroy()
		end

		self._firePool = SoundPool.new({
			id = fireSoundId2,
			parent = self:_getSoundParent(),
			volume = 1,
			size = 4,
			audioGroup = "Towers",
			timeScaled = true
		})
	end)

	self.Maid:Mark(RunService.Heartbeat:Connect(function()
		self:_updateSpinPlaybackSpeeds()
	end))

	local animations = self.Model:WaitForChild("Animations")

	local fire = animations:FindFirstChild("Fire")

	if fire then
		for _, folder in pairs(fire:GetChildren()) do
			if not folder:IsA("Folder") then
				continue
			end

			local name = folder.Name
			self._fireStances[name] = {}
			table.insert(self._fireAnimKeys, name)

			for _, animation in pairs(folder:GetChildren()) do
				if animation:IsA("Animation") then
					self._fireStances[name][animation.Name] = animationController:LoadAnimation(animation)
				end
			end
		end
	end

	local adsIdle = animations:FindFirstChild("ADSIdle")

	if adsIdle then
		for _, animation in pairs(adsIdle:GetChildren()) do
			if not animation:IsA("Animation") then
				continue
			end

			self._adsAnimations[animation.Name] = animationController:LoadAnimation(animation)
			table.insert(self._adsAnimKeys, animation.Name)
		end
	end

	local function sortKeys(value, value2): boolean
		local v3 = tonumber(value:match("^(%d+)")) or 0
		local v4 = tonumber(value2:match("^(%d+)")) or 0

		if v3 == v4 then
			return value < value2
		end

		return v3 < v4
	end

	table.sort(self._fireAnimKeys, sortKeys)
	table.sort(self._adsAnimKeys, sortKeys)

	local torso = not self.FBXModel and self.Model:FindFirstChild("Torso")

	if torso then
		local v3 = {}
		local rightShoulder = torso:FindFirstChild("Right Shoulder")
		local leftShoulder = torso:FindFirstChild("Left Shoulder")

		if rightShoulder then
			table.insert(v3, rightShoulder)
		end

		if leftShoulder then
			table.insert(v3, leftShoulder)
		end

		if #v3 > 0 then
			SharedControllerFunctions.RegisterJoints(self, v3)
		end
	end

	self:Thread(function()
		local target = self:FindTarget()
		local animKey = self:_getAnimKey(self._fireAnimKeys)
		local now = tick()

		if (now - v) * GameState.TimeScale >= self.State.Cooldown then
			if target and target.PrimaryPart then
				if self._adsTrack then
					self._adsTrack:Stop()
					self._adsTrack = nil
					self._currentStance = ""
				end

				if flag then
					flag = false
					v2 = now
					self:_startSpinLoop()
				end

				if flag or not ((now - v2) * GameState.TimeScale >= (self.Stats.Attributes.RevTime or 1.4)) then
					self:_setFireStance(
						animKey,
						"Intro",
						1.5 / (self.Stats.Attributes.RevTime or 1.4) * GameState.TimeScale
					)

					self:Face(target.PrimaryPart.Position)
					SharedControllerFunctions.AimArmsAt(self, target.PrimaryPart.Position)
					self:Delay(self.State.Cooldown)
				else
					self:Fire(target)
				end

				v = now
			elseif flag or not ((now - v) * GameState.TimeScale < (self.Stats.Attributes.SlowTime or 1)) then
				if not flag and (now - v) * GameState.TimeScale >= (self.Stats.Attributes.SlowTime or 1) then
					flag = true

					if self._adsTrack then
						self._adsTrack:Stop()
						self._adsTrack = nil
					end

					self:_stopSpinLoop()

					self:_setFireStance(animKey, "Outro", 1 * GameState.TimeScale)
				end
			elseif self._currentStance ~= "ADSIdle" then
				self:_stopAllFireStances()
				local animKey2 = self:_getAnimKey(self._adsAnimKeys)
				local adsAnimation = self._adsAnimations[animKey2]

				if adsAnimation then
					adsAnimation:Play()
					adsAnimation.Looped = true
					self._adsTrack = adsAnimation
				end

				self._currentStance = "ADSIdle"
			end
		end
	end)
end

return Animator