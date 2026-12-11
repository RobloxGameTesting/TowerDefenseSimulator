local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")

local CameraController = require(script.CameraController)
local CameraSpring = require(script.CameraSpring)
local ClientAtoms = require(ReplicatedStorage.Shared.Modules.ClientAtoms)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local CrosshairStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.CrosshairStore)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local HitmarkerStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.HitmarkerStore)
local KeybindsStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.KeybindsStore)
local LockedAbilties = require(script.LockedAbilties)

local LockedAbilitiesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.LockedAbilitiesStore)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TowerAmmoStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.TowerAmmoStore)
local UpgradesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.UpgradesStore)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)
local Keybinds = require(script.Keybinds)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local Animator = {}
Animator.__index = Animator

local create = Create("Sound", { SoundId = "rbxassetid://74643671307263", Volume = 0.6 })

local random = Random.new()

local channel = NewNetwork.Channel("GatlingGun")

local function lerp(p, p2, p3)
	return p + (p2 - p) * p3
end

local function worldCFrameToC0ObjectSpace(data, cframe) -- 2 equivalent calls inferred from this helper
	local cframe2 = data.Part1.CFrame
	local c1 = data.C1
	local c0 = data.C0
	local v = c0 * c1:Inverse() * cframe2:Inverse() * cframe * c1
	return v - v.Position + c0.Position
end

function Animator:_emit(instance)
	for _, emitter in instance:GetChildren() do
		if emitter:IsA("ParticleEmitter") then
			emitter:Emit(emitter:GetAttribute("EmitCount"))
		end
	end
end

function Animator:_updateHumanRig(p)
	if not self.Model.Character:FindFirstChild("HumanoidRootPart") then
		return
	end

	local rightShoulder = self.Model.Character.Torso["Right Shoulder"]
	local leftShoulder = self.Model.Character.Torso["Left Shoulder"]

	local gripL = self.Model.Weapon.Main.Handle.GripL
	local gripR = self.Model.Weapon.Main.Handle.GripR

	local leftArm = self.Model.Character["Left Arm"]
	local rightArm = self.Model.Character["Right Arm"]

	leftShoulder.C0 = worldCFrameToC0ObjectSpace( -- inferred equivalent call
		leftShoulder,
		CFrame.lookAt(leftArm.Position, gripL.WorldPosition, Vector3.new(0, 1, 0))
	) * CFrame.Angles(0, 0, -1.5707963267948966)

	rightShoulder.C0 = worldCFrameToC0ObjectSpace( -- inferred equivalent call
		rightShoulder,
		CFrame.lookAt(rightArm.Position, gripR.WorldPosition, Vector3.new(0, 1, 0))
	) * CFrame.Angles(0, 0, 1.5707963267948966)

	local cframe = self.Model.Weapon.Goal.CFrame

	local v = (cframe.Position - self.Model.Character.HumanoidRootPart.Position).Magnitude * 15

	local objectSpace = self.Model.Character.HumanoidRootPart.CFrame:ToObjectSpace(cframe)

	local flag = true

	if self._alreadySit then
		self._characterAnimations.Walk.Left:AdjustWeight(0)
		self._characterAnimations.Walk.Right:AdjustWeight(0)
		flag = false
	else
		self._characterAnimations.Walk.Left:AdjustSpeed((math.clamp(v, 0, 4)))
		self._characterAnimations.Walk.Right:AdjustSpeed((math.clamp(v, 0, 4)))

		if objectSpace.X > 0 then
			self._characterAnimations.Walk.Left:AdjustWeight(0)
			self._characterAnimations.Walk.Right:AdjustWeight(v)
		else
			self._characterAnimations.Walk.Left:AdjustWeight(v)
			self._characterAnimations.Walk.Right:AdjustWeight(0)
		end
	end

	if flag then
		cframe = self._characterGoal:Lerp(cframe, 5 * p)
	end

	self._characterGoal = cframe

	self.Model.Character.HumanoidRootPart.CFrame = self._characterGoal
end

