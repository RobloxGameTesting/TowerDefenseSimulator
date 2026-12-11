local v = {
	"K",
	"M",
	"B",
	"T",
	"Qd",
	"Qn",
	"Sx",
	"Sp",
	"O",
	"N"
}

local function abbreviateNumber(p: number, value: number?)
	local v2 = math.floor((math.log(p, 1000)))
	local v3 = v[v2]

	if not v3 then
		return (tostring(p))
	end

	local v4 = 10 ^ (value or 2)
	return `{math.round(p / 1000 ^ v2 * v4) / v4}{v3}`
end

return abbreviateNumber