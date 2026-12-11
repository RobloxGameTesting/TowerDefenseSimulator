local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

local v = {
	["Game Master"] = function(p, p2, p3)
		local dynamicSound = p.Model.HumanoidRootPart.DynamicSound
		local percSound = p.Model.HumanoidRootPart.PercSound

		if not percSound.IsPlaying then
			percSound:Play()
		end

		dynamicSound.SoundGroup = SoundService.Towers

		if not dynamicSound.IsPlaying then
			dynamicSound:Play()
		end

		if not p3 then
			TweenService:Create(dynamicSound, TweenInfo.new(1, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut), {
				Volume = p2 and 0.2 or 0.3,
				PlaybackSpeed = p2 and 0.85 or 1
			}):Play()
			return
		end

		TweenService:Create(dynamicSound, TweenInfo.new(3, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			Volume = 0.1,
			PlaybackSpeed = 0
		}):Play()

		TweenService:Create(percSound, TweenInfo.new(2.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {
			Volume = 0.1,
			PlaybackSpeed = 0
		}):Play()
	end
}

local v2 = {
	Narrator = {
		Shooting = function(p)
			p.Model.Cane.Transparency = 1
		end,
		Walk = function(p)
			p.Model.Cane.Transparency = 0
		end,
		Death = function(p)
			p.Model.Cane.Transparency = 0
		end
	}
}

function Animator:Initialize()
	local v3 = v2[self.Model.Name]

	local animations = self.Model:FindFirstChild("Animations")
	self.animController = self.Model:FindFirstChild("AnimationController")

	if v[self.Model.Name] then
		v[self.Model.Name](self, false)
	end

	self._walkAnim = Animation.new({
		Target = self.animController,
		Track = animations.Walk,
		IsPersistent = true,
		IgnorePriority = true
	})

	self._idleAnim = Animation.new({
		Target = self.animController,
		Track = animations.Idle,
		IsPersistent = true,
		IgnorePriority = true,
		Preload = true
	})

	self._fireAnim = Animation.new({
		Target = self.animController,
		Track = animations.Fire,
		IsPersistent = true,
		IgnorePriority = true,
		Preload = true
	})

	self._firing = false
	self._lastShot = tick()

	function self:fire(vector3: Vector3)
		local weapon = self.Model.Weapon
		local configuration = weapon:FindFirstChild("Configuration")
		local handle = weapon:FindFirstChild("Handle", true)

		local value = configuration and configuration.Start.Value or handle and handle:FindFirstChild("Start")
		local value2 = configuration and configuration.Fire.Value or handle and handle:FindFirstChild("Fire")

		if not value then
			return
		end

		if value2 and value2:IsA("Sound") then
			if SoundService:FindFirstChild("Towers") then
				value2.SoundGroup = SoundService.Towers
			end

			self._soundPools = self._soundPools or {}
			local v4 = self._soundPools[value2]

			if not v4 then
				local v5 = string.match(value2.SoundId or "", "%d+")
				local id = v5 and tonumber(v5) or nil

				if id then
					v4 = SoundPool.new({
						id = id,
						parent = value2.Parent,
						volume = value2.Volume,
						playbackSpeed = value2.PlaybackSpeed,
						size = 5,
						audioGroup = "Towers",
						timeScaled = true
					})

					self._soundPools[value2] = v4
				end
			end

			if v4 then
				local playbackSpeed = value2:GetAttribute("PlaybackSpeed") or value2.PlaybackSpeed or 1

				v4:play({
					playbackSpeed = Random.new():NextNumber(playbackSpeed * 0.9, playbackSpeed * 1.1),
					volume = value2.Volume
				})
			else
				value2.PlaybackSpeed = GameState.TimeScale
				value2:Play()
			end
		end

		self._fireAnim:Play()
		EmitterManager.manualEmit(value)

		if weapon then
			local v4 = {}
			v4.Start = value.WorldPosition
			v4.End = vector3
			v4.Spread = 50
			v4.Speed = 140
			local bullet

			if configuration then
				bullet = configuration:GetAttribute("Bullet") or nil
			end

			v4.Bullet = bullet
			local reversed

			if configuration then
				reversed = configuration:GetAttribute("Reversed") or nil
			end

			v4.Reversed = reversed
			v4.NoColor = configuration and configuration:GetAttribute("NoColor") or nil
			v4.Color = weapon:GetAttribute("BulletColor") or nil
			self:Bullet(v4)
		end

		if v3 and v3.Shooting then
			v3.Shooting(self)
		end

		self:Delay(self.Cooldown)
	end

	self.Executables = {
		ShootState = function(flag: boolean)
			if flag then
				self._walkAnim:Stop()
				self._idleAnim:Play()
			else
				if v3 and v3.Walk then
					v3.Walk(self)
				end

				self._walkAnim:Play()
				self._idleAnim:Stop()
			end

			if v[self.Model.Name] then
				v[self.Model.Name](self, flag)
			end
		end,
		Death = function()
			if v[self.Model.Name] then
				v[self.Model.Name](self, false, true)
			end

			if v3 and v3.Death then
				v3.Death(self)
			end

			self.Dead = true
			Animation.new({ Track = animations.Death, Target = self.animController }):Play()

			self._walkAnim:Stop()
			self._idleAnim:Stop()
		end,
		Face = function(vector3: Vector3)
			self:Face(vector3, TweenInfo.new(0.3))
		end,
		Shoot = function(vector3: Vector3)
			self:fire(vector3)
		end
	}

	self.Replicator:Set("Name", "Tommy Goon")

	self._walkAnim:Play()

	if self.Model.Name == "Rat King" then
		self._keySpin = Animation.new({
			Target = self.animController,
			Track = animations.KeySpin,
			IsPersistent = true,
			IgnorePriority = true,
			Preload = true
		})

		self._keySpin:Play()
	end

	self._fireAnim.Priority = Enum.AnimationPriority.Action

	if self.Maid then
		self.Maid:Mark(function()
			if self._soundPools then
				for _, soundPool in self._soundPools do
					soundPool:destroy()
				end

				self._soundPools = nil
			end
		end)
	end
end

return Animator