local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)
local TimeField = require(ReplicatedStorage.Shared.Modules.TimeField)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local SharedControllerFunctions = require(ReplicatedStorage.Client.Modules.SharedControllerFunctions)

local Animator = {}
Animator.__index = Animator

local v = { "Golden", "Golden Plushie", "Punk", "Road Rage", "Gardener", "Chocolatier", "Ox" }

local v2 = { Cursed = 1 }

function Animator:FireSound(flag: boolean, firePlaybackSpeed: number?)
	local weapon = self.Model:FindFirstChild("Weapon")
	local minigun = weapon and weapon:FindFirstChild("Minigun")
	local handle

	if self.FBXModel then
		handle = self.Model.PrimaryPart:FindFirstChild("Handle", true)
	else
		handle = minigun and minigun:FindFirstChild("Handle")
	end

	if not handle then
		return
	end

	local v3 = handle:FindFirstChild("Fire")

	if self.Model.Name == "Holiday" and self:GetLevel() < 3 then
		for _, sound in handle:GetChildren() do
			if sound:IsA("Sound") and sound.Name == "Fire" and sound.TimeLength > 1 then
				v3 = sound
				break
			end
		end
	end

	if flag then
		self.goalSFXVolume = 0
		return
	end

	if not v3 then
		return
	end

	local v4 = v2[self.Model.Name] or 0.5

	if self._firePlayer then
		if self._firePlayer.Volume <= 0.001 then
			local parent = self._firePlayer.Parent
			EasySound.Destroy(self._firePlayer)

			self._firePlayer = nil
			local v5 = string.match(v3.SoundId or "", "%d+")
			local id = v5 and tonumber(v5)

			if id then
				self._firePlayer = EasySound.Play({
					id = id,
					parent = parent or v3.Parent,
					looped = true,
					volume = v4,
					soundGroupName = "Towers"
				})
			end

			self.currentSFXVolume = v4
		end

		self.goalSFXVolume = v4
	else
		local v5 = string.match(v3.SoundId or "", "%d+")
		local id = v5 and tonumber(v5)

		if id then
			self._firePlayer = EasySound.Play({
				id = id,
				parent = v3.Parent,
				looped = true,
				volume = v4,
				soundGroupName = "Towers"
			})

			self.currentSFXVolume = v4
			self.goalSFXVolume = v4
		end
	end

	if self._firePlayer and firePlaybackSpeed then
		self._firePlaybackSpeed = firePlaybackSpeed
	end
end

function Animator:_updateAudioPlaybackSpeeds()
	local playbackSpeed = GameState.TimeScale * TimeField.scaleFor(self.Model)

	if self._firePlayer and self._firePlaybackSpeed then
		self._firePlayer.PlaybackSpeed = self._firePlaybackSpeed * GameState.TimeScale
	end

	if self._spinPlayer then
		self._spinPlayer.PlaybackSpeed = playbackSpeed
	end

	if self._startPlayer then
		self._startPlayer.PlaybackSpeed = playbackSpeed
	end

	if self._slowPlayer then
		self._slowPlayer.PlaybackSpeed = playbackSpeed
	end

	local head = not self.FBXModel and self.Model:FindFirstChild("Head")

	if head then
		local spin = head:FindFirstChild("Spin")
		local start = head:FindFirstChild("Start")
		local slow = head:FindFirstChild("Slow")

		if spin and spin:IsA("Sound") then
			spin.PlaybackSpeed = playbackSpeed
		end

		if start and start:IsA("Sound") then
			start.PlaybackSpeed = playbackSpeed
		end

		if slow and slow:IsA("Sound") then
			slow.PlaybackSpeed = playbackSpeed
		end
	end
end

