local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local AbilityAmmoStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AbilityAmmoStore)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)

local PathPlacementCursorController = require(ReplicatedStorage.Client.Controllers.Game.PathPlacementCursorController)
local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local SharedControllerFunctions = require(ReplicatedStorage.Client.Modules.SharedControllerFunctions)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local Animator = {}
Animator.__index = Animator

local v = { Trooper = BrickColor.new("Cyan").Color }

local v2 = { [true] = Color3.fromRGB(12, 239, 255), [false] = Color3.fromRGB(255, 22, 138) }

local function watchValue(getState, fn)
	local v3 = nil
	local v4 = false
	local flag = false
	local heartbeatConnection = nil

	local function disconnect()
		flag = true

		if heartbeatConnection then
			heartbeatConnection:Disconnect()
		end
	end

	local function update()
		if flag then
			return
		end

		local v5 = getState()

		if v4 and v5 == v3 then
			return
		end

		v4 = true
		v3 = v5
		fn(v5, disconnect)
	end

	task.defer(update)
	heartbeatConnection = RunService.Heartbeat:Connect(update)

	return disconnect
end

function Animator:_playSound(childName)
	local sound = self.Model.HumanoidRootPart:FindFirstChild(childName)

	if not (sound and sound:IsA("Sound")) then
		return sound
	end

	local v3 = string.match(sound.SoundId or "", "%d+")
	local id = v3 and tonumber(v3)

	if not id then
		return sound
	end

	self._fireSoundPools = self._fireSoundPools or {}
	local v4 = self._fireSoundPools[id]

	if not v4 then
		v4 = SoundPool.new({
			id = id,
			parent = sound.Parent,
			volume = sound.Volume,
			size = 8,
			audioGroup = "Towers"
		})

		self._fireSoundPools[id] = v4
	end

	v4:play({ playbackSpeed = sound.PlaybackSpeed, volume = sound.Volume })

	return sound
end

function Animator:_playAnimation(p: string, value)
	return self:Animate(p, nil, { value or 0.1 })
end

function Animator:_fireTarget(instance)
	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return
	end

	local torso = instance:FindFirstChild("Torso")
	local head = instance:FindFirstChild("Head")

	local position = torso and torso.Position or primaryPart.Position
	local v3

	if head then
		v3 = head.Position or position
	else
		v3 = position
	end

	self:Face(position)
	SharedControllerFunctions.AimArmsAt(self, position)
	SharedControllerFunctions.AimHeadAt(self, v3)

	self:_playSound(self:GetLevel() < self._maxUpgrades and "Fire" or "MaxFire")

	local color = v[self.Model.Name] or nil

	for i = 1, 2 do
		self:Bullet({
			Start = self.Model.Weapon["Gun" .. i].Handle.Attachment.WorldPosition,
			End = position,
			Size = 0.05,
			Spread = 20,
			Color = color
		})

		EmitterManager.manualEmit(self.Model.Weapon["Gun" .. i].Handle.Attachment)
	end
end

function Animator:_pathPlacement()
	if self._currentPromise then
		self._currentPromise:cancel()
		self._currentPromise = nil
	end

	self._currentPromise = TypedPromise.new(function(callback, callback2, callback3)
		local v3 = Maid.new()

		local function finish(...)
			v3:Sweep()
			self._currentPromise = nil

			callback(...)
		end

		callback3(function()
			self._currentPromise = nil
			v3:Sweep()
		end)

		local v4 = self:GetRange() * self.Replicator:Get("MissileRangeMultiplier")

		local clone = ReplicatedStorage.Assets.Effects.Client.Circle:Clone()
		clone.Size = Vector3.new(0, 0, 0)
		spr.target(clone, 0.6, 4, {
			Size = Vector3.new(v4 * 2, 0, v4 * 2)
		})

		clone.Position = self.BottomPosition
		clone.Parent = workspace:FindFirstChild("Trash") or workspace

		v3:Mark(clone)

		local clone2 = ReplicatedStorage.Assets.Effects.Client.Airstrike_Crosshair:Clone()
		v3:Mark(clone2)
		clone2.Arrow:Destroy()
		clone2.Parent = workspace

		v3:Mark(RunService.RenderStepped:Connect(function(dt)
			local currentPosition = PathPlacementCursorController.CurrentPosition
			clone2.OuterRing.Outer.CFrame *= CFrame.Angles(0, math.rad(90 * dt), 0)
			clone2:PivotTo(CFrame.new(currentPosition) * CFrame.new(0, 0, 0.025))

			local fillColor = v2[(currentPosition - self.BottomPosition).Magnitude <= v4]
			clone2.Highlight.FillColor = fillColor
		end))

		PathPlacementCursorController:Start({ constrainToPath = true, uiEnabled = false })

		v3:Mark(PathPlacementCursorController.OnClicked:Connect(finish))
		v3:Mark(PathPlacementCursorController.Canceled:Connect(function()
			self._currentPromise = nil
			v3:Sweep()
			callback2("cancelled")
		end))
	end)

	return self._currentPromise
