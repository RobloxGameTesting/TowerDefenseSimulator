--!native
local HexCoordinate = {}
HexCoordinate.__index = HexCoordinate
HexCoordinate.__class = "HexCoordinate"

function HexCoordinate.new(p: number, p2: number)
	return (setmetatable({
		q = p,
		r = p2,
		GetS = function(self)
			return -self.q - self.r
		end
	}, HexCoordinate))
end

function HexCoordinate:Add(p)
	local v = self.q + p.q
	local v2 = self.r + p.r

	return HexCoordinate.new(v, v2)
end

function HexCoordinate.Subtract(p, p2)
	local v = p.q - p2.q
	local v2 = p.r - p2.r

	return HexCoordinate.new(v, v2)
end

function HexCoordinate.DistanceTo(object, object2)
	return (math.max(
		math.abs(object.q - object2.q),
		math.abs(object.r - object2.r),
		(math.abs(object:GetS() - object2:GetS()))
	))
end

local v = {
	HexCoordinate.new(1, 0),
	HexCoordinate.new(1, -1),
	HexCoordinate.new(0, -1),
	HexCoordinate.new(-1, 0),
	HexCoordinate.new(-1, 1),
	HexCoordinate.new(0, 1)
}

function HexCoordinate:Neighbor(p: number)
	local v2 = p >= 0 and p <= 5
	assert(v2, "Direction must be between 0 and 5.")
	return self:Add(v[p + 1])
end

function HexCoordinate.ToString(p)
	return "(" .. p.q .. ", " .. p.r .. ")"
end

function HexCoordinate.ToWorldPosition_FlatTopped(p)
	return (Vector3.new(2.2 * (1.5 * p.q), -1000, 2.2 * (1.7320508075688772 * (p.r + p.q / 2))))
end

function HexCoordinate.ToWorldPosition_PointyTopped(p)
	return (Vector3.new(2.2 * (1.7320508075688772 * (p.q + p.r / 2)), -1000, 2.2 * (1.5 * p.r)))
end

return HexCoordinate