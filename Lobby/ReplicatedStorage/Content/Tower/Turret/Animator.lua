local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)
local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local Animator = {}
Animator.__index = Animator

local v = {
	Default = {
		[0] = CFrame.Angles(1.5707963267948966, 3.141592653589793, 3.141592653589793),
		[3] = CFrame.Angles(1.5707963267948966, 3.141592653589793, 3.141592653589793),
		[5] = CFrame.Angles(1.5707963267948966, 3.141592653589793, 3.141592653589793)
	},
	XR300 = {
		[0] = CFrame.Angles(1.5707963267948966, 3.141592653589793, 3.141592653589793),
		[3] = CFrame.Angles(1.5707963267948966, 3.141592653589793, 3.141592653589793),
		[5] = CFrame.Angles(1.5707963267948966, 3.141592653589793, 3.141592653589793)
	},
	XR500 = {
		[0] = CFrame.Angles(1.5707963267948966, 0, 1.5707963267948966),
		[1] = CFrame.Angles(1.5707963267948966, 0, 1.5707963267948966),
		[2] = CFrame.Angles(1.5707963267948966, 0, 1.5707963267948966),
		[3] = CFrame.Angles(1.5707963267948966, 0, 1.5707963267948966),
		[4] = CFrame.Angles(1.5707963267948966, 0, 1.5707963267948966),
		[5] = CFrame.Angles(-1.5707963267948966, 0, 0)
	},
	Crossbow = {
		[0] = CFrame.Angles(-1.5707963267948966, 0, 0),
		[3] = CFrame.Angles(0.6981317007977318, 0, 0),
		[5] = CFrame.Angles(0.5235987755982988, 0, 0)
	},
	Jetski = {
		[0] = CFrame.Angles(1.5707963267948966, 0, 0)
	},
	Bunny = {
		[0] = CFrame.Angles(1.5707963267948966, 0, 1.5707963267948966),
		[1] = CFrame.Angles(1.5707963267948966, 0, 1.5707963267948966),
		[2] = CFrame.Angles(1.5707963267948966, 0, 1.5707963267948966),
		[3] = CFrame.Angles(1.5707963267948966, 0, 1.5707963267948966),
		[4] = CFrame.Angles(1.5707963267948966, 0, 1.5707963267948966),
		[5] = CFrame.Angles(1.5707963267948966, 3.141592653589793, 3.141592653589793)
	}
}

local v2 = {
	Jetski = {
		[0] = CFrame.Angles(1.5707963267948966, 0, 0)
	},
	Grinch = { [0] = CFrame.Angles(0, 0, 0) }
}

local v3 = { Default = true, XR300 = true, Crossbow = true }

local v4 = { Default = true, XR300 = true }

function Animator:FaceAngle(p)
	local configuration = self.Model:WaitForChild("Weapon"):FindFirstChild("Configuration", true)
	local value = configuration.Bones.Head.Value
	local value2 = configuration.Bones.Pivot.Value

	local cframe = CFrame.new(value2.WorldCFrame.Position, p)
	local unit = (p - cframe.Position).Unit
	local unit2 = Vector3.new(unit.X, 0, unit.Z).Unit
	local v5 = cframe.Position + unit2
	local v6 = CFrame.new()
	local v7 = v2[self.Model.Name]

	if v7 then
		local level = self:GetLevel()
		local v8 = 1e999
		local v9 = nil

		for k, _ in v7 do
			if not (k <= level) then
				continue
			end

			local v10 = level - k

			if not (v10 < v8) then
				continue
			end

			v9 = k
			v8 = v10
		end

		if v9 then
			v6 = v7[v9]
		end
	end

	value2.WorldCFrame = CFrame.new(cframe.Position, v5) * v6

	local v8 = CFrame.new()
	local v9 = v[self.Model.Name]

	if v9 then
		local level = self:GetLevel()
		local v10 = 1e999
		local v11 = nil

		for k, _ in v9 do
			if not (k <= level) then
				continue
			end

			local v12 = level - k

			if not (v12 < v10) then
				continue
			end

			v11 = k
			v10 = v12
		end

		if v11 then
			v8 = v9[v11]
		end
	end

	value.WorldCFrame = CFrame.new(value.WorldCFrame.Position, p) * v8
end

function Animator:_findAnimation(childName: string, childName2: string)
	local child = self.Model:WaitForChild("Animations"):WaitForChild(childName):FindFirstChild(childName2)

	if not child then
		return nil
	end

	local v5 = Animation.new({ Track = child, Target = self.Model.AnimationController.Animator })

	self.currentAnimations[childName2] = v5
	return v5
end

