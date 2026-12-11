local ServerStorage = game:GetService("ServerStorage")

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ProjectilePath = require(ReplicatedStorage.Shared.Modules.ProjectilePath)
local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
local TimeField = require(ReplicatedStorage.Shared.Modules.TimeField)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local isServer = RunService:IsServer()
local ProjectilePool

if isServer then
	ProjectilePool = nil
else
	ProjectilePool = require(ReplicatedStorage.Shared.Modules.ProjectilePool)
end

local v = {}
local v2

if isServer then
	local NPC = require(ServerStorage.Server.Modules.NPC)
	v2 = NPC.Container or workspace
else
	v2 = workspace
end

local Projectile = {}

local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Math = require(ReplicatedStorage.Shared.Modules.Utils.math)
local heartbeat = isServer and RunService.Heartbeat or RunService.RenderStepped
local random = Random.new()
local count = 0

local function isPointInsidePart(vector3: Vector3, part): boolean
	local pointToObjectSpace = part.CFrame:PointToObjectSpace(vector3)
	local v3 = part.Size * 0.5

	return Math.abs(pointToObjectSpace.X) <= v3.X
		and Math.abs(pointToObjectSpace.Y) <= v3.Y
		and Math.abs(pointToObjectSpace.Z) <= v3.Z
end

local function emitProjectileHitParticles(indicator)
	local damageEmitter = indicator:FindFirstChild("DamageEmitter")

	if damageEmitter and damageEmitter:IsA("ParticleEmitter") then
		EmitterManager.emitParticle(damageEmitter, Math.random(5, 10), indicator)
	end

	local hitEmitter = indicator:FindFirstChild("HitEmitter")

	if hitEmitter and hitEmitter:IsA("ParticleEmitter") then
		EmitterManager.emitParticle(hitEmitter, 1, indicator)
	end
end

local function playPierceHitSound(sound, folder)
	if count >= 12 then
		debug.profilebegin("ProjectilePierceHitSoundCapped")
		debug.profileend()
	else
		if not sound:IsA("Sound") then
			return
		end

		count += 1

		debug.profilebegin("ProjectilePierceHitSound")
		local hitClone = sound:Clone()
		hitClone.PlaybackSpeed = random:NextNumber(hitClone.PlaybackSpeed * 0.8, hitClone.PlaybackSpeed * 1.3)
		hitClone.Name = "HitClone"
		hitClone.Parent = folder
		hitClone:Play()
		TimescaleUtilities.CleanUp(hitClone, hitClone.TimeLength)
		debug.profileend()
	end
end

local v3 = {}
local v4 = {}
local v5 = {}
local v6 = { heartbeat = 0, connect = 0, preSim = 0 }

local v7 = {}

local function queueThrowBullet(p, cframe: CFrame) -- 1 equivalent call inferred from this helper
	v7[p] = cframe
end

local function clearThrowBullet(p) -- 1 equivalent call inferred from this helper
	if p then
		v7[p] = nil
	end
end

local function flushThrowBullets()
	debug.profilebegin("ProjectileFlushThrowBullets")
	local count2 = 0

	for _ in v7 do
		count2 += 1
	end

	if count2 == 0 then
		debug.profileend()
		return
	end

	local v8 = table.create(count2)
	local v9 = table.create(count2)
	local v10 = 1

	for k, v11 in v7 do
		v8[v10] = k
		v9[v10] = v11
		v10 += 1
	end

	table.clear(v7)
	debug.profilebegin("ProjectileThrowBulkMoveTo")
	local success, result = xpcall(function()
		workspace:BulkMoveTo(v8, v9, Enum.BulkMoveMode.FireCFrameChanged)
	end, debug.traceback)
	debug.profileend()
	debug.profileend()

	if not success then
		error(result, 0)
	end
end

local function usesClientHitDetection(p): boolean -- 2 equivalent calls inferred from this helper
	return p.ClientHitDetection == true
end

