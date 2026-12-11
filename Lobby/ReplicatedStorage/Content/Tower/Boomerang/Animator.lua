local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local ArcPath = require(ReplicatedStorage.Shared.Modules.ArcPath)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)
local Sounds = require(script.Parent.Sounds)
local TimeField = require(ReplicatedStorage.Shared.Modules.TimeField)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local Animator = {}
Animator.__index = Animator

local random = Random.new()

local function getClosestAsset(instance, level: number)
	local closestAsset = nil

	for i = 0, level do
		local folder = instance:FindFirstChild((tostring(i)))

		if folder and folder:IsA("Folder") then
			closestAsset = folder
		end
	end

	return closestAsset
end

function Animator:_aim()
	if self._throwing then
		return
	end

	self._aiming = true

	local v = self:Animate("Windup")
	local v2 = nil
	self._aimingMaid:Mark(v.Stopped:Once(function()
		v2 = self:Animate("Windup_Idle", nil, { 0 })
	end))

	self._aimingMaid:Mark(function()
		v:Stop()

		if v2 then
			v2:Stop()
		end
	end)

	self._aimingMaid:Mark(task.spawn(function()
		local v3 = self:FindTarget()

		while self._aiming and v3 and v3.Parent and v3:IsDescendantOf(workspace) do
			local position = v3.PrimaryPart and v3.PrimaryPart.Position or v3.Position

			if math.isfinite(position.X) and math.isfinite(position.Y) and math.isfinite(position.Z) then
				self:Face(position)
			end

			task.wait()
			v3 = self:FindTarget()
		end
	end))
end

function Animator:_stopAttacking()
	self._aiming = false
	self._aimingMaid:Sweep()
end

function Animator:_attackAnimation()
	self._attackAnimationInstance = self:Animate("Attack")
	self._attackLoopHold = self:Animate("Attack_Idle")
end

function Animator:_catch()
	if self._attackLoopHold then
		self._attackLoopHold:Stop(0)
		self._attackLoopHold = nil
	end

	if self._attackAnimationInstance then
		self._attackAnimationInstance:Stop(0)
		self._attackAnimationInstance = nil
	end

	self:Animate("Catch", nil, { 0 })

	TimescaleUtilities.Delay(0.1, function()
		self._throwing = false
	end)

	self:_playSound("Catch")
end

function Animator:_getSound(p)
	local level = self:GetLevel()

	local sound = nil
	local sound2 = self._sounds[p]

	if sound2 then
		for i = 0, level do
			if sound2[i] then
				sound = sound2[i]
			end
		end
	end

	return sound
end

function Animator:_playSound(p, parent)
	local sound = self:_getSound(p)

	if sound then
		if parent then
			local clone = sound:Clone()
			clone.Parent = parent
			clone:Play()
			clone.PlaybackSpeed = random:NextNumber(0.9, 1.1)
			TimescaleUtilities.CleanUp(clone, 5)
		else
			sound:Play()
		end
	end
end

