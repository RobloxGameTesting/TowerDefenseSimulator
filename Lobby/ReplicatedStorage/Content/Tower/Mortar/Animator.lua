local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)

local Animator = {}
Animator.__index = Animator

local projectile = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Projectile")

function Animator:getWeaponConfig()
	return (self.Model.Weapon.Mortar:FindFirstChildWhichIsA("Configuration", true))
end

function Animator:Initialize()
	self._hasCustomProjectiles = self.Model:FindFirstChild("Projectiles") ~= nil
	self._prevLevel = nil
	self._shellRef = nil
	self._clusterRef = nil
	self._customShell = nil
	self._customCluster = nil
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = {
		workspace:WaitForChild("Ground"),
		workspace:WaitForChild("Cliff"),
		workspace:WaitForChild("Boundaries"),
		workspace:WaitForChild("Map"):WaitForChild("Environment")
	}

	self:_updateProjectile(self.Upgrade)
	self:_updateFace(self.Upgrade)
	self.OnUpgrade:Connect(function(p: number)
		self:_updateProjectile(p)
		self:_updateFace(p)
	end)

	self.Executables = {
		Projectile = function(p, state)
			local mortar = self.Model.Weapon.Mortar
			local v

			if p == "Cluster" then
				v = self._clusterRef
			else
				v = self._shellRef
			end

			local clone = v:Clone()
			local part

			if p == "Cluster" then
				part = self._clusterRefEmitter
			else
				part = self._shellRefEmitter
			end

			local clone2

			if part and part:IsA("BasePart") then
				clone2 = part:Clone()
				clone2.CanCollide = false
				clone2.Parent = workspace.CurrentCamera
			else
				clone2 = nil
			end

			local part2

			if clone:IsA("Model") then
				part2 = clone.PrimaryPart or clone
			else
				part2 = clone
			end

			for _, part3 in clone:GetChildren() do
				if part3:IsA("BasePart") then
					part3.Transparency = 0
				end
			end

			if part2:IsA("BasePart") then
				part2.Transparency = 0
			end

			local transparencyOverride = part2:GetAttribute("TransparencyOverride")

			if transparencyOverride then
				part2.Transparency = transparencyOverride
			end

			clone.Parent = workspace.CurrentCamera
			EmitterManager.toggle(clone, true)

			if p == "Shell" then
				self:_fire()
				self:Face(state.goal)

				local weaponConfig = self:getWeaponConfig()

				if self.FBXModel and weaponConfig then
					state.start = weaponConfig.Start.Value.WorldPosition
					EmitterManager.manualEmit(weaponConfig.Start.Value)
				else
					state.start = mortar.Cannon.Start.WorldPosition
				end
			end

			local number = Random.new():NextNumber()

			ItemDrop.Drop(
				state.start,
				state.goal,
				part2,
				state.dtMultiplier,
				state.gravity,
				state.velocity,
				function(p2, p3, p4)
					CFrame.new()
					local v2

					if p == "Cluster" then
						v2 = CFrame.lookAt(p3, p4) * CFrame.Angles(number + p2, number + p2, 0)
					else
						v2 = CFrame.lookAt(p4, p3)
					end

					return v2 - v2.Position
				end
			):andThen(function(_)
				clone:Destroy()

				if not clone2 then
					EffectsController.Explosion({ Position = state.goal, Radius = state.radius })

					return
				end

				local position = state.goal

				if clone2:GetAttribute("LandOnGround") == true then
					local raycastResult = workspace:Raycast(
						state.goal + Vector3.new(0, 100, 0),
						-Vector3.new(0, 200, 0),
						raycastParams
					)

					position = raycastResult and raycastResult.Position + Vector3.new(0, 1, 0) * (clone2.Size.Y / 2)
						or position
				end

				clone2.Position = position
				EmitterManager.manualEmit(clone2)
				EasySound.Play({
					id = clone2.Explosion.SoundId,
					parent = self.Model.PrimaryPart,
					volume = 0.5,
					soundGroupName = "Towers",
					destroyOnEnd = true
				}).Ended:Once(function()
					clone2:Destroy()
				end)
			end)
		end
	}
