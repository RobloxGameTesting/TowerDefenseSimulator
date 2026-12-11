local parent = script.Parent.Parent
require(parent.PubTypes)

local function updateAll(p)
	local count = 0
	local v = {}
	local v2 = {}
	local count2 = 0
	local v3 = {}

	for k in pairs(p.dependentSet) do
		count += 1
		v[count] = k
	end

	while true do
		local flag = true

		for _, v4 in ipairs(v) do
			v2[v4] = true

			if v4.dependentSet == nil then
				continue
			end

			for k in pairs(v4.dependentSet) do
				count2 += 1
				v3[count2] = k
				flag = false
			end
		end

		count2 = 0
		table.clear(v)

		if flag then
			break
		end

		v3, v = v, v3
	end

	table.clear(v3)
	local count3 = 0

	for k in pairs(p.dependentSet) do
		count3 += 1
		v3[count3] = k
	end

	repeat
		local flag = true

		for _, v4 in ipairs(v3) do
			v2[v4] = nil

			if not (v4:update() and v4.dependentSet ~= nil) then
				continue
			end

			for k in pairs(v4.dependentSet) do
				local flag2 = true

				for k2 in pairs(k.dependencySet) do
					if v2[k2] then
						flag2 = false
						break
					end
				end

				if not flag2 then
					continue
				end

				count2 += 1
				v[count2] = k
				flag = false
			end
		end

		if not flag then
			table.clear(v3)
			v, v3 = v3, v
			count2 = 0
		end
	until flag
end

return updateAll