function Animator:_wind()
	local windState = self.Replicator:Get("WindState")

	if not self._barrels or not windState or windState.Duration <= 0 then
		return
	end

	local direction = windState.Direction
	local function updateProgress(): boolean
		local v = math.max(0, workspace:GetServerTimeNow() - windState.StartedAt) * windState.Rate / windState.Duration

		local percent = windState.Percent

		if direction ~= "up" then
			v = -v
		end

		self._windPercent = math.clamp(percent + v, 0, 1)
		self._allowedToFire = self._windPercent == 1

		if direction == "up" then
			return self._windPercent == 1
		end

		return self._windPercent == 0
	end

	local v = updateProgress()
	local v2 = direction ~= self._currentDirection

	self._windMaid:Sweep()
	self._currentDirection = direction

	local barrel = self._barrels[self._currentBarrel]

	if v2 then
		self._windSoundMaid:Sweep()
	end

	if v2 and barrel and barrel:FindFirstChild("Start") then
		if direction == "up" and not v then
			barrel.Start:Play()
			self._windSoundMaid:Mark(barrel.Start.Ended:Once(function()
				if not self._allowedToFire then
					return
				end

				barrel.Start:Stop()
				barrel.Spin:Play()
			end))
		elseif direction == "up" then
			barrel.Spin:Play()
		else
			barrel.Start:Stop()
			barrel.Spin:Stop()

			if not v then
				barrel.Slow:Play()
			end
		end
	end

	if v then
		return
	end

	self._windMaid:Mark(RunService.Stepped:Connect(function()
		local v3 = direction == "up" and self:FindTarget()

		if v3 then
			self:_aim(v3.PrimaryPart.Position, true)
		end

		if updateProgress() then
			self._windMaid:Sweep()
		end
	end))
end

function Animator:_fire(p)
	local barrel = self._barrels[self._currentBarrel]

	if not barrel then
		return
	end

	self._fireTick = tick()

	self._currentBarrel += 1

	if self._currentBarrel > #self._barrels then
		self._currentBarrel = 1
	end

	self:_emit(barrel.Fire)

	local sound = barrel.Fire:FindFirstChild("Sound")
	local fireLoop = barrel:FindFirstChild("FireLoop")

	if sound and sound:IsA("Sound") then
		self._soundPools = self._soundPools or {}
		local v = self._soundPools[sound]

		if not v then
			local v2 = string.match(sound.SoundId or "", "%d+")
			local id = v2 and tonumber(v2)

			if id then
				v = SoundPool.new({
					id = id,
					parent = barrel,
					volume = sound.Volume,
					size = 8,
					audioGroup = "Towers",
					timeScaled = true
				})

				self._soundPools[sound] = v
			end
		end

		if v then
			v:play({
				playbackSpeed = sound.PlaybackSpeed * random:NextNumber(0.95, 1.05),
				volume = sound.Volume
			})
		end
	end

	if fireLoop and fireLoop:IsA("Sound") then
		self._barrelLoopPlayers = self._barrelLoopPlayers or {}

		if not self._barrelLoopPlayers[barrel] then
			local playbackSpeed = fireLoop:GetAttribute("PlaybackSpeed") or fireLoop.PlaybackSpeed
			local v = EasySound.Create({
				id = fireLoop.SoundId,
				parent = barrel,
				audioGroup = "Towers",
				looped = true,
				playbackSpeed = playbackSpeed,
				timeScaled = true
			})

			v:Play()
			self._barrelLoopPlayers[barrel] = v
		end
	end

	local v = nil

	for i = 0, self:GetLevel() do
		if self._characterAnimations.Fire[tostring(i)] then
			v = i
		end
	end

	self._characterAnimations.Fire[tostring(v)]:Play(0)

	local v2 = self.Replicator:Get("MaxAmmo") / 2.5
	local ammo = self.Replicator:Get("Ammo")

	if ammo <= v2 then
		Create("EqualizerSoundEffect", {
			LowGain = 0 + -5 * (1 - ammo / v2),
			HighGain = 0 + 8 * (1 - ammo / v2),
			MidGain = 0 + -5 * (1 - ammo / v2),
			Parent = barrel
		})

		local dry = barrel:FindFirstChild("Dry")

		if dry and dry:IsA("Sound") then
			self._soundPools = self._soundPools or {}
			local v3 = self._soundPools[dry]

			if not v3 then
				local v4 = string.match(dry.SoundId or "", "%d+")
				local id = v4 and tonumber(v4)

				if id then
					v3 = SoundPool.new({
						id = id,
						parent = barrel,
						volume = dry.Volume,
						size = 3,
						audioGroup = "Towers",
						timeScaled = true
					})

					self._soundPools[dry] = v3
				end
			end

			if v3 then
				local v4 = { playbackSpeed = dry.PlaybackSpeed, volume = 0 }
				local volume = dry.Volume
				local v5 = 1 - ammo / v2
				v4.volume = 0 + (volume - 0) * v5
				v3:play(v4)
			end
		end
	end

	spr.stop(barrel.Spring)

	spr.target(barrel.Spring, 0.4, 8, {
		C1 = self._c0s[barrel] * CFrame.new(0, 0, 0.4)
	})

	TimescaleUtilities.Delay(0.05, function()
		if not barrel.Parent then
			return
		end

		spr.target(barrel.Spring, 0.4, 8, { C1 = self._c0s[barrel] })
	end)

	self:Bullet({
		["Start"] = barrel.Fire.WorldPosition,
		End = p,
		Spread = CrosshairStore.getState().spread,
		Speed = 140
	})

	self._recoilModelSpring:shove((Vector3.new(random:NextNumber(-0.3, 0.3), 20, 0)))
