--!native
local BackroomsLayout = {}
BackroomsLayout.Floor = 158.8
BackroomsLayout.DoorWidth = 10
BackroomsLayout.MinRooms = 30
BackroomsLayout.MaxRooms = 56
BackroomsLayout.Clearance = 3
BackroomsLayout.Hub = { X0 = 10985.42, Z0 = -120.58, X1 = 11242.42, Z1 = 106.42 }

BackroomsLayout.HubDoorSlots = {
	{ 10990.42, 11000.42 },
	{ 11100.42, 11110.42 },
	{ 11230.42, 11240.42 }
}

BackroomsLayout.Sections = {
	Level0 = {
		Name = "Level0",
		Rect = { X0 = 10985.42, Z0 = 106.42, X1 = 11242.42, Z1 = 426.42 },
		Height = 16,
		MinSize = 22,
		Features = { "Pillars", "Stubs", "Open", "Dark", "Maze", "Maze", "Stubs", "Pillars" }
	},
	Poolrooms = {
		Name = "Poolrooms",
		Rect = { X0 = 11242.42, Z0 = 106.42, X1 = 11562.42, Z1 = 426.42 },
		Height = 26,
		MinSize = 36,
		Features = { "Basin", "Columns", "Basin", "Flooded", "Columns" }
	},
	Level1 = {
		Name = "Level1",
		Rect = { X0 = 10985.42, Z0 = 520.42, X1 = 11305.42, Z1 = 840.42 },
		Height = 20,
		MinSize = 26,
		Features = { "Crates", "Pillars", "Open", "Puddles", "Crates", "Maze", "Dark" }
	}
}

BackroomsLayout.Grasslands = { X0 = 12000, Z0 = -800, X1 = 13600, Z1 = 800 }

BackroomsLayout.Levels = {
	Hub = { Profile = "Backrooms", Sign = "LEVEL 0" },
	Level0 = { Profile = "Backrooms", Sign = "LEVEL 0" },
	Poolrooms = { Profile = "Poolrooms", Sign = "LEVEL 37" },
	Level1 = { Profile = "Level1", Sign = "LEVEL 1" },
	Grasslands = { Profile = "Grasslands", Sign = "THE GRASSLANDS" }
}

BackroomsLayout.PortalPairs = {
	{ "Level0ToLevel1", "Level1ToLevel0" },
	{ "Level1ToGrasslands", "GrasslandsToLevel1" },
	{ "PoolroomsToGrasslands", "GrasslandsToPoolrooms" }
}

local function near(p: number, p2: number): boolean -- 8 equivalent calls inferred from this helper
	return math.abs(p - p2) < 0.01
end

local function bsp(random, rect, p: number, minSize: number)
	local result = { table.clone(rect) }
	local count = 0

	while #result < p and count < 200 do
		count += 1
		table.sort(result, function(a, b): boolean
			local v = (a.X1 - a.X0) * (a.Z1 - a.Z0)
			local v2 = (b.X1 - b.X0) * (b.Z1 - b.Z0)

			if v ~= v2 then
				return v2 < v
			end

			if a.X0 == b.X0 then
				return a.Z0 < b.Z0
			end

			return a.X0 < b.X0
		end)
		local v = false

		for k, v2 in result do
			local v3 = v2.X1 - v2.X0
			local v4 = v2.Z1 - v2.Z0

			if v2.Hall then
				continue
			end

			local v5

			if minSize * 2 <= v3 and minSize * 2 <= v4 then
				v5 = random:NextNumber() < v3 / (v3 + v4)
			else
				v5 = minSize * 2 <= v3
			end

			if v5 then
				v4 = v3
			end

			if minSize * 2 <= v4 then
				local v6

				if random:NextNumber() < 0.3 then
					v6 = minSize * 2 + 18 <= v4
				else
					v6 = false
				end

				local integer = random:NextInteger(minSize, (math.floor(v4 - minSize - (v6 and 18 or 0))))
				local v7 = not v6 and 0 or random:NextInteger(16, 18)
				table.remove(result, k)

				if v5 then
					table.insert(result, {
						X0 = v2.X0,
						Z0 = v2.Z0,
						X1 = v2.X0 + integer,
						Z1 = v2.Z1
					})

					if v6 then
						table.insert(result, {
							X0 = v2.X0 + integer,
							Z0 = v2.Z0,
							X1 = v2.X0 + integer + v7,
							Z1 = v2.Z1,
							Hall = true
						})
					end

					table.insert(result, {
						X0 = v2.X0 + integer + v7,
						Z0 = v2.Z0,
						X1 = v2.X1,
						Z1 = v2.Z1
					})
				else
					table.insert(result, {
						X0 = v2.X0,
						Z0 = v2.Z0,
						X1 = v2.X1,
						Z1 = v2.Z0 + integer
					})

					if v6 then
						table.insert(result, {
							X0 = v2.X0,
							Z0 = v2.Z0 + integer,
							X1 = v2.X1,
							Z1 = v2.Z0 + integer + v7,
							Hall = true
						})
					end

					table.insert(result, {
						X0 = v2.X0,
						Z0 = v2.Z0 + integer + v7,
						X1 = v2.X1,
						Z1 = v2.Z1
					})
				end

				v = true
				break
			end
		end

		if not v then
			break
		end
	end

	table.sort(result, function(a, b): boolean
		if near(a.Z0, b.Z0) then -- inferred equivalent call
			return a.X0 < b.X0
		end

		return a.Z0 < b.Z0
	end)

	return result