local function writeClientHits(p, items)
	local clientHits = {}

	for k, item in items do
		local v8 = item.model

		if item.enemy and item.enemy.Replicator then
			v8 = item.enemy.Replicator.ReplicationFolder
		end

		clientHits[k] = { v8, item.position, item.time }
	end

	if not (#clientHits > 0) then
		clientHits = nil
	end

	p.ClientHits = clientHits
end

local function readClientHitTime(p)
	return p.Time or p.time or p[3] or 0
end

local function fireClientHits(clientHits, count2, total, callback)
	local count3 = 0
	local result = {}

	while count2 <= #clientHits do
		local item = clientHits[count2]

		if total < (item.Time or item.time or item[3] or 0) then
			break
		end

		local model = item.Model or item.model or item[1]
		local position = item.Position or item.position or item[2]

		if model then
			table.insert(result, { model, position })

			if callback then
				callback(model, position)
			end
		end

		count3 += 1
		count2 += 1
	end

	return count2, count3, result
end

local function addCallback(p, p2: string, p3, p4: string?)
	if not p3 or p[p3] then
		return
	end

	p[p3] = p4 or p2
	v6[p2] += 1
end

local function removeCallback(p, p2: string, fn) -- 4 equivalent calls inferred from this helper
	if not (fn and p[fn]) then
		return
	end

	p[fn] = nil
	v6[p2] -= 1
end

local function runCallbackSet(items, p: string, p2)
	for callback, item in items do
		debug.profilebegin(`{p}_{item}`)
		local success, result = xpcall(callback, debug.traceback, p2)
		debug.profileend()

		if not success then
			error(result, 0)
		end
	end
end

local v8 = {}
local NPC

if isServer then
	NPC = require(ServerStorage.Server.Modules.NPC)
else
	NPC = nil
end

local quadBezier = ProjectilePath.quadBezier

local function getCurved(position, clamped, data, p) -- 1 equivalent call inferred from this helper
	local v9 = quadBezier(clamped, data.Start.p, p, data.End)

	if isServer then
		return CFrame.new(v9)
	end

	return CFrame.new(position, v9) - position + v9
end

local function getLinear(p, p2, p3)
	local lerped = Math.lerp(CFrame.new(p3.Start.p).p, p3.End, p2)
	return CFrame.new(p, lerped) - p + lerped
end

local throwPosition = ProjectilePath.throwPosition

if not isServer then
	local DebugController = require(ReplicatedStorage.Client.Controllers.Shared.DebugController)

	local gizmo = DebugController.Gizmo

	DebugController.createGizmo("Projectiles", function()
		for k, v9 in v do
			local cframe = k.CFrame
			local size = k.Size

			gizmo.PushProperty(gizmo.Styles.Color, Color3.fromRGB(122, 245, 241))
			gizmo.Box:Draw(cframe, size, false)

			gizmo.PushProperty(gizmo.Styles.Color, Color3.fromRGB(255, 53, 144))
			gizmo.Ray:Draw(cframe.Position, cframe.Position + v9)
		end
	end)
end

function Projectile.CalcDuration(_, p)
	return ProjectilePath.throwDilatedDuration(p)
end

function MultiHitRayCast(data)
	local ray = Ray.new(data.Position, data.Direction)

	local parents = {}
	local count2 = 0

	repeat
		local part, _, _ = v2:FindPartOnRayWithIgnoreList(ray, data.Ignore)
		local v9

		if part then
			if CollectionService:HasTag(part, "NPCHitbox") then
				table.insert(data.Ignore, part.Parent)
				table.insert(parents, part.Parent)

				count2 += 1
			else
				table.insert(data.Ignore, part)
			end

			v9 = false
		else
			v9 = true
		end
	until v9 or data.Hits + count2 >= (data.MaxHits or 1)

	return nil, nil, nil, parents
end

local function laser(p, p2)
	local part = Instance.new("Part")
	part.Parent = workspace.Trash
	part.BrickColor = BrickColor.new("Bright red")
	part.Material = "Neon"
	part.Transparency = 0.25
	part.Anchored = true
	part.CanCollide = false

	local magnitude = (p - p2).magnitude
	part.Size = Vector3.new(0.1, 0.1, magnitude)
	part.CFrame = CFrame.new(p, p2) * CFrame.new(0, 0, -magnitude / 2)
	TimescaleUtilities.CleanUp(part, 1)
end

if not isServer then
	local DebugController = require(ReplicatedStorage.Client.Controllers.Shared.DebugController)
	local gizmo = DebugController.Gizmo

	DebugController.createGizmo("Projectiles", function()
		for k, v9 in v do
			local cframe = k.CFrame
			local size = k.Size

			gizmo.PushProperty(gizmo.Styles.Color, Color3.fromRGB(122, 245, 241))
			gizmo.Box:Draw(cframe, size, false)

			gizmo.PushProperty(gizmo.Styles.Color, Color3.fromRGB(255, 53, 144))
			gizmo.Ray:Draw(cframe.Position, cframe.Position + v9)
		end
	end)
end

local function createHitscanModel(p)
	local worldModel = Instance.new("WorldModel")
	worldModel.Name = `{p.UserId}'s world model`
	worldModel.Parent = ServerStorage

	v8[p] = worldModel

	return worldModel
end

function Projectile.MultiRaycast(data)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterDescendantsInstances = CollectionService:GetTagged("NPCHitbox")
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	local npcByModels = {}
	local positions = {}
	local count2 = 0

	repeat
		local raycastResult = v2:Raycast(data.Origin, data.Direction, raycastParams)

		if raycastResult then
			local npcByModel = NPC.getNPCByModel(raycastResult.Instance)

			if npcByModel then
				if not (data.EnemyFilter and data.EnemyFilter(npcByModel)) then
					table.insert(npcByModels, npcByModel)

					table.insert(positions, raycastResult.Position)

					count2 += 1
				end
			else
				table.insert(positions, raycastResult.Position)

				count2 += 1
			end
		end
	until raycastResult == nil or data.MaxHits <= count2

	return npcByModels, positions
end

function Projectile.MultiHitRaycast(data)
	local npcByModels = {}
	local result = {}
	local raycastParams = RaycastParams.new()
	local max = Math.max(1, data.MaxHits or 1)
	local direction = data.Direction
	local magnitude = direction.Magnitude

	if magnitude <= 0 then
		return npcByModels, result
	end

	local unit = direction.Unit
	local v9 = data.Origin

	local raycastFilterType = data.RaycastFilterType or Enum.RaycastFilterType.Include
	local filterDescendantsInstances = {}

	for _, v10 in data.FilterList or CollectionService:GetTagged("NPCHitbox") do
		if typeof(v10) == "Instance" then
			table.insert(filterDescendantsInstances, v10)
		end
	end

	raycastParams.FilterType = raycastFilterType

	if raycastFilterType == Enum.RaycastFilterType.Include then
		for i = #filterDescendantsInstances, 1, -1 do
			local part = filterDescendantsInstances[i]

			if not (part:IsA("BasePart") and isPointInsidePart(v9, part)) then
				continue
			end

			table.remove(filterDescendantsInstances, i)
			local npcByModel = NPC.getNPCByModel(part)

			if not npcByModel or data.EnemyFilter and data.EnemyFilter(npcByModel) then
				continue
			end

			table.insert(npcByModels, npcByModel)
			table.insert(result, v9)

			if max <= #npcByModels then
				return npcByModels, result
			end
		end
	end

	while
		#npcByModels < max
		and magnitude > 0
		and (raycastFilterType ~= Enum.RaycastFilterType.Include or #filterDescendantsInstances ~= 0)
	do
		raycastParams.FilterDescendantsInstances = filterDescendantsInstances

		local raycastResult = v2:Raycast(v9, unit * magnitude, raycastParams)

		if not raycastResult then
			break
		end

		local instance = raycastResult.Instance

		if raycastFilterType == Enum.RaycastFilterType.Include then
			for i = #filterDescendantsInstances, 1, -1 do
				local v10 = filterDescendantsInstances[i]

				if v10 == instance or instance:IsDescendantOf(v10) then
					table.remove(filterDescendantsInstances, i)
				end
			end
		end

		local npcByModel = NPC.getNPCByModel(instance)

		if npcByModel and not (data.EnemyFilter and data.EnemyFilter(npcByModel)) then
			table.insert(npcByModels, npcByModel)
			table.insert(result, raycastResult.Position)
		end

		magnitude -= (raycastResult.Position - v9).Magnitude + 0.05
		v9 = raycastResult.Position + unit * 0.05
	end

	return npcByModels, result
end

function Projectile.LagCompensatedRaycast(_, data)
	local parent = v8[data.player]

	if not parent then
		local player = data.player
		parent = Instance.new("WorldModel")
		parent.Name = `{player.UserId}'s world model`
		parent.Parent = ServerStorage

		v8[player] = parent
	end

	if data.clientSync == nil then
		return
	end

	local sync = workspace:GetAttribute("Sync")

	if not sync then
		return nil, Vector3.new(), nil, {}
	end

	local function getClosestSync()
		local closestSync = 0

		for _, previousPosition in NPC.PreviousPositions do
			for _, v9 in previousPosition do
				if v9.CurrentSync <= data.clientSync and closestSync < v9.CurrentSync then
					closestSync = v9.CurrentSync
				end
			end

			if closestSync ~= 0 then
				break
			end
		end

		return closestSync
	end

	local function getNextClosestSync(closestSync: number)
		for _, previousPosition in NPC.PreviousPositions do
			for k, v9 in previousPosition do
				if previousPosition[k - 1] and closestSync == previousPosition[k - 1].CurrentSync then
					return v9.CurrentSync
				end
			end
		end

		return nil
	end

	local closestSync = getClosestSync()
	local v9 = getNextClosestSync(closestSync) or sync

	local v10 = closestSync == v9 and 0 or Math.clamp(Math.ilerp(closestSync, v9, data.clientSync), 0, 1)

	parent:ClearAllChildren()
	local v11 = {}

	for k, previousPosition in NPC.PreviousPositions do
		local npcByModel = NPC.getNPCByModel(k)

		if not (npcByModel and npcByModel:IsAlive()) then
			continue
		end

		local v12 = false

		for k2, v13 in previousPosition do
			local cframe = k.CFrame

			if v13[k2 + 1] then
				cframe = v13[k2 + 1].CFrame
			end

			if v13.CurrentSync == closestSync then
				local part = Instance.new("Part")
				part:AddTag("NPCHitbox")

				part.Size = k.Size + Vector3.new(0, 0, 2)

				part.CFrame = v13.CFrame:Lerp(cframe, v10) * CFrame.new(
					0,
					Math.abs(v13.Model.PrimaryPart.Node.Position.Y) - part.Size.Y / 2,
					0
				)
				part.Anchored = true
				part.CanCollide = false

				part.Size += Vector3.new(0, 1, 0)
				part.Parent = parent
				v11[part] = k

				task.delay(10, function()
					part:Destroy()
				end)
				v12 = true
				break
			end
		end

		if v12 then
			continue
		end

		local part = Instance.new("Part")
		part:AddTag("NPCHitbox")

		part.Size = k.Size + Vector3.new(0, 0, 2)
		part.CFrame = k.CFrame
		part.Anchored = true
		part.CanCollide = false

		part.Size += Vector3.new(0, 1, 0)
		part.Parent = parent
		v11[part] = k

		task.delay(10, function()
			part:Destroy()
		end)
	end

	local ray = Ray.new(data.position, data.direction)
	local count2 = 0
	local replicationFolders = {}
	local v12, v13, v14

	repeat
		v12, v13, v14 = parent:FindPartOnRayWithIgnoreList(ray, data.ignore)
		local v15

		if v12 then
			if v12:HasTag("NPCHitbox") then
				table.insert(data.ignore, v12)
				v15 = false

				local npcByModel = NPC.getNPCByModel(v11[v12])

				if npcByModel and npcByModel:IsAlive() and npcByModel.Team ~= data.inheritance.Team then
					data.inheritance:DealDamage(npcByModel, count2, Enum2.DamageType.Normal)
					table.insert(replicationFolders, npcByModel.Replicator.ReplicationFolder)

					count2 += 1
				end
			else
				table.insert(data.ignore, v12)
				v15 = false
			end
		else
			v15 = true
		end
	until v15 or count2 >= 3

	return v12, v13, v14, replicationFolders
end

function Projectile.PeirceRaycast(_, data)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = {}
	local count2 = 0
	local replicationFolders = {}

	repeat
		local raycastResult = v2:Raycast(data.start, data.direction, raycastParams)
		local v9

		if raycastResult then
			if CollectionService:HasTag(raycastResult.Instance, "NPCHitbox") then
				raycastParams:AddToFilter({ raycastResult.Instance.Parent })

				v9 = false

				local npcByModel = NPC.getNPCByModel(raycastResult.Instance)

				if npcByModel.Team ~= data.tower.Team then
					data.tower:DealDamage(npcByModel, count2, Enum2.DamageType.Normal)
					table.insert(replicationFolders, npcByModel.Replicator.ReplicationFolder)
					count2 += 1
				end
			else
				raycastParams:AddToFilter({ raycastResult.Instance })
				v9 = false
			end
		else
			v9 = true
		end
	until v9 or data.maxPerice <= count2

	return replicationFolders
end

function Projectile:Raycast(object, p, p2, list)
	local ray = Ray.new(p, p2)
	local count2 = 0
	local replicationFolders = {}

	for _, part in CollectionService:GetTagged("NPCHitbox") do
		if not (part:IsA("BasePart") and isPointInsidePart(p, part)) then
			continue
		end

		table.insert(list, part.Parent)
		local npcByModel = NPC.getNPCByModel(part)

		if not (npcByModel and npcByModel.Team ~= object.Team) then
			continue
		end

		object:DealDamage(npcByModel, count2, Enum2.DamageType.Normal)
		table.insert(replicationFolders, npcByModel.Replicator.ReplicationFolder)
		count2 += 1

		if count2 >= 3 then
			return part, p, Vector3.new(0, 0, 0), replicationFolders
		end
	end

	local v9, v10, v11

	repeat
		v9, v10, v11 = v2:FindPartOnRayWithIgnoreList(ray, list)
		local v12

		if v9 then
			if CollectionService:HasTag(v9, "NPCHitbox") then
				table.insert(list, v9.Parent)
				v12 = false

				local npcByModel = NPC.getNPCByModel(v9)

				if npcByModel.Team ~= object.Team then
					object:DealDamage(npcByModel, count2, Enum2.DamageType.Normal)
					table.insert(replicationFolders, npcByModel.Replicator.ReplicationFolder)

					count2 += 1
				end
			else
				table.insert(list, v9)
				v12 = false
			end
		else
			v12 = true
		end
	until v12 or count2 >= 3

	return v9, v10, v11, replicationFolders
end

local getLogicalThrowHits

function Projectile.Throw(_, data, callback)
	local total = 0

	local start = data.Start
	local total2 = 0

	local v9 = nil
	local v10

	if isServer then
		v10 = nil
	else
		if data.Part:IsA("BasePart") then
			v9 = ProjectilePool.get(data.Part, data.PoolSize)
			v10 = v9:take()
		else
			v10 = data.Part:Clone()
			v10.Parent = workspace.CurrentCamera
		end

		v10.CFrame = start
	end

	local position = start.Position

	local v11 = (start.p - data.End).Magnitude / data.Speed
	local v12 = ProjectilePath.throwMid(data)
	local maxHits = data.MaxHits or 1
	local ignore = data.Ignore or {}
	local v13 = usesClientHitDetection(data) -- inferred equivalent call

	if isServer then
		local v14 = getLogicalThrowHits(data, maxHits, ignore, v12)
		writeClientHits(data, v14)

		for _, v15 in v14 do
			TimescaleUtilities.Delay(v15.delay, function()
				if v15.enemy:IsAlive() and callback then
					callback(v15.model, v15.position)
				end
			end)
		end
	else
		local fn
		local clientHits = data.ClientHits or {}
		local v14 = 1

		local function finishProjectile()
			removeCallback(v3, "heartbeat", fn) -- inferred equivalent call
			v[v10] = nil
			clearThrowBullet(v10) -- inferred equivalent call

			if v10.Name == "RailgunBullet" then
				v10.Transparency = 1
				task.wait(1)
			end

			if v9 then
				v9:release(v10)
			else
				v10:Destroy()
			end
		end

		fn = function(p)
			if maxHits <= total2 then
				finishProjectile()
				return
			end

			local v15 = p * GameState.TimeScale

			if TimeField.hasFields() then
				v15 *= TimeField.scaleAt(position)
			end

			local v16 = total
			total += v15
			local v17 = Math.clamp(v16 / v11, 0, 1)
			local clamped = Math.clamp(total / v11, 0, 1)
			local v18, v19, v20, lerped

			if data.Type == "Curve" then
				v18 = getCurved(position, clamped, data, v12) -- inferred equivalent call

				if not v18 then
					v19 = position
					v20 = data
					lerped = Math.lerp(CFrame.new(v20.Start.p).p, v20.End, clamped)
					v18 = CFrame.new(v19, lerped) - v19 + lerped
				end
			else
				v19 = position
				v20 = data
				lerped = Math.lerp(CFrame.new(v20.Start.p).p, v20.End, clamped)
				v18 = CFrame.new(v19, lerped) - v19 + lerped
			end

			if not isServer then
				if data.Type == "Curve" then
					v18 *= CFrame.Angles(0, 0, Math.rad(data.Turn * total))
				else
					v18 *= CFrame.Angles(Math.rad(-data.Turn * total), 0, 0)
				end
			end

			local v21 = v18.Position - position

			if #clientHits > 0 then
				local v22, v23 = fireClientHits(clientHits, v14, total, callback)
				v14 = v22

				total2 += v23
			elseif v13 then
				local position2 = throwPosition(v17, data, v12)
				v21 = v18.Position - position2

				while v17 < clamped and total2 < maxHits do
					v17 = Math.min(v17 + 0.125, clamped)
					local v22 = throwPosition(v17, data, v12)
					local direction = v22 - position2

					if not (direction.Magnitude <= 0) then
						local _, _, _, v23 = MultiHitRayCast({
							Position = position2,
							Direction = direction,
							Ignore = ignore,
							Hits = total2,
							MaxHits = maxHits
						})

						for _, v24 in pairs(v23) do
							if callback then
								callback(v24)
							end

							total2 += 1
						end
					end

					position2 = v22
				end
			end

			if not isServer then
				v[v10] = v21
				position = v18.Position
				queueThrowBullet(v10, v18) -- inferred equivalent call
			end

			if clamped >= 1 or maxHits <= total2 then
				finishProjectile()
			end
		end

		local v15 = v3
		local v16 = fn

		if v16 and not v15[v16] then
			v15[v16] = "Throw"
			v6.heartbeat += 1
		end

		return v10
	end
end

local v9 = {}
local preRenderConnection = nil

local function flushPierceBullets()
	debug.profilebegin("ProjectileFlushPierceBullets")

	local count2 = 0

	for _ in v9 do
		count2 += 1
		break
	end

	if count2 == 0 then
		if preRenderConnection then
			preRenderConnection:Disconnect()
			preRenderConnection = nil
		end

		debug.profileend()
	else
		local count3 = 0
		local v10 = {}
		local v11 = {}

		for k, v12 in v9 do
			count3 += 1
			v10[count3] = k
			v11[count3] = v12
		end

		table.clear(v9)

		debug.profilebegin("ProjectilePierceBulkMoveTo")
		local success, result = xpcall(function()
			workspace:BulkMoveTo(v10, v11, Enum.BulkMoveMode.FireCFrameChanged)
		end, debug.traceback)
		debug.profileend()
		debug.profileend()

		if not success then
			error(result, 0)
		end
	end
end

local function setPierceBulletCFrame(folder, cframe: CFrame) -- 1 equivalent call inferred from this helper
	v9[folder] = cframe

	if not preRenderConnection then
		preRenderConnection = RunService.PreRender:Connect(flushPierceBullets)
	end
end

local function isIgnoredByList(instance, items): boolean
	if not items then
		return false
	end

	for _, ancestor in items do
		if ancestor and (instance == ancestor or instance:IsDescendantOf(ancestor)) then
			return true
		end
	end

	return false
end

local function getNPCPathVelocity(object) -- 1 equivalent call inferred from this helper
	local v10 = 0

	if typeof(object.Speed) == "number" then
		v10 = object.Speed
	elseif object.GetWalkSpeed then
		v10 = object:GetWalkSpeed()
	end

	local npcPathVelocity = object.Stopped and 0 or v10

	if object.Reverse then
		npcPathVelocity = -npcPathVelocity
	end

	if typeof(object.ForceSpeed) == "number" then
		npcPathVelocity += object.ForceSpeed
	end

	return npcPathVelocity
end

local function getNPCCenterAtTime(npcByModel, p: number)
	local height = npcByModel.Height or Vector3.new(0, 0, 0)

	if npcByModel.Path and not npcByModel.ForcePosition and typeof(npcByModel.PathDistance) == "number" then
		local npcPathVelocity = getNPCPathVelocity(npcByModel) -- inferred equivalent call

		if npcPathVelocity ~= 0 then
			return npcByModel.Path:GetScalar(npcByModel.PathDistance + npcPathVelocity * p) + height
		end
	end

	if npcByModel.Position then
		return npcByModel.Position + height
	end

	if npcByModel.Part then
		return npcByModel.Part.Position
	end

	return Vector3.new(0, 0, 0)
end

local function getNPCHitRadius(npcByModel, p: number) -- 2 equivalent calls inferred from this helper
	local hitboxSize = npcByModel._hitboxSize or npcByModel.Part and npcByModel.Part.Size or Vector3.new(0, 0, 0)
	local size = npcByModel.Part and npcByModel.Part.Size or Vector3.new(0, 0, 0)
	return Math.max(hitboxSize.X, hitboxSize.Z, size.X, size.Z) * 0.5 + p
end

local function sortAndLimitLogicalHits(list, p: number)
	table.sort(list, function(a, b): boolean
		if a.time == b.time then
			return a.missDistance < b.missDistance
		end

		return a.time < b.time
	end)

	local result = {}

	for i = 1, Math.min(p, #list) do
		result[i] = list[i]
	end

	return result
end

local function getLogicalPierceHits(data, maxHits: number, ignore, value: number?)
	debug.profilebegin("ProjectileLogicalPierceHits")

	local start = data.Start
	local v10 = data.End - start
	local magnitude = v10.Magnitude
	local speed = data.Speed

	if magnitude <= 0 or not speed or speed <= 0 then
		debug.profileend()
		return {}
	end

	local v11 = v10 / magnitude
	local v12 = magnitude / speed
	local v13 = (data.Size or 0) * 0.5

	local timeMap = TimeField.timeMap(v12, function(p)
		return start + v10 * p
	end)
	local v14 = value or 0
	local v15 = {}

	for _, v16 in CollectionService:GetTagged("NPCHitbox") do
		if not v16.Parent or isIgnoredByList(v16, ignore) then
			continue
		end

		local npcByModel = NPC.getNPCByModel(v16)

		if not (npcByModel and npcByModel:IsAlive()) then
			continue
		end

		local v17 = getNPCCenterAtTime(npcByModel, v14)
		local v18 = 0

		for _ = 1, 4 do
			v18 = Math.clamp((v17 - start):Dot(v11) / magnitude, 0, 1)
			local v19 = v18 * v12

			if timeMap then
				v19 = timeMap(v19)
			end

			v17 = getNPCCenterAtTime(npcByModel, v14 + v19)
		end

		local position = start + v11 * magnitude * v18
		local npcHitRadius = getNPCHitRadius(npcByModel, v13) -- inferred equivalent call
		local magnitude2 = (v17 - position).Magnitude

		if not (magnitude2 <= npcHitRadius) then
			continue
		end

		local v19 = v18 * v12
		local v20 = {
			enemy = npcByModel,
			model = v16.Parent,
			position = position,
			time = v19,
			delay = 0,
			missDistance = 0
		}

		if timeMap then
			v19 = timeMap(v19)
		end

		v20.delay = v19
		v20.missDistance = magnitude2
		table.insert(v15, v20)
	end

	local v16 = sortAndLimitLogicalHits(v15, maxHits)
	debug.profileend()
	return v16
end

function Projectile:PreparePierceClientHits(state, p: number?)
	if not isServer then
		return {}
	end

	local maxHits = state.MaxHits or 1
	local ignore = state.Ignore or {}
	state.Ignore = ignore

	local logicalPierceHits = getLogicalPierceHits(state, maxHits, ignore, p)
	writeClientHits(state, logicalPierceHits)

	return logicalPierceHits
end

getLogicalThrowHits = function(data, maxHits: number, ignore, vector3: Vector3)
	debug.profilebegin("ProjectileLogicalThrowHits")

	local magnitude = (data.Start.p - data.End).Magnitude
	local speed = data.Speed

	if magnitude <= 0 or not speed or speed <= 0 then
		debug.profileend()
		return {}
	end

	local v10 = magnitude / speed
	local ceil = Math.ceil(8)
	local clamped = Math.clamp(Math.ceil(v10 * 30), ceil, 48)

	local v11 = (data.Size or 0) * 0.5

	local timeMap = TimeField.timeMap(v10, function(p)
		return throwPosition(p, data, vector3)
	end)
	local v12 = {}

	for _, v13 in CollectionService:GetTagged("NPCHitbox") do
		if not v13.Parent or isIgnoredByList(v13, ignore) then
			continue
		end

		local npcByModel = NPC.getNPCByModel(v13)

		if not (npcByModel and npcByModel:IsAlive()) then
			continue
		end

		local missDistance = Math.huge
		local position = nil
		local v14 = 0

		for i = 0, clamped - 1 do
			local v15 = i / clamped
			local v16 = (i + 1) / clamped
			local v17 = throwPosition(v15, data, vector3)
			local v18 = throwPosition(v16, data, vector3) - v17
			local magnitude2 = v18.Magnitude

			if magnitude2 <= 0 then
				continue
			end

			local v19 = v18 / magnitude2
			local v20 = 0.5
			local v21 = Math.lerp(v15, v16, v20) * v10

			if timeMap then
				v21 = timeMap(v21)
			end

			local v22 = getNPCCenterAtTime(npcByModel, v21)

			for _ = 1, 4 do
				v20 = Math.clamp((v22 - v17):Dot(v19) / magnitude2, 0, 1)

				local v23 = Math.lerp(v15, v16, v20) * v10

				if timeMap then
					v23 = timeMap(v23)
				end

				v22 = getNPCCenterAtTime(npcByModel, v23)
			end

			local v23 = v17 + v18 * v20
			local magnitude3 = (v22 - v23).Magnitude

			if not (magnitude3 < missDistance) then
				continue
			end

			v14 = Math.lerp(v15, v16, v20) * v10
			position = v23
			missDistance = magnitude3
		end

		local npcHitRadius = getNPCHitRadius(npcByModel, v11) -- inferred equivalent call

		if not (position and missDistance <= npcHitRadius) then
			continue
		end

		local v15 = {
			enemy = npcByModel,
			model = v13.Parent,
			position = position,
			time = v14,
			delay = 0,
			missDistance = 0
		}

		if timeMap then
			v14 = timeMap(v14)
		end

		v15.delay = v14
		v15.missDistance = missDistance
		table.insert(v12, v15)
	end

	local v13 = sortAndLimitLogicalHits(v12, maxHits)
	debug.profileend()
	return v13
end

function Projectile:Pierce(state, callback)
	local magnitude = (state.Start - state.End).magnitude
	local speed = state.Speed

	if magnitude <= 0 or not speed or speed <= 0 then
		return
	end

	local maxHits = state.MaxHits or 1
	local ignore = state.Ignore or {}
	state.Ignore = ignore

	if isServer then
		for _, v10 in self:PreparePierceClientHits(state) do
			TimescaleUtilities.Delay(v10.delay, function()
				if v10.enemy:IsAlive() and callback then
					callback(v10.model, v10.position)
				end
			end)
		end
	else
		local v10 = magnitude / speed
		local total = 0
		local total2 = 0
		local v11 = usesClientHitDetection(state) -- inferred equivalent call
		local clientHits = state.ClientHits or {}
		local v12 = 1
		local folder = nil
		local v13 = nil
		local v14 = false
		local descendants = {}

		local function hideBullet()
			if not folder then
				return
			end

			v[folder] = nil
			v9[folder] = nil

			if v13 then
				v13:hide(folder)
				return
			end

			folder.Transparency = 1

			for _, v15 in pairs(descendants) do
				v15.Enabled = false
			end

			for _, part in pairs(folder:GetDescendants()) do
				if part:IsA("BasePart") then
					part.Transparency = 1
				end
			end
		end

		local function releaseBullet() -- 1 equivalent call inferred from this helper
			if not folder or v14 then
				return
			end

			v14 = true
			v[folder] = nil
			v9[folder] = nil

			if v13 then
				v13:release(folder)
			else
				folder:Destroy()
			end
		end

		if state.Projectile then
			if state.Projectile:IsA("BasePart") then
				v13 = ProjectilePool.get(state.Projectile, state.PoolSize)
				folder = v13:take()
				v13:enableEffects(folder)
			else
				folder = state.Projectile:Clone()
				folder.Parent = workspace.CurrentCamera

				for _, descendant in pairs(folder:GetDescendants()) do
					if descendant:IsA("Trail") or descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") then
						descendant.Enabled = true
						table.insert(descendants, descendant)
					elseif descendant:IsA("Weld") or descendant:IsA("WeldConstraint") then
						descendant:Destroy()
					end
				end

				folder.Anchored = true
			end

			folder.CFrame = CFrame.new(state.Start, state.End)
		end

		local v15 = state.Start
		local function fn(p)
			local v16 = p * GameState.TimeScale

			if TimeField.hasFields() then
				v16 *= TimeField.scaleAt(v15)
			end

			total += v16
			local clamped = Math.clamp(total / v10, 0, 1)

			if clamped >= 1 or maxHits <= total2 then
				if folder then
					if state.Decay then
						hideBullet()
						TimescaleUtilities.Delay(state.Decay, releaseBullet)
					else
						releaseBullet() -- inferred equivalent call
					end
				end

				removeCallback(v4, "connect", fn) -- inferred equivalent call
			else
				local v17 = CFrame.new(state.Start, state.End) * CFrame.new(0, 0, -magnitude * clamped)
				local lookVector = v17.lookVector
				v15 = v17.Position

				local v18 = {}
				local v19 = 0

				if #clientHits > 0 then
					local v20
					v20, v19, v18 = fireClientHits(clientHits, v12, total, nil)
					v12 = v20
				elseif v11 then
					local _, _, _, v20 = MultiHitRayCast({
						Position = v17.p,
						Direction = lookVector * state.Size,
						Ignore = ignore,
						Hits = total2,
						MaxHits = maxHits
					})

					for _, v21 in v20 do
						table.insert(v18, { v21 })
					end

					v19 = #v18
				end

				total2 += v19

				if folder then
					setPierceBulletCFrame(folder, v17) -- inferred equivalent call
				end

				if folder then
					v[folder] = lookVector * state.Size
				end

				if #v18 > 0 then
					debug.profilebegin("ProjectilePierceHitEffects")

					if folder then
						local hitSound = folder:FindFirstChild("HitSound")

						if hitSound then
							playPierceHitSound(hitSound, folder)
						end

						local indicator = folder:FindFirstChild("Indicator")

						if indicator then
							debug.profilebegin("ProjectilePierceHitParticles")
							emitProjectileHitParticles(indicator)
							debug.profileend()
						end
					end

					debug.profilebegin("ProjectilePierceHitFunctions")
					local success, result = xpcall(function()
						for _, v20 in pairs(v18) do
							if callback then
								callback(v20[1], v20[2])
							end
						end
					end, debug.traceback)
					debug.profileend()
					debug.profileend()

					if not success then
						error(result, 0)
					end
				end
			end
		end

		local v16 = v4
		local v17 = fn

		if v17 and not v16[v17] then
			v16[v17] = "Pierce"
			v6.connect += 1
		end
	end
end

function Projectile.throwWithPhysics(_, data)
	return TypedPromise.new(function(callback, callback2)
		local asset = data.asset

		assert(asset and asset:IsA("BasePart"), "asset must be a BasePart")

		local bounce = data.bounce
		local rotation = data.rotation
		local gravity = data.gravity or Vector3.new(0, -workspace.Gravity, 0)
		local v10 = data.start

		local total = 0
		local v11

		if data.velocity then
			v11 = data.velocity
		else
			local duration = data.duration
			v11 = (data.target - v10 - 0.5 * gravity * duration * duration) / duration
		end

		local destroyingConnection = nil

		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Include
		raycastParams.FilterDescendantsInstances = data.include or {}
		raycastParams.RespectCanCollide = true
		raycastParams.IgnoreWater = true

		asset.Anchored = true
		asset.CanCollide = false
		asset.Position = data.start
		local function fn(delta: number): boolean
			local v12 = delta * GameState.TimeScale

			if TimeField.hasFields() then
				v12 *= TimeField.scaleAt(asset.Position)
			end

			total += v12

			local v13 = 0.5 * gravity * total * total + v11 * total + v10
			local v14 = v13 - asset.Position
			local vector = v14.Unit * Math.max(v14.Magnitude, (asset.Size * v14.Unit).Magnitude / 2)

			local shapecast = workspace:Shapecast(asset, vector, raycastParams)
			v[asset] = vector

			local v15 = false

			if shapecast then
				v15 = true
				asset.CFrame = CFrame.new(shapecast.Position + shapecast.Normal * asset.Size * 0.57) * (rotation and rotation(v11) or CFrame.identity)

				v11 = (vector - 2 * vector:Dot(shapecast.Normal) * shapecast.Normal).Unit * v11.Magnitude * 0.3
				v10 = asset.Position
				total = 0

				if data.onHit then
					data.onHit(shapecast.Instance)
				end

				if bounce then
					bounce(v11)
				end
			else
				asset.CFrame = CFrame.new(v13) * (rotation and rotation(vector) or CFrame.identity)
			end

			if not (v13.Y < workspace.FallenPartsDestroyHeight or v11.Magnitude < 0.1 or v15 and data.finishOnHit) then
				return false
			end

			destroyingConnection:Disconnect()
			removeCallback(v5, "preSim", fn) -- inferred equivalent call
			v[asset] = nil

			callback(v13)

			return true
		end

		local function onDestroying()
			removeCallback(v5, "preSim", fn) -- inferred equivalent call
			callback2()
		end

		local v12 = v5
		local v13 = fn

		if v13 and not v12[v13] then
			v12[v13] = "Physics"
			v6.preSim += 1
		end

		destroyingConnection = asset.Destroying:Once(onDestroying)

		if data.delta and data.delta < total then
			for _ = total, data.delta, 1 / 60 do
				if fn(data.delta) then
					break
				end
			end
		end
	end)
end

Scheduler.add("Projectile_PreSim", RunService.PreSimulation, function(p)
	if v6.preSim <= 0 then
		return
	end

	debug.profilebegin("ProjectilePreSimCallbacks")

	local success, result = xpcall(runCallbackSet, debug.traceback, v5, "ProjectilePreSimCallback", p)
	debug.profileend()

	if not success then
		error(result, 0)
	end
end)

Scheduler.add("Projectile_Heartbeat", RunService.Heartbeat, function(p)
	if v6.heartbeat <= 0 then
		return
	end

	debug.profilebegin("ProjectileHeartbeatCallbacks")
	local success, result = xpcall(runCallbackSet, debug.traceback, v3, "ProjectileHeartbeatCallback", p)

	debug.profileend()

	if not success then
		error(result, 0)
	end

	flushThrowBullets()
end)

Scheduler.add("Projectile_Conn", heartbeat, function(p)
	if v6.connect <= 0 then
		return
	end

	count = 0

	debug.profilebegin("ProjectileConnectCallbacks")

	local success, result = xpcall(runCallbackSet, debug.traceback, v4, "ProjectileConnectCallback", p)
	debug.profileend()

	if not success then
		error(result, 0)
	end
end)

return Projectile