function Animator:_getBlade()
	local level = self:GetLevel()
	local closestAsset = getClosestAsset(self._assets.Blades, level)

	return closestAsset and closestAsset:GetChildren()[math.random(1, #closestAsset:GetChildren())]:Clone()
end

function Animator:_getHitEffect()
	local level = self:GetLevel()
	local closestAsset = getClosestAsset(self._assets.HitEffects, level)

	return closestAsset and closestAsset:GetChildren()[math.random(1, #closestAsset:GetChildren())]:Clone()
end

function Animator:_getRotationFactor(p)
	self._rotationAngle = self._rotationAngle or 0
	self._rotationAngle += p * 2880
	return CFrame.fromOrientation(0, math.rad(self._rotationAngle), 0)
end

function Animator:Initialize()
	self._aiming = false
	self._aimingMaid = Maid.new()
	self._sounds = {}
	self._assets = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("BoomerangAssets"):FindFirstChild(self.Model.Name)
		or ReplicatedStorage:WaitForChild("Assets"):WaitForChild("BoomerangAssets"):FindFirstChild("Default")

	for k, v in Sounds[self.Model.Name] or Sounds.Default do
		for k2, v2 in v do
			local v3, volume

			if typeof(v2) == "table" then
				v3 = v2.id
				volume = v2.volume or 1
			else
				v3 = v2
				volume = 0.5
			end

			local sound = Instance.new("Sound")
			sound.SoundId = "rbxassetid://" .. v3
			sound.Name = k .. "_" .. k2
			sound.Parent = self.Model.PrimaryPart
			sound.SoundGroup = SoundService.Towers
			sound.Volume = volume
			self._sounds[k] = self._sounds[k] or {}
			self._sounds[k][k2] = sound
		end
	end

	self.Executables = {
		HitTarget = function(instance)
			if not (instance and instance.PrimaryPart) then
				return
			end

			local hitEffect = self:_getHitEffect()

			if hitEffect then
				hitEffect:PivotTo(CFrame.new(instance.PrimaryPart.Position))
				hitEffect.Parent = workspace.Trash
				EmitterManager.manualEmit(hitEffect)
				TimescaleUtilities.CleanUp(hitEffect, 3)

				local attachment = Instance.new("Attachment")
				attachment.Parent = workspace.Trash
				attachment.WorldPosition = instance.PrimaryPart.Position

				self:_playSound("Hit", attachment)
				TimescaleUtilities.CleanUp(attachment, 3)
			end
		end,
		ThrowBoomerang = function(data)
			self._throwing = true

			if not data.reverse then
				self:_stopAttacking()
				self:_attackAnimation()
			end

			local v = {}

			for k, point in data.points do
				local target = data.targets[tostring(k)]

				if target and target.Parent then
					table.insert(v, target.PrimaryPart.Position)
				else
					table.insert(v, point)
				end
			end

			local v2 = ArcPath.new(v, data.startTangentUnit, data.endTangentUnit, {
				Resolution = 200,
				ArcAngleStep = 0.1
			})

			local steppedConnection = nil
			local length = v2.Length
			local speed = data.speed
			local total = 0
			local v3 = false
			local v4 = false
			local flag = false

			local v5 = nil

			if v[2] then
				self:Face(v[2])
			end

			local folder = self:_getBlade()
			folder.Parent = workspace.Trash
			local spinRotation = folder:FindFirstChild("SpinRotation", true)

			local sound = self:_getSound("ThrowLoop")
			local clone

			if sound then
				clone = sound:Clone()
				clone.PlaybackSpeed = random:NextNumber(0.9, 1.1)
				clone.Looped = true
				clone.Parent = folder.PrimaryPart
				clone:Play()
			else
				clone = nil
			end

			self:_playSound("Throw")

			local total2 = 0

			local function onUpdate(p)
				total2 += p

				if length <= total then
					if folder then
						if clone then
							clone:Destroy()
						end

						for _, descendant in folder:GetDescendants() do
							if descendant:IsA("BasePart") then
								descendant.Transparency = 1
							end

							if descendant:IsA("ParticleEmitter") then
								descendant.Enabled = false
							end
						end

						TimescaleUtilities.CleanUp(folder, 1)
					end

					if v5 then
						v5:Destroy()
					end

					if steppedConnection then
						steppedConnection:Disconnect()
					end

					if not v3 then
						self:_catch()
					end

					flag = true
				else
					local v6

					if data.reverse then
						v6 = 1 - total / length
					else
						v6 = total / length
					end

					local v7 = total

					if length - 17 <= v7 and not (v4 or data.reverse) then
						v4 = true
						self:Face(v2:getCFrame(0.9), TweenInfo.new(0.3), true)
					end

					local v8 = total

					if length - 1 <= v8 and not (v3 or data.reverse) then
						v3 = true
						self:_catch()
					end

					if TimeField.hasFields() then
						p *= TimeField.scaleAt(v2:getCFrame(v6).Position)
					end

					if folder and folder.PrimaryPart then
						folder.PrimaryPart.CFrame = CFrame.new(v2:getCFrame(v6).Position)

						if spinRotation then
							spinRotation.C1 = self:_getRotationFactor(p)
						end
					end

					if v5 then
						v5.CFrame = v2:getCFrame(v6)
					end

					total += speed * p
				end
			end

			local v6 = ServerTicks.getTime() - data.startTime
			local total3 = 0

			while total3 < v6 do
				total3 += 1 / 60
				onUpdate(1 / 60)
			end

			if flag then
				return
			end

			steppedConnection = RunService.Stepped:Connect(function(_, dt)
				onUpdate(dt * GameState.TimeScale)
			end)
		end
	}

	self:Thread(function()
		local target = self:FindTarget()

		if target and not self._aiming then
			self:_aim()
		elseif not target and self._aiming then
			self:_stopAttacking()
		end
	end)
end

return Animator