end

local function sharedEdges(list)
	local v = BackroomsLayout.DoorWidth + 6
	local result = {}

	for i = 1, #list do
		for j = i + 1, #list do
			local item = list[i]
			local item2 = list[j]

			for _, v2 in {
				{ item, item2 },
				{ item2, item }
			} do
				local v3 = v2[1]
				local v4 = v2[2]

				if near(v3.X1, v4.X0) then -- inferred equivalent call
					local from = math.max(v3.Z0, v4.Z0)
					local to = math.min(v3.Z1, v4.Z1)

					if v <= to - from then
						table.insert(result, {
							A = i,
							B = j,
							Axis = "X",
							Line = v3.X1,
							From = from,
							To = to,
							Transition = item.Section ~= item2.Section
						})
					end
				end

				if not near(v3.Z1, v4.Z0) then -- inferred equivalent call
					continue
				end

				local from = math.max(v3.X0, v4.X0)
				local to = math.min(v3.X1, v4.X1)

				if v <= to - from then
					table.insert(result, {
						A = i,
						B = j,
						Axis = "Z",
						Line = v3.Z1,
						From = from,
						To = to,
						Transition = item.Section ~= item2.Section
					})
				end
			end
		end
	end

	return result
end

local function placeDoor(random, data)
	local doorWidth = BackroomsLayout.DoorWidth
	local v = data.From + 3
	local v2 = data.To - 3 - doorWidth
	local from = v + math.floor(random:NextNumber() * math.max(0, v2 - v))
	return {
		A = data.A,
		B = data.B,
		Axis = data.Axis,
		Line = data.Line,
		From = from,
		To = from + doorWidth,
		Transition = data.Transition
	}
end

local function doorsOnRoom(p, id: number)
	local result = {}

	for _, door in p.Doors do
		if door.A == id or door.B == id then
			table.insert(result, door)
		end
	end

	for _, hubDoor in p.HubDoors do
		if hubDoor.Room == id then
			table.insert(result, {
				A = 0,
				B = id,
				Axis = "Z",
				Line = BackroomsLayout.Hub.Z1,
				From = hubDoor.From,
				To = hubDoor.To,
				Transition = false
			})
		end
	end

	return result
end

local function blockedNearDoor(items, p: string, p2: number, p3: number, p4: number, p5: number): boolean
	for _, item in items do
		if item.Axis == p and near(item.Line, p2) and item.From - p5 < p4 and p3 < item.To + p5 then -- inferred equivalent call
			return true
		end
	end

	return false
end

local function insideDoorApproach(items, data, p: number): boolean
	for _, item in items do
		local v

		if item.Axis == "X" then
			v = {
				X0 = item.Line - p,
				X1 = item.Line + p,
				Z0 = item.From - 2,
				Z1 = item.To + 2
			}
		else
			v = {
				X0 = item.From - 2,
				X1 = item.To + 2,
				Z0 = item.Line - p,
				Z1 = item.Line + p
			}
		end

		if data.X1 > v.X0 and data.X0 < v.X1 and data.Z1 > v.Z0 and data.Z0 < v.Z1 then
			return true
		end
	end

	return false
end

