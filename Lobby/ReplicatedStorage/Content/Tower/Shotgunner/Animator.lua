local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)

local SharedControllerFunctions = require(ReplicatedStorage.Client.Modules.SharedControllerFunctions)

local Animator = {}
Animator.__index = Animator

function Animator:Fire(p)
	local _, v, v2 = self._getWeapon()
	local value = v and v.Start.Value or v2.Start

	local value2 = v and v.Fire.Value or v2:FindFirstChild("Fire")

	if value2 and value2:IsA("Sound") then
		self._soundPools = self._soundPools or {}
		local v3 = self._soundPools[value2]

		if not v3 then
			local v4 = string.match(value2.SoundId or "", "%d+")
			local id = v4 and tonumber(v4)

			if id then
				v3 = SoundPool.new({
					id = id,
					parent = self.Model.PrimaryPart,
					volume = value2.Volume,
					size = 5,
					audioGroup = "Towers",
					timeScaled = true
				})

				self._soundPools[value2] = v3
			end
		end

		if v3 then
			v3:play({
				playbackSpeed = Random.new():NextNumber(value2.PlaybackSpeed * 0.9, value2.PlaybackSpeed * 1.2),
				volume = value2.Volume
			})
		end
	end

	self._fireAnim:Play()

	local length = self._fireAnim.Controller.Length

	if length then
		local cooldown = self.State.Cooldown

		if cooldown < length then
			local v3 = 1 / (cooldown / length)
			self._fireAnim.Controller:AdjustSpeed(v3 * GameState.TimeScale)
		end
	end

	if value then
		EmitterManager.manualEmit(value)
	end

	self:Face(p)
	SharedControllerFunctions.AimArmsAt(self, p)
	SharedControllerFunctions.AimHeadAt(self, p)
end

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	self._fireAnim = nil

	function self._getWeapon()
		local gun = self.Model.Weapon.Gun
		local configuration = gun:FindFirstChild("Configuration")
		return gun, configuration, not configuration and gun:FindFirstChild("Handle")
	end

	local function updateFireAnim(childName: number)
		local child = (childName == 0 or childName == 2) and animations.Fire:FindFirstChild(childName)

		if child then
			local fireAnim = Animation.new({
				Track = child.Fire,
				Target = animationController,
				Preload = true
			})

			fireAnim.Controller:GetMarkerReachedSignal("Sound"):Connect(function(childName2)
				local _, v, v2 = self._getWeapon()
				local value = v and v[childName2].Value or v2:FindFirstChild(childName2)

				if value and value:IsA("Sound") then
					self._soundPools = self._soundPools or {}
					local v3 = self._soundPools[value]

					if not v3 then
						local v4 = string.match(value.SoundId or "", "%d+")
						local id = v4 and tonumber(v4)

						if id then
							v3 = SoundPool.new({
								id = id,
								parent = self.Model.PrimaryPart,
								volume = value.Volume,
								size = 3,
								audioGroup = "Towers",
								timeScaled = true
							})

							self._soundPools[value] = v3
						end
					end

					if v3 then
						v3:play({ playbackSpeed = value.PlaybackSpeed, volume = value.Volume })
					end
				end
			end)
			self._fireAnim = fireAnim
		end
	end

	if not self.FBXModel then
		SharedControllerFunctions.RegisterJoints(self, {
			self.Model.Torso["Left Shoulder"],
			self.Model.Torso["Right Shoulder"],
			self.Model.HumanoidRootPart.Gun
		})
	end

	self.OnUpgrade:Connect(updateFireAnim)
	updateFireAnim(0)

	self.Maid:Mark(function()
		if self._soundPools then
			for _, soundPool in self._soundPools do
				soundPool:destroy()
			end

			self._soundPools = nil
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
	end)

	self.Executables = {
		Gun = function(p, items)
			if not (self.Model and self.Model:FindFirstChild("Weapon")) then
				return
			end

			local _, v, v2 = self._getWeapon()
			local value = v and v.Start.Value or v2.Start

			if not value then
				return
			end

			self:Fire(p)

			local bulletType = v and v:GetAttribute("BulletType") or "Normal"

			for _, item in pairs(items) do
				self:Bullet({
					["Start"] = value.WorldPosition,
					End = item,
					Spread = 50,
					Speed = 140,
					Bullet = bulletType
				})
			end
		end
	}
end

return Animator