end

function Animator:_aim(p, flag: boolean)
	if not p or self._updatingRig then
		return
	end

	self._goalPosition = p

	local weapon = self.Model:FindFirstChild("Weapon")
	local weaponMain = weapon and weapon:FindFirstChild("Main")

	if not weaponMain then
		return
	end

	p = flag and self._aimPosition or p
	local pivot = weaponMain:GetPivot()

	local cframe = CFrame.new(pivot.Position, p) * CFrame.Angles(
		0,
		-math.rad(CameraController.RollValue.X),
		(math.rad(CameraController.RollValue.X))
	)

	local _, v = cframe:ToEulerAnglesYXZ()
	local _, v2 = self.Model.HumanoidRootPart.CFrame:ToEulerAnglesYXZ()

	local recoilPosition = self._recoilPosition

	self.Model.Weapon.Main:PivotTo(cframe * CFrame.Angles(math.rad(recoilPosition.Y), recoilPosition.X, 0))

	if self.Model.Weapon:FindFirstChild("Tilt") then
		local pivot2 = self.Model.Weapon.Tilt:GetPivot()
		local tilt = self._cframeData.tilt

		local v3 = tilt and CFrame.new(pivot2.Position) * (tilt - tilt.Position)

		self.Model.Weapon.Tilt:PivotTo(v3 * CFrame.Angles(0, 0, -v + v2))
	end

	self._lastPosition = p
end

function Animator._replicatePosition(_, vector3: Vector3)
	channel:fireUnreliableServer("ReplicateAimPosition", vector3)
end

function Animator:_toggleFPS(p)
	local shoppingGui = Players.LocalPlayer.PlayerGui:FindFirstChild("ShoppingGui")

	if shoppingGui then
		shoppingGui.Enabled = false
	end

	if p then
		UpgradesStore.reset()
	end

	for _, descendant in self.Model.Character:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.LocalTransparencyModifier = p and 1 or 0
		end

		if descendant:IsA("Decal") then
			descendant.Transparency = p and 1 or 0
		end
	end
end

function Animator:_fireGun()
	local canFire = self.Replicator:Get("Minigun") and self.Replicator:Get("CanFire")

	if not self.Replicator:Get("Minigun") or canFire then
		self:_fire(CameraController.position)

		CrosshairStore.addSpread(self.Stats.Attributes.SpreadAdd or 10)
		CameraController.recoil(self.Stats.Attributes.Recoil or 0.03)
	end

	local position = CameraController.result and CameraController.result.Position or CameraController.position

	if position then
		channel:fireServer("Fire", position, workspace:GetAttribute("Sync"), workspace:GetServerTimeNow())
	end

	self:Wait(self:GetCooldown())
end

function Animator:_updateRig()
	local level = self:GetLevel()

	if not self.Model.Upgrades:FindFirstChild((tostring(level))) then
		return
	end

	local cframeData = {
		main = self.Model.Weapon.Main:GetPivot(),
		tilt = 0
	}
	local tilt

	if self.Model.Weapon:FindFirstChild("Tilt") then
		tilt = self.Model.Weapon.Tilt:GetPivot() or nil
	end

	cframeData.tilt = tilt
	self._cframeData = cframeData

	self._barrels = {}
	self._c0s = {}
	self._currentBarrel = 1

	for _, part in self.Model.Weapon:GetDescendants() do
		if not (part:IsA("BasePart") and string.find(string.lower(part.Name), "barrel")) then
			continue
		end

		table.insert(self._barrels, part)
		self._c0s[part] = part.Spring.C1
	end

	if self.Model.Weapon.Main.Handle:FindFirstChild("Sit") and not self._alreadySit then
		self._alreadySit = true
	end

	local goal = self.Model.Weapon:WaitForChild("Goal", 20)

	if goal then
		goal.Transparency = 1
	end

	local v = 0

	for i = 0, level do
		if self._characterAnimations.Idle[tostring(i)] then
			v = i
		end
	end

	for _, v2 in self._characterAnimations.Idle do
		v2:Stop(0)
	end

	self._characterAnimations.Idle[tostring(v)]:Play(0)
