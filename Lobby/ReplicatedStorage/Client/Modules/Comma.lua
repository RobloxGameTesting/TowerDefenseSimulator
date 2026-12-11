local function isFiniteFraction(value: number): boolean -- 1 equivalent call inferred from this helper
	return value == value and math.abs(value) ~= 1e999 and value % 1 ~= 0
end

local function toText(value)
	if type(value) == "number" and isFiniteFraction(value) then -- inferred equivalent call
		if math.abs(value) >= 1000000000000 then
			return string.format("%.0f", value)
		end

		return string.format("%.12g", value)
	end

	return (tostring(value))
end

return function(p)
	local v = toText(p)

	repeat
		local v2
		v, v2 = string.gsub(v, "^(-?%d+)(%d%d%d)", "%1,%2")
	until v2 == 0

	return v
end