local function decorate(random, p, state)
	local v = doorsOnRoom(p, state.Id)
	local v2 = state.X1 - state.X0
	local v3 = state.Z1 - state.Z0

	if state.Feature == "Pillars" or state.Feature == "Columns" or state.Feature == "Crates" then
		local v4 = state.Feature == "Pillars" and 2 or state.Feature == "Crates" and 5 or 4
		local v5

		if state.Feature == "Columns" then
			v5 = random:NextInteger(18, 24)
		else
			v5 = random:NextInteger(14, 18)
		end

		local v6 = math.floor((v2 - 18) / v5)
		local v7 = math.floor((v3 - 18) / v5)
		local v8 = state.X0 + (v2 - v6 * v5) / 2
		local v9 = state.Z0 + (v3 - v7 * v5) / 2

		for i = 0, v6 do
			for j = 0, v7 do
				local v10 = v8 + i * v5
				local v11 = v9 + j * v5
				local v12 = {
					X0 = v10 - v4 / 2,
					X1 = v10 + v4 / 2,
					Z0 = v11 - v4 / 2,
					Z1 = v11 + v4 / 2
				}

				if not (v12.X0 > state.X0 + 9 - 1 and v12.X1 < state.X1 - 9 + 1 and v12.Z0 > state.Z0 + 9 - 1) then
					continue
				end

				if not (v12.Z1 < state.Z1 - 9 + 1) or insideDoorApproach(v, v12, 10) then
					continue
				end

				table.insert(state.Blocks, v12)
			end
		end
	elseif state.Feature == "Stubs" then
		local v4 = v3 <= v2
		local v5 = if v4 then v3 else v2
		local v6 = v5 - 14

		if v6 >= 8 then
			local v7 = random:NextNumber() < 0.5

			if not v4 then
				v2 = v3
			end

			local v8 = math.floor((v2 - 20) / 14)

			for i = 1, v8 do
				local v9 = if v4 then state.X0 else state.Z0
				local v10 = math.floor(v9 + 10 + i * ((v2 - 20) / (v8 + 1))) + 0.42
				local v11

				if v4 then
					local z0

					if v7 then
						z0 = state.Z0
					else
						z0 = state.Z1 - v6
					end

					v11 = {
						X0 = v10 - 0.5,
						X1 = v10 + 0.5,
						Z0 = z0,
						Z1 = z0 + v6
					}
				else
					local x0

					if v7 then
						x0 = state.X0
					else
						x0 = state.X1 - v6
					end

					v11 = {
						X0 = x0,
						X1 = x0 + v6,
						Z0 = v10 - 0.5,
						Z1 = v10 + 0.5
					}
				end

				local v12

				if v4 then
					v12 = if v7 then state.Z0 else state.Z1
				else
					v12 = if v7 then state.X0 else state.X1
				end

				if not (blockedNearDoor(v, v4 and "Z" or "X", v12, v10 - 0.5, v10 + 0.5, 9) or insideDoorApproach(v, v11, 9)) then
					table.insert(state.Blocks, v11)
				end

				v7 = not v7
			end
		end
	elseif state.Feature == "Maze" then
		for i = state.X0 + 8 + 8, state.X1 - 8 - 8, 16 do
			for j = state.Z0 + 8 + 8, state.Z1 - 8 - 8, 16 do
				if not (random:NextNumber() < 0.55) then
					continue
				end

				local v4

				if random:NextNumber() < 0.5 then
					v4 = {
						X0 = i,
						X1 = math.min(i + 8, state.X1 - 8),
						Z0 = j - 0.5,
						Z1 = j + 0.5
					}
				else
					v4 = {
						X0 = i - 0.5,
						X1 = i + 0.5,
						Z0 = j,
						Z1 = math.min(j + 8, state.Z1 - 8)
					}
				end

				if not insideDoorApproach(v, v4, 10) then
					table.insert(state.Blocks, v4)
				end
			end
		end
	elseif state.Feature == "Basin" and v2 - 22 >= 16 and v3 - 22 >= 16 then
		state.Basin = {
			X0 = state.X0 + 11,
			Z0 = state.Z0 + 11,
			X1 = state.X1 - 11,
			Z1 = state.Z1 - 11
		}
	end
end

local function rasterize(data)
	local minValue = 1e999
	local minZ0 = 1e999
	local maxX1 = -1e999
	local maxZ1 = -1e999

	for _, room in data.Rooms do
		local x0 = room.X0
		minValue = math.min(minValue, x0)
		minZ0 = math.min(minZ0, room.Z0)
		maxX1 = math.max(maxX1, room.X1)
		maxZ1 = math.max(maxZ1, room.Z1)
	end

	local v = minZ0 - 12
	local v2 = math.ceil(maxX1 - minValue) + 2
	local v3 = math.ceil(maxZ1 - v) + 2
	local result = table.create(v2 * v3, true)

	local function fill(flag: boolean, p: number, p2: number, p3: number, p4: number)
		local v4 = math.max(1, math.floor(p - minValue) + 1)
		local v5 = math.min(v2, (math.ceil(p3 - minValue)))

		for i = math.max(1, math.floor(p2 - v) + 1), math.min(v3, (math.ceil(p4 - v))) do
			for j = v4, v5 do
				result[(i - 1) * v2 + j] = flag
			end
		end
	end
	local function mark(p: number, p2: number, p3: number, p4: number) -- 6 equivalent calls inferred from this helper
		fill(true, p, p2, p3, p4)
	end
	local function clear(x0: number, p: number, x1: number, z1: number) -- 2 equivalent calls inferred from this helper
		fill(false, x0, p, x1, z1)
	end

	for _, room in data.Rooms do
		clear(room.X0, room.Z0, room.X1, room.Z1) -- inferred equivalent call
	end

	clear(BackroomsLayout.Hub.X0, v, BackroomsLayout.Hub.X1, BackroomsLayout.Hub.Z1) -- inferred equivalent call

	for _, wall in data.Walls do
		if wall.Axis == "X" then
			mark(wall.Line - 0.5, wall.From, wall.Line + 0.5, wall.To) -- inferred equivalent call
		else
			mark(wall.From, wall.Line - 0.5, wall.To, wall.Line + 0.5) -- inferred equivalent call
		end
	end

	local z1 = BackroomsLayout.Hub.Z1
	local v4 = BackroomsLayout.Hub.X0
	local clone = table.clone(data.HubDoors)
	table.sort(clone, function(a, b): boolean
		return a.From < b.From
	end)

	for _, v5 in clone do
		mark(v4, z1 - 1, v5.From, z1) -- inferred equivalent call
		v4 = v5.To
	end

	mark(v4, z1 - 1, BackroomsLayout.Hub.X1, z1) -- inferred equivalent call
	mark(minValue, v, maxX1, v + 1) -- inferred equivalent call

	for _, room in data.Rooms do
		for _, block in room.Blocks do
			mark(block.X0, block.Z0, block.X1, block.Z1) -- inferred equivalent call
		end
	end

	return result, v2, v3, minValue, v