function Animator:Fire(instance)
	local primaryPart = instance.PrimaryPart

	local configuration = self.Model:WaitForChild("Weapon"):FindFirstChild("Configuration", true)

	if not (primaryPart and configuration) then
		return
	end

	self.lastShot = tick()

	local torso = instance:FindFirstChild("Torso") or instance:FindFirstChild("Upper Torso")
	local position = torso and torso.Position or primaryPart.Position

	self:FaceAngle(position)

	local function shootEffects(value: string?)
		local descendants = configuration.Attachments.Start:GetDescendants()
		local child

		if configuration.Attachments:FindFirstChild("BulletDrop") then
			child = configuration.Attachments.BulletDrop:FindFirstChild(value or "BulletDrop")
		end

		for _, objectValue in child and { child, unpack(descendants) } or descendants do
			if not objectValue:IsA("ObjectValue") then
				continue
			end

			for _, instance2 in { objectValue.Value, unpack(objectValue.Value:GetDescendants()) } do
				if not (value == nil or not instance2:GetAttribute("Side") or instance2:GetAttribute("Side") == value) then
					continue
				end

				if instance2:IsA("Sound") then
					local v5 = string.match(instance2.SoundId or "", "%d+")
					local id = v5 and tonumber(v5)

					if id then
						local parent = instance2.Parent

						while parent and not parent:IsA("BasePart") do
							parent = parent.Parent
						end

						local parent2 = parent or self.Model.PrimaryPart

						self._soundPools = self._soundPools or {}
						local v6 = self._soundPools[parent2]

						if not v6 then
							v6 = {}
							self._soundPools[parent2] = v6
						end

						local v7 = v6[id]

						if not v7 then
							v7 = SoundPool.new({
								id = id,
								parent = parent2,
								volume = instance2.Volume,
								size = 6,
								audioGroup = "Towers",
								timeScaled = true
							})

							v6[id] = v7
						end

						local v8 = v7:play({
							playbackSpeed = Random.new():NextNumber(
								instance2.PlaybackSpeed * 0.9,
								instance2.PlaybackSpeed * 1.2
							),
							volume = instance2.Volume
						})

						local lengthLimit = instance2:GetAttribute("LengthLimit")

						if lengthLimit and v8 then
							TimescaleUtilities.Delay(lengthLimit, function()
								if v8.IsPlaying then
									v8:Stop()
								end
							end)
						end
					end
				elseif instance2:IsA("ParticleEmitter") then
					local emitCount = instance2:GetAttribute("EmitCount") or 1

					if emitCount then
						instance2:Emit(emitCount)
					end
				elseif instance2:IsA("Attachment") and instance2.Name == "Start" then
					Laser:Cast({
						["Start"] = instance2.WorldPosition,
						Pos = position,
						Fade = 90,
						Type = "Bullet",
						Color = BrickColor.new("Cork"),
						Bullet = configuration:GetAttribute("SpecialBullet") or "Normal"
					})
				end
			end
		end
	end

	local v5

	if v3[self.Model.Name] then
		v5 = self:GetLevel() == 5 and 5 or self:GetLevel() < 5 and self:GetLevel() >= 3 and 3 or 0
	else
		v5 = self:GetLevel()
	end

	if v4[self.Model.Name] and v5 == 3 then
		if self.isShootLeft then
			local animation = self:_findAnimation("Fire", "3L")

			if animation then
				animation:Play()
			end

			shootEffects("Left")
			self.isShootLeft = false
		else
			local animation = self:_findAnimation("Fire", "3R")

			if animation then
				animation:Play()
			end

			shootEffects("Right")
			self.isShootLeft = true
		end
	else
		local currentAnimation = self.currentAnimations[v5]

		if currentAnimation then
			currentAnimation:Play()
		else
			local animation = self:_findAnimation("Fire", (tostring(v5)))

			if animation then
				animation:Play()
			end
		end

		shootEffects()
	end
end

function Animator:Initialize()
	self.lastShot = tick() - self.State.Cooldown
	self.currentTarget = nil
	self.currentAnimations = {}

	self.Maid:Mark(function()
		if self._soundPools then
			for _, soundPool in self._soundPools do
				for _, v5 in soundPool do
					v5:destroy()
				end
			end

			self._soundPools = nil
		end
	end)

	self.OnUpgrade:Connect(function()
		if self._soundPools then
			for _, soundPool in self._soundPools do
				for _, v5 in soundPool do
					v5:destroy()
				end
			end

			for k in self._soundPools do
				self._soundPools[k] = nil
			end
		end
	end)

	self:Thread(function()
		self.currentTarget = self:FindTarget()

		if (tick() - self.lastShot) * GameState.TimeScale >= self.State.Cooldown and self.currentTarget then
			self:Fire(self.currentTarget)
		end
	end)
end

return Animator