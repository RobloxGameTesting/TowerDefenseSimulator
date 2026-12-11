local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local CustomProjectile = require(ReplicatedStorage.Shared.Modules.CustomProjectile)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local NPCReplicator = require(ReplicatedStorage.Client.Modules.Replicators.NPCReplicator)

local PathPlacementCursorController = require(ReplicatedStorage.Client.Controllers.Game.PathPlacementCursorController)
local PursuitStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.PursuitStore)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)
local TaggedInstances = require(ReplicatedStorage.Shared.Modules.TaggedInstances)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local v = { Dragon = true }

local _ = { SingleBarrel = "SingleBarrel", DualBarrel = "DualBarrel", Minigun = "Minigun" }

local v2 = 0
local v3 = {}
local renderSteppedConnection = nil
local v4 = nil

local Animator = {}
Animator.__index = Animator

local function toVector(vector3: Vector3) -- 3 equivalent calls inferred from this helper
	return (vector.create(vector3.X, vector3.Y, vector3.Z))
end

local function flatten(vector3: Vector3) -- 2 equivalent calls inferred from this helper
	return (vector.create(vector3.x, 0, vector3.z))
end

local function stepProjectile(data)
	local alpha = data.alpha
	local start = data.start
	local goal = data.goal
	local cframe = CFrame.lookAt(start, goal)
	return (cframe:Lerp(CFrame.lookAlong(goal, cframe.LookVector), alpha))
end

local function stepPursuits(p: number)
	if v2 == 0 and renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end

	p *= GameState.TimeScale

	local v5 = {}
	local v6 = {}

	for k, v7 in v3 do
		if not (k and k.Parent) then
			continue
		end

		table.insert(v5, k)
		table.insert(v6, v7)
	end

	workspace:BulkMoveTo(v5, v6)
	v3 = {}
end

local function addToBulkMove(p, cframe: CFrame) -- 2 equivalent calls inferred from this helper
	v3[p] = cframe

	if not renderSteppedConnection then
		renderSteppedConnection = RunService.RenderStepped:Connect(stepPursuits)
	end
end

local function getPlacement()
	return TypedPromise.new(function(callback, callback2, callback3)
		local onClickedConnection = nil
		local canceledConnection = nil

		local function cleanUp() -- 2 equivalent calls inferred from this helper
			onClickedConnection:Disconnect()
			canceledConnection:Disconnect()
		end

		PathPlacementCursorController:Start({
			constrainToGround = true,
			constrainToPath = false,
			uiEnabled = false
		})

		onClickedConnection = PathPlacementCursorController.OnClicked:Connect(function(_, _, p)
			cleanUp() -- inferred equivalent call

			if p == Vector3.new(0, 0, 0) then
				callback2("Invalid position")
			else
				callback(p)
			end
		end)

		canceledConnection = PathPlacementCursorController.Canceled:Connect(function()
			cleanUp() -- inferred equivalent call
			callback2("Canceled")
		end)

		callback3(cleanUp)
	end)
end

local function cleanUpAbility() -- 2 equivalent calls inferred from this helper
	if v4 then
		v4:cancel()
	end

	PursuitStore.setVisible(false)
end

