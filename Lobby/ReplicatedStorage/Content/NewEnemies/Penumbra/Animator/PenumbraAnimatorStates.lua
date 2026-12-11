local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local PenumbraEffects = require(script.Parent.PenumbraEffects)
local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)
require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TowerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.TowerReplicator)

local Penumbra = ReplicatedStorage.Assets.Effects.Mob.Penumbra

local random = Random.new()

local function createRainOfCrystalsState(p, rainOfCrystals)
	local aoeMoveDelay = rainOfCrystals.AOEMoveDelay or 0.25
	local aoeMoveSpeed = rainOfCrystals.AOEMoveSpeed or 0
	local aoeProjectileSpread = rainOfCrystals.AOEProjectileSpread or rainOfCrystals.AOERadius or 0
	local aoeProjectileHeightOffset = rainOfCrystals.AOEProjectileHeightOffset or 0
	local cframe = CFrame.Angles(0, 0, 1.5707963267948966)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = {
		workspace:WaitForChild("Ground"),
		workspace:WaitForChild("Cliff"),
		workspace:WaitForChild("Boundaries"),
		workspace:WaitForChild("Map"):WaitForChild("Environment")
	}

	local function positionRainIndicator(clone, vector3: Vector3) -- 2 equivalent calls inferred from this helper
		PenumbraEffects.positionOnGround(clone, vector3, cframe, raycastParams)
	end

	local function getProjectilePosition(vector3: Vector3) -- 1 equivalent call inferred from this helper
		local number = random:NextNumber(0, 6.283185307179586)
		local v = math.sqrt((random:NextNumber())) * aoeProjectileSpread
		return vector3 + Vector3.new(math.cos(number) * v, 0, math.sin(number) * v)
	end

	return {
		name = p or rainOfCrystals.Name or "RainOfCrystals",
		onEnter = function(object, p2, p3, p4: number?)
			object:Animate("Attack3")
			local time = ServerTicks.getTime()
			local v = p4 or time + aoeMoveDelay
			local v2 = math.max(time - v, 0)

			if aoeMoveSpeed <= v2 then
				return { object }
			end

			EasySound.Play({
				id = 81238528877918,
				parent = object.Model.PrimaryPart,
				destroyOnEnd = true,
				soundGroupName = "Enemies"
			})

			local v3 = Maid.new()
			object.Maid:Mark(v3)

			local vector3 = Vector3.new(p3.X, 0, p3.Z)
			local v4 = p2 + (not (vector3.Magnitude > 0) and Vector3.new(0, 0, 1) or vector3.Unit) * (rainOfCrystals.AOEDirectionRange or 0)

			local function getCurrentPosition() -- 2 equivalent calls inferred from this helper
				local v5 = not (aoeMoveSpeed > 0) and 1 or math.clamp(v2 / aoeMoveSpeed, 0, 1)
				return p2:Lerp(v4, v5 * v5 * (3 - v5 * 2))
			end

			local clone = Penumbra.RainOfCrystals:Clone()
			local v5 = not (aoeMoveSpeed > 0) and 1 or math.clamp(v2 / aoeMoveSpeed, 0, 1)
			positionRainIndicator(clone, p2:Lerp(v4, v5 * v5 * (3 - v5 * 2))) -- inferred equivalent call

			local v6 = PenumbraEffects.create(clone)
			local v7 = EasySound.Play({
				id = 128521639288470,
				parent = clone,
				looped = true,
				soundGroupName = "Enemies"
			})

			v3:Mark(v6.Container)
			v3:Mark(v6.Container.Destroying:Once(function()
				v7:Stop()
			end))
			PenumbraEffects.play(v6, math.max(v - time, 0) + math.max(aoeMoveSpeed - v2, 0))

			local v8 = v2
			local renderSteppedConnection = nil
			renderSteppedConnection = RunService.RenderStepped:Connect(function()
				if not v6.Container.Parent then
					renderSteppedConnection:Disconnect()
					return
				end

				v2 = math.max(ServerTicks.getTime() - v, 0)
				positionRainIndicator(clone, getCurrentPosition()) -- inferred equivalent call

				if v8 <= v2 then
					local projectilePosition = getProjectilePosition(getCurrentPosition()) -- inferred equivalent call
					local raycastResult = workspace:Raycast(
						projectilePosition + Vector3.new(0, 5, 0),
						-Vector3.new(0, 100, 0),
						raycastParams
					)

					if raycastResult then
						projectilePosition = raycastResult.Position
					end

					local v9 = 30 + random:NextNumber(-aoeProjectileHeightOffset, aoeProjectileHeightOffset)
					local v10 = projectilePosition + Vector3.new(0, 1, 0) * v9
					local clone2 = Penumbra.Projectile:Clone()
					local place = PenumbraEffects.place(clone2, v10)
					v3:Mark(place.Container)
					PenumbraEffects.show(place, 0.2)

					ItemDrop.Drop(v10, projectilePosition, clone2, 1, -9.8, 0):andThen(function()
						if not place.Container.Parent then
							return
						end

						PenumbraEffects.hide(place, 0.2)

						local clone3 = Penumbra.ProjectImpact:Clone()
						clone3.CFrame = CFrame.new(projectilePosition)
						clone3.CanQuery = false
						clone3.Parent = workspace.CurrentCamera
						EasySound.Play({
							id = 139111659936500,
							parent = clone3,
							destroyOnEnd = true,
							soundGroupName = "Enemies"
						})

						EmitterManager.manualEmit(clone3)
						TimescaleUtilities.CleanUp(clone3, 5)
					end)

					v8 += 0.25
				end

				if aoeMoveSpeed <= v2 then
					renderSteppedConnection:Disconnect()
					v3:Sweep()
				end
			end)
			v3:Mark(renderSteppedConnection)

			return { object }
		end
	}
