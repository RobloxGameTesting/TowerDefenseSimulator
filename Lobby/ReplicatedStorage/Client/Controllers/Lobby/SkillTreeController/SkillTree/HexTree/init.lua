--!native
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
require(script.HexTile.HexCoordinate)
local HexTile = require(script.HexTile)
local Promise = require(ReplicatedStorage.Packages.Promise)

local atom = Charm.atom
local subscribe = Charm.subscribe

local HexTree = {}
HexTree.__index = HexTree
HexTree.__class = "HexTree"

function HexTree.new(skillTreeAtoms, p: number?, p2: number?, coordinateMap, nodeDataMap)
	local object = setmetatable({
		Initialized = false,
		SkillTreeAtoms = skillTreeAtoms,
		Atoms = { Active = atom(false) },
		CoordinateMap = coordinateMap,
		NodeDataMap = nodeDataMap,
		TileMeshes = {},
		Threads = {},
		TileMap = {},
		Tiles = {},
		Promises = {},
		ActivatorTiles = {},
		TileCount = 0
	}, HexTree)

	object:_createTiles(p, p2)

	subscribe(object.Atoms.Active, function(p3, _)
		if p3 then
			object:_setActive()
		else
			object:_setInactive()
		end
	end)

	return object
end

function HexTree:GetTileAt(p: number, p2: number)
	return self.TileMap[p] and self.TileMap[p][p2]
end

function HexTree:SetActivatorTiles(activatorTiles)
	self.ActivatorTiles = activatorTiles
end

function HexTree:GetNeighbors(p)
	local coordinate = p.Coordinate
	local tileAts = {}

	for i = 0, 5 do
		local neighbor = coordinate:Neighbor(i)
		local tileAt = self:GetTileAt(neighbor.q, neighbor.r)

		if tileAt then
			table.insert(tileAts, tileAt)
		end
	end

	return tileAts
end

function HexTree:Render(...)
	for _, tile in self.Tiles do
		tile:Render(...)
	end
end

function HexTree:RippleFromTile_BFS(tile2, value: number?, value2: number?)
	if not self.Initialized then
		return
	end

	table.insert(self.Promises, Promise.new(function()
		local set = {}
		local v = {}

		local coordinate = tile2.Coordinate
		set[coordinate:ToString()] = true

		table.insert(v, { tile = tile2, depth = 0 })

		while #v > 0 do
			local v2 = table.remove(v, 1)

			if not v2 then
				continue
			end

			local tile = v2.tile
			local depth = v2.depth
			local v3 = depth * 0.05
			table.insert(self.Promises, Promise.new(function()
				task.wait(v3)
				local subtract = tile.Coordinate:Subtract(coordinate)
				local vector3 = Vector3.new(subtract.q, 0, subtract.r)

				if vector3.Magnitude > 0 then
					tile._tiltAxis = vector3:Cross(Vector3.new(0, 1, 0)).Unit
				else
					tile._tiltAxis = Vector3.new(1, 0, 0)
				end

				tile.TiltSpring:SetOffset(value or 90, true)
				tile.TiltSpring:SetGoal(0)

				tile.BounceSpring:SetOffset(value2 or 1, true)
				tile.BounceSpring:SetGoal(0)

				tile.Atoms.Visible(true)
			end))

			for _, tile3 in self:GetNeighbors(tile) do
				local str = tile3.Coordinate:ToString()

				if set[str] then
					continue
				end

				set[str] = true
				table.insert(v, {
					tile = tile3,
					depth = depth + 1
				})
			end
		end

		table.clear(v)
	end))
end

function HexTree.RippleFromTile_Distance(data, p, flag: boolean?)
	if not data.Initialized then
		return
	end

	local coordinate = p.Coordinate

	table.insert(data.Promises, Promise.new(function()
		for _, tile in data.Tiles do
			tile.Atoms.Visible(true)

			local v = tile.Coordinate:DistanceTo(coordinate) * 0.1

			table.insert(data.Promises, Promise.new(function()
				task.wait(v)
				local subtract = tile.Coordinate:Subtract(coordinate)
				local vector3 = Vector3.new(subtract.q, 0, subtract.r)

				if vector3.Magnitude == 0 then
					return
				end

				local unit = vector3:Cross(Vector3.new(0, 1, 0)).Unit

				tile._tiltAxis = unit

				tile:PlayUnlockAnimation(flag)

				tile.Atoms.Visible(true)
			end))
		end
	end))
end

function HexTree.SetActive(p, flag: boolean)
	p.Atoms.Active(flag)
end

function HexTree.GetTileIndexFromMesh(p, p2)
	for k, tileMesh in p.TileMeshes do
		if tileMesh == p2 then
			return k
		end
	end

	return nil
end

function HexTree:_placeTile(p: number, p2: number, flag: boolean, p3)
	self.TileCount += 1
	local tileCount = self.TileCount

	local v = self.NodeDataMap and self.NodeDataMap[p3]
	local rootTile = HexTile.new(tileCount, p, p2, flag, p3, v)
	self.Tiles[p3] = rootTile
	self.TileMeshes[p3] = rootTile.Mesh

	self.TileMap[p] = self.TileMap[p] or {}
	self.TileMap[p][p2] = rootTile

	if flag then
		self.RootTile = rootTile
	end

	return rootTile
end

function HexTree.WaitUntilLoaded(p)
	repeat
		task.wait(1)
	until p.Initialized
end

function HexTree:_createTiles(p: number?, p2: number?)
	if not self.CoordinateMap then
		return
	end

	for k, coordinate in self.CoordinateMap do
		local v = p and p2 and p == coordinate.q and p2 == coordinate.r and true or false

		local placeTile = self:_placeTile(coordinate.q, coordinate.r, v, k)
		self.TileMap[coordinate.q] = self.TileMap[coordinate.q] or {}
		self.TileMap[coordinate.q][coordinate.r] = placeTile
	end

	self.Initialized = true
end

function HexTree:_setActive()
	self:RippleFromTile_BFS(self.RootTile)
end

function HexTree:_setInactive()
	for _, promis in self.Promises do
		promis:cancel()
	end

	for _, tile in self.Tiles do
		tile.Atoms.Visible(false)
		tile.TiltSpring:SetGoal(0)
	end
end

return HexTree