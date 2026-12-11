local Arrow = {}
Arrow.__index = Arrow

function Arrow.Init(ceive, propertys, request, release, retain)
	local self = setmetatable({}, Arrow)

	self.Ceive = ceive
	self.Propertys = propertys
	self.Request = request
	self.Release = release
	self.Retain = retain

	return self
end

function Arrow:Draw(vector3: Vector3, vector3_2: Vector3, p: number, p2: number, p3: number)
	local ceive = self.Ceive

	if not ceive.Enabled then
		return
	end

	ceive.Ray:Draw(vector3, vector3_2)

	local cframe = CFrame.lookAt(vector3_2 + (vector3 - vector3_2).Unit * (p2 / 2), vector3_2)
	ceive.Cone:Draw(cframe, p, p2, p3)
end

function Arrow.Create(p, origin: Vector3, vector3: Vector3, radius: number, length: number, subdivisions: number)
	local v = {
		Origin = origin,
		End = vector3,
		Radius = radius,
		Length = length,
		Subdivisions = subdivisions,
		AlwaysOnTop = p.Propertys.AlwaysOnTop,
		Transparency = p.Propertys.Transparency,
		Color3 = p.Propertys.Color3,
		Enabled = true,
		Destroy = false
	}

	p.Retain(p, v)

	return v
end

function Arrow:Update(data)
	local ceive = self.Ceive

	ceive.PushProperty("AlwaysOnTop", data.AlwaysOnTop)
	ceive.PushProperty("Transparency", data.Transparency)
	ceive.PushProperty("Color3", data.Color3)

	self:Draw(data.Origin, data.End, data.Radius, data.Length, data.Subdivisions)
end

return Arrow