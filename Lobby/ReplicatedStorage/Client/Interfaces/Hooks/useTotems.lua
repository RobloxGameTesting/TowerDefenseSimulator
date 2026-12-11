local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ContentAssets = require(ReplicatedStorage.Shared.Modules.ContentAssets)
local React = require(ReplicatedStorage.Shared.UI.React)
local NewTotems = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.NewTotems)
local useChildren = require(script.Parent.useChildren)

local contentAssets = ContentAssets("Totems")

return function()
	local v = useChildren(contentAssets)

	return React.useMemo(function()
		local result = {}

		for _, v2 in v do
			local newTotems = NewTotems(v2.Name)

			if newTotems then
				result[v2.Name] = newTotems
			end
		end

		return result
	end, { v })
end