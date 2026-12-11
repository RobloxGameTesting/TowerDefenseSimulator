local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local CatRom = require(ReplicatedStorage.Shared.Modules.CatRom)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local OverideSkins = require(script.OverideSkins)
local SkinEffects = require(script.SkinEffects)
local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)
local TimeField = require(ReplicatedStorage.Shared.Modules.TimeField)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local Math = require(ReplicatedStorage.Shared.Modules.Utils.math)

local Animator = {}
Animator.__index = Animator

local v = { "DoorLeft", "DoorRight" }

local function figure8(p, p2, i)
	return p * Math.cos(i) / (1 + Math.sin(i) ^ 2), p2 * Math.sin(i) * Math.cos(i) / (1 + Math.sin(i) ^ 2)
end

local function giveShake(p: number) -- 2 equivalent calls inferred from this helper
	return Math.sin(p * 3) / 2 * 5, Math.cos(p * 3) * 5
end

local v2 = {
	Default = function(object)
		local rotationValue = object._rotationValue
		local height = object._height
		local flightRange = object._flightRange

		local overRide = object._overRide or object.Replicator:Get("CurrentMode") or "Default"

		object._cfs = {}
		object._parts = {}

		if object.Model.Weapon:FindFirstChild("Propeller") then
			object.Model.Weapon.Propeller.Motor.Transform *= CFrame.Angles(0, 0, Math.rad(-1800 * object._delta))
		end

		if overRide == "Default" or object.allowed == false then
			return object.Model.PrimaryPart.CFrame * CFrame.Angles(0, Math.rad(-rotationValue), 0) * (CFrame.new(0, 0, -flightRange) + height * 1.5) * CFrame.Angles(Math.rad(12), Math.rad(-90), 0)
		end

		local time = object:_getTime()

		local splineFromT, v2 = object._spline:GetSplineFromT(time)

		local solveUniformAcceleration = splineFromT:SolveUniformAcceleration(v2)
		local cframe = splineFromT:SolveUniformCFrame(v2)
		local v3 = -cframe:VectorToObjectSpace(solveUniformAcceleration).X * 100
		local v4 = (time <= 0.05 or time >= 0.98) and -0.3 or v3

		return cframe * CFrame.Angles(0, 0, v4)
	end
}

function Animator:_overideName()
	return OverideSkins[self.Model.Name] or self.Model.Name
end

function Animator:_getWeaponConfigValue(childName: string)
	local weapon = self.Model:FindFirstChild("Weapon")
	local configuration = weapon and weapon:FindFirstChildOfClass("Configuration")

	if not configuration then
		return nil
	end

	local child = configuration:FindFirstChild(childName)
	return child and child.Value
end

function Animator:_getWeaponConfigAttribute(attributeName: string)
	local weapon = self.Model:FindFirstChild("Weapon")
	local configuration = weapon and weapon:FindFirstChildOfClass("Configuration")

	if configuration then
		return configuration:GetAttribute(attributeName)
	end

	return nil
end

function Animator:_shootSound(instance)
	local weaponConfigValue = self:_getWeaponConfigValue("FireSound")
	local instance2

	if weaponConfigValue then
		instance2 = weaponConfigValue.Parent
	else
		instance2 = instance.Parent
	end

	local sound = weaponConfigValue or instance:FindFirstChild("Fire")

	if not sound or not sound:IsA("Sound") or sound.SoundId == "" then
		return
	end

	if not (instance2 and (instance2:IsA("BasePart") or instance2:IsA("Attachment"))) then
		instance2 = self.Model.Weapon.Main
	end

	self._fireSoundPools = self._fireSoundPools or {}
	local v3 = self._fireSoundPools[sound]

	if not v3 then
		v3 = SoundPool.new({
			id = sound.SoundId,
			parent = instance2,
			volume = sound.Volume,
			size = 6,
			audioGroup = "Towers"
		})

		self._fireSoundPools[sound] = v3
	end

	v3:play({
		playbackSpeed = (1 + Random.new():NextNumber(-0.2, 0.2)) * GameState.TimeScale,
		volume = sound.Volume
	})
end

function Animator:_getTime()
	local v3 = self._spline:SolveLength() / 9.3
	return self._elaspedTime % v3 / v3
end