end

function Animator:_toggleAmmo(p)
	TowerAmmoStore.setEnabled(p)
end

function Animator:_toggleBinds(p)
	if not p then
		KeybindsStore.setEnabled(false)

		return
	end

	local inputType = self:_getInputType()

	KeybindsStore.setInputType(inputType)

	KeybindsStore.setBinds(Keybinds(inputType, self))
	KeybindsStore.setEnabled(true)
end

function Animator:_canShoot(): boolean
	return self.Replicator:Get("Ammo") > 0 and self.Replicator:Get("Reloading") == false
end

function Animator:_getInputType(): boolean | string
	local gamepadEnabled = UserInputService.GamepadEnabled
	local touchEnabled = UserInputService.TouchEnabled

	if gamepadEnabled then
		return "Console"
	end

	if touchEnabled then
		return "Mobile"
	end

	return not (gamepadEnabled or touchEnabled) and "PC"
end

function Animator:_isFirstPerson(): boolean
	return not (self._isOwner or not self.Replicator:Get("FPS"))
end

function Animator:_toggleLockedAbilities(flag: boolean)
	local lockedAbiltySet = {}

	if flag then
		for _, lockedAbilty in pairs(LockedAbilties) do
			lockedAbiltySet[lockedAbilty] = true
		end
	end

	LockedAbilitiesStore.set(lockedAbiltySet)
end

function Animator:_updateAmmo()
	if not self._FPSEnabled then
		return
	end

	TowerAmmoStore.setAmmo(self.Replicator:Get("Ammo"))
	TowerAmmoStore.setMaxAmmo(self.Replicator:Get("MaxAmmo"))
	TowerAmmoStore.setReloading(self.Replicator:Get("Reloading"))
end

