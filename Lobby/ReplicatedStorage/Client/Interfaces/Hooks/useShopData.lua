local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.Types.ShopTypes)
local useNewNetworkCall = require(ReplicatedStorage.Client.Interfaces.Hooks.useNewNetworkCall)
local useNewNetworkEvent = require(ReplicatedStorage.Client.Interfaces.Hooks.useNewNetworkEvent)

local function useShopData()
	local v = useNewNetworkCall("NewShop", true)
	local state, setState = React.useState(true)
	local state2, setState2 = React.useState({})
	local state3, setState3 = React.useState({})
	local ref = React.useRef(0)

	local v2 = React.useCallback(function(data)
		if type(data) ~= "table" then
			warn("[SHOP]: Received invalid shop data", data)
			return
		end

		local current = type(data.version) ~= "number" and 0 or data.version

		if current < ref.current then
			return
		end

		ref.current = current
		setState2(data.template or {})
		setState3(data.data or {})
		setState(false)
	end, {})

	useNewNetworkEvent("NewShop", "shopDataUpdated", v2)

	React.useEffect(function()
		local flag = false

		task.spawn(function()
			local success, result = pcall(v, "getShopData")
			task.wait(1)

			if flag then
				return
			end

			if success then
				v2(result)
			else
				warn("[SHOP]: Failed to load shop data", result)
			end
		end)

		return function()
			flag = true
		end
	end, { v, v2 })

	return { loading = state, template = state2, items = state3 }
end

return useShopData