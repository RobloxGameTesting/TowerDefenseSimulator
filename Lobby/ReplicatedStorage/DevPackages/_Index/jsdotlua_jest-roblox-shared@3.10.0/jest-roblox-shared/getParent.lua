local function getParent(value: string, value2: number?)
	local v = string.sub(value, 1, 1) == "/"
	local v2 = {}
	local v3 = value2 or 0

	for k in string.gmatch(value, "[^\\/][^\\/]*") do
		table.insert(v2, k)
	end

	local v4 = v3 > 0 and { table.unpack(v2, 1, #v2 - v3) } or v2

	if v then
		return "/" .. table.concat(v4, "/")
	end

	return table.concat(v4, "\\")
end

return getParent