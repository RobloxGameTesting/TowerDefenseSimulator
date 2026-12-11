local Shared = require(script.Parent.Parent:WaitForChild("shared"))
local console = Shared.console
local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local object = luaupolyfill.Object
local inspect = luaupolyfill.util.inspect

local reactSymbols = Shared.ReactSymbols
local REACT_MEMO_TYPE = reactSymbols.REACT_MEMO_TYPE
local REACT_ELEMENT_TYPE = reactSymbols.REACT_ELEMENT_TYPE
local isValidElementType = Shared.isValidElementType
local getComponentName = Shared.getComponentName

return {
	memo = function(state, callback)
		if _G.__DEV__ and not isValidElementType(state) then
			local v = ""

			if state == nil or typeof(state) == "table" and #object.keys(state) == 0 then
				v ..= " You likely forgot to export your component from the file it's defined in, or you might have mixed up default and named imports."
			end

			local v2

			if state == nil then
				v2 = "nil"
			elseif array.isArray(state) then
				v2 = "array"
			elseif state == nil or typeof(state) ~= "table" or state["$$typeof"] ~= REACT_ELEMENT_TYPE then
				v2 = typeof(state)

				if state ~= nil then
					v = "\n" .. inspect(state)
				end
			else
				v2 = string.format("<%s />", getComponentName(state.type) or "UNKNOWN")
				v = " Did you accidentally export a JSX literal or Element instead of a component?"
			end

			console.error("memo: The first argument must be a component. Instead received: `%s`.%s", v2, v)
		end

		local v = {
			["$$typeof"] = REACT_MEMO_TYPE,
			type = state,
			compare = callback or nil
		}

		if _G.__DEV__ then
			local displayName = nil

			setmetatable(v, {
				__index = function(p, p2)
					if p2 == "displayName" then
						return displayName
					end

					return (rawget(p, p2))
				end,
				__newindex = function(p, p2, p3)
					if p2 == "displayName" then
						displayName = p3

						if typeof(state) == "table" and state.displayName == nil then
							state.displayName = displayName
						end
					else
						rawset(p, p2, p3)
					end
				end
			})
		end

		return v
	end
}