function Animator:Fire(instance)
	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return
	end

	local weapon = self.Model:FindFirstChild("Weapon")
	local minigun

	if not (self.FBXModel or not weapon) then
		minigun = weapon:WaitForChild("Minigun")
	end

	local handle = minigun and minigun.Handle or (self.BoneVFX or self.Model.PrimaryPart):FindFirstChild("Handle", true)

	if not handle then
		warn("No handle found for minigunner", self.Model.Name)
		return
	end

	local vfxStart = nil
	local v3 = nil

	local v4 = self.maxAnimsFound and self:GetLevel() >= 4 and 4 or 1
	local v5 = 0.1 / self.State.Cooldown
	self:SetStanceAnimation(v4, "Fire", v5)

	self:FireSound(false, v5)

	if table.find(v, self.Model.Name) and not (self.Upgrade < 4 and table.find(v, self.Model.Name)) then
		if self.Upgrade >= 4 then
			if self.right then
				v3 = handle:FindFirstChild("Barrel1")
				vfxStart = handle:WaitForChild("Start1")
			else
				v3 = handle:FindFirstChild("Barrel2")
				vfxStart = handle:WaitForChild("Start2")
			end

			self.right = not self.right
		end
	else
		vfxStart = handle:WaitForChild("Start")
		v3 = handle:FindFirstChild("Barrel")
	end

	if self.FBXModel then
		vfxStart = handle:FindFirstChild(`Start{self:GetLevel()}`, true) or handle:FindFirstChild("Start")
	end

	if self.FBXModel then
		EmitterManager.manualEmit(vfxStart)
		self._vfxStart = vfxStart
	else
		for _, emitter in pairs(vfxStart:GetChildren()) do
			if not emitter:IsA("ParticleEmitter") then
				continue
			end

			local emitCount = emitter:GetAttribute("EmitCount")

			if emitCount then
				emitter:Emit(emitCount)
			end
		end
	end

	if minigun and v3 then
		local barrelJoint = self.barrelJoints[minigun]

		local v6 = barrelJoint and barrelJoint[v3]

		if v6 then
			v6.spring.v += 20
		end
	end

	local torso = instance:FindFirstChild("Torso")
	local head = instance:FindFirstChild("Head")
	local position = torso and torso.Position or primaryPart.Position
	local v6

	if head then
		v6 = head.Position or position
	else
		v6 = position
	end

	self:Face(position)
	SharedControllerFunctions.AimArmsAt(self, position)
	SharedControllerFunctions.AimHeadAt(self, v6)

	self:Bullet({
		Start = vfxStart.WorldPosition,
		End = position,
		Spread = 50,
		Speed = 140,
		Bullet = "Normal"
	})
end

