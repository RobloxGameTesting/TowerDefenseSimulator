local ServerStorage = game:GetService("ServerStorage")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local SharedGameFunctions = {}

local isClient = RunService:IsClient()

local GameState = require(script.Parent.GameState)
local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local DarkestHourPlacement = require(ReplicatedStorage.Shared.Modules.DarkestHourPlacement)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local HermiteCardinalSpline = require(ReplicatedStorage.Shared.Modules.HermiteCardinalSpline)
local MapManager = require(ReplicatedStorage.Shared.Modules.MapManager)
local SharedGameConstants = require(ReplicatedStorage.Shared.Modules.SharedGameConstants)
local v

if RunService:IsServer() then
	v = require(ServerStorage.Server.Modules.TowerClass)
else
	v = require(ReplicatedStorage.Client.Modules.Replicators.TowerReplicator)
end

local Towers = workspace:WaitForChild("Towers")

local v2 = {}
local v3 = nil

local darkestHour = nil
local v4 = nil
local lastTime = 0
local function getDarkestHour()
	if not v3 then
		return nil
	end

	if
		v4 ~= v3
		or darkestHour and not darkestHour:IsDescendantOf(v3)
		or not darkestHour and os.clock() - lastTime > 1
	then
		darkestHour = v3:FindFirstChild("DarkestHour", true)
		v4 = v3
		lastTime = os.clock()
	end

	return darkestHour
end

for _, v5 in Enum2.Team do
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include

	local raycastParams2 = RaycastParams.new()
	raycastParams2.FilterType = Enum.RaycastFilterType.Include

	local raycastParams3 = RaycastParams.new()
	raycastParams3.FilterType = Enum.RaycastFilterType.Exclude

	v2[v5] = {
		whitelistParamsGround = raycastParams,
		whitelistParamsCliff = raycastParams2,
		blacklistParams = raycastParams3
	}
end

local npcs = {}
local characters = {}

local function getBlacklistCharacters()
	local clone = table.clone(npcs)

	for _, v5 in characters do
		table.insert(clone, v5)
	end

	return clone
end

local function onPlayerAdded(player)
	player.CharacterAdded:Connect(function(character)
		table.insert(characters, character)
	end)

	player.CharacterRemoving:Connect(function(character)
		for k, v5 in pairs(characters) do
			if v5 == character then
				table.remove(characters, k)
				break
			end
		end
	end)

	if player.Character then
		table.insert(characters, player.Character)
	end
end

game.Players.PlayerAdded:Connect(onPlayerAdded)
local v5 = false

for _, v6 in game.Players:GetPlayers() do
	onPlayerAdded(v6)
end

local function onNewMap(p)
	v3 = p

	local v6 = { [Enum2.Team.Player] = p }

	if GameState.GameMode == "PVP" and not isClient then
		v6 = {}
		v6[Enum2.Team.Blue] = p.Blue
		v6[Enum2.Team.Red] = p.Red
	end

	if isClient then
		local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)
		local localPlayerRaw = PlayerReplicator.GetLocalPlayerRaw()
		v6 = {
			[localPlayerRaw and localPlayerRaw.Team or Enum2.Team.Player] = p
		}

		if not (localPlayerRaw or v5) then
			v5 = true
			PlayerReplicator.GetLocalPlayer():andThen(function()
				v5 = false

				local loadedMapRaw = MapManager.GetLoadedMapRaw()

				if loadedMapRaw then
					onNewMap(loadedMapRaw)
				end
			end)
		end
	end

	for k, v7 in v6 do
		local cliff

		if isClient then
			cliff = workspace:WaitForChild("Cliff")
		else
			cliff = v7:WaitForChild("Cliff")
		end

		local ground

		if isClient then
			ground = workspace:WaitForChild("Ground")
		else
			ground = v7:WaitForChild("Ground")
		end

		local paths = v7:WaitForChild("Paths")
		local v8

		if isClient then
			v8 = workspace:WaitForChild("ClientUnits")
		end

		npcs = { Towers, v8, workspace.CurrentCamera, paths }

		if isClient then
			table.insert(npcs, workspace:WaitForChild("NPCs"))
		end

		local v9 = v2[k]

		v9.blacklistParams.FilterDescendantsInstances = npcs

		v9.whitelistParamsCliff.FilterDescendantsInstances = { cliff }

		v9.whitelistParamsGround.FilterDescendantsInstances = { ground }
	end
end

