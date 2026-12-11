local ReleaseVersion = {}

function ReleaseVersion.parse(value)
	if type(value) ~= "string" then
		return nil, nil, nil
	end

	local v, v2, v3 = string.match(value, "^v(%d+)%.(%d+)%.(%d+)$")
	return tonumber(v), tonumber(v2), (tonumber(v3))
end

function ReleaseVersion.isValid(p): boolean
	return ReleaseVersion.parse(p) ~= nil
end

function ReleaseVersion.compare(p: string, p2: string)
	local parsed, v, v2 = ReleaseVersion.parse(p)
	local parsed2, v3, v4 = ReleaseVersion.parse(p2)

	if parsed and parsed2 then
		if parsed ~= parsed2 then
			return parsed - parsed2
		end

		if v == v3 then
			return v2 - v4
		end

		return v - v3
	end

	if p == p2 then
		return 0
	end

	return if p2 < p then 1 else -1
end

function ReleaseVersion.latestAtOrBelow(items, value)
	if type(value) ~= "string" or not ReleaseVersion.isValid(value) then
		return nil
	end

	local v = nil

	for _, item in items do
		if not ReleaseVersion.isValid(item) or ReleaseVersion.compare(item, value) > 0 then
			continue
		end

		if not (v == nil or ReleaseVersion.compare(item, v) > 0) then
			continue
		end

		v = item
	end

	return v
end

function ReleaseVersion.displayVersion(p: string?, p2: string)
	local parsed, v = ReleaseVersion.parse(p)

	if not parsed then
		return p2
	end

	local parsed2, v2 = ReleaseVersion.parse(p2)
	local v3

	if parsed2 == parsed and v2 == v then
		v3 = ReleaseVersion.compare(p2, p) >= 0
	else
		v3 = false
	end

	return if v3 then p2 else p
end

return ReleaseVersion