local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Consumables = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Consumables)
local React = require(ReplicatedStorage.Shared.UI.React)
local useChild = require(script.Parent.useChild)
local useChildren = require(script.Parent.useChildren)

local isRunning = RunService:IsRunning()

return function()
	local v = useChild(isRunning and ReplicatedStorage or ServerStorage, "Content")
	local v2 = useChild(v, "Consumables")
	local v3 = useChildren(v2)

	return React.useMemo(function()
		local result = {}

		for _, v4 in v3 do
			local consumables = Consumables(v4.Name)

			if consumables then
				result[v4.Name] = consumables
			end
		end

		return result
	end, { v, v2, v3 })
end