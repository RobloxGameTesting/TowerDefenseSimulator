local concat = table.concat
local sub = string.sub
local rep = string.rep

return function(value: string, value2: string?, value3: string?, value4: string?)
	local v = value4 or " "
	local v2 = #value
	local v3 = sub(v, -1) == "\n"
	local v4 = nil
	local v5 = nil
	local v6 = 0
	local v7 = 0
	local v8 = {}
	local v9 = 1
	local v10 = value3 or "\t"
	local v11 = value2 or "\n"

	for i = 1, v2 do
		local v12 = sub(value, i, i)

		if v4 or v12 ~= "{" and v12 ~= "[" then
			if v4 or v12 ~= "}" and v12 ~= "]" then
				if v4 or v12 ~= "," then
					if v4 or v12 ~= ":" then
						if v12 == "\"" and v5 ~= "\\" then
							v4 = not v4 or nil
						end

						if v6 ~= v7 then
							v8[v9] = rep(v10, v6)
							v9 += 1
							v7 = v6
						end

						v8[v9] = v12
					else
						v8[v9] = concat({ ":", v })

						if v3 then
							v9 += 1
							v8[v9] = rep(v10, v6)
						end
					end
				else
					v8[v9] = concat({ ",", v11 })
					v7 = -1
				end
			else
				v6 -= 1

				if v5 == "{" or v5 == "[" then
					v9 -= 1
					v8[v9] = concat({ rep(v10, v6), v5, v12 })
				else
					v8[v9] = concat({ v11, rep(v10, v6), v12 })
				end
			end
		else
			v8[v9] = v5 == ":" and concat({ v12, v11 }) or concat({ rep(v10, v6), v12, v11 })
			v6 += 1
		end

		v9 += 1
		v5 = v12
	end

	return concat(v8)
end