function Animator:Initialize()
	self._updatingRig = true
	self._windPercent = self.Replicator:Get("WindPercent") or 0
	self._goalPosition = (self.Model.HumanoidRootPart.CFrame * CFrame.new(0, 0, -2)).Position
	self._aimPosition = self._goalPosition
	self._currentDirection = nil
	self._windMaid = Maid.new()
	self._windSoundMaid = Maid.new()

	self._barrelLoopPlayers = {}

	local character = self.Model:WaitForChild("Character")

	while #character:WaitForChild("Animations"):GetDescendants() < 9 do
		RunService.Heartbeat:Wait()
	end

	self.Maid:Mark(self._windMaid)
	self.Maid:Mark(self._windSoundMaid)

	self._isOwner = self.Replicator:Get("OwnerId") == Players.LocalPlayer.UserId

	self._defaultY = self.Model:WaitForChild("Character").PrimaryPart.Position.Y
	self._characterGoal = self.Model:WaitForChild("Character").PrimaryPart.CFrame
	self._recoilModelSpring = CameraSpring:new(5, 50, 4, 8)

	self.AbilityCallbacks = {
		FPS = function(_, fpsEnabled)
			if fpsEnabled == nil then
				fpsEnabled = nil
			end

			if fpsEnabled == nil then
				fpsEnabled = not self._FPSEnabled
			end

			if fpsEnabled and not self._FPSEnabled and ClientAtoms.cloneTowerAtom().blockOtherAbilities == true then
				return false
			end

			self._FPSEnabled = fpsEnabled

			if GameState.Replicator:Get("GameOver") then
				self._FPSEnabled = false
			end

			self:_toggleFPS(self._FPSEnabled)

			CrosshairStore.setForcedModel(self._FPSEnabled and self.Model or false)

			CrosshairStore.setEnabled(self._FPSEnabled)

			task.defer(function()
				ViewController:setView(self._FPSEnabled and "Crate" or "Hotbar")
				self:StopPlacement()
				task.delay(1, function()
					if self._FPSEnabled then
						ViewController:setView(self._FPSEnabled and "Crate" or "Hotbar")
					end
				end)
			end)

			self._firing = false

			self:_toggleBinds(self._FPSEnabled)
			self:_toggleAmmo(self._FPSEnabled)
			self:_toggleLockedAbilities(self._FPSEnabled)

			CameraController:toggle(self._FPSEnabled, self)

			self:_updateAmmo()

			return { enabled = self._FPSEnabled }
		end
	}

	self._inputCallbacks = {
		FIRE = function(firing)
			self._firing = firing
		end,
		EXIT = function(p)
			if self._FPSEnabled and not p then
				self.AbilityCallbacks.FPS()
			end

			channel:fireServer("FpsEnabled", self._FPSEnabled)
		end,
		RELOAD = function(p)
			if self._FPSEnabled and p then
				channel:fireServer("Reload")
			end
		end
	}

	local function updateStore() -- 1 equivalent call inferred from this helper
		self:_updateAmmo()
	end

	self.Maid:Mark(self.Replicator:GetStateChangedSignal("Ammo"):Connect(updateStore))
	self.Maid:Mark(self.Replicator:GetStateChangedSignal("MaxAmmo"):Connect(updateStore))
	self.Maid:Mark(self.Replicator:GetStateChangedSignal("Reloading"):Connect(updateStore))
	self.Maid:Mark(self.Replicator:GetStateChangedSignal("WindState"):Connect(function()
		self:_wind()
	end))
	self.Maid:Mark(GameState.Replicator:GetStateChangedSignal("GameOver"):Connect(function(p)
		if p and self._FPSEnabled then
			self.AbilityCallbacks.FPS()
		end
	end))
	updateStore() -- inferred equivalent call
	self.Maid:Mark(self.Replicator:GetStateChangedSignal("Reloading"):Connect(function(p)
		local barrel = self._barrels[self._currentBarrel]

		if not barrel then
			return
		end

		local reloadStart = barrel:FindFirstChild("ReloadStart")
		local sound = barrel:FindFirstChild("ReloadFinished")

		if not p and reloadStart and reloadStart:IsA("Sound") then
			reloadStart:Stop()
		end

		sound = p and reloadStart or sound

		if sound and sound:IsA("Sound") then
			self._soundPools = self._soundPools or {}
			local v = self._soundPools[sound]

			if not v then
				local v2 = string.match(sound.SoundId or "", "%d+")
				local id = v2 and tonumber(v2)

				if id then
					v = SoundPool.new({
						id = id,
						parent = barrel,
						volume = sound.Volume,
						size = 2,
						audioGroup = "Towers",
						timeScaled = true
					})

					self._soundPools[sound] = v
				end
			end

			if v then
				v:play({ playbackSpeed = sound.PlaybackSpeed, volume = sound.Volume })
			end
		end
	end))

	self.Maid:Mark(RunService.Stepped:Connect(function(_, dt)
		if self.Replicator:Get("WindDuration") and self._barrels then
			local barrel = self._barrels[self._currentBarrel]

			if barrel and barrel:FindFirstChild("Spring") then
				if GameState.TimeScale == 0 then
					barrel.Spring.MaxVelocity = 0
				else
					barrel.Spring.MaxVelocity = 0.05 / self:GetCooldown() * self._windPercent * GameState.TimeScale
				end
			end
		end

		if self._fireTick and tick() - self._fireTick > self:GetCooldown() + 0.05 then
			for k, barrelLoopPlayer in self._barrelLoopPlayers do
				if not barrelLoopPlayer then
					continue
				end

				barrelLoopPlayer:Stop()
				EasySound.Destroy(barrelLoopPlayer)
				self._barrelLoopPlayers[k] = nil
			end
		end

		self._aimPosition = self._aimPosition:Lerp(self._goalPosition, 10 * dt)
		CrosshairStore.removeSpread(80 * dt * GameState.TimeScale)

		self._recoilPosition = self._recoilModelSpring:update(dt)
		self:_updateHumanRig(dt)

		if self:_isFirstPerson() then
			return
		end

		if not CameraController.enabled[self] and self.Replicator:Get("CanFire") then
			self:_aim(self._currentTargetPosition)
		end
	end))

	self.Maid:Mark(channel:onUnreliableEvent("ReplicateAimPosition", function(p, p2)
		if p2 ~= self.Replicator:Get("UID") then
			return
		end

		self:_aim(p, true)
	end))

	self.Maid:Mark(channel:onUnreliableEvent("FireVisual", function(p, p2)
		if p2 ~= self.Replicator:Get("UID") then
			return
		end

		self:_fire(p)
	end))

	self.Maid:Mark(self.Replicator:GetStateChangedSignal("FPS"):Connect(function(p)
		if p then
			self._currentTargetPosition = nil
		end
	end))

	self.Maid:Mark(channel:onEvent("KickOut", function()
		self.AbilityCallbacks.FPS(nil, false)
	end))

	self.Maid:Mark(channel:onUnreliableEvent("BulletHit", function(position)
		EmitterManager.Emit("BulletHit", CFrame.new(position), 2, 1, true)
	end))

	if self._isOwner then
		self.Maid:Mark(channel:onEvent("Hit", function(_)
			local clone = create:Clone()
			clone.Parent = SoundService
			clone.PlaybackSpeed = random:NextNumber(0.9, 1.1)
			clone:Play()

			clone.Ended:Once(function()
				clone:Destroy()
			end)

			local guid = HttpService:GenerateGUID(false)

			HitmarkerStore.add(guid)

			task.delay(1, function()
				HitmarkerStore.remove(guid)
			end)
		end))
	end

	self:Thread(function()
		if self._FPSEnabled and self.Replicator:Get("Ammo") == 0 and not self.Replicator:Get("Reloading") then
			channel:fireServer("Reload")
		end

		if self._FPSEnabled and self:_canShoot() then
			if self._firing then
				self:_fireGun()
			elseif self.Replicator:Get("WindDirection") == "up" then
				channel:fireServer("StopFiring")
			end
		else
			if self.Replicator:Get("Reloading") or self.Replicator:Get("Ammo") == 0 or self.Replicator:Get("FPS") then
				return
			end

			local target = self:FindTarget()

			if target and self.Replicator:Get("CanFire") then
				self._currentTargetPosition = target.PrimaryPart.Position

				self:_fire(target.PrimaryPart.Position)
				self:Delay(self:GetCooldown())
			end
		end
	end)

	self.Maid:Mark(self.OnDestroy:Connect(function()
		if self._FPSEnabled then
			self.AbilityCallbacks.FPS()
		end

		if self._barrelLoopPlayers then
			for _, barrelLoopPlayer in self._barrelLoopPlayers do
				if not barrelLoopPlayer then
					continue
				end

				barrelLoopPlayer:Stop()
				EasySound.Destroy(barrelLoopPlayer)
			end

			self._barrelLoopPlayers = nil
		end

		if self._soundPools then
			for _, soundPool in self._soundPools do
				soundPool:destroy()
			end

			self._soundPools = nil
		end
	end))

	self._characterAnimations = {}

	for _, child in character.Animations:GetChildren() do
		self._characterAnimations[child.Name] = {}

		for _, animation in child:GetChildren() do
			self._characterAnimations[child.Name][animation.Name] = self.Model.Character.Humanoid.Animator:LoadAnimation(animation)
		end
	end

	self:_updateRig()
	self._updatingRig = false

	self.OnUpgrade:Connect(function()
		self._updatingRig = true
		RunService.Heartbeat:Wait()
		self:_updateRig()
		self._updatingRig = false

		if self._lastPosition then
			self:_aim(self._lastPosition, false)
		end

		if self._soundPools then
			for _, soundPool in self._soundPools do
				soundPool:destroy()
			end

			for k in self._soundPools do
				self._soundPools[k] = nil
			end
		end
	end)

	self.Maid:Mark(self.Replicator:GetStateChangedSignal("Position"):Connect(function()
		self._updatingRig = true
		RunService.Heartbeat:Wait()
		self:_updateRig()
		self._updatingRig = false

		if self._lastPosition then
			self:_aim(self._lastPosition, false)
		end
	end))

	self._characterAnimations.Walk.Left:Play(0)
	self._characterAnimations.Walk.Right:Play(0)

	self._characterAnimations.Walk.Left:AdjustWeight(0)
	self._characterAnimations.Walk.Right:AdjustWeight(0)
	self:_wind()
end

function Animator.PreviewPlacement(_, p)
	p.model.fakeCharacter:Destroy()
end

return Animator