function Animator:Initialize()
	local replicator = self.Replicator
	local name = self.Model.Name
	local weapon = self.Model:WaitForChild("Weapon")
	local flightPos = self.Model:WaitForChild("FlightPos")
	local v5 = replicator:WaitForState("FlightPos") + Vector3.new(0, 1, 0) * flightPos.Position.Y
	local v6 = v5.y + 8

	local v7 = SpringClass.new(v5, 1, self.Stats.Attributes.Speed)
	v7.p = v5
	v7.t = v5

	local v8 = SpringClass.new(v6, 0.8, 5)
	v8.p = v6
	v8.t = v6

	local v9 = SpringClass.new(0, 0.6, 2)
	local v10 = SpringClass.new(0, 1, 20)
	local v11 = SpringClass.new(0, 0.6, 30)
	local v12 = SpringClass.new(0, 0.6, 30)

	local cframe = CFrame.fromOrientation(0, flightPos.CFrame.Rotation.Y, 0)
	local v13 = cframe
	local v14 = 1
	local v15 = nil
	local v16 = nil
	local v17 = {}
	local flag = false
	local flag2 = false

	local count = 0
	local lastTime = 0

	self._specialSkin = v[name]
	self._customEffects = {}
	self._hasShootingAnimation = self.Model.Animations:FindFirstChild("Shoot") ~= nil
	self._shootingTrack = nil

	if self.Model.PrimaryPart:FindFirstChild("Placement") then
		EmitterManager.manualEmit(self.Model.PrimaryPart.Placement)
	end

	local taggedInstances = TaggedInstances.getTaggedInstances(self.Model)

	if taggedInstances.UpgradeEffects then
		for _, upgradeEffect in taggedInstances.UpgradeEffects do
			for _, child in upgradeEffect:GetChildren() do
				local name2 = child.Name

				if not self._customEffects[name2] then
					self._customEffects[name2] = {}
				end

				table.insert(self._customEffects[name2], child)
			end
		end
	end

	self.OnUpgrade:Connect(function(p, p2)
		local v18

		if p2 and p2 > 0 then
			v18 = `{p}{string.char(96 + p2)}`
		else
			v18 = `{p}`
		end

		local v19 = self._customEffects[v18] or self._customEffects[`{p}`]

		if v19 then
			for _, v20 in v19 do
				EmitterManager.toggle(v20, true)
			end
		end

		if name == "Dragon" then
			if v18 == "5a" then
				taggedInstances.MuzzleFlash[1].Color = ColorSequence.new(Color3.fromRGB(57, 255, 27))
				taggedInstances.MuzzleFlash[2].Color = ColorSequence.new(Color3.fromRGB(57, 255, 27))
			elseif v18 == "5b" then
				taggedInstances.MuzzleFlash[1].Color = ColorSequence.new(Color3.fromRGB(152, 27, 255))
				taggedInstances.MuzzleFlash[2].Color = ColorSequence.new(Color3.fromRGB(152, 27, 255))
			end
		end
	end)

	local v18 = self.Model.Animations:FindFirstChild("Fly") and self:Animate("Fly")

	if v18 then
		v18:GetMarkerReachedSignal("PlaySound"):Connect(function(p)
			self:_playOneShot(p)
		end)
	end

	local function getAttackTarget() -- 1 equivalent call inferred from this helper
		local attackTarget = replicator:Get("AttackTarget")
		return attackTarget and NPCReplicator.GetNPCFromFolder(attackTarget)
	end

	local PursuitSounds = require(script.PursuitSounds)

	local function getSoundId(value: string) -- 2 equivalent calls inferred from this helper
		local match, v19 = value:match("^(.-)(%d+)$")

		local pursuitSound = PursuitSounds[match or value]

		if not pursuitSound then
			return nil
		end

		local selected = pursuitSound[name] or pursuitSound.Default

		if typeof(selected) == "table" then
			return selected[tonumber(v19) or 1]
		end

		return selected
	end

	function self:_getLoop(value: string)
		local v19 = v17[value]

		if v19 then
			return v19
		end

		local soundId = getSoundId(value) -- inferred equivalent call

		if not soundId then
			return nil
		end

		local v20 = EasySound.Create({
			id = soundId,
			volume = 0.5,
			parent = flightPos,
			looped = true,
			audioGroup = "Towers"
		})

		v17[value] = v20
		return v20
	end

	function self:_playOneShot(value: string, p)
		local soundId = getSoundId(value) -- inferred equivalent call

		if soundId then
			return EasySound.Play({
				id = soundId,
				parent = flightPos,
				volume = 0.5,
				audioGroup = "Towers",
				destroyOnEnd = true,
				playbackSpeed = p and p.playbackSpeed or nil
			})
		end
	end

	self._minigunStartPlayer = nil
	self._minigunSpinLoop = nil
	self._minigunFireLoop = nil
	self._minigunSlowTriggered = false

	local function playMinigunSlowOnce() -- 4 equivalent calls inferred from this helper
		if self._minigunSlowTriggered then
			return
		end

		self._minigunSlowTriggered = true
		self:_playOneShot("MinigunSlow")
	end

	v2 += 1
	self.Maid:Mark(function()
		v2 -= 1
	end)

	local loop = self:_getLoop("FlightLoop")

	if loop then
		loop:Play()
	end

	self.AbilityCallbacks = {
		Patrol = function()
			cleanUpAbility() -- inferred equivalent call
			PursuitStore.setVisible(true)
			PursuitStore.setModel(self.Model)

			local v19 = nil
			local v20 = TypedPromise.new(function(callback, callback2, callback3)
				local onClickedConnection = nil
				local canceledConnection = nil

				local function cleanUp() -- 2 equivalent calls inferred from this helper
					onClickedConnection:Disconnect()
					canceledConnection:Disconnect()
				end

				PathPlacementCursorController:Start({
					constrainToGround = true,
					constrainToPath = false,
					uiEnabled = false
				})

				onClickedConnection = PathPlacementCursorController.OnClicked:Connect(function(_, _, p)
					cleanUp() -- inferred equivalent call

					if p == Vector3.new(0, 0, 0) then
						callback2("Invalid position")
					else
						callback(p)
					end
				end)

				canceledConnection = PathPlacementCursorController.Canceled:Connect(function()
					cleanUp() -- inferred equivalent call
					callback2("Canceled")
				end)

				callback3(cleanUp)
			end)

			v4 = v20

			v20:andThen(function(vector3: Vector3)
				v19 = vector3
			end):finally(function()
				if v4 == v20 then
					cleanUpAbility() -- inferred equivalent call
				end
			end):await()

			if not v19 then
				return false
			end

			return {
				position = toVector(v19) + Vector3.new(0, 0.1, 0) -- inferred equivalent call
			}
		end
	}

	self.Executables = {
		ReloadAmmo = function()
			lastTime = 0

			local v19 = self:_playOneShot("ReloadStart")

			if v19 and v19.Ended then
				v19.Ended:Once(function()
					self:_playOneShot("ReloadFinished")
				end)
			end
		end,
		ReloadMissiles = function()
			lastTime = 0

			local configuration = weapon.Heli:FindFirstChild("Configuration")

			if not configuration then
				return
			end

			local missiles = configuration.Bones:FindFirstChild("Missiles")

			if missiles then
				for _, child in missiles:GetChildren() do
					local value = child.Value

					if value and value:IsA("Bone") then
						value.Transform = CFrame.new()
					end
				end
			end
		end,
		Radio = function(vector3: Vector3, p: number)
			local normalized = vector.normalize(flatten(vector3 - v7.p)) -- inferred equivalent call
			v13 = CFrame.lookAlong(Vector3.new(0, 0, 0), normalized)

			self:_playOneShot(`Ability{p}`)
		end,
		Projectile = function(position: Vector3, childName: number, p: number, radius: number)
			local configuration = weapon.Heli:FindFirstChild("Configuration")

			if not configuration then
				return
			end

			local value = configuration.Attachments.Missiles:FindFirstChild(childName).Value
			EmitterManager.manualEmit(value)

			self:_playOneShot("RocketFire", {
				playbackSpeed = Random.new():NextNumber(0.9, 1.1)
			})

			local missiles = configuration.Bones:FindFirstChild("Missiles")

			if missiles then
				local child = missiles:FindFirstChild(childName)
				local value2 = child and child.Value

				if value2 and value2:IsA("Bone") then
					value2.Transform = value2.CFrame:Inverse() * CFrame.new(0, 0, 50)
				end
			end

			local explosionMdl = configuration:FindFirstChild("ExplosionMdl")
			local clone = configuration:FindFirstChild("RocketMdl").Value:Clone()
			clone.Parent = workspace
			clone.Anchored = true

			for _, effect in pairs(clone:GetDescendants()) do
				if effect:IsA("ParticleEmitter") or effect:IsA("Trail") then
					effect.Enabled = true
				end
			end

			CustomProjectile:ThrowProjectile(value.WorldPosition, position, p, clone, stepProjectile, function()
				clone.Transparency = 1

				for _, effect in clone:GetDescendants() do
					if effect:IsA("ParticleEmitter") or effect:IsA("Trail") then
						effect.Enabled = false
					end
				end

				if explosionMdl and explosionMdl.Value then
					local clone2

					if explosionMdl.Value:GetAttribute("Group") then
						clone2 = explosionMdl.Value:GetChildren()[math.random(1, #explosionMdl.Value:GetChildren())]:Clone()
					else
						clone2 = explosionMdl.Value:Clone()
					end

					clone2:ScaleTo(radius)
					clone2:PivotTo(CFrame.new(position))
					clone2.Parent = workspace.CurrentCamera
					EmitterManager.manualEmit(clone2)
					self:_playOneShot("RocketExplode")
					Debris:AddItem(clone2, 2)
				else
					EffectsController.Explosion({
						["Position"] = position,
						Radius = radius,
						Sound = 4725504496
					})
				end

				Debris:AddItem(clone, 1)
			end)
		end
	}

	local total = 0
	local v19 = nil
	self.Maid:Mark(RunService.PreSimulation:Connect(function(dt)
		local v20 = dt * GameState.TimeScale

		local flightPos2 = replicator:Get("FlightPos")

		if not flightPos2 then
			return
		end

		local heli = weapon.Heli
		local v21

		if self._specialSkin then
			v21 = self.Model.RootPart
		else
			v21 = heli.PrimaryPart
		end

		local v22

		if self._specialSkin then
			v22 = self.Model.BaseRootPart
		else
			v22 = self.Model.PrimaryPart
		end

		if not v19 or (v19 - flightPos2).Magnitude > 0.1 then
			local raycastParams = RaycastParams.new()
			raycastParams.FilterType = Enum.RaycastFilterType.Include
			raycastParams.FilterDescendantsInstances = {
				workspace:FindFirstChild("Cliff"),
				workspace:FindFirstChild("Ground"),
				workspace:FindFirstChild("Map")
			}

			local raycastResult = workspace:Raycast(
				Vector3.new(flightPos2.X, v22.Position.Y + 8, flightPos2.Z),
				Vector3.new(0, -8, 0),
				raycastParams
			)

			v8.t = raycastResult and raycastResult.Position.Y + 8 or v22.Position.Y + 8
			v19 = flightPos2
		end

		v7.t = flightPos2

		if v15 and v15.PrimaryPart then
			local normalized = vector.normalize(flatten(toVector(v15.PrimaryPart.Position) - v7.p)) -- inferred equivalent call
			v13 = CFrame.lookAlong(Vector3.new(0, 0, 0), normalized)
		end

		if v13 ~= cframe then
			cframe = cframe:Lerp(v13, v20 * 2)
		end

		local v23 = v7.p + vector.create(0, v8.p, 0)

		if v7.v.magnitude > 1 then
			v14 = math.lerp(v14, 0, v20)
		else
			v14 = math.lerp(v14, 1, v20)
		end

		local v24 = vector.create(math.cos(total * 1.5), math.sin(total * 2), (math.sin(total))) * 0.25

		local v25 = CFrame.lookAt(v23, v23 + cframe.LookVector) + v24
		addToBulkMove(v21, v25) -- inferred equivalent call
		addToBulkMove(flightPos, v25) -- inferred equivalent call
		total += v20
	end))

	self:Thread(function()
		local configuration = self.Model.Weapon.Heli.Configuration
		local kind = configuration:GetAttribute("Type")
		local bulletType = configuration:GetAttribute("BulletType")
		local bulletReversed = configuration:GetAttribute("BulletReversed")

		v15 = self:FindTarget()
		v16 = getAttackTarget() -- inferred equivalent call

		if flag2 then
			lastTime = tick()

			if self._hasShootingAnimation and not self._shootingTrack then
				self._shootingTrack = self:Animate("Shoot")
			end
		elseif (tick() - lastTime) * GameState.TimeScale >= 1 and self._shootingTrack then
			self._shootingTrack:Stop()
			self._shootingTrack = nil
		end

		if v16 and v16.Model then
			local vector = toVector(v16.Model.PrimaryPart.Position) -- inferred equivalent call

			if kind == "SingleBarrel" then
				self:_playOneShot("RifleFire", {
					playbackSpeed = Random.new():NextNumber(0.9, 1.1)
				})
				flag2 = true
			elseif kind == "DualBarrel" then
				self:_playOneShot("BaseFire", {
					playbackSpeed = Random.new():NextNumber(0.9, 1.1)
				})
				flag2 = true
			elseif kind == "Minigun" then
				v9.t = 1
				local revved = replicator:Get("Revved")

				if not flag then
					flag = true
					self._minigunSlowTriggered = false

					self._minigunSpinLoop = self._minigunSpinLoop or self:_getLoop("MinigunSpin")
					local minigunSpinLoop = self._minigunSpinLoop

					self._minigunStartPlayer = self:_playOneShot("MinigunStart", {
						playbackSpeed = 1
					})
					local minigunStartPlayer = self._minigunStartPlayer

					if minigunStartPlayer then
						local v20 = false

						if minigunStartPlayer.Ended then
							minigunStartPlayer.Ended:Once(function()
								v20 = true

								if flag and not flag2 and minigunSpinLoop then
									minigunSpinLoop:Play()

									local isPlayingChangedConnection = nil

									isPlayingChangedConnection = minigunSpinLoop:GetPropertyChangedSignal("IsPlaying"):Connect(function()
										if not minigunSpinLoop.IsPlaying then
											isPlayingChangedConnection:Disconnect()
											playMinigunSlowOnce() -- inferred equivalent call
										end
									end)
								end
							end)
						end

						local isPlayingChangedConnection = nil
						isPlayingChangedConnection = minigunStartPlayer:GetPropertyChangedSignal("IsPlaying"):Connect(function()
							if not (minigunStartPlayer.IsPlaying or v20) then
								isPlayingChangedConnection:Disconnect()
								playMinigunSlowOnce() -- inferred equivalent call
							end
						end)
					end
				end

				if revved and not flag2 then
					flag2 = true

					if self._minigunSpinLoop and self._minigunSpinLoop.IsPlaying then
						self._minigunSpinLoop:Stop()
					end

					self._minigunFireLoop = self._minigunFireLoop or self:_getLoop("MinigunLoop")

					if self._minigunFireLoop then
						self._minigunFireLoop:Play()

						if not self._minigunFireLoopWatchConnected then
							self._minigunFireLoopWatchConnected = true
							local isPlayingChangedConnection = nil
							isPlayingChangedConnection = self._minigunFireLoop:GetPropertyChangedSignal("IsPlaying"):Connect(function()
								if not self._minigunFireLoop.IsPlaying then
									if isPlayingChangedConnection.Connected then
										isPlayingChangedConnection:Disconnect()
									end

									if flag then
										playMinigunSlowOnce() -- inferred equivalent call
									end
								end
							end)
							self.Maid:Mark(function()
								if isPlayingChangedConnection.Connected then
									isPlayingChangedConnection:Disconnect()
								end
							end)
						end
					end
				end
			end

			if flag2 then
				local v20 = count % 2 > 0 and 1 or 2

				count += 1
				local value

				if kind == "DualBarrel" then
					value = configuration.Attachments[`Start{v20}`].Value

					if v20 == 1 then
						v11.v += 5
						v11.s = 7.5
					else
						v12.v += 5
						v12.s = 7.5
					end
				else
					value = configuration.Attachments.Start.Value

					if kind == "Minigun" then
						v11.v += 5
					else
						v11.v += 15
					end

					v11.s = 25
				end

				self:Bullet({
					["Start"] = value.WorldPosition,
					End = vector,
					Spread = 100,
					Speed = 140,
					Bullet = bulletType,
					NoColor = bulletType ~= nil,
					Reversed = bulletReversed
				})

				EmitterManager.manualEmit(value)
			end

			self:Wait(self:GetCooldown())
		else
			flag2 = false

			if kind == "Minigun" and flag then
				v9.t = 0
				flag = false

				if self._minigunStartPlayer and self._minigunStartPlayer.IsPlaying then
					self._minigunStartPlayer:Stop()
				end

				if self._minigunFireLoop and self._minigunFireLoop.IsPlaying then
					self._minigunFireLoop:Stop()
					playMinigunSlowOnce() -- inferred equivalent call
				end

				if self._minigunSpinLoop and self._minigunSpinLoop.IsPlaying then
					self._minigunSpinLoop:Stop()
				end
			end
		end
	end)

	local v20 = 0
	self.Maid:Mark(RunService.PostSimulation:Connect(function(dt)
		local v21 = dt * GameState.TimeScale

		local heli = weapon.Heli
		local configuration = heli.Configuration
		local kind = configuration:GetAttribute("Type")
		local bones = configuration.Bones

		local value = bones:FindFirstChild("TopRotor") and bones.TopRotor.Value
		local value2 = bones:FindFirstChild("BottomRotor") and bones.BottomRotor.Value
		local value3 = bones:FindFirstChild("TailRotor") and bones.TailRotor.Value

		if value then
			value.Transform *= CFrame.Angles(0, 17.453292519943297 * v21, 0)
		end

		if value2 then
			value2.Transform *= CFrame.Angles(0, -17.453292519943297 * v21, 0)
		end

		if value3 then
			value3.Transform *= CFrame.Angles(0, 17.453292519943297 * v21 * 1.5, 0)
		end

		local p = v9.p

		if kind then
			local value4 = nil
			local v22 = 0

			local value5 = nil
			local v23 = false
			local model = v16 and v16.Model
			local primaryPart = model and model.PrimaryPart
			local value6

			if kind == "DualBarrel" then
				value6 = bones.Barrel1.Value
				value4 = bones.Barrel2.Value
				v22 = v12.p
			else
				value6 = bones.Barrel.Value
				value5 = bones.Handle.Value
				v23 = true
			end

			if kind == "Minigun" and p > 0 then
				local v24 = math.rad(1080 * p * v21)
				v20 = (v20 + v24) % 6.283185307179586
			end

			if value5 and v23 and primaryPart then
				local v24 = value5:GetAttribute("Inverse") and -1 or 1
				local position = heli.PrimaryPart.Position
				local v25 = v24 * math.asin((primaryPart.Position - position).Unit.Y) + v24 * 0.2617993877991494
				local v26

				if v24 then
					v26 = math.clamp(v25, 0, 1.5707963267948966)
				else
					v26 = math.clamp(v25, -1.5707963267948966, 0)
				end

				v10.t = v26
				value5.Transform = CFrame.Angles(v10.p, 0, 0)
			end

			local p2 = v11.p

			if value6 and value6:IsA("Bone") then
				local v24 = value6:GetAttribute("Inverse") and -1 or 1
				value6.Transform = CFrame.new(0, v24 * 2 * p2, 0) * CFrame.Angles(0, v20, 0)
			end

			if value4 and value4:IsA("Bone") then
				local v24 = value4:GetAttribute("Inverse") and -1 or 1
				value4.Transform = CFrame.new(0, v24 * 2 * v22, 0) * CFrame.Angles(0, v24 * v20, 0)
			end
		end
	end))
end

return Animator