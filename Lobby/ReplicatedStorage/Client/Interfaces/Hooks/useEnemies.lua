local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local useChild = require(script.Parent.useChild)
local useChildren = require(script.Parent.useChildren)

return function()
	local v = useChild(ReplicatedStorage, "Assets")
	local v2 = useChild(v, "NewEnemies")
	local v3 = useChild(v, "Enemies")
	local v4 = useChildren(v2)
	local v5 = useChildren(v3)

	return React.useMemo(function()
		local names = {}

		for _, v6 in v4 do
			table.insert(names, v6.Name)
		end

		for _, v6 in v5 do
			table.insert(names, v6.Name)
		end

		return names
	end, { v4, v5 })
end