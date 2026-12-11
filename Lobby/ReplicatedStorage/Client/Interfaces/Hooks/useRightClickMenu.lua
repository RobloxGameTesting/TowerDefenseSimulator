local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RightClickMenuStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.RightClickMenuStore)
local useMouse = require(ReplicatedStorage.Client.Interfaces.Hooks.useMouse)
local useRefCallback = require(ReplicatedStorage.Client.Interfaces.Hooks.useRefCallback)

return function(p, values, flag: boolean?, options)
	local v, v2 = useMouse()

	useRefCallback(p, "MouseButton2Click", function()
		if not flag and flag ~= nil then
			return
		end

		RightClickMenuStore.update({
			Enabled = true,
			Values = values,
			Position = UDim2.fromOffset(v:getValue(), v2:getValue())
		})
	end, { flag, unpack(options or {}) })
end