end

function BackroomsLayout.walkable(p, p2: number)
	local v, sx, sz, minX, minZ = rasterize(p)

	local v2 = table.create(sx * sz, false)

	for i = 1, sz do
		local v3 = (i - 1) * sx

		for j = 1, sx do
			local v4 = true

			for k = math.max(1, j - p2), math.min(sx, j + p2) do
				if v[v3 + k] then
					v4 = false
					break
				end
			end

			v2[v3 + j] = v4
		end
	end

	local walkable = table.create(sx * sz, false)

	for i = 1, sz do
		for j = 1, sx do
			local v3 = true

			for k = math.max(1, i - p2), math.min(sz, i + p2) do
				if not v2[(k - 1) * sx + j] then
					v3 = false
					break
				end
			end

			walkable[(i - 1) * sx + j] = v3
		end
	end

	return {
		Walkable = walkable,
		SX = sx,
		SZ = sz,
		MinX = minX,
		MinZ = minZ
	}
end

function BackroomsLayout.cellOf(data, vector3: Vector3)
	local v = math.floor(vector3.X - data.MinX)
	local v2 = math.floor(vector3.Z - data.MinZ)

	if v < 0 or v2 < 0 or data.SX <= v or data.SZ <= v2 then
		return nil
	end

	return v2 * data.SX + v + 1
end

function BackroomsLayout.flowField(data, vector3: Vector3, value: number?)
	local v = value or 1e999
	local sx = data.SX
	local v2 = data.SX * data.SZ
	local walkable = data.Walkable
	local result = table.create(v2, 1e999)
	local v3 = BackroomsLayout.cellOf(data, vector3)

	if not v3 then
		return result
	end

	if not walkable[v3] then
		local v4 = (v3 - 1) % sx
		local v5 = 1e999
		local v6 = nil

		for i = -6, 6 do
			for j = -6, 6 do
				local v7 = v3 + i * sx + j
				local v8 = v4 + j

				if not (v8 >= 0 and v8 < sx and v7 >= 1 and v7 <= v2) then
					continue
				end

				if not (walkable[v7] and j * j + i * i < v5) then
					continue
				end

				v5 = j * j + i * i
				v6 = v7
			end
		end

		if not v6 then
			return result
		end

		v3 = v6
	end

	result[v3] = 0
	local v4 = table.create(4096)
	v4[1] = v3
	local v5 = 1
	local v6 = 1

	while v5 <= v6 do
		local v7 = v4[v5]
		v5 += 1
		local v8 = result[v7] + 1

		if not (v8 <= v) then
			continue
		end

		local v9 = (v7 - 1) % sx

		if v9 > 0 and walkable[v7 - 1] and v8 < result[v7 - 1] then
			result[v7 - 1] = v8
			v6 += 1
			v4[v6] = v7 - 1
		end

		if v9 < sx - 1 and walkable[v7 + 1] and v8 < result[v7 + 1] then
			result[v7 + 1] = v8
			v6 += 1
			v4[v6] = v7 + 1
		end

		if sx < v7 and walkable[v7 - sx] and v8 < result[v7 - sx] then
			result[v7 - sx] = v8
			v6 += 1
			v4[v6] = v7 - sx
		end

		if not (v7 + sx <= v2 and walkable[v7 + sx] and v8 < result[v7 + sx]) then
			continue
		end

		result[v7 + sx] = v8
		v6 += 1
		v4[v6] = v7 + sx
	end

	return result
end

function BackroomsLayout.flowDirection(p, p2, vector3: Vector3, flag: boolean?)
	local cell = BackroomsLayout.cellOf(p, vector3)

	if not cell or p2[cell] == 1e999 then
		return nil
	end

	local sx = p.SX
	local v = (cell - 1) % sx
	local v2 = p2[cell]
	local total = 0
	local total2 = 0

	for i = -2, 2 do
		for j = -2, 2 do
			if not ((j ~= 0 or i ~= 0) and v + j >= 0 and v + j < sx) then
				continue
			end

			local v3 = p2[cell + i * sx + j]

			if not (v3 and v3 ~= 1e999) then
				continue
			end

			local v4

			if flag then
				v4 = v2 < v3
			else
				v4 = v3 < v2
			end

			if not v4 then
				continue
			end

			local v5 = math.abs(v2 - v3) / math.sqrt(j * j + i * i)
			total += j * v5
			total2 += i * v5
		end
	end

	local vector3_2 = Vector3.new(total, 0, total2)

	if vector3_2.Magnitude < 0.001 then
		return nil
	end

	return vector3_2.Unit
