local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local __subscribeToBinding = React.__subscribeToBinding
local useEffect = React.useEffect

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

				local v4 = v[k]
				v[k] = p

				if v4 ~= p or typeof(p) == "table" then
					callback(unpack(v))
				end
			end)
		end

		callback(unpack(v))

		return function()
			for _, v4 in v3 do
				v4()
			end

			v2 = false
			tbl.clear(v3)
			tbl.clear(v)
		end
	end, { unpack(list), unpack(options or {}) })
end

return useBindings