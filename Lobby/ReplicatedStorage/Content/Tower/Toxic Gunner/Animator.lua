local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local SharedControllerFunctions = require(ReplicatedStorage.Client.Modules.SharedControllerFunctions)
local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)

local Animator = {}
Animator.__index = Animator

function Animator:_rebuildSoundPools()
	if self._soundPools then
		for k, soundPool in self._soundPools do
			soundPool:destroy()
			self._soundPools[k] = nil
		end
	else
		self._soundPools = {}
	end

	local value = self.Model.Weapon.Weapon.Configuration.FireSFX.Value

	if value and value:IsA("Sound") then
		local v = SoundPool.new({
			id = value.SoundId,
			parent = value.Parent,
			size = 6,
			audioGroup = "Towers",
			timeScaled = true
		})

		self._soundPools[value] = v
	end
end

function Animator:CreateSound(instance, parent)
	local v = self._soundPools[instance]

	if not v then
		v = SoundPool.new({
			id = instance.SoundId,
			parent = parent,
			size = 6,
			audioGroup = "Towers",
			timeScaled = true
		})

		self._soundPools[instance] = v
	end

	local playbackSpeed = instance:GetAttribute("PlaybackSpeed") or instance.PlaybackSpeed
	v:play({
		playbackSpeed = Random.new():NextNumber(playbackSpeed * 0.9, playbackSpeed * 1.2)
	})
end

function Animator:Fire(instance)
	local primaryPart = instance.PrimaryPart

	if not primaryPart or (self.Model.PrimaryPart.Position - primaryPart.Position).Magnitude > self:GetRange() then
		return
	end

	local torso = instance:FindFirstChild("Torso") or instance:FindFirstChild("UpperTorso")
	local head = instance:FindFirstChild("Head")
	local position = torso and torso.Position or primaryPart.Position
	local v

	if head then
		v = head.Position or position
	else
		v = position
	end

	local configuration = self.Model.Weapon.Weapon.Configuration
	local start = configuration.Start
	local value = configuration.FireSFX.Value

	local v2 = #start:GetChildren()
	local value2 = start:FindFirstChild((self._fireNum - 1) % v2 + 1).Value

	self:Face(position)
	self:CreateSound(value, value.Parent)

	if not self.FBXModel then
		SharedControllerFunctions.AimArmsAt(self, position)
		SharedControllerFunctions.AimHeadAt(self, v)
	end

	self:Animate("Fire")
	EmitterManager.manualEmit(value2)

	self:Bullet({
		["Start"] = value2.WorldPosition,
		End = position,
		Spread = 50,
		Speed = 140,
		Color = BrickColor.new("Olive").Color
	})

	self:Delay(self.State.Cooldown)
end

function Animator:Initialize()
	self._fireNum = 1
	self._reloading = false
	self._soundPools = {}
	self:_rebuildSoundPools()

	if not self.FBXModel then
		SharedControllerFunctions.RegisterJoints(self, {
			self.Model.Torso["Left Shoulder"],
			self.Model.Torso["Right Shoulder"]
		})
	end

	self:Thread(function()
		local v = self:FindTarget() and not self._reloading and self:FindTarget()

		if v then
			local primaryPart = self.Model.PrimaryPart
			local primaryPart2 = v.PrimaryPart

			if
				not (primaryPart and primaryPart2)
				or (primaryPart.Position - primaryPart2.Position).Magnitude > self:GetRange()
			then
				return
			end

			self:Fire(v)
			self._fireNum += 1
		end
	end)

	self.Executables = {
		Reloading = function(reloading: boolean)
			self._reloading = reloading
			self._fireNum = 1
		end
	}

	if self.Maid then
		self.Maid:Mark(function()
			if self._soundPools then
				for _, soundPool in self._soundPools do
					soundPool:destroy()
				end

				self._soundPools = nil
			end
		end)

		self.OnUpgrade:Connect(function()
			self:_rebuildSoundPools()
		end)
	end
end

return Animator