end

function BackroomsLayout.validate(data)
	local count = #data.Rooms

	if count < BackroomsLayout.MinRooms or BackroomsLayout.MaxRooms < count then
		return false, `room count {count}`
	end

	if #data.HubDoors == 0 then
		return false, "no hub door"
	end

	for _, door in data.Doors do
		if door.To - door.From < 8 then
			return false, "narrow door"
		end
	end

	local walkable = BackroomsLayout.walkable(data, BackroomsLayout.Clearance)
	local walkable2 = walkable.Walkable
	local sx = walkable.SX
	local sz = walkable.SZ
	local minX = walkable.MinX
	local minZ = walkable.MinZ

	local function cellOf(p: number, p2: number) -- 6 equivalent calls inferred from this helper
		return math.floor(p2 - minZ) * sx + math.floor(p - minX) + 1
	end

	local hubDoor = data.HubDoors[1]
	local v = cellOf((hubDoor.From + hubDoor.To) / 2, BackroomsLayout.Hub.Z1 - 6) -- inferred equivalent call

	if not walkable2[v] then
		return false, "hub door blocked"
	end

	local v2 = table.create(sx * sz, false)
	local v3 = { v }
	v2[v] = true
	local level1ToLevel0 = data.Portals.Level1ToLevel0

	if level1ToLevel0 then
		local v4 = cellOf(level1ToLevel0.X + level1ToLevel0.NX * 6, level1ToLevel0.Z + level1ToLevel0.NZ * 6) -- inferred equivalent call

		if not walkable2[v4] then
			return false, "level 1 arrival blocked"
		end

		v2[v4] = true
		table.insert(v3, v4)
	end

	local v4 = 1

	while v4 <= #v3 do
		local v5 = v3[v4]
		v4 += 1
		local v6 = (v5 - 1) % sx
		local v7

		if v6 > 0 then
			v7 = v5 - 1
		end

		local v8

		if v6 < sx - 1 then
			v8 = v5 + 1
		end

		for _, v9 in {
			v7,
			v8,
			v5 - sx,
			v5 + sx
		} do
			if not v9 or not (v9 >= 1) or not (v9 <= sx * sz) or v2[v9] then
				continue
			end

			if not walkable2[v9] then
				continue
			end

			v2[v9] = true
			table.insert(v3, v9)
		end
	end

	for _, room in data.Rooms do
		local flag = false

		for i = math.floor(room.Z0) + 1, math.floor(room.Z1) - 1, 2 do
			for j = math.floor(room.X0) + 1, math.floor(room.X1) - 1, 2 do
				if v2[cellOf(j, i)] then -- inferred equivalent call
					flag = true
					break
				end
			end

			if flag then
				break
			end
		end

		if not flag then
			return false, `room {room.Id} unreachable`
		end
	end

	local exit = data.Exit

	if not v2[cellOf(exit.X + exit.NX * 5, exit.Z + exit.NZ * 5)] then -- inferred equivalent call
		return false, "exit unreachable"
	end

	for k, portal in data.Portals do
		if not v2[cellOf(portal.X + portal.NX * 5, portal.Z + portal.NZ * 5)] then -- inferred equivalent call
			return false, `{k} unreachable`
		end
	end

	for _, spawn in data.Spawns do
		if not v2[cellOf(spawn.X, spawn.Z)] then -- inferred equivalent call
			return false, "spawn unreachable"
		end
	end

	return true, nil
end

local function wallKey(p: string, p2: number, section: string) -- 2 equivalent calls inferred from this helper
	return `{section == "Level1" and "Level1" or "Level0"}:{p}:{math.floor(p2 * 100 + 0.5)}`
end

