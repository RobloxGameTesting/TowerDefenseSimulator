local v = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local React = require(v.Shared.UI.React)
local Troops = require(v.Shared.Modules.Asset.Handlers.Troops)
local useChild = require(script.Parent.useChild)
local useChildren = require(script.Parent.useChildren)

v = not RunService:IsRunning() and ServerStorage or v

return function()
	local v2 = useChild(v, "Content")
	local v3 = useChild(v2, "Tower")
	local v4 = useChildren(v3)

	return React.useMemo(function()
		local result = {}

		for _, v5 in v4 do
			local troops = Troops(v5.Name)

			if troops then
				result[v5.Name] = troops
			end
		end

		return result
	end, { v2, v3, v4 })
end