end

function Animator:_getMissileAmmo()
	local uid = self.Replicator and self.Replicator:Get("UID")

	if uid ~= nil then
		local v3 = AbilityAmmoStore.getState()["Missile" .. tostring(uid)]

		if v3 and v3.ammo ~= nil then
			return v3.ammo
		end
	end

	local missile = self.AbilityDataReplicator and self.AbilityDataReplicator:Get("Missile")
	return missile and missile.Ammo or nil
end

function Animator:_updateAmmoVisuals()
	if not self.Model.Weapon:FindFirstChild("Pack") then
		return
	end

	local launcher = self.Model.Weapon.Pack.Launcher
	local v3 = self:_getMissileAmmo() or 0

	for _, child in launcher:GetChildren() do
		if tonumber(child.Name) then
			child.Transparency = 1
		end
	end

	for i = 1, v3 do
		if launcher:FindFirstChild((tostring(i))) then
			launcher[tostring(i)].Transparency = 0
		end
	end
end

function Animator:Initialize()
	self._fireAnim = "Left"
	self._maxUpgrades = #self.Model.Upgrades:GetChildren() - 1
	self._missileObjects = {}

	self.AbilityCallbacks = {
		Missile = function()
			local missileAmmo = self:_getMissileAmmo()

			if missileAmmo ~= nil and missileAmmo <= 0 then
				return {}
			end

			local v3, pathName, pathToEnd = self:_pathPlacement():await()

			if v3 then
				return { pathName = pathName, pathToEnd = pathToEnd }
			end

			return false
		end
	}

	self.Executables = {
		Reload = function()
			local v3 = self:_playAnimation("Reload")

			local reloadTime = self.Replicator:Get("ReloadTime")
			local v4 = v3.Length / reloadTime
			v3:AdjustSpeed(v4 * GameState.TimeScale)

			local v5 = self:GetLevel() < self._maxUpgrades and "0_Reload" or "4_Reload"
			local sound = self.Model.HumanoidRootPart:FindFirstChild(v5)

			if sound and sound:IsA("Sound") then
				EasySound.Play({
					id = sound.SoundId,
					parent = sound.Parent,
					audioGroup = "Towers",
					volume = 0.7,
					playbackSpeed = v4 * GameState.TimeScale,
					destroyOnEnd = true
				})
			end
		end,
		MissileHit = function(p)
			local missileObject = self._missileObjects[p.id]

			if missileObject then
				local position = missileObject.Position
				missileObject:Destroy()
				self._missileObjects[p.id] = nil

				EmitterManager.Emit("BigExplosion", CFrame.new(position), p.raidus)
			end
		end,
		MissileVisual = function(data)
			local launcher = self.Model.Weapon.Pack.Launcher

			local v3 = launcher:FindFirstChild((tostring(data.missile)))

			if not v3 then
				for i = 1, data.missile do
					v3 = launcher:FindFirstChild((tostring(i)))

					if v3 then
						break
					end
				end
			end

			if launcher:FindFirstChild("Fire") and launcher.Fire:IsA("Sound") then
				EasySound.Play({
					id = launcher.Fire.SoundId,
					parent = launcher,
					audioGroup = "Towers",
					playbackSpeed = launcher.Fire.PlaybackSpeed,
					destroyOnEnd = true
				})
			end

			EmitterManager.manualEmit(launcher.Start)

			if not v3 then
				return
			end

			local clone = v3:Clone()

			for _, trail in clone:GetDescendants() do
				if trail:IsA("Trail") then
					trail.Enabled = true
				end
			end

			(clone:FindFirstChildWhichIsA("WeldConstraint") or clone:FindFirstChildWhichIsA("Weld")):Destroy()
			clone.Anchored = true
			clone.Transparency = 0

			for _, trail in clone:GetChildren() do
				if trail:IsA("Trail") then
					trail.Enabled = true
				end
			end

			local size2 = clone.Size * 5

			clone.Size *= 3

			clone.Parent = workspace

			self._missileObjects[data.id] = clone

			local total = 0
			local duration = data.duration
			local position = v3.Position
			local v4 = v3.CFrame.UpVector * 15
			local v5 = v3.Position + v3.CFrame.UpVector * 2
			local v6 = v5

			local heartbeatConnection = nil
			heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
				total += dt * GameState.TimeScale / duration

				if total > 1 then
					local sound = Instance.new("Sound")
					sound.SoundId = "rbxassetid://95646540843028"
					sound.Volume = 1.1
					sound.SoundGroup = SoundService.Towers
					sound.Parent = clone
					sound.PlayOnRemove = true

					local sound2 = Instance.new("Sound")
					sound2.SoundId = "rbxassetid://101356378534341"
					sound2.Volume = 1.1
					sound2.SoundGroup = SoundService.Towers
					sound2.Parent = clone
					sound2:Play()
					sound2.Ended:Connect(function()
						sound2:Destroy()
					end)

					local rotation = clone.CFrame.Rotation
					clone.CFrame = CFrame.new(data.endPosition) * rotation * CFrame.Angles(
						math.rad((math.random(-20, 20))),
						0,
						(math.rad((math.random(-20, 20))))
					)

					local size = clone.Size
					clone.Size = size2

					spr.target(clone, 0.3, 2.5, { Size = size })

					heartbeatConnection:Disconnect()
				else
					local v7 = math.sin(total * 3.141592653589793)
					local v8 = math.cos(total * 3.141592653589793 / 2)

					local v9 = position + (data.endPosition - position) * total + v4 * v7

					local v10 = CFrame.new(v5, v9) * CFrame.Angles(0, 0, 3.141592653589793 * total * 2) * CFrame.new(v7 * v8 * 5, 0, 0)

					clone.CFrame = CFrame.new(v6, v10.Position) * CFrame.Angles(-1.5707963267948966, 0, 0)

					v5 = v9
					v6 = v10.Position
				end
			end)
		end
	}

	self.OnUpgrade:Connect(function()
		self:_updateAmmoVisuals()

		if self._inADS and self._currentADS then
			self._currentADS:Stop()
			self._currentADS = self:_playAnimation("Ads")
		end
	end)

	self.Maid:Mark(function()
		for _, missileObject in self._missileObjects do
			missileObject:Destroy()
		end
	end)

	self.Maid:Mark(self.AbilityDataReplicator:GetStateChangedSignal("Missile"):Connect(function()
		self:_updateAmmoVisuals()
	end))

	local v3 = "Missile" .. tostring(self.Replicator:Get("UID"))
	local v4 = self:_getMissileAmmo()
	self.Maid:Mark(watchValue(AbilityAmmoStore.getState, function(p)
		local v5 = p[v3]
		local ammo = v5 and v5.ammo

		if ammo == v4 then
			return
		end

		v4 = ammo
		self:_updateAmmoVisuals()
	end))

	self.Maid:Mark(RunService.Heartbeat:Connect(function(dt)
		if not self._tick then
			return
		end

		if self._tick > 0 then
			self._tick -= dt * GameState.TimeScale
		end

		if self._tick <= 0 and self._inADS then
			self._inADS = false
			self:_playSound("AdsIdle")
			self:_playAnimation("Holster")
			self._currentADS:Stop()
		end
	end))

	self:Thread(function()
		local target = self:FindTarget()

		if target then
			self:_fireTarget(target)

			if not self._inADS then
				self._inADS = true
				self._currentADS = self:_playAnimation("Ads")
			end

			self._tick = 3
			self._currentFire = self:_playAnimation("Fire", 0)
			self:Delay(self:GetCooldown())
			self._currentFire:Stop()
		end
	end)

	SharedControllerFunctions.RegisterJoints(self, {
		self.Model.Torso["Right Shoulder"],
		self.Model.Torso["Left Shoulder"]
	})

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
	end)
end

return Animator