local function buildWalls(state)
	local v = {}
	local function add(axis: string, line: number, p: number, p2: number, section: string)
		local v2 = wallKey(axis, line, section) -- inferred equivalent call
		local v3 = v[v2]

		if not v3 then
			v3 = {
				Axis = axis,
				Line = line,
				Spans = {},
				Cuts = {},
				Section = section
			}
			v[v2] = v3
		end

		if section == "Poolrooms" then
			v3.Section = "Poolrooms"
		end

		table.insert(v3.Spans, { p, p2 })
	end

	for _, room in state.Rooms do
		add("Z", room.Z0, room.X0, room.X1, room.Section)
		add("Z", room.Z1, room.X0, room.X1, room.Section)
		add("X", room.X0, room.Z0, room.Z1, room.Section)
		add("X", room.X1, room.Z0, room.Z1, room.Section)
	end

	local hub = BackroomsLayout.Hub

	for _, v2 in v do
		if v2.Axis == "Z" and near(v2.Line, hub.Z1) then -- inferred equivalent call
			table.insert(v2.Cuts, { hub.X0, hub.X1 })
		end
	end

	for _, door in state.Doors do
		table.insert(v[wallKey(door.Axis, door.Line, state.Rooms[door.A].Section)].Cuts, { door.From, door.To }) -- inferred equivalent call
	end

	local walls = {}

	for _, v2 in v do
		table.sort(v2.Spans, function(a, b): boolean
			return a[1] < b[1]
		end)

		local v3 = {}

		for _, span in v2.Spans do
			local v4 = v3[#v3]

			if v4 and span[1] <= v4[2] + 0.01 then
				v4[2] = math.max(v4[2], span[2])
			else
				table.insert(v3, { span[1], span[2] })
			end
		end

		table.sort(v2.Cuts, function(a, b): boolean
			return a[1] < b[1]
		end)

		for _, v4 in v3 do
			local from = v4[1]

			for _, cut in v2.Cuts do
				if not (from < cut[2] and cut[1] < v4[2]) then
					continue
				end

				if cut[1] - from > 0.01 then
					table.insert(walls, {
						Axis = v2.Axis,
						Line = v2.Line,
						From = from,
						To = cut[1],
						Section = v2.Section
					})
				end

				from = math.max(from, cut[2])
			end

			if v4[2] - from > 0.01 then
				table.insert(walls, {
					Axis = v2.Axis,
					Line = v2.Line,
					From = from,
					To = v4[2],
					Section = v2.Section
				})
			end
		end
	end

	table.sort(walls, function(a, b): boolean
		if a.Axis ~= b.Axis then
			return a.Axis < b.Axis
		end

		if near(a.Line, b.Line) then -- inferred equivalent call
			return a.From < b.From
		end

		return a.Line < b.Line
	end)

	state.Walls = walls
end

local function graphDistances(p)
	local result = {}
	local v = {}

	for _, hubDoor in p.HubDoors do
		if result[hubDoor.Room] ~= nil then
			continue
		end

		result[hubDoor.Room] = 0
		table.insert(v, hubDoor.Room)
	end

	local v2 = 1

	while v2 <= #v do
		local v3 = v[v2]
		v2 += 1

		for _, door in p.Doors do
			local v4

			if door.A == v3 then
				v4 = door.B
			elseif door.B == v3 then
				v4 = door.A
			end

			if not (v4 and result[v4] == nil) then
				continue
			end

			result[v4] = result[v3] + 1
			table.insert(v, v4)
		end
	end

	return result
end

local function pickWallSpot(object, p, list, items)
	local v = {}

	for _, item in list do
		local v2 = false

		for _, item2 in items do
			if item2.Room == item.Id then
				v2 = true
			end
		end

		if not v2 then
			table.insert(v, item)
		end
	end

	if #v > 0 then
		list = v
	end

	if #list == 0 then
		return nil
	end

	for _ = 1, 40 do
		local item = list[object:NextInteger(1, #list)]
		local v2 = doorsOnRoom(p, item.Id)
		local integer = object:NextInteger(1, 4)
		local v3, v4, v5, v6, nz, nx

		if integer == 1 then
			v3 = item.X0
			v4 = item.Z0
			v5 = item.Z1
			v6 = "X"
			nz = 0
			nx = 1
		elseif integer == 2 then
			v3 = item.X1
			v4 = item.Z0
			v5 = item.Z1
			v6 = "X"
			nz = 0
			nx = -1
		else
			if integer == 3 then
				v3 = item.Z0
				v4 = item.X0
				v5 = item.X1
				v6 = "Z"
				nz = 1
			else
				v3 = item.Z1
				v4 = item.X0
				v5 = item.X1
				v6 = "Z"
				nz = -1
			end

			nx = 0
		end

		local v7

		if v6 == "Z" then
			v7 = near(v3, BackroomsLayout.Hub.Z1) -- inferred equivalent call
		else
			v7 = false
		end

		if not (v5 - v4 >= 30) or v7 then
			continue
		end

		local v8 = math.floor(v4 + 12 + object:NextNumber() * (v5 - v4 - 24)) + 0.42
		local v9

		if v6 == "X" then
			v9 = {
				X0 = v3 + nx * 1,
				X1 = v3 + nx * 12,
				Z0 = v8 - 5,
				Z1 = v8 + 5
			}
		else
			v9 = {
				X0 = v8 - 5,
				X1 = v8 + 5,
				Z0 = v3 + nz * 1,
				Z1 = v3 + nz * 12
			}
		end

		local v10 = {
			X0 = math.min(v9.X0, v9.X1),
			X1 = math.max(v9.X0, v9.X1),
			Z0 = math.min(v9.Z0, v9.Z1),
			Z1 = math.max(v9.Z0, v9.Z1)
		}

		local v11 = not blockedNearDoor(v2, v6, v3, v8 - 6, v8 + 6, 4)

		for _, block in item.Blocks do
			if not (block.X1 > v10.X0 and block.X0 < v10.X1 and block.Z1 > v10.Z0 and block.Z0 < v10.Z1) then
				continue
			end

			v11 = false
		end

		if item.Basin then
			local basin = item.Basin

			if basin.X1 > v10.X0 and basin.X0 < v10.X1 and basin.Z1 > v10.Z0 and basin.Z0 < v10.Z1 then
				v11 = false
			end
		end

		for _, item2 in items do
			local x = item2.X
			local v12 = if v6 == "X" then v3 else v8

			if not (math.abs(x - v12) < 14) then
				continue
			end

			local z = item2.Z
			local v13 = if v6 == "Z" then v3 else v8

			if math.abs(z - v13) < 14 then
				v11 = false
			end
		end

		if v11 then
			local v12

			if v6 == "X" then
				v12 = v3 + nx * 0.5
			else
				v12 = v8
			end

			if v6 == "Z" then
				v8 = v3 + nz * 0.5
			end

			return {
				X = v12,
				Z = v8,
				NX = nx,
				NZ = nz,
				Room = item.Id
			}
		end
	end

	return nil
end

local function pickExit(random, p)
	local v = graphDistances(p)
	local maxValue = 0

	for _, room in p.Rooms do
		maxValue = math.max(maxValue, v[room.Id] or 0)
	end

	local rooms = {}

	for _, room in p.Rooms do
		if not (v[room.Id] and v[room.Id] >= math.max(2, maxValue - 1)) then
			continue
		end

		table.insert(rooms, room)
	end

	return pickWallSpot(random, p, rooms, {})
end

local function roomsIn(p, p2: string)
	local rooms = {}

	for _, room in p.Rooms do
		if room.Section == p2 then
			table.insert(rooms, room)
		end
	end

	return rooms
end

local function pickSpawns(random, p)
	local vector3s = {}

	for _, room in p.Rooms do
		for _ = 1, 6 do
			local v = room.X0 + 6 + random:NextNumber() * (room.X1 - room.X0 - 12)
			local v2 = room.Z0 + 6 + random:NextNumber() * (room.Z1 - room.Z0 - 12)
			local flag = true

			for _, block in room.Blocks do
				if not (block.X0 - 4 < v and v < block.X1 + 4 and block.Z0 - 4 < v2 and v2 < block.Z1 + 4) then
					continue
				end

				flag = false
			end

			if room.Basin then
				local basin = room.Basin

				if basin.X0 - 2 < v and v < basin.X1 + 2 and basin.Z0 - 2 < v2 and v2 < basin.Z1 + 2 then
					flag = false
				end
			end

			if flag then
				table.insert(vector3s, (Vector3.new(v, BackroomsLayout.Floor, v2)))
				break
			end
		end
	end

	return vector3s
end

function BackroomsLayout.attempt(seed: number)
	local random = Random.new(seed)
	local level0 = BackroomsLayout.Sections.Level0
	local poolrooms = BackroomsLayout.Sections.Poolrooms
	local level1 = BackroomsLayout.Sections.Level1

	local rooms = {}

	for _, v in {
		{ level0, (random:NextInteger(14, 22)) },
		{ poolrooms, (random:NextInteger(8, 14)) },
		{ level1, (random:NextInteger(8, 14)) }
	} do
		local v2 = v[1]
		local v3 = v[2]

		for _, v4 in bsp(random, v2.Rect, v3, v2.MinSize) do
			v4.Id = #rooms + 1
			v4.Section = v2.Name
			v4.Feature = v4.Hall and "Hall" or v2.Features[random:NextInteger(1, #v2.Features)]
			v4.Hall = nil
			v4.Blocks = {}
			table.insert(rooms, v4)
		end
	end

	local hub = BackroomsLayout.Hub
	local v = {
		Seed = seed,
		Rooms = rooms,
		Doors = {},
		HubDoors = {},
		Walls = {},
		Exit = {
			X = 0,
			Z = 0,
			NX = 1,
			NZ = 0,
			Room = 0
		},
		Portals = {},
		Spawns = {}
	}

	for _, hubDoorSlot in BackroomsLayout.HubDoorSlots do
		for _, v2 in rooms do
			if not (v2.Section == "Level0" and near(v2.Z0, hub.Z1) and hubDoorSlot[1] >= v2.X0 + 3 and hubDoorSlot[2] <= v2.X1 - 3) then -- inferred equivalent call
				continue
			end

			if not (#v.HubDoors == 0 or random:NextNumber() < 0.6) then
				continue
			end

			table.insert(v.HubDoors, { From = hubDoorSlot[1], To = hubDoorSlot[2], Room = v2.Id })
		end
	end

	local v2 = sharedEdges(rooms)

	for i = #v2, 2, -1 do
		local integer = random:NextInteger(1, i)
		local v3 = v2[integer]
		local v4 = v2[i]
		v2[i] = v3
		v2[integer] = v4
	end

	local v3 = {}

	for _, v4 in rooms do
		v3[v4.Id] = v4.Id
	end

	local function find(p: number) -- 2 equivalent calls inferred from this helper
		while v3[p] ~= p do
			v3[p] = v3[v3[p]]
			p = v3[p]
		end

		return p
	end

	local count = 0

	for _, v4 in v2 do
		local v5 = find(v4.A) -- inferred equivalent call
		local v6 = find(v4.B) -- inferred equivalent call

		if not (v5 ~= v6 or not v4.Transition and random:NextNumber() < 0.3 or v4.Transition and count < 2 and random:NextNumber() < 0.35) then
			continue
		end

		v3[v5] = v6
		table.insert(v.Doors, placeDoor(random, v4))

		if v4.Transition then
			count += 1
		end
	end

	for _, v4 in rooms do
		decorate(random, v, v4)
	end

	buildWalls(v)

	local exit = pickExit(random, v)

	if not exit then
		return nil
	end

	v.Exit = exit
	local v4 = { exit }

	for _, v5 in {
		{ "Level0ToLevel1", "Level0" },
		{ "Level1ToLevel0", "Level1" },
		{ "Level1ToGrasslands", "Level1" },
		{ "PoolroomsToGrasslands", "Poolrooms" }
	} do
		local v6 = pickWallSpot(random, v, roomsIn(v, v5[2]), v4)

		if not v6 then
			return nil
		end

		v.Portals[v5[1]] = v6
		table.insert(v4, v6)
	end

	v.Spawns = pickSpawns(random, v)

	if BackroomsLayout.validate(v) then
		return v
	end

	for _, v5 in rooms do
		if not (v5.Feature == "Maze" or v5.Feature == "Stubs") then
			continue
		end

		v5.Feature = "Open"
		v5.Blocks = {}
	end

	return if BackroomsLayout.validate(v) then v else nil
end

function BackroomsLayout.generate(p: number)
	for i = 0, 11 do
		local attempt = BackroomsLayout.attempt(p + i * 7919)

		if attempt then
			return attempt
		end
	end

	return nil
end

function BackroomsLayout.sectionAt(vector3: Vector3)
	for k, section in BackroomsLayout.Sections do
		local rect = section.Rect

		if vector3.X >= rect.X0 and vector3.X <= rect.X1 and vector3.Z >= rect.Z0 and vector3.Z <= rect.Z1 then
			return k
		end
	end

	local grasslands = BackroomsLayout.Grasslands

	if
		vector3.X >= grasslands.X0
		and vector3.X <= grasslands.X1
		and vector3.Z >= grasslands.Z0
		and vector3.Z <= grasslands.Z1
	then
		return "Grasslands"
	end

	local hub = BackroomsLayout.Hub

	if vector3.X >= hub.X0 and vector3.X <= hub.X1 and vector3.Z >= hub.Z0 and vector3.Z <= hub.Z1 then
		return "Hub"
	end

	return nil
end

function BackroomsLayout.flat(vector3: Vector3)
	return (Vector3.new(vector3.X, BackroomsLayout.Floor, vector3.Z))
end

function BackroomsLayout.ceilingAt(vector3: Vector3)
	local v = BackroomsLayout.Sections[BackroomsLayout.sectionAt(vector3) or ""] or BackroomsLayout.Sections.Level0
	return BackroomsLayout.Floor + v.Height
end

function BackroomsLayout.spawnsIn(p, p2: string)
	local spawns = {}

	for _, spawn in p.Spawns do
		local roomAt = BackroomsLayout.roomAt(p, spawn)

		if roomAt and roomAt.Section == p2 then
			table.insert(spawns, spawn)
		end
	end

	return spawns
end

function BackroomsLayout.roomAt(p, vector3: Vector3)
	for _, room in p.Rooms do
		if vector3.X >= room.X0 and vector3.X <= room.X1 and vector3.Z >= room.Z0 and vector3.Z <= room.Z1 then
			return room
		end
	end

	return nil
end

function BackroomsLayout.doorCenter(data)
	local midpoint = (data.From + data.To) / 2

	if data.Axis == "X" then
		return (Vector3.new(data.Line, BackroomsLayout.Floor, midpoint))
	end

	return (Vector3.new(midpoint, BackroomsLayout.Floor, data.Line))
end

function BackroomsLayout.route(p, p2: number, p3: number)
	if p2 == p3 then
		return {}
	end

	local v = { [p2] = false }
	local v2 = { p2 }
	local v3 = 1

	while v3 <= #v2 do
		local room = v2[v3]
		v3 += 1

		for _, door in p.Doors do
			local v4

			if door.A == room then
				v4 = door.B
			elseif door.B == room then
				v4 = door.A
			end

			if not (v4 and v[v4] == nil) then
				continue
			end

			v[v4] = { Room = room, Door = door }

			if v4 == p3 then
				local result = {}

				while v[v4] do
					table.insert(result, 1, v[v4].Door)
					v4 = v[v4].Room
				end

				return result
			end

			table.insert(v2, v4)
		end
	end

	return nil
end

return BackroomsLayout