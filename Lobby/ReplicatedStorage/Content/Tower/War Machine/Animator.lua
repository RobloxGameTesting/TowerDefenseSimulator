local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Sounds = require(script.Parent.Sounds)
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Projectile = require(ReplicatedStorage.Shared.Modules.Projectile)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local v = {}

local Animator = {}
Animator.__index = Animator

local function getWeaponConfiguration(instance)
	local weapon = instance:FindFirstChild("Weapon")

	if not weapon then
		return nil
	end

	return weapon:FindFirstChild("Configuration") or nil
end

local function resolveAttachment(configuration, childName: string)
	local attachments = configuration:FindFirstChild("Attachments")
	local objectValue = attachments and attachments:FindFirstChild(childName)

	if not (objectValue and objectValue:IsA("ObjectValue")) then
		return nil
	end

	local value = objectValue.Value
	return if value and value:IsA("Attachment") then value else nil
end

local function resolveBone(configuration, childName: string)
	local bones = configuration:FindFirstChild("Bones")
	local objectValue = bones and bones:FindFirstChild(childName)

	if not (objectValue and objectValue:IsA("ObjectValue")) then
		return nil
	end

	local value = objectValue.Value
	return if value and value:IsA("Bone") then value else nil
end

function Animator:_applyVisuals()
	self._cachedMinigunBones = nil
	self._cachedMuzzles = nil
	self._cachedRocketMuzzle = nil
end

function Animator:_getMuzzles()
	if self._cachedMuzzles then
		return self._cachedMuzzles
	end

	local weapon = self.Model:FindFirstChild("Weapon")
	local configuration

	if weapon then
		configuration = weapon:FindFirstChild("Configuration") or nil
	end

	if not configuration then
		self._cachedMuzzles = {}
		return {}
	end

	local attachments = {}

	local attachment = resolveAttachment(configuration, "LeftCannon")

	if attachment then
		table.insert(attachments, attachment)
	end

	local attachment2 = resolveAttachment(configuration, "RightCannon")

	if attachment2 then
		table.insert(attachments, attachment2)
	end

	self._cachedMuzzles = attachments
	return attachments
end

function Animator:_getRocketMuzzle()
	local weapon = self.Model:FindFirstChild("Weapon")
	local weapon2 = weapon and weapon:FindFirstChild("Weapon")
	local configuration = weapon2 and weapon2:FindFirstChild("Configuration")

	if not configuration then
		warn("[War Machine] Cannot find active weapon Configuration (Weapon/Weapon/Configuration)")
		return nil
	end

	self._rocketMuzzleIndex = (self._rocketMuzzleIndex or 0) + 1
	local v2 = resolveAttachment(configuration, "RocketLauncher" .. tostring(self._rocketMuzzleIndex))

	if not v2 then
		self._rocketMuzzleIndex = 1
		v2 = resolveAttachment(configuration, "RocketLauncher1")
	end

	local v3 = v2 or resolveAttachment(configuration, "RocketLauncher")

	if not v3 then
		warn("[War Machine] No RocketLauncher ObjectValue in Weapon/Weapon/Configuration/Attachments")
	end

	return v3
end

function Animator:_getMinigunBones()
	local level = self:GetLevel()

	if self._cachedMinigunBones and self._cachedMinigunBonesLevel == level then
		return self._cachedMinigunBones
	end

	local weapon = self.Model:FindFirstChild("Weapon")
	local configuration

	if weapon then
		configuration = weapon:FindFirstChild("Configuration") or nil
	else
		configuration = nil
	end

	local function findBone(childName: string)
		local v2 = configuration and resolveBone(configuration, childName)

		if v2 then
			return v2
		end

		local bone = self.Model:FindFirstChild(childName, true)
		return if bone and bone:IsA("Bone") then bone else nil
	end

	local bone = configuration and resolveBone(configuration, "MinigunRotateBoneL")

	if not bone then
		bone = self.Model:FindFirstChild("MinigunRotateBoneL", true)

		if not (bone and bone:IsA("Bone")) then
			bone = nil
		end
	end

	local bone2 = configuration and resolveBone(configuration, "MinigunRotateBoneR")

	if not bone2 then
		bone2 = self.Model:FindFirstChild("MinigunRotateBoneR", true)

		if not (bone2 and bone2:IsA("Bone")) then
			bone2 = nil
		end
	end

	local cachedMinigunBones = { left = bone, right = bone2 }

	self._cachedMinigunBonesLevel = level
	self._cachedMinigunBones = cachedMinigunBones
	return cachedMinigunBones
