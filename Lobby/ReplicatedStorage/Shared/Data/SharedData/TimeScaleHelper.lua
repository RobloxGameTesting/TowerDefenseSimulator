local v = {
	{ value = 0, name = "paused" },
	{ value = 0.5, name = "normal" },
	{ value = 1, name = "normal" },
	{ value = 1.5, name = "fast" },
	{ value = 2, name = "fast" }
}
local TimeScaleHelper = {}

function TimeScaleHelper.getTimeScaleState(flag: boolean, p: number)
	if flag then
		return "locked"
	end

	for _, v2 in v do
		if v2.value == p then
			return v2.name
		end
	end

	return "normal"
end

function TimeScaleHelper.getNextTimeScale(p: number)
	local value = v[1].value

	for _, v2 in v do
		if p < v2.value then
			return v2.value
		end
	end

	return value
end

function TimeScaleHelper.isEnabled(p: number, flag: boolean, flag2: boolean?): boolean
	return p == 1 and flag == true and flag2 == false
end

return TimeScaleHelper