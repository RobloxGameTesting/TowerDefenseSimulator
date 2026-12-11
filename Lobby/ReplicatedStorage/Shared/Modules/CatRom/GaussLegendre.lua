--!native
local GaussLegendre = {}

function GaussLegendre.Five(callback, p, p2)
	if p == p2 then
		return 0
	end

	local v = math.min(p, p2)
	local v2 = math.max(p, p2)

	local v3 = (v2 - v) / 2
	local midpoint = (v2 + v) / 2

	local v4 = v3 * 0.5384693101056831
	local v5 = v3 * 0.906179845938664

	return v3 * (128 / 225 * callback(midpoint) + 0.47862867049936647 * (callback(midpoint - v4) + callback(midpoint + v4)) + 0.23692688505618908 * (callback(midpoint - v5) + callback(midpoint + v5)))
end

function GaussLegendre.Ten(callback, p, p2)
	if p == p2 then
		return 0
	end

	local v = math.min(p, p2)
	local v2 = math.max(p, p2)

	local v3 = (v2 - v) / 2
	local midpoint = (v2 + v) / 2

	local v4 = v3 * 0.14887433898163122
	local v5 = v3 * 0.4333953941292472
	local v6 = v3 * 0.6794095682990244
	local v7 = v3 * 0.8650633666889845
	local v8 = v3 * 0.9739065285171717

	return v3 * (0.29552422471475287 * (callback(midpoint - v4) + callback(midpoint + v4)) + 0.26926671930999635 * (callback(midpoint - v5) + callback(midpoint + v5)) + 0.21908636251598204 * (callback(midpoint - v6) + callback(midpoint + v6)) + 0.1494513491505806 * (callback(midpoint - v7) + callback(midpoint + v7)) + 0.06667134430868814 * (callback(midpoint - v8) + callback(midpoint + v8)))
end

function GaussLegendre.Twenty(callback, p, p2)
	if p == p2 then
		return 0
	end

	local v = math.min(p, p2)
	local v2 = math.max(p, p2)

	local v3 = (v2 - v) / 2
	local midpoint = (v2 + v) / 2

	local v4 = v3 * 0.07652652113349734
	local v5 = v3 * 0.22778585114164507
	local v6 = v3 * 0.37370608871541955
	local v7 = v3 * 0.5108670019508271
	local v8 = v3 * 0.636053680726515
	local v9 = v3 * 0.74633190646015
	local v10 = v3 * 0.839116971822218
	local v11 = v3 * 0.912234428251326
	local v12 = v3 * 0.963971927277913
	local v13 = v3 * 0.9931285991850949

	return v3 * (0.15275338713072584 * (callback(midpoint - v4) + callback(midpoint + v4)) + 0.14917298647260374 * (callback(midpoint - v5) + callback(midpoint + v5)) + 0.14209610931838204 * (callback(midpoint - v6) + callback(midpoint + v6)) + 0.13168863844917664 * (callback(midpoint - v7) + callback(midpoint + v7)) + 0.11819453196151841 * (callback(midpoint - v8) + callback(midpoint + v8)) + 0.10193011981724044 * (callback(midpoint - v9) + callback(midpoint + v9)) + 0.08327674157670475 * (callback(midpoint - v10) + callback(midpoint + v10)) + 0.06267204833410907 * (callback(midpoint - v11) + callback(midpoint + v11)) + 0.0406014298003869 * (callback(midpoint - v12) + callback(midpoint + v12)) + 0.017614007139152118 * (callback(midpoint - v13) + callback(midpoint + v13)))
end

return GaussLegendre