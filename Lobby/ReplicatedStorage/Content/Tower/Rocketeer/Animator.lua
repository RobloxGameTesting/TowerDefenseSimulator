local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CustomProjectile = require(ReplicatedStorage.Shared.Modules.CustomProjectile)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ProjectilePool = require(ReplicatedStorage.Shared.Modules.ProjectilePool)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local v = { Duck = true, Ghost = true }

local Animator = {}
Animator.__index = Animator
local random = Random.new()

local function stepProjDefault(data)
	local v2 = data.elapsedTime / data.timeToDest
	local v3 = v2 > 1 and 1 or v2
	local lerped = data.start:Lerp(data.goal, v3)
	local v4 = math.sin(v3 * 3.141592653589793)

	local v5 = math.min(v4 * 2, 1)
	local v6 = (data.elapsedTime + data._podPow) * 8
	local peakOffsetX = data._peakOffsetX
	local height = data._height
	local v7 = math.sin(v6 * 1.75)
	local v8 = math.sin(v6)
	local cframe = CFrame.new((v7 + peakOffsetX) * v5, height * v4 + v8 * v5, 0)

	local v9 = CFrame.new(lerped) * cframe
	local unit = (v9.Position - data.lastCFrame.Position).Unit
	return CFrame.lookAlong(v9.Position, unit)
end

local function duckStepProj(data)
	local v2 = math.min(data.elapsedTime / data.timeToDest, 1)
	local podNumber = data.podNumber or 0
	local lerped = data.start:Lerp(data.goal, v2)
	local v3 = (data.start - data.goal).Magnitude / 8
	local v4 = math.sin(v2 * 3.141592653589793)
	local v5 = podNumber > 2 and 0 or 1
	local cframe = CFrame.new(0, (v3 + v5) * v4, 0)
	local v6 = CFrame.new(lerped) * cframe
	local unit = (v6.Position - data.lastCFrame.Position).Unit
	return CFrame.lookAlong(v6.Position, unit) * CFrame.Angles(math.rad(-1080 * data.timeToDest * v2), 0, 0)
end

local function defaultOnFinish(data)
	local skinName = data.skinName
	local explosionSound = data.explosionSound
	local upgrade = data.upgrade
	local explosionRadius = data.explosionRadius

	if skinName == "Lunar" then
		EmitterManager.Emit("RocketeerLunarExplosion", CFrame.new(data.goal), explosionRadius, 1, true, "Towers")

		EasySound.Play({
			id = explosionSound,
			audioGroup = "Towers",
			destroyOnEnd = true,
			timeScaled = true,
			position = data.goal
		})
	elseif skinName == "Lovestriker" then
		if upgrade < 4 then
			EmitterManager.Emit("LovestrikerExplosionBase", CFrame.new(data.goal))
		else
			EmitterManager.Emit("LovestrikerExplosionMax", CFrame.new(data.goal))
		end

		EasySound.Play({
			id = explosionSound,
			audioGroup = "Towers",
			destroyOnEnd = true,
			timeScaled = true,
			position = data.goal
		})
	elseif skinName == "Pumpkin" then
		EmitterManager.Emit("PumpkinExplosion", CFrame.new(data.goal), explosionRadius * 0.5, 1, true, "Towers")

		EasySound.Play({
			id = explosionSound,
			audioGroup = "Towers",
			destroyOnEnd = true,
			timeScaled = true,
			position = data.goal
		})
	elseif skinName == "Duck" then
		local v2

		if upgrade >= 4 then
			local podNumber = data.podNumber
			v2 = `DuckRocketeerMaxExplosion{podNumber == 2 and "Blue" or podNumber == 1 and "Green" or "Pink"}`
		else
			v2 = "DuckRocketeerBaseExplosion"
		end

		EmitterManager.Emit(v2, CFrame.new(data.goal), explosionRadius / 2, 1, true, "Towers")
	elseif skinName == "Ghost" then
		local v2 = upgrade >= 4 and "GhostRocketeerMaxExplosion" or "GhostRocketeerBaseExplosion"
		EmitterManager.Emit(v2, CFrame.new(data.goal), explosionRadius / 2, 1, true, "Towers")

		EasySound.Play({
			id = explosionSound,
			soundGroupName = "Towers",
			destroyOnEnd = true,
			timeScaled = true,
			position = data.goal
		})
	elseif skinName == "Leprechaun" then
		local v2 = upgrade >= 4 and "LeprechaunRocketeerMaxExplosion" or "LeprechaunRocketeerBaseExplosion"
		EmitterManager.Emit(v2, CFrame.new(data.goal), explosionRadius / 2, 1, true, "Towers")

		EasySound.Play({
			id = explosionSound,
			soundGroupName = "Towers",
			destroyOnEnd = true,
			timeScaled = true,
			position = data.goal
		})
	else
		if skinName ~= "Beach" then
			EffectsController.Explosion({
				Position = data.goal,
				Radius = explosionRadius,
				Sound = explosionSound
			})

			return
		end

		local v2 = upgrade >= 4 and "BeachRocketeerMaxExplosion" or "BeachRocketeerBaseExplosion"
		EmitterManager.Emit(v2, CFrame.new(data.goal), explosionRadius / 2, 1, true, "Towers")

		EasySound.Play({
			id = explosionSound,
			soundGroupName = "Towers",
			destroyOnEnd = true,
			timeScaled = true,
			position = data.goal
		})
	end