end

local function createShardTossState(p, data)
	local name = p or data.Name or "AOEChainThrow"
	local part = Penumbra.ShardToss.Part
	local towerVFX = Penumbra.ShardToss.TowerVFX

	return {
		name = name,
		onEnter = function(object, list, p2)
			object:Animate("Attack2")
			EasySound.Play({
				id = 125389236386284,
				parent = object.Model.PrimaryPart,
				destroyOnEnd = true,
				soundGroupName = "Enemies"
			})

			local v = Maid.new()
			object.Maid:Mark(v)
			local total = Vector3.new(0, 0, 0)

			for _, item in list do
				total += item
			end

			object:Face(total / #list)

			local function throw(position, p3) -- 1 equivalent call inferred from this helper
				local position2 = object.Model.PrimaryPart.Position
				local projectileData = data.ProjectileData

				TimescaleUtilities.Delay(projectileData.LaunchDelay, function()
					local clone = part:Clone()
					clone.CFrame = CFrame.new(position2)
					local v2 = PenumbraEffects.create(clone)
					v:Mark(v2.Container)
					PenumbraEffects.show(v2, 0.2)

					ItemDrop.Drop(
						position2,
						position,
						clone,
						projectileData.DtMultiplier,
						projectileData.Gravity,
						projectileData.Velocity,
						projectileData.RotationFunction
					):andThen(function()
						PenumbraEffects.hide(v2, 0.2)

						local clone2 = Penumbra.ShardToss:Clone()
						clone2.TowerVFX:Destroy()
						local primaryPart = clone2.PrimaryPart
						local v3 = data.RingRadiusRange * 2
						local ring = Instance.new("Model")
						ring.Name = "Ring"
						ring.Parent = clone2
						primaryPart.Parent = ring
						ring.PrimaryPart = primaryPart
						local v4 = v3 / primaryPart.Size.X
						clone2:PivotTo(CFrame.new(position))

						local mainCore = primaryPart:FindFirstChild("MainCore") or primaryPart:FindFirstChild("Core")

						for _, v5 in object.Replicator:Get(p3) or {} do
							local towerByUID = TowerReplicator.getTowerByUID(v5)
							local primaryPart2 = towerByUID and towerByUID.Model.PrimaryPart

							if not primaryPart2 then
								continue
							end

							local clone3 = towerVFX:Clone()
							clone3.CFrame = CFrame.new(primaryPart2.Position) * towerVFX.CFrame.Rotation
							local character = clone3:FindFirstChild("Character")

							if character and mainCore then
								for _, beam in clone3:GetDescendants() do
									if not beam:IsA("Beam") then
										continue
									end

									beam.Attachment0 = character
									beam.Attachment1 = mainCore
								end
							end

							clone3.Parent = clone2
						end

						local v5 = PenumbraEffects.create(clone2, ring, v4)
						EasySound.Play({
							id = 76553505510239,
							parent = v5.Container.PrimaryPart,
							destroyOnEnd = true,
							soundGroupName = "Enemies"
						})

						v:Mark(v5.Container)
						PenumbraEffects.play(v5, data.ChainDuration)
					end)
				end)
			end

			for k, item in list do
				if item and p2[k] then
					throw(item, p2[k]) -- inferred equivalent call
				end
			end

			return { object }
		end
	}
end

local v = {
	name = "SummoningEclipse",
	onEnter = function(object)
		object:Animate("Attack1")
		object:Animate("SummoningEclipse")
		EasySound.Play({
			id = 107294978641732,
			parent = object.Model.PrimaryPart,
			destroyOnEnd = true,
			soundGroupName = "Enemies"
		})

		local summoningEclipse = object.Stats.Moveset.SummoningEclipse

		local clone = Penumbra.Eclipse:Clone()
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Include
		raycastParams.FilterDescendantsInstances = {
			workspace:WaitForChild("Ground"),
			workspace:WaitForChild("Cliff"),
			workspace:WaitForChild("Boundaries"),
			workspace:WaitForChild("Map"):WaitForChild("Environment")
		}

		local raycastResult = workspace:Raycast(
			object.Model.PrimaryPart.Position,
			-Vector3.new(0, 100, 0),
			raycastParams
		)
		local position = raycastResult and raycastResult.Position or object.Model.PrimaryPart.Position
		local cframe = CFrame.Angles(0, 0, 1.5707963267948966)
		clone:PivotTo(CFrame.new(position) * cframe)

		local primaryPart = clone.PrimaryPart
		local v = math.abs(primaryPart.CFrame.XVector.Y) * primaryPart.Size.X / 2 + math.abs(primaryPart.CFrame.YVector.Y) * primaryPart.Size.Y / 2 + math.abs(primaryPart.CFrame.ZVector.Y) * primaryPart.Size.Z / 2
		local v2 = primaryPart.Position.Y - v
		clone:PivotTo(clone:GetPivot() + Vector3.new(0, 1, 0) * (position.Y - v2 + 0.2))

		local v3 = PenumbraEffects.create(clone)
		object.Maid:Mark(function()
			v3.Container:Destroy()
		end)

		PenumbraEffects.play(
			v3,
			(math.max((summoningEclipse.MovementLockDuration or summoningEclipse.AttackDuration) - 0.5, 0))
		)

		return { object }
	end
}

local v2 = {
	name = "Death",
	onEnter = function(object)
		object:Animate("Death")
		object._animations.Death:AdjustSpeed(0.5)
		return { object }
	end
}

return function(p)
	local shardToss = p.Stats.Moveset.ShardToss or {}
	local part = Penumbra.ShardToss.Part
	local towerVFX = Penumbra.ShardToss.TowerVFX

	return {
		v,
		v2,
		{
			name = "ShardToss",
			onEnter = function(object, list, p2)
				object:Animate("Attack2")
				EasySound.Play({
					id = 125389236386284,
					parent = object.Model.PrimaryPart,
					destroyOnEnd = true,
					soundGroupName = "Enemies"
				})

				local v3 = Maid.new()
				object.Maid:Mark(v3)
				local total = Vector3.new(0, 0, 0)

				for _, item in list do
					total += item
				end

				object:Face(total / #list)

				local function throw(position, p3) -- 1 equivalent call inferred from this helper
					local position2 = object.Model.PrimaryPart.Position
					local projectileData = shardToss.ProjectileData

					TimescaleUtilities.Delay(projectileData.LaunchDelay, function()
						local clone = part:Clone()
						clone.CFrame = CFrame.new(position2)
						local v4 = PenumbraEffects.create(clone)
						v3:Mark(v4.Container)
						PenumbraEffects.show(v4, 0.2)

						ItemDrop.Drop(
							position2,
							position,
							clone,
							projectileData.DtMultiplier,
							projectileData.Gravity,
							projectileData.Velocity,
							projectileData.RotationFunction
						):andThen(function()
							PenumbraEffects.hide(v4, 0.2)

							local clone2 = Penumbra.ShardToss:Clone()
							clone2.TowerVFX:Destroy()
							local primaryPart = clone2.PrimaryPart
							local v5 = shardToss.RingRadiusRange * 2
							local ring = Instance.new("Model")
							ring.Name = "Ring"
							ring.Parent = clone2
							primaryPart.Parent = ring
							ring.PrimaryPart = primaryPart
							local v6 = v5 / primaryPart.Size.X
							clone2:PivotTo(CFrame.new(position))

							local mainCore = primaryPart:FindFirstChild("MainCore")
								or primaryPart:FindFirstChild("Core")

							for _, v7 in object.Replicator:Get(p3) or {} do
								local towerByUID = TowerReplicator.getTowerByUID(v7)
								local primaryPart2 = towerByUID and towerByUID.Model.PrimaryPart

								if not primaryPart2 then
									continue
								end

								local clone3 = towerVFX:Clone()
								clone3.CFrame = CFrame.new(primaryPart2.Position) * towerVFX.CFrame.Rotation
								local character = clone3:FindFirstChild("Character")

								if character and mainCore then
									for _, beam in clone3:GetDescendants() do
										if not beam:IsA("Beam") then
											continue
										end

										beam.Attachment0 = character
										beam.Attachment1 = mainCore
									end
								end

								clone3.Parent = clone2
							end

							local v7 = PenumbraEffects.create(clone2, ring, v6)
							EasySound.Play({
								id = 76553505510239,
								parent = v7.Container.PrimaryPart,
								destroyOnEnd = true,
								soundGroupName = "Enemies"
							})

							v3:Mark(v7.Container)
							PenumbraEffects.play(v7, shardToss.ChainDuration)
						end)
					end)
				end

				for k, item in list do
					if item and p2[k] then
						throw(item, p2[k]) -- inferred equivalent call
					end
				end

				return { object }
			end
		},
		createRainOfCrystalsState("RainOfCrystals", p.Stats.Moveset.RainOfCrystals or {})
	}
end