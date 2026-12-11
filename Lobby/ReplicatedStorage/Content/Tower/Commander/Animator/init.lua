local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local EmitterUtil = require(ReplicatedStorage.Shared.Modules.EmitterUtil)

local SharedControllerFunctions = require(ReplicatedStorage.Client.Modules.SharedControllerFunctions)
local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local module = require("@self/CommanderSkinConfig")

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local primaryPart = self.Model.PrimaryPart
	local rotation = primaryPart.CFrame.Rotation

	self._currentState = ""

	function self:_refreshStance()
		local animation = self:GetAnimation("Stance")
		local stanceAnimation = self._stanceAnimation

		if
			stanceAnimation == animation
			or not (stanceAnimation and stanceAnimation.Controller and stanceAnimation.Controller.IsPlaying)
		then
			return
		end

		self._stanceAnimation = animation

		if animation then
			animation:Play()
		end

		stanceAnimation:Stop()
	end

	function self:_playAnimation(...)
		for _, v in { ... } do
			local animation = self:GetAnimation(v)

			if animation then
				animation.IgnorePriority = false
				animation.IsPersistent = false
				local v2 = animation:Play()
				return if v2 then v2.Length else 0
			end
		end

		return 0
	end

	function self:_fire(instance)
		local weaponConfig = self:_getWeaponConfig()

		local primaryPart2 = instance.PrimaryPart

		if not primaryPart2 then
			return 0
		end

		local torso = instance:FindFirstChild("Torso")
		local head = instance:FindFirstChild("Head")
		local position = torso and torso.Position or primaryPart2.Position
		local v

		if head then
			v = head.Position or position
		else
			v = position
		end

		self:Face(position)

		if not self.FBXModel then
			SharedControllerFunctions.AimArmsAt(self, position)
			SharedControllerFunctions.AimHeadAt(self, v)
		end

		local attachment, sound, sound2

		if weaponConfig then
			attachment = weaponConfig.FireEffect.Value
			sound = weaponConfig.FireSound.Value
			sound2 = weaponConfig:FindFirstChild("ExtraSound") and weaponConfig.ExtraSound.Value
		else
			local gun = self.Model.Weapon:FindFirstChild("Gun")
			local v2

			if gun then
				v2 = gun:FindFirstChild("Handle") or gun:FindFirstChild("Gun2")
			else
				v2 = self.Model.Weapon:FindFirstChild("Revolver1")
			end

			sound = v2:FindFirstChild("Fire")

			sound2 = (self.Model:FindFirstChild("Head") or self.PrimaryPart):FindFirstChild("ExtraSound")

			attachment = v2:FindFirstChild("Start")
		end

		if sound and sound:IsA("Sound") then
			local v2 = string.match(sound.SoundId or "", "%d+")
			local id = v2 and tonumber(v2)

			if id then
				self._fireSoundPools = self._fireSoundPools or {}
				local v3 = self._fireSoundPools[id]

				if not v3 then
					v3 = SoundPool.new({
						id = id,
						parent = self.Model.PrimaryPart,
						volume = sound.Volume,
						size = 6,
						audioGroup = "Towers"
					})

					self._fireSoundPools[id] = v3
				end

				v3:play({
					playbackSpeed = Random.new():NextNumber(0.8, 1.2),
					volume = sound.Volume
				})
			end
		end

		if sound2 and sound2:IsA("Sound") then
			local v2 = string.match(sound2.SoundId or "", "%d+")
			local id = v2 and tonumber(v2)

			if id then
				self._fireSoundPools = self._fireSoundPools or {}
				local v3 = self._fireSoundPools[id]

				if not v3 then
					v3 = SoundPool.new({
						id = id,
						parent = self.Model.PrimaryPart,
						volume = sound2.Volume,
						size = 4,
						audioGroup = "Towers"
					})

					self._fireSoundPools[id] = v3
				end

				v3:play({
					playbackSpeed = Random.new():NextNumber(0.8, 1.2),
					volume = sound2.Volume
				})
			end
		end

		EmitterManager.manualEmit(attachment)

		local worldPosition = attachment:IsA("Attachment") and attachment.WorldPosition or attachment.Position
		local v2 = module.Overrides.Bullet[self.Model.Name]

		if v2 then
			v2(self, worldPosition, position)
		else
			self:Bullet({ ["Start"] = worldPosition, End = position, Spread = 40, Speed = 100 })
		end

		return self:_playAnimation("Fire")
	end

	function self:_registerJoints()
		if self.FBXModel then
			return
		end

		local torso = self.Model:WaitForChild("Torso")
		local guns = { torso:WaitForChild("Left Shoulder"), torso:WaitForChild("Right Shoulder") }

		local gun = primaryPart:FindFirstChild("Gun")

		if gun then
			table.insert(guns, gun)
		end

		SharedControllerFunctions.RegisterJoints(self, guns)
	end

	function self:_getModelConfig()
		return self.Model:FindFirstChild("Configuration")
	end

	function self:_getWeaponConfig()
		local gun = self.Model.Weapon:FindFirstChild("Gun")
		return gun and gun:FindFirstChild("Configuration")
	end

	function self:_changeFace(flag: boolean)
		local modelConfig = self:_getModelConfig()

		if flag and self.Model:FindFirstChild("CallOfArmsEffect") then
			EmitterManager.manualEmit(self.Model.CallOfArmsEffect)
		end

		local head = self.Model:FindFirstChild("Head")
		local v = nil
		local v2 = nil
		local v3 = nil

		if modelConfig then
			v = modelConfig:FindFirstChild("DefaultFace") and modelConfig.DefaultFace.Value
			v2 = modelConfig:FindFirstChild("AbilityFace") and modelConfig.AbilityFace.Value
			v3 = modelConfig.ScreamEffect.Value
		elseif head then
			v = head:FindFirstChild("face")
			v2 = head:FindFirstChild("face2")
			v3 = head:FindFirstChild("Scream")
		end

		if flag then
			if v then
				v.Transparency = 1
			end

			if v2 then
				v2.Transparency = 0
			end

			if v3 then
				EmitterUtil.toggleEmitter(v3, true)
			end
		else
			if v then
				v.Transparency = 0
			end

			if v2 then
				v2.Transparency = 1
			end

			if v3 then
				EmitterUtil.toggleEmitter(v3, false)
			end
		end
	end

	self.states = {
		Idle = {
			onEnter = function() end
		},
		["Call To Arms"] = {
			onEnter = function()
				if self.FBXModel then
					SharedControllerFunctions.ResetJoints(self)
				end

				local v = self:_playAnimation("Equip1", "Equip")
				self:_changeFace(true)

				self:Wait(v * 0.95)

				if self._currentState == "Call To Arms" then
					self:_changeState("FireIdle")
				end
			end
		},
		["Backup Call"] = {
			onEnter = function()
				SharedControllerFunctions.ResetJoints(self)
				local v = self:_playAnimation("Equip2", "Equip")
				self:_changeFace(true)
				self:Wait(v * 0.95)

				if self._currentState == "Backup Call" then
					self:_changeState("FireIdle")
				end
			end
		},
		Unequip = {
			onEnter = function()
				local v = module.Effects.Unequip[self.Model.Name]

				if v then
					task.spawn(v, self)
				end

				local v2 = self:_playAnimation("Unequip")

				if self._stanceAnimation then
					self._stanceAnimation:Stop()
					self._stanceAnimation = nil
				end

				self:_changeFace(false)

				TweenService:Create(
					primaryPart,
					TweenInfo.new(0.65, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					{
						CFrame = CFrame.new(self.Model.PrimaryPart.Position) * rotation
					}
				):Play()

				self:Wait(v2)

				if self._currentState == "Unequip" then
					self:_changeState("Idle")
				end
			end
		},
		Fire = {
			onEnter = function(p)
				self:Wait(self:_fire(p))

				if self._currentState == "Fire" then
					self:_changeState("FireIdle")
				end
			end
		},
		FireIdle = {
			onEnter = function()
				local animation = self:GetAnimation("Stance")
				self._stanceAnimation = animation

				if animation and not (animation.Controller and animation.Controller.IsPlaying) then
					animation:Play()
				end
			end
		}
	}

	function self:_changeState(currentState: string, ...)
		local v = { ... }

		local state = self.states[self._currentState]
		self._currentState = currentState

		local onLeave = state and state.onLeave

		if onLeave then
			onLeave()
		end

		local state2 = self.states[currentState]

		local onEnter = state2 and state2.onEnter

		if onEnter then
			onEnter(table.unpack(v))
		end
	end

	self.Executables = {
		Command = function()
			self:_changeState("Call To Arms")
		end,
		BackupCall = function()
			self:_changeState("Backup Call")
		end,
		Shoot = function(p)
			if not p then
				return
			end

			self:_changeState("Fire", p)
		end,
		Unequip = function()
			self:_changeState("Unequip")
		end
	}

	self:_registerJoints()
	self:_changeState("Idle")

	self.Maid:Mark(function()
		if self._fireSoundPools then
			for _, fireSoundPool in self._fireSoundPools do
				fireSoundPool:destroy()
			end

			self._fireSoundPools = nil
		end
	end)

	self.OnUpgrade:Connect(function()
		if self._fireSoundPools then
			for _, fireSoundPool in self._fireSoundPools do
				fireSoundPool:destroy()
			end

			table.clear(self._fireSoundPools)
		end

		self:_refreshStance()
	end)
end

return Animator