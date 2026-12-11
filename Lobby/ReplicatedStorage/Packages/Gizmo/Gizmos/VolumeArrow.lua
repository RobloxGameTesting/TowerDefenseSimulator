local VolumeArrow = {}
VolumeArrow.__index = VolumeArrow

function VolumeArrow.Init(ceive, propertys, request, release, retain, register)
	local self = setmetatable({}, VolumeArrow)

	self.Ceive = ceive
	self.Propertys = propertys
	self.Request = request
	self.Release = release
	self.Retain = retain
	self.Register = register

	return self
end

function VolumeArrow:Draw(vector3: Vector3, vector3_2: Vector3, p: number, p2: number, p3: number, flag: boolean?)
	local ceive = self.Ceive

	if not ceive.Enabled then
		return
	end

	local cframe = CFrame.lookAt(vector3_2 - (vector3_2 - vector3).Unit * (p3 / 2), vector3_2)

	if flag == true then
		local position = cframe.Position
		local magnitude = (position - vector3).Magnitude
		local cframe2 = CFrame.lookAt((vector3 + position) / 2, vector3_2)

		ceive.VolumeCylinder:Draw(cframe2, p, magnitude)
	else
		ceive.Ray:Draw(vector3, vector3_2)
	end

	ceive.VolumeCone:Draw(cframe, p2, p3)
end

function VolumeArrow.Create(p, origin: Vector3, vector3: Vector3, cylinderRadius: number, coneRadius: number, length: number, useCylinder: boolean?)
	local v = {
		Origin = origin,
		End = vector3,
		CylinderRadius = cylinderRadius,
		ConeRadius = coneRadius,
		Length = length,
		UseCylinder = useCylinder,
		AlwaysOnTop = p.Propertys.AlwaysOnTop,
		Transparency = p.Propertys.Transparency,
		Color3 = p.Propertys.Color3,
		Enabled = true,
		Destroy = false
	}

	p.Retain(p, v)

	return v
end

function VolumeArrow:Update(data)
	local ceive = self.Ceive

	ceive.PushProperty("AlwaysOnTop", data.AlwaysOnTop)
	ceive.PushProperty("Transparency", data.Transparency)
	ceive.PushProperty("Color3", data.Color3)

	self:Draw(data.Origin, data.End, data.Radius, data.Length, data.UseCylinder)
end

return VolumeArrow