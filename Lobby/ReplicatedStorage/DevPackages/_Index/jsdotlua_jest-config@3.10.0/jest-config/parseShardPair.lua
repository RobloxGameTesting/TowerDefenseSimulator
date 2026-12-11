local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean
local number = luaupolyfill.Number
local err = luaupolyfill.Error
local str = luaupolyfill.String
local luauregexp = require(script.Parent.Parent:WaitForChild("luau-regexp"))
return {
	parseShardPair = function(p: string)
		local filtered = array.filter(array.map(array.filter(str.split(p, "/"), function(p2)
			return luauregexp("^\\d+$"):test(p2)
		end), function(p2)
			return (tonumber(p2, 10))
		end), function(p2): boolean
			return not boolean.toJSBoolean(number.isNaN(p2))
		end)

		local shardIndex, shardCount = table.unpack(filtered, 1, 2)

		if #filtered ~= 2 then
			error(err.new("The shard option requires a string in the format of <n>/<m>."))
		end

		if shardIndex == 0 or shardCount == 0 then
			error(err.new("The shard option requires 1-based values, received 0 or lower in the pair."))
		end

		if shardCount < shardIndex then
			error(err.new("The shard option <n>/<m> requires <n> to be lower or equal than <m>."))
		end

		return { shardCount = shardCount, shardIndex = shardIndex }
	end
}