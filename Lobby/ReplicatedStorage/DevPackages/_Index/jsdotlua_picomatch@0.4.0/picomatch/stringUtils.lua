local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array

require(script.Parent.Parent:WaitForChild("luau-regexp"))

return {
	stringReplace = function(value: string, object, callback)
		local v = object:exec(value)

		local v2 = {}
		local total = 0

		while v ~= nil and v.index ~= nil do
			local v3 = v[1]
			local slice = array.slice(v, 1, v.n + 1)

			local from = v.index + total

			table.insert(slice, from)

			local v4 = callback(table.unpack(slice))

			table.insert(v2, {
				from = from,
				length = #v3,
				value = v4
			})

			total += #v3 + v.index - 1
			v = object:exec((value:sub(total + 1)))
		end

		local v3 = value:sub(1)

		for _, v4 in ipairs(array.reverse(v2)) do
			local from = v4.from
			local length = v4.length
			local value2 = v4.value
			v3 = v3:sub(1, from - 1) .. value2 .. v3:sub(from + length)
		end

		return v3
	end
}