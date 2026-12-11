local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)

local Animator = {}
Animator.__index = Animator

function Animator:Fire(instance)
	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return
	end

	local position = primaryPart.Position
	local handle = self.Model.Weapon.Gun:FindFirstChild("Handle")

	if not handle then
		return
	end

	local fire = handle:FindFirstChild("Fire")

	if fire and fire:IsA("Sound") then
		self._soundPools = self._soundPools or {}
		local v = self._soundPools[fire]

		if not v then
			local v2 = string.match(fire.SoundId or "", "%d+")
			local id = v2 and tonumber(v2)

			if id then
				v = SoundPool.new({ id = id, parent = handle, volume = fire.Volume, size = 4 })

				self._soundPools[fire] = v
			end
		end

		if v then
			v:play({
				playbackSpeed = Random.new():NextNumber(fire.PlaybackSpeed * 0.9, fire.PlaybackSpeed * 1.2),
				volume = fire.Volume
			})
		end
	end

	handle.Start.Flash:Emit(1)
	handle.Start.Spark:Emit(1)

	self:Bullet({ ["Start"] = handle.Start.WorldPosition, End = position, Spread = 30, Speed = 180 })

	local level = self:GetLevel()
	local fire2 = self.Model.Animations.Fire
	local v = 0

	for i = 0, level do
		if fire2:FindFirstChild((tostring(i))) then
			v = i
		end
	end

	if not self._fireAnims then
		self._fireAnims = {}
	end

	if not self._fireAnims[v] then
		self._fireAnims[v] = Animation.new({
			Track = fire2[v].Fire,
			Target = self.Model.AnimationController
		})
	end

	local fireAnim = self._fireAnims[v]
	fireAnim:Play()

	self:Face(position)

	if self._conn then
		self._conn:Disconnect()
	end

	self._conn = fireAnim.Controller:GetMarkerReachedSignal("Sound"):Connect(function(childName)
		local sound = handle:FindFirstChild(childName)

		if sound and sound:IsA("Sound") then
			self._soundPools = self._soundPools or {}
			local v2 = self._soundPools[sound]

			if not v2 then
				local v3 = string.match(sound.SoundId or "", "%d+")
				local id = v3 and tonumber(v3)

				if id then
					v2 = SoundPool.new({ id = id, parent = handle, volume = sound.Volume, size = 2 })

					self._soundPools[sound] = v2
				end
			end

			if v2 then
				v2:play({
					playbackSpeed = Random.new():NextNumber(0.9, 1),
					volume = sound.Volume
				})
			end
		end
	end)

	self:Delay(self.State.Cooldown)
end

function Animator:Initialize()
	self._conn = nil
	self._soundPools = nil
	self._fireAnims = nil

	self.Maid:Mark(function()
		if self._soundPools then
			for _, soundPool in self._soundPools do
				soundPool:destroy()
			end

			self._soundPools = nil
		end

		if self._conn then
			self._conn:Disconnect()
			self._conn = nil
		end
	end)

	self.OnUpgrade:Connect(function()
		if self._soundPools then
			for _, soundPool in self._soundPools do
				soundPool:destroy()
			end

			for k in self._soundPools do
				self._soundPools[k] = nil
			end
		end

		self._fireAnims = nil
	end)

	self.Executables = {
		Fire = function(p)
			if p then
				self:Fire(p)
			end
		end
	}
end

return Animator