function Animator:_getProjectile()
	if self.Model.Weapon:FindFirstChild("Bombs") then
		local v3 = self.Model.Weapon.Bombs:GetChildren()[Math.random(1, #self.Model.Weapon.Bombs:GetChildren())]

		v3.Transparency = 1
		local clone = v3:Clone()
		clone.Transparency = 0
		clone.Anchored = true
		TimescaleUtilities.Delay(1, function()
			v3.Transparency = 0
		end)
		return clone, clone.Position
	elseif self.Model.Weapon:FindFirstChild("DropBomb") then
		self.Model.Weapon.DropBomb.Transparency = 1
		local clone = self.Model.Weapon.DropBomb:Clone()
		clone.Transparency = 0
		clone.Anchored = true
		TimescaleUtilities.Delay(1, function()
			self.Model.Weapon.DropBomb.Transparency = 0
		end)

		return clone
	else
		local clone = self._currentProjectile:Clone()
		clone.Transparency = 0
		return clone
	end
end

function Animator:_toggleDoors(flag: boolean)
	for _, childName in v do
		if not self.Model.Weapon:FindFirstChild(childName) then
			continue
		end

		local motor = self.Model.Weapon[childName].Motor

		local v3 = childName == "DoorLeft" and -1 or 1

		TweenService:Create(motor, TweenInfo.new(0.75, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut), {
			Transform = motor.Transform * CFrame.Angles(0, 0, Math.rad(v3 * 90) * (flag and 1 or -1))
		}):Play()
	end
end

function Animator:_fireEnded(p: number)
	if
		SkinEffects.EXTRA_FIRE_END_SOUNDS[self:_overideName()]
		and SkinEffects.EXTRA_FIRE_END_SOUNDS[self:_overideName()][self:GetLevel()]
	then
		SkinEffects.EXTRA_FIRE_END_SOUNDS[self:_overideName()][self:GetLevel()](self, p)
	end
end

function Animator:_fireEffect(p, p2)
	if
		SkinEffects.SHOOT_SOUNDS[self:_overideName()]
		and SkinEffects.SHOOT_SOUNDS[self:_overideName()][self:GetLevel()]
	then
		SkinEffects.SHOOT_SOUNDS[self:_overideName()][self:GetLevel()](self, p)
	else
		self:_shootSound(p)
	end

	local v3 = SkinEffects.BULLET[self:_overideName()]

	if v3 then
		v3(self, self:GetLevel(), p, p2)
	else
		self:Bullet({ ["Start"] = p.WorldPosition, End = p2, Spread = 50, Speed = 140 })
	end

	EmitterManager.manualEmit(p, "ParticleEmitter")
end

function Animator:_fire(instance)
	self._fireNum += 1

	local v3 = self:_getWeaponConfigValue(`Start{self._fireNum}`)

	if not v3 then
		v3 = self:_getWeaponConfigValue("Start1")

		if v3 or self._fireNum > self._limit then
			self._fireNum = 1
		end
	end

	local attachment = v3 or self.Model.Weapon.Main:FindFirstChild(`Gun-Shoot{self._fireNum}`)

	if attachment and attachment:IsA("Attachment") then
		self:_fireEffect(attachment, instance.PrimaryPart.Position)
	end

	self:Delay(self.State.Cooldown)
end

function Animator:_bomb(state)
	self:_toggleDoors(true)
	local weaponConfigAttribute = self:_getWeaponConfigAttribute("Explosion")
	local projectile, v3 = self:_getProjectile()

	if v3 then
		state.startPosition = projectile.Position
	end

	local sound = self:_getWeaponConfigValue("BombDropSound") or self.Model.Weapon.Main:FindFirstChild("Bomb Drop")

	if sound and sound:IsA("Sound") and sound.SoundId ~= "" then
		local parent = sound.Parent or self.Model.Weapon.Main
		EasySound.Play({
			id = sound.SoundId,
			parent = parent,
			volume = sound.Volume,
			playbackSpeed = (1 + Random.new():NextNumber(-0.1, 0.1)) * GameState.TimeScale,
			audioGroup = "Towers",
			destroyOnEnd = true
		})
	end

	projectile:PivotTo(CFrame.new(state.startPosition))
	projectile.Parent = workspace

	ItemDrop.Drop(
		state.startPosition,
		state.endPosition,
		projectile,
		state.dtMultiplier,
		state.gravity,
		state.velocity,
		function(_, p, p2)
			return CFrame.new(p2, p).Rotation
		end
	):andThen(function()
		projectile:Destroy()

		if weaponConfigAttribute then
			EmitterManager.Emit(weaponConfigAttribute, CFrame.new(state.endPosition), state.radius * 2)
		else
			EffectsController.Explosion({ Position = state.endPosition, Radius = state.radius })
		end

		TimescaleUtilities.Delay(1, function()
			if not self.Model.Parent then
				return
			end

			self:_toggleDoors(false)
		end)
	end)
end

function Animator:_transitionMode(p)
	local function fn()
		local v3 = self.Model.FlightPos.Position * Vector3.new(1, 0, 1)
		local v4 = self._spline:SolveUniformPosition(0) * Vector3.new(1, 0, 1)

		local magnitude = (v3 - v4).Magnitude

		while magnitude > 1 and p ~= self.Replicator:Get("FullyIn") do
			magnitude = (self.Model.FlightPos.Position * Vector3.new(1, 0, 1) - v4).Magnitude
			RunService.Stepped:Wait()
		end
	end

	self:toggleFigure8(p == "Figure8")

	if p == "Default" then
		self._overRide = "Figure8"
		fn()
		self._elaspedTime = 1.9
		self._overRide = nil
	end

	if p == "Figure8" then
		self.allowed = false
		fn()
		self._elaspedTime = 0
		self.allowed = true
	end
end

function Animator:_initializePoints()
	if self._spline then
		self._spline:Destroy()
		self._spline = nil
	end

	local v3 = {}

	for i = 0, Math.pi * 2, 0.01 do
		local v4, v5 = figure8(10, 15, i)
		table.insert(v3, self.Model:GetPivot() * CFrame.new(v4, 0, v5) + self._height * 1.5)
	end

	self._spline = CatRom.new(v3, 0.5, 0)
end

function Animator:_updateProjectile()
	local bomb = self.Model.Weapon:FindFirstChild("Bomb")

	if bomb then
		self._currentProjectile = bomb:Clone()
		bomb:Destroy()
	end
end

function Animator:Initialize()
	self._propRotation = CFrame.new()
	self._rotationValue = 0
	self._fireNum = 0
	self._limit = 0
	self._speedMultiplier = 1
	self._targetSpeedMultiplier = 1
	self._lastElasped = 0
	self._fireTime = 0
	self._firing = false

	self._flightRange = self.Replicator:Get("FlightRange") / 2
	self._height = self.Replicator:Get("Height")

	self:_initializePoints()

	if self.FBXModel then
		local fly = self.Model.Animations:FindFirstChild("Fly")
		local animator = self.Model:FindFirstChildWhichIsA("Animator", true)

		if fly and fly:IsA("Animation") and animator then
			Animation.new({
				Target = animator,
				Track = fly,
				IgnorePriority = true,
				IsPersistent = true,
				Entity = { TimeScaled = true },
				Properties = { Looped = true }
			}):Play()
		elseif fly and fly:IsA("Folder") then
			local v3 = self:Animate("Fly")

			if self:GetLevel() < 5 then
				local onUpgradeConnection = nil
				onUpgradeConnection = self.OnUpgrade:Connect(function(p)
					if p < 5 then
						return
					end

					if v3 then
						v3:Stop()
					end

					self:Animate("Fly")
					onUpgradeConnection:Disconnect()
				end)
				self.Maid:Mark(onUpgradeConnection)
			end
		end
	end

	function self:_setFlightCFrame(cframe: CFrame)
		local v3, v4 = giveShake(self._elaspedTime) -- inferred equivalent call
		local v5 = cframe * (CFrame.new(0, v4 / 50, 0) * CFrame.Angles(Math.rad(v3), 0, Math.rad(v4)))

		if self._elaspedTime - self._lastElasped < 0 then
			v5 *= CFrame.Angles(0, Math.rad(180), 0)
		end

		table.insert(self._cfs, v5)
		table.insert(self._parts, self.Model.FlightPos)
		workspace:BulkMoveTo(self._parts, self._cfs, Enum.BulkMoveMode.FireCFrameChanged)
	end

	self.Maid:Mark(GameState.Replicator:GetStateChangedSignal("TimeScale"):Connect(function()
		if self._idleLoop and self._idleLoop.SetPlaybackSpeed then
			self._idleLoop:SetPlaybackSpeed(1 * GameState.TimeScale)
		end
	end))

	function self:_updateLevel(p)
		self._limit = 0

		if self._idleLoop then
			EasySound.Destroy(self._idleLoop)
			self._idleLoop = nil
		end

		local idle = self.Model.Weapon.Main:FindFirstChild("Idle")

		if idle and idle:IsA("Sound") and idle.SoundId ~= "" then
			self._idleLoop = EasySound.Create({
				id = idle.SoundId,
				parent = self.Model.Weapon.Main,
				volume = idle.Volume,
				playbackSpeed = 1,
				looped = true,
				audioGroup = "Towers"
			})

			self._idleLoop:Play()
		end

		for _, part in self.Model.Upgrades:GetDescendants() do
			local v3 = string.find(part.Name, "Face") and part:IsA("BasePart")
			local decal = v3 and part:FindFirstChildWhichIsA("Decal")

			if not (v3 and decal) then
				continue
			end

			if part:GetAttribute("Level") == p then
				decal.Transparency = 0
			else
				decal.Transparency = 1
			end
		end

		for _, descendant in self.Model.Weapon.Main:GetDescendants() do
			if string.find(string.lower(descendant.Name), "gun-") and descendant:IsA("Attachment") then
				self._limit += 1
			end

			if not (descendant:IsA("Light") or descendant:IsA("ParticleEmitter") and descendant.Parent.Name == "Effect") then
				continue
			end

			descendant.Enabled = true
		end

		self:_updateProjectile()
	end

	self.OnUpgrade:Connect(function()
		if self._fireSoundPools then
			for _, fireSoundPool in self._fireSoundPools do
				fireSoundPool:destroy()
			end

			for k in self._fireSoundPools do
				self._fireSoundPools[k] = nil
			end
		end

		self:_updateLevel(self:GetLevel())
	end)

	self:_updateLevel(self:GetLevel())

	local spawnTime = self.Replicator:Get("SpawnTime")

	self._elaspedTime = 0 + (workspace:GetServerTimeNow() - spawnTime) * GameState.TimeScale

	self.Maid:Mark(RunService.Stepped:Connect(function(_, dt)
		local delta = dt * (self._speedMultiplier * GameState.TimeScale)

		if self._lastCFrame and TimeField.hasFields() then
			delta *= TimeField.scaleAt(self._lastCFrame.Position)
		end

		self._delta = delta

		if self.Replicator:Get("Reversed") then
			self._elaspedTime -= delta
		else
			self._elaspedTime += delta
		end

		self._speedMultiplier = Math.lerp(self._speedMultiplier, self._targetSpeedMultiplier, 1.5 * delta)
		self._rotationValue = self._elaspedTime * 45 % 360
		local lastCFrame

		if v2[self.Model.Name] then
			lastCFrame = v2[self.Model.Name](self)
		else
			lastCFrame = v2.Default(self)
		end

		self:_setFlightCFrame(lastCFrame)
		self._lastCFrame = lastCFrame
		self._lastElasped = self._elaspedTime
	end))

	self.Replicator:GetStateChangedSignal("currentElasped"):Connect(function()
		task.defer(function()
			local currentElasped = self.Replicator:Get("currentElasped")

			if Math.abs(currentElasped - self._elaspedTime) > 0.2 then
				self._elaspedTime = currentElasped + (workspace:GetServerTimeNow() - self.Replicator:Get("started")) * GameState.TimeScale
			end
		end)
	end)

	self.Replicator:GetStateChangedSignal("SpeedMultiplier"):Connect(function()
		self._targetSpeedMultiplier = self.Replicator:Get("SpeedMultiplier")
	end)

	self._targetSpeedMultiplier = self.Replicator:Get("SpeedMultiplier")

	self.Executables = {
		Bomb = function(p)
			self:_bomb(p)
		end
	}

	self.Replicator:GetStateChangedSignal("CurrentMode"):Connect(function()
		if self._thread then
			task.cancel(self._thread)
		end

		self._thread = task.spawn(function()
			self:_transitionMode(self.Replicator:Get("CurrentMode"))
		end)
	end)

	self.Replicator:GetStateChangedSignal("Position"):Connect(function()
		self:_initializePoints()
	end)

	self:Thread(function()
		local target = self:FindTarget()

		if target then
			if not self._firing then
				self._firing = true
				self._fireTime = tick()
			end

			self:_fire(target)
		elseif self._firing then
			self._firing = false
			self:_fireEnded(tick() - self._fireTime)
		end
	end)
end

function Animator.PreviewPlacement(_, p)
	local total = 0

	local cframe = CFrame.new()

	if p.model.Weapon:FindFirstChild("Bomb") then
		p.model.Weapon.Bomb:Destroy()
	end

	p.maid:Mark(RunService.Stepped:Connect(function(_, dt)
		local v3, v4 = giveShake(total) -- inferred equivalent call
		local v5 = {}
		local flightPos = {}

		local v6 = dt * GameState.TimeScale

		total += v6

		local v7 = total * 45 % 360

		cframe *= CFrame.Angles(0, 0, Math.rad(-1800 * v6))

		if p.model.Weapon:FindFirstChild("Propeller") then
			p.model.Weapon.Propeller.Motor.Transform *= CFrame.Angles(0, 0, Math.rad(1440 * v6))
		end

		table.insert(
			v5,
			CFrame.new(p.model.PrimaryPart.Position) * CFrame.Angles(0, Math.rad(-v7), 0) * (CFrame.new(0, 0, -10) + Vector3.new(0, 9, 0)) * CFrame.Angles(Math.rad(12), Math.rad(-90), 0) * CFrame.Angles(Math.rad(v3), 0, Math.rad(v4))
		)
		table.insert(flightPos, p.model.FlightPos)

		workspace:BulkMoveTo(flightPos, v5, Enum.BulkMoveMode.FireCFrameChanged)
	end))
end

function Animator:Remove()
	self._spline:Destroy()

	if self._idleLoop then
		EasySound.Destroy(self._idleLoop)
		self._idleLoop = nil
	end

	if self._fireSoundPools then
		for _, fireSoundPool in self._fireSoundPools do
			fireSoundPool:destroy()
		end

		self._fireSoundPools = nil
	end
end

return Animator