end

function Animator:_resolveSoundId(p: string)
	local sound = Sounds[p]

	if type(sound) == "table" then
		return sound[self.Model:GetAttribute("Skin") or self.Model.Name] or sound.Default
	end

	return sound
end

function Animator:_applyMinigunSound(p: string)
	local primaryPart = self.Model.PrimaryPart

	if not primaryPart then
		return
	end

	if not self._minigunSounds then
		local function makeSound(id, looped: boolean)
			return EasySound.Create({
				id = id,
				looped = looped,
				volume = 0.6,
				parent = primaryPart,
				audioGroup = "Towers",
				emitter = { RollOffMaxDistance = 80 }
			})
		end

		self._minigunSounds = {
			start = makeSound(self:_resolveSoundId("MinigunStart") or 5590319547, true),
			spin = makeSound(self:_resolveSoundId("MinigunSpin") or 5590320285, true),
			finish = makeSound(self:_resolveSoundId("MinigunEnd") or 5590319988, false)
		}

		self.Maid:Mark(function()
			if self._minigunSounds then
				EasySound.Destroy(self._minigunSounds.start)
				EasySound.Destroy(self._minigunSounds.spin)
				EasySound.Destroy(self._minigunSounds.finish)
			end
		end)
	end

	local minigunSounds = self._minigunSounds

	if p == "Intro" then
		minigunSounds.spin:Stop()
		minigunSounds.finish:Stop()

		local attributes = self.Stats and self.Stats.Attributes
		local v2

		if not attributes then
			v2 = 1.2
		elseif (self:GetLevel() or 0) < (attributes.MinUpgradeForMinigunRevSpool or 4) then
			v2 = 0
		else
			v2 = (attributes.RevTime or 4) / (math.max(self:GetBuffCount("Cooldown") or 0, -90) / 100 + 1)
		end

		if v2 > 0 then
			local soundP = math.clamp(1 - v2 * 0.15, 0.45, 0.8)

			self._soundP0 = soundP
			self._soundP1 = 1.05
			minigunSounds.start:SetAttribute("PlaybackSpeed", soundP)
		else
			self._soundP0 = 1
			self._soundP1 = 1
			minigunSounds.start:SetAttribute("PlaybackSpeed", 1)
		end

		minigunSounds.start:Play()
	elseif p == "Shoot" then
		minigunSounds.start:Stop()
		minigunSounds.finish:Stop()

		if not minigunSounds.spin.IsPlaying then
			minigunSounds.spin:Play()
		end
	elseif p == "Outro" or p == "ADS" then
		minigunSounds.spin:Stop()
		minigunSounds.start:Stop()

		if not minigunSounds.finish.IsPlaying then
			minigunSounds.finish:Play()
		end
	elseif p == "Idle" or p == "Placement" then
		minigunSounds.start:Stop()
		minigunSounds.spin:Stop()
		minigunSounds.finish:Stop()
	end
end

function Animator:_applyPhase(wmPhase)
	if self._wmPhase == wmPhase then
		return
	end

	self._wmPhase = wmPhase

	self:_stopTracks("Intro", 0.15)
	self:_stopTracks("Loop", 0.15)
	self:_stopTracks("ADS", 0.15)
	self:_stopTracks("Outro", 0.15)

	if self._animations and self._animations.Placement then
		pcall(function()
			self._animations.Placement:Stop(0.15)
		end)
	end

	self:_applyMinigunSound(wmPhase)

	if wmPhase == "Intro" then
		self._introElapsed = 0
		self._minigunSpeedNorm = 0
		self:_playStance("Intro")
	elseif wmPhase == "Shoot" then
		self._leftMuzzle = true
		self:_playStance("Loop")
	elseif wmPhase == "Outro" then
		self:_stopTracks("Loop", 0.15)
		self:_playStance("Outro", 0.15)
	elseif wmPhase == "ADS" then
		local v2 = self:PlayAnimation("ADS", { Looped = true }, { 0.15 })

		if v2 then
			v2.TimePosition = 0
			v2:Play(0.15)
		else
			local v3 = self:PlayAnimation("Outro", { Looped = false }, nil, "ADS")
				or self:PlayAnimation("Intro", { Looped = false }, nil, "ADS")

			if v3 then
				v3:Play(0.15)
				v3:AdjustSpeed(0)

				if v3.Length > 0 then
					v3.TimePosition = v3.Length - 0.05
				end
			end
		end
	elseif wmPhase == "Placement" then
		local placement = self._animations.Placement

		if placement then
			placement:Play()

			TimescaleUtilities.Delay(1.6500000000000001, function()
				if not self:IsAlive() then
					return
				end

				if self._wmPhase == wmPhase then
					self._wmPhase = "Idle"
				end
			end)
		else
			self._wmPhase = "Idle"
		end
	end