end

function Animator:_updateFace(p)
	local face = self.Model.Upgrades[p]:FindFirstChild("Face")

	if face then
		if self._currentFace then
			self._currentFace:Destroy()
		end

		self._currentFace = face
		local decal = face:FindFirstChildWhichIsA("Decal")

		if decal then
			decal.Transparency = 0
		end
	end
end

function Animator:_updateProjectile(childName)
	local child = self._hasCustomProjectiles and self.Model.Projectiles:FindFirstChild(childName)
	local shell = child and child:FindFirstChild("Shell")

	self._customShell = child and shell or self._customShell
	self._customCluster = child and child:FindFirstChild("Cluster") or self._customCluster

	self._shellRef = self._customShell or childName >= 3 and projectile.PlaneBomb or projectile.MortarShell
	self._clusterRef = self._customCluster or projectile.ClusterBomb

	self._clusterRefEmitter = child and child:FindFirstChild("CustomEmitterCluster") or self._clusterRefEmitter
	self._shellRefEmitter = child and child:FindFirstChild("CustomEmitterShell") or self._shellRefEmitter
end

function Animator:_getFireAnimation(p)
	if p >= 3 and p < 5 then
		return (Animation.new({
			Track = self.Model.Animations.Fire[3].Fire,
			Target = self.Model.AnimationController,
			Entity = { TimeScaled = true }
		}):Play())
	end

	if p >= 5 then
		return (Animation.new({
			Track = self.Model.Animations.Fire[5].Fire,
			Target = self.Model.AnimationController,
			Entity = { TimeScaled = true }
		}):Play())
	end

	return (Animation.new({
		Track = self.Model.Animations.Fire[0].Fire,
		Target = self.Model.AnimationController,
		Entity = { TimeScaled = true }
	}):Play())
end

function Animator:_fire()
	local fireAnimation = self:_getFireAnimation(self:GetLevel())
	local mortar = self.Model.Weapon.Mortar

	if mortar:FindFirstChild("Ammo") then
		fireAnimation:GetMarkerReachedSignal("Hide"):Connect(function(childName)
			local folder = mortar:FindFirstChild(childName)

			if folder then
				folder.Transparency = 1

				for _, part in ipairs(folder:GetDescendants()) do
					if part:IsA("BasePart") then
						part.Transparency = 1
					end
				end
			end
		end)

		fireAnimation:GetMarkerReachedSignal("Appear"):Connect(function(childName)
			local folder = mortar:FindFirstChild(childName)

			if folder then
				folder.Transparency = 0

				for _, part in ipairs(folder:GetDescendants()) do
					if part:IsA("BasePart") then
						part.Transparency = 0
					end
				end
			end
		end)
	end

	fireAnimation:GetMarkerReachedSignal("Sound"):Connect(function(childName)
		local sound = self.Model.Head:FindFirstChild(childName)

		if sound and sound:IsA("Sound") then
			EasySound.Play({
				id = sound.SoundId,
				parent = sound.Parent,
				audioGroup = "Towers",
				playbackSpeed = sound.PlaybackSpeed,
				destroyOnEnd = true,
				timeScaled = true
			})
		end
	end)

	local cannon = mortar:FindFirstChild("Cannon") or self.Model.PrimaryPart
	local fire = cannon and cannon:FindFirstChild("Fire")

	if fire and fire:IsA("Sound") then
		EasySound.Play({
			id = fire.SoundId,
			parent = cannon or self.Model.PrimaryPart,
			audioGroup = "Towers",
			playbackSpeed = Random.new():NextNumber(fire.PlaybackSpeed * 0.9, fire.PlaybackSpeed * 1.2),
			destroyOnEnd = true,
			timeScaled = true
		})
	end

	local start = cannon and cannon:FindFirstChild("Start")

	if start then
		start.Smoke:Emit(35)
	end
end

return Animator