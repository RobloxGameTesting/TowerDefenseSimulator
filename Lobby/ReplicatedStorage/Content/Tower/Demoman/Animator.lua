local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local InstanceUtil = require(ReplicatedStorage.Shared.Modules.InstanceUtil)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)

local SharedControllerFunctions = require(ReplicatedStorage.Client.Modules.SharedControllerFunctions)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	if not self.FBXModel then
		SharedControllerFunctions.RegisterJoints(self, { self.Model.Torso["Left Arm"], self.Model.Torso["Right Arm"] })
	end

	local model = self.Model
	local primaryPart = model.PrimaryPart
	local animationController = model:WaitForChild("AnimationController")
	local fire = model:WaitForChild("Animations"):WaitForChild("Fire")
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = {
		workspace:WaitForChild("Ground"),
		workspace:WaitForChild("Cliff"),
		workspace:WaitForChild("Boundaries"),
		workspace:WaitForChild("Map"):WaitForChild("Environment")
	}

	local v = nil

	local function getWeapon() -- 5 equivalent calls inferred from this helper
		local weapon = model:FindFirstChild("Weapon")
		return weapon and weapon:FindFirstChild("Weapon")
	end

	local function getWeaponConfig() -- 4 equivalent calls inferred from this helper
		local weapon = getWeapon() -- inferred equivalent call
		return weapon and weapon:FindFirstChild("Configuration")
	end

	local function getProjectileMdl()
		local level = self:GetLevel()
		local weapon = getWeapon() -- inferred equivalent call
		local weaponConfig = getWeaponConfig() -- inferred equivalent call

		if weaponConfig and weaponConfig:FindFirstChild("Shell") then
			return weaponConfig.Shell.Value
		end

		return level >= 3 and weapon:FindFirstChild("Shell") or weapon:FindFirstChild("Handle")
	end

	local function getProjectileDelay() -- 1 equivalent call inferred from this helper
		local weaponConfig = getWeaponConfig() -- inferred equivalent call

		if not weaponConfig then
			return 0
		end

		local shell = weaponConfig:FindFirstChild("Shell")

		if not shell then
			return 0
		end

		local projectileDelay = shell:GetAttribute("ProjectileDelay")

		if type(projectileDelay) == "number" then
			return projectileDelay
		end

		return 0
	end

	local function getCustomExplosion() -- 1 equivalent call inferred from this helper
		local weaponConfig = getWeaponConfig() -- inferred equivalent call
		local explosion = weaponConfig and weaponConfig:FindFirstChild("Explosion")
		return explosion and explosion.Value
	end

	local function getFireAnimation(level: number)
		local fireAnimation = nil

		for i = 0, level do
			local child = fire:FindFirstChild((tostring(i)))
			local fire2 = child and child:FindFirstChild("Fire")

			if fire2 and fire2:IsA("Animation") then
				fireAnimation = fire2
			end
		end

		return fireAnimation
	end

	local function fire2()
		local level = self:GetLevel()
		local weapon = getWeapon() -- inferred equivalent call
		local weaponConfig = getWeaponConfig() -- inferred equivalent call
		local handle = weapon:FindFirstChild("Handle")

		if not handle then
			warn("No Handle found")
			return
		end

		local value = weaponConfig and weaponConfig.Start.Value or handle:FindFirstChild("Start")

		if v then
			v:Stop()
			v = nil
		end

		local fireAnimation = getFireAnimation(level)

		if not fireAnimation then
			return
		end

		local v2 = Animation.new({ Target = animationController, Track = fireAnimation }):Play()

		v2:GetMarkerReachedSignal("Sound"):Connect(function(childName)
			local sound = self.FBXModel and model.PrimaryPart:FindFirstChild(childName)
				or handle:FindFirstChild(childName)

			if sound and sound:IsA("Sound") then
				EasySound.Play({
					id = sound.SoundId,
					parent = handle,
					audioGroup = "Towers",
					playbackSpeed = Random.new():NextNumber(0.9, 1),
					destroyOnEnd = true,
					timeScaled = true
				})
			end
		end)

		v2:GetMarkerReachedSignal("BallTransparency"):Connect(function(transparency)
			if transparency == 0 then
				TweenService:Create(handle, TweenInfo.new(0.5), { Transparency = 0 }):Play()
			else
				handle.Transparency = transparency
			end
		end)

		if level < 3 then
			handle.Transparency = 1
			v2.Ended:Once(function()
				handle.Transparency = 0
			end)
		end

		if value then
			EmitterManager.manualEmit(value)
		end

		local value2 = weaponConfig and weaponConfig:FindFirstChild("Fire") and weaponConfig.Fire.Value
			or handle:FindFirstChild("Fire")

		if value2 and value2:IsA("Sound") then
			EasySound.Play({
				id = value2.SoundId,
				parent = handle,
				audioGroup = "Towers",
				playbackSpeed = Random.new():NextNumber(value2.PlaybackSpeed * 0.9, value2.PlaybackSpeed * 1.2),
				destroyOnEnd = true,
				timeScaled = true
			})
		end
	end

	local function aimAt(p, p2)
		local position = primaryPart.Position
		local v2 = (position - p).Magnitude / (p2 * 3)
		local v3 = position:lerp(p, 0.5) + Vector3.new(0, -v2, 0)

		self:Face(p)

		if not self.FBXModel then
			SharedControllerFunctions.AimArmsAt(self, v3)
			SharedControllerFunctions.AimHeadAt(self, v3)
		end
	end

	self.Executables = {
		Aim = function(p, p2)
			local level = self:GetLevel()

			local handle = getWeapon():FindFirstChild("Handle") -- inferred equivalent call

			if not handle then
				warn("No Handle found")
				return
			end

			if v then
				v:Stop()
				v = nil
			end

			if handle then
				handle.Transparency = 0
			end

			local aim = (level >= 2 and fire:FindFirstChild("2") and fire["2"] or fire["0"]):FindFirstChild("Aim")

			if aim then
				Animation.new({ Track = aim, Target = animationController }):Play()
			end

			aimAt(p, p2)

			if v then
				v:GetMarkerReachedSignal("Pause"):Connect(function()
					v:AdjustSpeed(0)
				end)

				v:GetMarkerReachedSignal("Sound"):Connect(function(childName)
					local sound = handle:FindFirstChild(childName)

					if sound and sound:IsA("Sound") then
						EasySound.Play({
							id = sound.SoundId,
							parent = handle,
							audioGroup = "Towers",
							playbackSpeed = sound.PlaybackSpeed or 1,
							destroyOnEnd = true,
							timeScaled = true
						})
					end
				end)
			end
		end,
		Projectile = function(state)
			local weapon = getWeapon() -- inferred equivalent call
			local handle = weapon:FindFirstChild("Handle")

			if not handle then
				warn("No Handle found")
				return
			end

			local projectileMdl = getProjectileMdl()

			if not projectileMdl then
				return
			end

			local v2

			if self.FBXModel then
				v2 = weapon.Configuration.Start.Value
			else
				v2 = handle:FindFirstChild("Start")
			end

			state.start = v2 and v2.WorldPosition or handle.Position

			if v2 then
				aimAt(state.goal, state.gravity)
			end

			fire2()

			local function launchProjectile()
				local clone = projectileMdl:Clone()
				clone.Anchored = true
				clone.Parent = workspace.CurrentCamera
				clone.Transparency = 0
				InstanceUtil.clearDescendantsByType(clone, { "Weld", "WeldConstraint" })

				local number = Random.new():NextNumber()

				ItemDrop.Drop(
					state.start,
					state.goal,
					clone,
					state.dtMultiplier,
					state.gravity,
					state.velocity,
					function(p, p2, p3)
						local v3

						if v2 == nil then
							v3 = CFrame.lookAt(p2, p3) * CFrame.Angles(number + p, 0, 0)
						else
							v3 = CFrame.lookAt(p3, p2)
						end

						return v3.Rotation
					end
				):andThen(function()
					clone:Destroy()
					local customExplosion = getCustomExplosion() -- inferred equivalent call

					if not customExplosion then
						EffectsController.Explosion({
							["Position"] = state.goal,
							Radius = state.radius,
							Sound = 4725504496
						})

						return
					end

					local clone2 = customExplosion:Clone()
					clone2.CanCollide = false
					local position = state.goal

					if customExplosion:GetAttribute("LandOnGround") == true then
						local raycastResult = workspace:Raycast(
							state.goal + Vector3.new(0, 100, 0),
							-Vector3.new(0, 200, 0),
							raycastParams
						)

						position = raycastResult
							and raycastResult.Position + Vector3.new(0, 1, 0) * (clone2.Size.Y / 2)
							or position
					end

					clone2.Position = position
					clone2.Parent = workspace
					clone2.Anchored = true
					EmitterManager.manualEmit(clone2)
					EasySound.Play({
						id = 4725504496,
						parent = clone2,
						audioGroup = "Towers",
						destroyOnEnd = true,
						volume = 0.5
					})

					game.Debris:AddItem(clone2, 2)
				end)
			end

			local projectileDelay = getProjectileDelay() -- inferred equivalent call

			if projectileDelay > 0 then
				TimescaleUtilities.Delay(projectileDelay, launchProjectile)
			else
				launchProjectile()
			end
		end
	}
end

return Animator