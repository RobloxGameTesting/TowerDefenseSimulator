local React = require(script.Parent.Parent.React)
local useEffect = React.useEffect

local __subscribeToBinding = React.__subscribeToBinding

local function useBindings(callback, list, options)
	useEffect(function()
		local v = {}
		local v2 = true
		local v3 = {}

		for k, item in list do
			v[k] = item:getValue()
		end

		for k, item in list do
			v3[k] = __subscribeToBinding(item, function(p)
				if not v2 then
					warn("Binding updated after unmount")
					return
				end

				if typeof(p) ~= "table" and v[k] == p then
					return
				end

				v[k] = p
				callback(unpack(v))
			end)
		end

		callback(unpack(v))

		return function()
			for _, v4 in v3 do
				v4()
			end

			v2 = false
			table.clear(v3)
			table.clear(v)
		end
	end, { unpack(list), unpack(options or {}) })
end

return useBindings