MapManager.GetLoadedMap():andThen(function(p)
	onNewMap(p)
	MapManager.MapChanged:Connect(onNewMap)
end)

function SharedGameFunctions.StopPlacement()
	local NewPlacementController = require(ReplicatedStorage.Client.Controllers.Game.NewPlacementController)
	NewPlacementController:Stop()
end

function SharedGameFunctions.GeneratePathFromNodes(instance)
	instance:WaitForChild(1)
	local count = #instance:GetChildren()
	local result = table.create(count)

	local position = instance:WaitForChild(1).Position

	table.insert(result, position)
	table.insert(result, position)

	table.insert(result, position:Lerp(instance:WaitForChild(2).Position, 0.5))

	local result2 = {}

	for i = 1, count do
		table.insert(result2, instance:WaitForChild(i))
	end

	for i = 2, count - 1 do
		local child = instance:WaitForChild(i)
		local child2 = instance:WaitForChild(i - 1)
		local child3 = instance:WaitForChild(i + 1)

		child.Transparency = 1
		child2.Transparency = 1
		child3.Transparency = 1

		if not (child and child2) then
			warn(string.format("Path node %s not found in path %s", tostring(i), instance.Name))
			break
		end

		local curveIntensity = child:GetAttribute("CurveIntensity") or 0.25
		local v6 = false

		local v7 = child.Position:Lerp(child2.Position, curveIntensity)

		if (child.Position - child.Position:Lerp(child2.Position, 0.5)).Magnitude > 12 then
			local unit = (child2.Position - child.Position).Unit
			v7 = child.Position + unit * 10.5

			table.insert(result, v7)
		end

		local magnitude = (child.Position - v7).Magnitude

		if (child.Position - result[#result]).Magnitude < 2 then
			table.remove(result, #result)
		end

		if magnitude > 2 then
			if magnitude < 3 then
				table.insert(result, v7)
			else
				local unit = (child2.Position - child.Position).Unit
				table.insert(result, child.Position + unit * 3)
			end
		else
			table.insert(result, child.Position)
			v6 = true
		end

		local lerped = child.Position:Lerp(child3.Position, curveIntensity)

		local magnitude2 = (child.Position - lerped).Magnitude

		if magnitude2 > 2 then
			if magnitude2 < 3 then
				table.insert(result, lerped)
			else
				local unit = (child3.Position - child.Position).Unit
				table.insert(result, child.Position + unit * 3)
			end
		elseif not v6 then
			table.insert(result, child.Position)
		end

		local lerped2 = child.Position:Lerp(child3.Position, 0.5)

		local magnitude3 = (child.Position - lerped2).Magnitude

		if magnitude3 > 12 then
			local unit = (child3.Position - child.Position).Unit
			table.insert(result, child.Position + unit * 10.5)
		end

		if magnitude3 > 24 then
			table.insert(result, lerped2)
		end
	end

	table.insert(result, instance:WaitForChild(count).Position)

	table.insert(result, instance:WaitForChild(count - 1).Position:Lerp(instance:WaitForChild(count).Position, 2))

	return HermiteCardinalSpline:ToLinearPath(result, 0.5, 0.2), result2, result
end

local set = {}

local function warnOnce(p) -- 1 equivalent call inferred from this helper
	if not set[p] then
		warn(p)
		set[p] = true
	end
end

function SharedGameFunctions.CheckTowerCollisions(p: string, vector3: Vector3, p2: number, options, p3, p4: number?)
	if not vector3 then
		return false
	end

	local asset = Asset("Troops", p)
	local v6 = vector3 + Vector3.new(0, 5, 0)

	local class = asset.Properties.Class

	local v7 = p4 or asset.Properties.BoundarySize or SharedGameConstants.DEFAULT_BOUNDARY_SIZE

	local v8 = v2[p2]
	local clone = table.clone(npcs)

	for _, v9 in characters do
		table.insert(clone, v9)
	end

	v8.blacklistParams.FilterDescendantsInstances = clone
	local v9

	if class == Enum2.TowerType.Cliff then
		v9 = v8.whitelistParamsCliff
	else
		v9 = v8.whitelistParamsGround
	end

	if class == Enum2.TowerType.Both then
		v9 = RaycastParams.new()
		v9.FilterType = Enum.RaycastFilterType.Include
		v9.FilterDescendantsInstances = {
			v8.whitelistParamsCliff.FilterDescendantsInstances[1],
			v8.whitelistParamsGround.FilterDescendantsInstances[1]
		}
	end

	local raycastResult = workspace:Raycast(v6, Vector3.new(0, -100, 0), v9)
	local raycastResult2 = workspace:Raycast(v6, Vector3.new(0, -100, 0), v8.blacklistParams)
	local isModifierEnabled = GameState.IsModifierEnabled("Quarantine")

	if
		not raycastResult
		or not raycastResult2
		or raycastResult.Instance ~= raycastResult2.Instance
		or DarkestHourPlacement.IsBlocked(getDarkestHour(), raycastResult.Position)
	then
		return false
	end

	local towers = v.getTowers()

	for _, tower in towers do
		if not (tower ~= p3 and tower.Model ~= p3 and tower and tower.Asset) then
			continue
		end

		if not (tower.PrimaryPart and tower.Model) then
			continue
		end

		local heightOffset = tower.PrimaryPart:FindFirstChild("HeightOffset")
		local v10

		if heightOffset and heightOffset:IsA("Attachment") then
			v10 = heightOffset.WorldPosition
		else
			warnOnce("Tower " .. tower.Name .. " has no HeightOffset attachment!") -- inferred equivalent call
			local boundingBox, v11 = tower.Model:GetBoundingBox()
			v10 = boundingBox.Position - Vector3.new(0, v11.Y * 0.5, 0)
		end

		if math.abs(v10.Y - vector3.Y) > SharedGameConstants.BOUNDARY_HEIGHT then
			continue
		end

		local magnitude = (v10 - raycastResult.Position).Magnitude
		local eventBoundarySize = tower.Replicator and tower.Replicator:Get("EventBoundarySize")
			or tower.Asset.Properties.BoundarySize
			or SharedGameConstants.DEFAULT_BOUNDARY_SIZE

		if isModifierEnabled then
			eventBoundarySize += 10
		end

		if magnitude < eventBoundarySize + v7 then
			return false, tower
		end
	end

	for _, v10 in options or {} do
		local v11 = v10[1]
		local v12 = v10[2]

		if (v11 - raycastResult.Position).Magnitude < (v12 or SharedGameConstants.DEFAULT_BOUNDARY_SIZE) + v7 then
			return false
		end
	end

	return true, raycastResult
end

function SharedGameFunctions.CalculatePlacementPoints(vector3: Vector3, p: number, p2: number)
	local function getValidPoints(p3)
		local points = {}

		for _, point in p3.Points do
			if (point - vector3).Magnitude <= p then
				table.insert(points, point)
			end
		end

		return points
	end

	local validPoints = {}

	for k, v6 in pairs(GameState.Paths[p2]) do
		if not tonumber(k) then
			continue
		end

		local validPoints2 = getValidPoints(v6)

		if not (#validPoints2 <= 0) then
			table.insert(validPoints, validPoints2)
		end
	end

	return validPoints
end

function SharedGameFunctions.CalculatePlacementDistances(vector3: Vector3, p: number, p2: number)
	local function getValidDistances(object)
		local distanceToEnds = {}

		for _, point in object.Points do
			if not ((point - vector3).Magnitude <= p) then
				continue
			end

			local _, v6 = object:GetClosestPoint(point)
			table.insert(distanceToEnds, object:GetDistanceToEnd(v6))
		end

		return distanceToEnds
	end

	local result = {}
	local validDistances = {}

	for k, v6 in pairs(GameState.Paths[p2]) do
		if not tonumber(k) then
			continue
		end

		local validDistances2 = getValidDistances(v6)

		if #validDistances2 <= 0 then
			continue
		end

		table.insert(result, k)
		table.insert(validDistances, validDistances2)
	end

	return validDistances, result
end

function SharedGameFunctions.GetClosestPathFromPoint(p: number, vector3: Vector3)
	local distance = 1e999
	local path = nil
	local position = nil
	local pathToEnd = nil
	local pathName = nil

	for k, v6 in GameState.Paths[p] or GameState.Paths[Enum2.Team.Player] do
		if not tonumber(k) then
			continue
		end

		local closestPoint, v7 = v6:GetClosestPoint(vector3)
		local magnitude = (closestPoint - vector3).Magnitude

		if not (magnitude < distance) then
			continue
		end

		pathName = k
		pathToEnd = v7
		position = closestPoint
		path = v6
		distance = magnitude
	end

	if path then
		return {
			path = path,
			distance = distance,
			position = position,
			pathToEnd = pathToEnd,
			pathName = pathName
		}
	end

	return nil
end

return SharedGameFunctions