function Animator:SetStanceAnimation(p, currentStance, p2)
	local currentAnimation = self.animationStances[p][currentStance]
	local timePosition = 0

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

	for _, animationStance in pairs(self.animationStances) do
		for k, v3 in pairs(animationStance) do
			if v3.IsPlaying and k == currentStance and currentAnimation then
				local v4 = v3.TimePosition / v3.Length
				timePosition = currentAnimation.Length * v4 * GameState.TimeScale
			end

			if v3 ~= currentAnimation then
				v3:Stop()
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
	if self.Model.Name == "Nutcracker" then
		self.Model.HumanoidRootPart:WaitForChild("Song"):Play()
	end

	local animationController = self.Model:WaitForChild("AnimationController")
	local v3 = tick()
	local v4 = tick()

	self._startPlayer = nil
	self._spinPlayer = nil
	self._slowPlayer = nil
	self._firePlayer = nil
	self._firePlaybackSpeed = nil
	self.barrelJoints = {}
	self.recoilSprings = {}

	self.currentSFXVolume = 0
	self.goalSFXVolume = 0
	self.right = true
	self.recoilSpring = SpringClass.new(0, 0.5, 30)

	self.Maid:Mark(function()
		for _, v5 in ipairs({ "_spinPlayer", "_slowPlayer", "_startPlayer", "_firePlayer" }) do
			local v6 = self[v5]

			if not v6 then
				continue
			end

			v6:Stop()
			EasySound.Destroy(v6)
			self[v5] = nil
		end
	end)
	local maxVelocity = 0
	local v5 = 0
	local flag = true
	local endedConnection = nil

	for _, model in pairs(self.Model:GetDescendants()) do
		if not (model:IsA("Model") and model.Name == "Minigun") then
			continue
		end

		local handle = model:WaitForChild("Handle")
		local v6 = {}

		for i, motor6D in pairs(handle:GetChildren()) do
			if not (motor6D:IsA("Motor6D") and motor6D.Name:match("Barrel")) then
				continue
			end

			local spring = self.recoilSprings[i]

			if not spring then
				self.recoilSprings[i] = SpringClass.new(0, 0.5, 20)
				spring = self.recoilSprings[i]
			end

			v6[motor6D] = { spring = spring, originalC0 = motor6D.C0 }
		end

		self.barrelJoints[model] = v6
	end

	if not self.FBXModel then
		local guns = { self.Model.Torso["Right Shoulder"], self.Model.Torso["Left Shoulder"] }

		if self.Model.Name == "Plushie" then
			table.insert(guns, self.Model:WaitForChild("HumanoidRootPart"):WaitForChild("Gun"))
		end

		SharedControllerFunctions.RegisterJoints(self, guns)
	end

	self.maxAnimsFound = self.Model.Animations:WaitForChild("Fire"):FindFirstChild("4") and true or false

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

	self.Maid:Mark(RunService.Heartbeat:Connect(function(dt)
		self:_updateAudioPlaybackSpeeds()

		local weapon = self.Model:FindFirstChild("Weapon")
		local minigun = weapon and weapon:FindFirstChild("Minigun")

		if not (minigun and minigun:FindFirstChild("Handle") or (self.BoneVFX or self.Model.PrimaryPart):FindFirstChild(
			"Handle",
			true
		)) then
			warn("No handle found for minigunner", self.Model.Name)
			return
		end

		maxVelocity = math.lerp(maxVelocity, v5, dt * GameState.TimeScale)

		if self._firePlayer then
			self.currentSFXVolume = math.lerp(self.currentSFXVolume, self.goalSFXVolume, dt * 10)
			self._firePlayer.Volume = self.currentSFXVolume

			if self.goalSFXVolume == 0 and self.currentSFXVolume <= 0.001 then
				self._firePlayer:Stop()
				EasySound.Destroy(self._firePlayer)
				self._firePlayer = nil
			end
		end

		for _, recoilSpring in pairs(self.recoilSprings) do
			recoilSpring.t = 0
		end

		if minigun then
			local handle = minigun:FindFirstChild("Handle")
			local barrelJoint = self.barrelJoints[minigun]

			if barrelJoint and handle then
				for k, v6 in pairs(barrelJoint) do
					k.C0 = v6.originalC0 * CFrame.new(
						0,
						0,
						v6.spring.p * 0.45 / math.clamp(GameState.TimeScale, 1, 1e999)
					)

					k.MaxVelocity = maxVelocity
					local part1 = k.Part1

					if not part1 then
						continue
					end

					local spin = part1:FindFirstChild("Spin")

					if spin then
						spin.Enabled = not flag
					end
				end
			end
		end
	end))

	self:Thread(function()
		local target = self:FindTarget()
		local v6 = self.maxAnimsFound and self:GetLevel() >= 4 and 4 or 1
		local now = tick()

		local humanoidRootPart = self.Model:FindFirstChild("HumanoidRootPart") or self.Model.PrimaryPart
		local v7

		if self.FBXModel then
			v7 = self.Model.PrimaryPart
		else
			v7 = self.Model:FindFirstChild("Head")
		end

		if (now - v3) * GameState.TimeScale >= self.State.Cooldown then
			if target then
				if target.PrimaryPart then
					if flag then
						flag = false
						v4 = now

						if humanoidRootPart and humanoidRootPart:FindFirstChild("Song") then
							TweenService:Create(
								self.Model.Torso.Key0,
								TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
								{ MaxVelocity = 0.8 }
							):Play()

							TweenService:Create(self.Model.HumanoidRootPart.Song, TweenInfo.new(1), {
								Volume = 1.5,
								PlaybackSpeed = 1
							}):Play()
						end

						if v7 then
							v7.Start:Play()

							endedConnection = v7.Start.Ended:Connect(function()
								v7.Spin:Play()
							end)
						end

						self:SetStanceAnimation(v6, "Intro", 1.5 / self.Stats.Attributes.RevTime * GameState.TimeScale)

						v5 = 0.35
					end

					local start = v7:FindFirstChild("Start")

					if start and start:IsA("Sound") then
						local v8 = string.match(start.SoundId or "", "%d+")
						local id = v8 and tonumber(v8)

						if id then
							if self._startPlayer then
								self._startPlayer:Stop()
								EasySound.Destroy(self._startPlayer)
								self._startPlayer = nil
							end

							self._startPlayer = EasySound.Play({
								id = id,
								parent = start.Parent,
								volume = start.Volume,
								soundGroupName = "Towers",
								destroyOnEnd = true
							})
						end
					end

					self:SetStanceAnimation(v6, "Intro", 1.5 / self.Stats.Attributes.RevTime * GameState.TimeScale)

					if endedConnection then
						endedConnection:Disconnect()
					end

					if self._startPlayer then
						endedConnection = self._startPlayer.Ended:Connect(function()
							if self._spinPlayer then
								return
							end

							local spin = v7:FindFirstChild("Spin")

							if spin and spin:IsA("Sound") then
								local v8 = string.match(spin.SoundId or "", "%d+")
								local id = v8 and tonumber(v8)

								if id then
									self._spinPlayer = EasySound.Play({
										id = id,
										parent = spin.Parent,
										looped = true,
										volume = spin.Volume,
										soundGroupName = "Towers"
									})
								end
							end
						end)
					end

					if flag or not ((now - v4) * GameState.TimeScale >= self.Stats.Attributes.RevTime) then
						self:Face(target.PrimaryPart.Position)
						self:Delay(self.State.Cooldown)
					else
						self:Fire(target)
					end

					v3 = now
				end
			else
				self:FireSound(true)

				if not flag and (now - v3) * GameState.TimeScale < self.Stats.Attributes.SlowTime then
					self:SetStanceAnimation(v6, "Holster")
				elseif not flag and (tick() - v3) * GameState.TimeScale >= self.Stats.Attributes.SlowTime then
					flag = true
					self:SetStanceAnimation(v6, "Outro", 1 * GameState.TimeScale)

					if humanoidRootPart and humanoidRootPart:FindFirstChild("Song") then
						TweenService:Create(
							self.Model.Torso.Key0,
							TweenInfo.new(
								self.Stats.Attributes.SlowTime * 2,
								Enum.EasingStyle.Exponential,
								Enum.EasingDirection.Out
							),
							{ MaxVelocity = 0 }
						):Play()
						TweenService:Create(humanoidRootPart.Song, TweenInfo.new(self.Stats.Attributes.SlowTime), {
							Volume = 0,
							PlaybackSpeed = 0.5
						}):Play()
					end

					if self._spinPlayer then
						self._spinPlayer:Stop()
						EasySound.Destroy(self._spinPlayer)
						self._spinPlayer = nil
					end

					if self._startPlayer then
						self._startPlayer:Stop()
						EasySound.Destroy(self._startPlayer)
						self._startPlayer = nil
					end

					local slow = v7:FindFirstChild("Slow")

					if slow and slow:IsA("Sound") then
						local v8 = string.match(slow.SoundId or "", "%d+")
						local id = v8 and tonumber(v8)

						if id then
							if self._slowPlayer then
								self._slowPlayer:Stop()
								EasySound.Destroy(self._slowPlayer)
								self._slowPlayer = nil
							end

							self._slowPlayer = EasySound.Play({
								id = id,
								parent = slow.Parent,
								volume = slow.Volume,
								soundGroupName = "Towers",
								destroyOnEnd = true
							})
						end
					end

					v5 = 0

					if endedConnection then
						endedConnection:Disconnect()
					end
				end
			end
		end
	end)
end

return Animator