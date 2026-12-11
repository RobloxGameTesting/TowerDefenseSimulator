local newCFrame = CFrame.new
local vector3 = Vector3.new()
newCFrame()
local dot = vector3.Dot
local cross = vector3.Cross

return function(p, p2, p3)
	local v = p.magnitude * p2.magnitude
	local v2 = dot(p, p2)
	local v3 = cross(p, p2)
	local cframe = newCFrame(0, 0, 0, v3.x, v3.y, v3.z, v2 + v)

	if p3 then
		return cframe - cframe * p3 + p3
	end

	return cframe
end