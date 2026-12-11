local function Map(p, p2, p3, p4, p5) -- 3 equivalent calls inferred from this helper
	return (p - p2) / (p3 - p2) * (p5 - p4) + p4
end

local Mesh = {}
Mesh.__index = Mesh

function Mesh.Init(ceive, propertys, request, release, retain)
	local self = setmetatable({}, Mesh)

	self.Ceive = ceive
	self.Propertys = propertys
	self.Request = request
	self.Release = release
	self.Retain = retain

	return self
end

function Mesh:Draw(cframe: CFrame, vector3: Vector3, items, items2)
	local ceive = self.Ceive

	if not ceive.Enabled then
		return
	end

	local maxX = -1e999
	local maxY = -1e999
	local maxZ = -1e999
	local minX = 1e999
	local minY = 1e999
	local minZ = 1e999

	for _, item in items do
		maxX = math.max(maxX, item.x)
		maxY = math.max(maxY, item.y)
		maxZ = math.max(maxZ, item.z)

		minX = math.min(minX, item.x)
		minY = math.min(minY, item.y)
		minZ = math.min(minZ, item.z)
	end

	for k, item in items do
		items[k] = cframe * CFrame.new(Vector3.new(
			Map(item.x, minX, maxX, -0.5, 0.5), -- inferred equivalent call
			Map(item.y, minY, maxY, -0.5, 0.5), -- inferred equivalent call
			Map(item.z, minZ, maxZ, -0.5, 0.5) -- inferred equivalent call
		) * vector3)
	end

	for _, item in items2 do
		if #item == 3 then
			local item2 = items[item[1].v]
			local item3 = items[item[2].v]
			local item4 = items[item[3].v]

			ceive.Ray:Draw(item2.Position, item3.Position)
			ceive.Ray:Draw(item3.Position, item4.Position)
			ceive.Ray:Draw(item4.Position, item2.Position)
		else
			local item2 = items[item[1].v]
			local item3 = items[item[2].v]
			local item4 = items[item[3].v]
			local item5 = items[item[4].v]

			ceive.Ray:Draw(item2.Position, item3.Position)
			ceive.Ray:Draw(item2.Position, item5.Position)
			ceive.Ray:Draw(item5.Position, item3.Position)

			ceive.Ray:Draw(item4.Position, item5.Position)
			ceive.Ray:Draw(item3.Position, item4.Position)
		end
	end
end

function Mesh.Create(p, transform: CFrame, size: Vector3, vertices, faces)
	local v = {
		Transform = transform,
		Size = size,
		Vertices = vertices,
		Faces = faces,
		AlwaysOnTop = p.Propertys.AlwaysOnTop,
		Transparency = p.Propertys.Transparency,
		Color3 = p.Propertys.Color3,
		Enabled = true,
		Destroy = false
	}

	p.Retain(p, v)

	return v
end

function Mesh:Update(data)
	local ceive = self.Ceive

	ceive.PushProperty("AlwaysOnTop", data.AlwaysOnTop)
	ceive.PushProperty("Transparency", data.Transparency)
	ceive.PushProperty("Color3", data.Color3)

	self:Draw(data.Transform, data.Size, data.Vertices, data.Faces)
end

return Mesh