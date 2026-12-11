local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean
local map = luaupolyfill.Map

local picomatch = require(script.Parent.Parent:WaitForChild("picomatch"))
require(script.Parent.Parent:WaitForChild("jest-types"))

local v = map.new()

local v2 = { dot = true }

local function globsToMatcher(list)
	if #list == 0 then
		return function(): boolean
			return false
		end
	end

	local mapped = array.map(list, function(p)
		if not v:has(p) then
			local isMatch = picomatch(p, v2, true)

			v:set(p, {
				isMatch = isMatch,
				negated = isMatch.state.negated or boolean.toJSBoolean(isMatch.state.negatedExtglob)
			})
		end

		return (v:get(p))
	end)

	return function(p)
		local count = 0
		local v3 = nil

		for i = 1, #mapped do
			local v4 = mapped[i]
			local isMatch = v4.isMatch
			local negated = v4.negated

			if negated then
				count += 1
			end

			local match = isMatch(p)

			if match or not negated then
				if match and not negated then
					v3 = true
				end
			else
				v3 = false
			end
		end

		if count == #mapped then
			return v3 ~= false
		end

		return (boolean.toJSBoolean(v3))
	end
end

return { default = globsToMatcher }