end

function Animator:_stopTracks(p, p2)
	if self._playingStances and self._playingStances[p] then
		self._playingStances[p]:Stop(p2)
	end
end

function Animator:PlayAnimation(p: string, p2, p3, p4: string?)
	local v2 = self:Animate(p, p2, p3)

	if not v2 then
		return nil
	end

	self._playingStances = self._playingStances or {}
	self._playingStances[p4 or p] = v2
	return v2
end

function Animator:_playStance(p, value)
	local v2 = value or 0.15
	local priority

	if p == "ADS" then
		priority = Enum.AnimationPriority.Idle
	end

	local v3 = self:PlayAnimation(p, {
		Priority = priority,
		Looped = p == "Loop" or p == "ADS"
	}, { v2 })

	if not v3 then
		return
	end

	v3.TimePosition = 0
	v3:Play(v2)

	if p == "Loop" then
		v3.Looped = true
		local cooldown = self.Replicator:Get("Cooldown") or 0.265
		v3:AdjustSpeed((math.clamp((self.Stats.Attributes.AnimatedFireLoopPeriod or 0.265) / cooldown, 0.05, 40)))
	elseif p == "Outro" then
		local cooldown = self.Replicator:Get("Cooldown") or 0.265
		local v4 = math.clamp((self.Stats.Attributes.AnimatedFireLoopPeriod or 0.265) / cooldown, 0.05, 40)

		v3:AdjustSpeed(v4)
		task.spawn(function()
			local v5 = v4
			local heartbeatConnection = nil
			heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
				if not v3.IsPlaying or self._wmPhase ~= "Outro" or not self:IsAlive() then
					heartbeatConnection:Disconnect()
					return
				end

				local v6 = dt / (1 / 60)
				v5 = math.max(1, v5 - v4 * 0.05 * v6)
				v3:AdjustSpeed(v5)

				if v5 <= 1 then
					heartbeatConnection:Disconnect()
				end
			end)
			self.Maid:Mark(function()
				if heartbeatConnection and heartbeatConnection.Connected then
					heartbeatConnection:Disconnect()
				end
			end)
		end)
	elseif p == "Intro" then
		v3.Looped = false

		local attributes = self.Stats and self.Stats.Attributes
		local v4

		if not attributes then
			v4 = 1.2
		elseif (self:GetLevel() or 0) < (attributes.MinUpgradeForMinigunRevSpool or 4) then
			v4 = 0
		else
			v4 = (attributes.RevTime or 4) / (math.max(self:GetBuffCount("Cooldown") or 0, -90) / 100 + 1)
		end

		if v3.Length > 0 then
			if v4 <= 0 then
				v3.TimePosition = v3.Length - 0.01
				v3:AdjustSpeed(0)
			else
				v3:AdjustSpeed(v3.Length / v4)

				self.Maid:Mark(v3.Stopped:Connect(function()
					if self._wmPhase == "Intro" then
						v3:Play(0)
						v3.TimePosition = v3.Length - 0.01
						v3:AdjustSpeed(0)
					end
				end))
			end
		end
	end
end

