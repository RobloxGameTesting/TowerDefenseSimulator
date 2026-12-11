local ZalgoText = {}

ZalgoText.RNG = Random.new()

ZalgoText.UP_CHARACTERS = {
	781,
	782,
	772,
	773,
	831,
	785,
	774,
	784,
	850,
	855,
	849,
	775,
	776,
	778,
	834,
	835,
	836,
	842,
	843,
	844,
	771,
	770,
	780,
	848,
	768,
	769,
	779,
	783,
	786,
	787,
	788,
	829,
	777,
	867,
	868,
	869,
	870,
	871,
	872,
	873,
	874,
	875,
	876,
	877,
	878,
	879,
	830,
	859,
	838,
	794
}

ZalgoText.LOW_CHARACTERS = {
	790,
	791,
	792,
	793,
	796,
	797,
	798,
	799,
	800,
	804,
	805,
	806,
	809,
	810,
	811,
	812,
	813,
	814,
	815,
	816,
	817,
	818,
	819,
	825,
	826,
	827,
	828,
	837,
	839,
	840,
	841,
	845,
	846,
	851,
	852,
	853,
	854,
	857,
	858,
	803
}

ZalgoText.MID_CHARACTERS = {
	789,
	795,
	832,
	833,
	856,
	801,
	802,
	807,
	808,
	820,
	821,
	822,
	847,
	860,
	861,
	862,
	863,
	864,
	866,
	824,
	823,
	865,
	1161
}

local function addToCharacter(p: string, p2: number, list)
	if p2 < 1 then
		return p
	end

	for _ = 1, p2 do
		p ..= utf8.char(list[ZalgoText.RNG:NextInteger(1, #list)])
	end

	return p
end

function ZalgoText.Generate(value: string, value2: number, value3: number?, value4: number?)
	local v = string.split(value, "")
	local v2 = value2 or 0
	local v3 = value3 or 0
	local v4 = value4 or 0

	for k, v5 in v do
		v[k] = addToCharacter(
			addToCharacter(addToCharacter(v5, v2, ZalgoText.UP_CHARACTERS), v3, ZalgoText.MID_CHARACTERS),
			v4,
			ZalgoText.LOW_CHARACTERS
		)
	end

	return table.concat(v, "")
end

function ZalgoText.GenerateRandom(p: string, p2: number)
	assert(p2, "Required 'max' zalgo character count")

	ZalgoText.RNG:NextInteger(1, p2)
	local integer = ZalgoText.RNG:NextInteger(1, p2)

	return ZalgoText.Generate(p, integer, 0, integer)
end

return ZalgoText