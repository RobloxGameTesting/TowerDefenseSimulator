local function mathTrunc(p: number) -- 1 equivalent call inferred from this helper
	if p > 0 then
		return (math.floor(p))
	end

	return (math.ceil(p))
end

local function stringPadStart(list: string, p: number, value: string?) -- 1 equivalent call inferred from this helper
	local v = math.max(#list, p)

	return ((value or " "):rep(v) .. list):sub(-v)
end

local function formatTime(p: number, value: number?, value2: number?)
	local v = { "n", "μ", "m", "" }
	local v2 = math.max(0, (math.min(mathTrunc((value or -3) / 3) + #v - 1, #v - 1))) + 1 -- inferred equivalent call
	return ("%s %ss"):format(stringPadStart(tostring(p), value2 or 0), v[v2]) -- inferred equivalent call
end

return { default = formatTime }