end

function Animator:Initialize()
	local primaryPart = self.Model.PrimaryPart
	local name = self.Model.Name

	if not (v[name] or self.FBXModel) then
		local rootJoint = primaryPart.RootJoint
		local rightHip = self.Model.Torso["Right Hip"]
		local leftHip = self.Model.Torso["Left Hip"]
		self._motorData = {
			[rootJoint] = rootJoint.C0,
			[rightHip] = rightHip.C0,
			[leftHip] = leftHip.C0
		}
	end

	self._skinName = name
	self._animationEvents = {
		Fire = function()
			local handle = self:_getHandle()
			local configuration = handle and handle:FindFirstChild("Configuration")
			local upgrade = self.Replicator:Get("Upgrade")

			if name == "Duck" then
				local v2 = primaryPart[`Fire{upgrade >= 1 and upgrade < 3 and 1 or upgrade}`]
				EasySound.Play({
					id = v2.SoundId,
					parent = handle,
					audioGroup = "Towers",
					destroyOnEnd = true,
					timeScaled = true
				})
			else
				local fireMax = upgrade >= 4 and primaryPart:FindFirstChild("FireMax")
					or primaryPart:FindFirstChild("Fire")

				EasySound.Play({
					id = fireMax.SoundId,
					parent = handle,
					volume = primaryPart.Fire.Volume,
					playbackSpeed = random:NextNumber(0.9, 1.1),
					audioGroup = "Towers",
					destroyOnEnd = true,
					timeScaled = true
				})

				local fire2 = primaryPart:FindFirstChild("Fire2")

				if fire2 then
					EasySound.Play({
						id = fire2.SoundId,
						parent = handle,
						volume = fire2.Volume,
						playbackSpeed = random:NextNumber(0.9, 1.1),
						audioGroup = "Towers",
						destroyOnEnd = true,
						timeScaled = true
					})
				end

				if self.Replicator:Get("Upgrade") == 4 then
					for i = 1, 4 do
						local child = configuration and configuration.Start:FindFirstChild((tostring(i)))
						local value = child and child.Value or handle:FindFirstChild(`Start{i}`)

						if value then
							EmitterManager.manualEmit(value)
						end
					end
				else
					local value = configuration and configuration.Start["1"].Value or handle.Start
					EmitterManager.manualEmit(value)
				end
			end
		end,
		Reload = function()
			local handle = self:_getHandle()
			local upgrade = self.Replicator:Get("Upgrade")

			if not v[name] then
				EasySound.Play({
					id = primaryPart.Reload.SoundId,
					parent = handle,
					volume = primaryPart.Reload.Volume,
					playbackSpeed = random:NextNumber(0.9, 1.1),
					audioGroup = "Towers",
					destroyOnEnd = true,
					timeScaled = true
				})
				return
			end

			local v2 = primaryPart[`Reload{upgrade >= 1 and upgrade < 3 and 1 or upgrade}`]
			EasySound.Play({
				id = v2.SoundId,
				parent = handle,
				volume = v2.Volume,
				playbackSpeed = random:NextNumber(0.9, 1.1),
				audioGroup = "Towers",
				destroyOnEnd = true,
				timeScaled = true
			})
		end,
		ShowAmmo = function()
			local handle = self:_getHandle()
			local configuration = handle and handle:FindFirstChild("Configuration")
			local ammo = configuration and configuration:FindFirstChild("Ammo")

			if ammo and ammo:IsA("ObjectValue") and ammo.Value and ammo.Value:IsA("BasePart") then
				ammo.Value.Transparency = 0
			elseif name == "Duck" then
				for i = 1, 4 do
					local child = self.Model.Weapon:FindFirstChild(`Ammo{i}`)

					if child then
						child.Transparency = 0
					end
				end
			else
				if name ~= "Ghost" then
					self.Model.Weapon.Weapon.Ammo.Transparency = 0

					return
				end

				for i = 1, 4 do
					local child = self.Model.Weapon:FindFirstChild(`Ammo{i}`)

					if not child then
						continue
					end

					child.Transparency = 0
					TweenService:Create(child, TweenInfo.new(1.3), { Transparency = 1 }):Play()
				end
			end
		end,
		HideAmmo = function()
			local handle = self:_getHandle()
			local configuration = handle and handle:FindFirstChild("Configuration")
			local ammo = configuration and configuration:FindFirstChild("Ammo")

			if ammo and ammo:IsA("ObjectValue") and ammo.Value and ammo.Value:IsA("BasePart") then
				ammo.Value.Transparency = 1
				return
			end

			if name ~= "Duck" and name ~= "Ghost" then
				self.Model.Weapon.Weapon.Ammo.Transparency = 1

				return
			end

			for i = 1, 4 do
				local child = self.Model.Weapon:FindFirstChild(`Ammo{i}`)

				if child then
					child.Transparency = 1
				end
			end
		end
	}

	for _, v2 in pairs(self.Animations.Fire) do
		v2:Load()
		v2.Controller:GetMarkerReachedSignal("Effect"):Connect(function(p: string)
			local animationEvent = self._animationEvents[p]

			if animationEvent then
				animationEvent()
			end
		end)
	end

	self.Executables = {
		FireMissiles = function(data)
			local primaryPart2 = self.Model.PrimaryPart
			local weapon = self.Model.Weapon.Weapon
			local handle = self:_getHandle()
			local configuration = handle and handle:FindFirstChild("Configuration")
			local cooldown = self.Replicator:Get("Cooldown")
			local upgrade = self.Replicator:Get("Upgrade")
			local targetPosition = data.TargetPosition

			self:Face(targetPosition)

			if not (v[name] or self.FBXModel) then
				self:_aimAt(targetPosition)
			end

			local v2 = self:Animate("Fire")
			v2:AdjustSpeed(1 / (cooldown / v2.Length) * GameState.TimeScale)

			local explosionSound = primaryPart2:FindFirstChild("Explosion")
				and primaryPart2.Explosion.SoundId:gsub("rbxassetid://", "")
			local solo = #data.Projectiles == 1

			for i, projectile in ipairs(data.Projectiles) do
				local child = configuration and configuration.Start:FindFirstChild((tostring(i)))
				local worldPosition = (#data.Projectiles > 1 and child and child.Value or handle:FindFirstChild(`Start{i}`) or configuration and configuration.Start["1"].Value or handle.Start).WorldPosition
				local v3 = projectile.End
				local v4 = stepProjDefault

				local v5 = nil

				if v[name] then
					if name == "Duck" then
						v5 = self.Model.Weapon[`Ammo{i}`]
						v4 = duckStepProj
					elseif name == "Ghost" then
						v5 = self.Model.Weapon[`Ammo{i}`]
					end
				else
					local ammo = configuration and configuration:FindFirstChild("Ammo")

					if ammo and ammo:IsA("ObjectValue") and ammo.Value and ammo.Value:IsA("BasePart") then
						v5 = ammo.Value
					else
						v5 = weapon.Ammo
					end
				end

				local v6 = ProjectilePool.get(v5, 8)
				local v7 = v6:take()

				local podPow = 2 ^ i
				local peakOffsetX = solo and 0 or (-1) ^ (i % 2)
				local v8 = i > 2 and 0 or 1
				local height = (worldPosition - v3).Magnitude / 4 + v8

				local function onFinish(p)
					defaultOnFinish(p)
					v6:release(p.part)
				end

				v7.Transparency = 0

				CustomProjectile:ThrowProjectile(worldPosition, v3, projectile.TravelTime, v7, v4, onFinish, {
					explosionSound = explosionSound,
					explosionRadius = data.ExplosionRadius,
					upgrade = upgrade,
					solo = solo,
					podNumber = i,
					skinName = name,
					_podPow = podPow,
					_peakOffsetX = peakOffsetX,
					_height = height
				})
			end
		end
	}

	local placementVFX = self.Model.PrimaryPart:FindFirstChild("PlacementVFX")

	if placementVFX then
		EmitterManager.manualEmit(placementVFX)
	end
end

function Animator:_getHandle()
	local name = self.Model.Name
	local primaryPart = self.Model.PrimaryPart
	local upgrade = self.Replicator:Get("Upgrade")

	local weapon = self.Model.Weapon.Weapon
	local handle = weapon:FindFirstChild("Handle") or weapon:FindFirstChild("Barrel")

	if not v[name] then
		return handle
	end

	local v2 = nil

	if name == "Duck" then
		local root = primaryPart.ROOT

		if upgrade >= 3 then
			v2 = root.DEF_BALLISTA_BODY
		elseif upgrade >= 1 then
			v2 = root.DEF_CROSSBOW_BODY
		else
			v2 = root.DEF_SLINGSHOT_01
		end
	elseif name == "Ghost" then
		v2 = primaryPart.Root.Torso.RightArm.Rocket_Launcher
	end

	handle = v2 or handle
	return handle
end

function Animator:_aimAt(vector3: Vector3)
	local primaryPart = self.Model.PrimaryPart
	local rootJoint = primaryPart.RootJoint
	local rightHip = self.Model.Torso["Right Hip"]
	local leftHip = self.Model.Torso["Left Hip"]
	local cooldown = self.Replicator:Get("Cooldown")

	local v2 = (vector3 - primaryPart.Position).Magnitude / 4
	local v3 = primaryPart.Position:Lerp(vector3, 0.5) + Vector3.new(0, v2 + 1, 0)

	if self._currentTween then
		self._currentTween:Cancel()
	end

	local v4 = math.asin((v3 - self.Model.PrimaryPart.Position).Unit.Y)

	rootJoint.C0 = self._motorData[rootJoint] * CFrame.Angles(-v4, 0, 0)
	rightHip.C0 = self._motorData[rightHip] * CFrame.Angles(-v4, 0, 0) * CFrame.Angles(0, 0, -v4)
	leftHip.C0 = self._motorData[leftHip] * CFrame.Angles(v4, 0, 0) * CFrame.Angles(0, 0, v4)

	for instance, c0 in pairs(self._motorData) do
		TweenService:Create(instance, TweenInfo.new(cooldown * 0.5), { C0 = c0 }):Play()
	end
end

return Animator