function Animator:Initialize(p)
	v[self] = true
	local maid = self.Maid

	if not maid then
		local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
		maid = Maid.new()
	end

	self.Maid = maid
	self.Maid:Mark(function()
		v[self] = nil
	end)

	local v2 = self.Model:GetAttribute("WarMachinePhase") == "Placement"
	local v3 = p == true or v2
	self._fireTracks = {}
	self._animations = {}
	self._cachedMuzzles = nil
	self._leftMuzzle = true
	self._wmPhase = nil
	self._lastTracerWarningAt = 0

	self._minigunSounds = nil
	self._cachedMinigunBones = nil
	self._minigunAngleX = 0
	self._minigunSpeedNorm = 0

	local model = self.Model

	local animationController = model:FindFirstChild("AnimationController")

	if not (animationController and self:IsAlive()) then
		return
	end

	local placement = nil
	local animations = model:FindFirstChild("Animations")
	local placement2 = animations and animations:FindFirstChild("Placement")

	if placement2 then
		local animation = placement2:FindFirstChildWhichIsA("Animation", true)

		if animation then
			self._animations.Placement = Animation.new({
				Track = animation,
				Target = animationController,
				IgnorePriority = true
			})

			if v3 then
				task.spawn(function()
					ContentProvider:PreloadAsync({ animation })
				end)
			end

			placement = self._animations.Placement
		end
	end

	self:_applyVisuals()

	local warMachinePhase = model:GetAttribute("WarMachinePhase") or "Idle"
	local function syncInitialPhase() -- 3 equivalent calls inferred from this helper
		if v3 then
			self._wmPhase = "Placement"
		end

		self:_applyPhase(warMachinePhase)
	end

	if v3 and placement then
		local primaryPart = model.PrimaryPart

		if primaryPart then
			Shaker:ShakePreset("Thump", 0.2, 0.12, { position = primaryPart.Position, radius = 120 })
		end

		placement:Play(0.15)

		local controller = placement.Controller

		if controller then
			self._wmPhase = "Placement"

			local function completePlacement() -- 3 equivalent calls inferred from this helper
				if self._wmPhase == "Placement" and self:IsAlive() then
					syncInitialPhase() -- inferred equivalent call
				end
			end

			local function tryScheduleByRemainingTime(): boolean
				if controller.Length <= 0 then
					return false
				end

				if controller.IsPlaying then
					local v4 = math.max(0, controller.Length - controller.TimePosition)
					TimescaleUtilities.Delay(v4, completePlacement)
					return true
				end

				completePlacement() -- inferred equivalent call
				return true
			end

			local v4

			if controller.Length <= 0 then
				v4 = false
			else
				if controller.IsPlaying then
					local v5 = math.max(0, controller.Length - controller.TimePosition)
					TimescaleUtilities.Delay(v5, completePlacement)
				else
					completePlacement() -- inferred equivalent call
				end

				v4 = true
			end

			if not v4 then
				local total = 0
				local heartbeatConnection = nil

				heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
					if self._wmPhase ~= "Placement" or not self:IsAlive() then
						heartbeatConnection:Disconnect()
						return
					end

					total += dt
					local flag

					if controller.Length <= 0 then
						flag = false
					else
						if controller.IsPlaying then
							local v5 = math.max(0, controller.Length - controller.TimePosition)
							TimescaleUtilities.Delay(v5, completePlacement)
						else
							completePlacement() -- inferred equivalent call
						end

						flag = true
					end

					if flag then
						heartbeatConnection:Disconnect()
					elseif total >= 1 then
						heartbeatConnection:Disconnect()
						TimescaleUtilities.Delay(1, completePlacement)
					end
				end)

				self.Maid:Mark(function()
					if heartbeatConnection and heartbeatConnection.Connected then
						heartbeatConnection:Disconnect()
					end
				end)
			end
		else
			syncInitialPhase() -- inferred equivalent call
			return
		end
	else
		syncInitialPhase() -- inferred equivalent call
	end

	self.Maid:Mark(self.Model:GetAttributeChangedSignal("WarMachinePhase"):Connect(function()
		self:_applyPhase(self.Model:GetAttribute("WarMachinePhase") or "Idle")
	end))

	self.Maid:Mark(self.OnUpgrade:Connect(function()
		self._cachedMuzzles = nil
		self._cachedRocketMuzzle = nil
		self:_applyVisuals()
	end))

	self.Executables = {
		Projectile = function(_, p2, value)
			local rocketMuzzle = self:_getRocketMuzzle()

			if rocketMuzzle then
				EmitterManager.manualEmit(rocketMuzzle)
			end

			EasySound.Play({
				id = self:_resolveSoundId("Cannon"),
				parent = self.Model.PrimaryPart,
				audioGroup = "Towers",
				timeScaled = true,
				destroyOnEnd = true
			})

			local v4 = self:Animate("Rocket", { Looped = false })

			if v4 then
				v4:Play(0.15)
			end

			p2.Part = ReplicatedStorage.Assets.Effects.Projectile:FindFirstChild("FastRocket")
			Projectile:Throw(p2)
			local position = p2.End
			TimescaleUtilities.Delay(Projectile:CalcDuration(p2), function()
				EffectsController.Explosion({
					Position = position,
					Radius = value or 5,
					Color = self.Stats.Attributes.MissileTracerColor,
					Sound = self:_resolveSoundId("MissileExplosion"),
					Visible = true
				})
			end)
		end,
		Convoy = function()
			local primaryPart = self.Model.PrimaryPart

			if primaryPart then
				Shaker:ShakePreset("Thump", 0.15, 0.1, {
					position = primaryPart.Position,
					radius = 120
				})
			end
		end
	}

	self.Maid:Mark(RunService.Heartbeat:Connect(function(dt)
		if not self:IsAlive() then
			return
		end

		local wmPhase = self._wmPhase

		local attributes = self.Stats and self.Stats.Attributes
		local v4

		if not attributes then
			v4 = 1.2
		elseif (self:GetLevel() or 0) < (attributes.MinUpgradeForMinigunRevSpool or 4) then
			v4 = 0
		else
			v4 = (attributes.RevTime or 4) / (math.max(self:GetBuffCount("Cooldown") or 0, -90) / 100 + 1)
		end

		local v5 = math.max(GameState.TimeScale or 1, 0.0001)

		if wmPhase == "Intro" then
			if v4 <= 0 then
				self._minigunSpeedNorm = 1
				self._introElapsed = nil
			else
				self._introElapsed = (self._introElapsed or 0) + dt * v5
				local v6 = math.clamp(self._introElapsed / v4, 0, 1)

				self._minigunSpeedNorm = v6 * v6 * v6 * v6 * 0.8125 + 0.1875

				if self._minigunSounds and self._minigunSounds.start and self._soundP0 and self._soundP1 then
					local v7 = self._soundP0 + (self._soundP1 - self._soundP0) * v6
					self._minigunSounds.start:SetAttribute("PlaybackSpeed", v7)
				end
			end
		elseif wmPhase == "Shoot" then
			self._minigunSpeedNorm = 1
			self._introElapsed = nil
		else
			self._introElapsed = nil
			self._minigunSpeedNorm = math.max(0, self._minigunSpeedNorm - dt * v5 / 1)
		end

		if self._minigunSpeedNorm <= 0 then
			return
		end

		self._minigunAngleX = (self._minigunAngleX + 50.26548245743669 * self._minigunSpeedNorm * dt * v5) % 6.283185307179586

		local cframe = CFrame.Angles(0, self._minigunAngleX, 0)
		local minigunBones = self:_getMinigunBones()

		if minigunBones.left then
			minigunBones.left.Transform = cframe
		end

		if minigunBones.right then
			minigunBones.right.Transform = cframe
		end
	end))

	local v4 = 0
	self:Thread(function()
		if not self:IsAlive() then
			return
		end

		if self._wmPhase == "Shoot" then
			local now = tick()
			local cooldown = self.Replicator:Get("Cooldown") or 0.265
			local v5 = math.max(GameState.TimeScale or 1, 0.0001)

			if cooldown <= (now - v4) * v5 then
				v4 = now

				local target = self:FindTarget()

				if not target then
					return
				end

				local position = target.PrimaryPart and target.PrimaryPart.Position or target:GetPivot().Position

				local muzzles = self:_getMuzzles()
				local v6 = muzzles[self._leftMuzzle and 1 or 2] or muzzles[1]
				self._leftMuzzle = not self._leftMuzzle

				if not v6 then
					return
				end

				EmitterManager.manualEmit(v6)

				EasySound.Play({
					id = self:_resolveSoundId("Gun"),
					parent = v6.Parent,
					audioGroup = "Towers",
					timeScaled = true,
					destroyOnEnd = true
				})

				self:Bullet({
					Start = v6.WorldPosition,
					End = position,
					Size = 0.06,
					Spread = 8,
					Speed = 140
				})
			end
		end
	end)
end
function Animator.Remove(p)
	p.Maid:Destroy()
end

return Animator