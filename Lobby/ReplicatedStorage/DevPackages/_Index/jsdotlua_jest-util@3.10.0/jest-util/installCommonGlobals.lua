return function()
	local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
	local array = luaupolyfill.Array
	local object = luaupolyfill.Object
	local str = luaupolyfill.String
	local symbol = luaupolyfill.Symbol

	local promise = require(script.Parent.Parent:WaitForChild("promise"))

	local v = {}

	require(script.Parent.Parent:WaitForChild("jest-types"))

	local createProcessObject = require(script.Parent:WaitForChild("createProcessObject"))
	local default = createProcessObject.default
	local deepCyclicCopy = require(script.Parent:WaitForChild("deepCyclicCopy"))
	local default2 = deepCyclicCopy.default

	local filtered = array.filter(object.keys(_G), function(value)
		return typeof(value) == "string" and str.startsWith(value, "DTRACE")
	end)

	function v:default(p)
		self.process = default()

		object.assign(self, {
			[symbol.for_("jest-native-promise")] = promise,
			[symbol.for_("jest-native-now")] = DateTime.now,
			["jest-symbol-do-not-touch"] = symbol
		})

		array.forEach(filtered, function(p2)
			self[p2] = function(_, ...)
				return _G[p2](self, table.unpack({ ... }))
			end
		end)
		return object.assign(self, default2(p))
	end

	return v
end