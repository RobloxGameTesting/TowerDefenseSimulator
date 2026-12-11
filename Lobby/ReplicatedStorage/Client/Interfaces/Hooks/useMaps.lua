local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)
local useChild = require(script.Parent.useChild)
local useChildren = require(script.Parent.useChildren)

return function()
	local v = useChildren((useChild(useChild(ReplicatedStorage, "Content"), "Maps")))

	local state, setState = React.useState(#v <= 0)

	return React.useMemo(function()
		local names = {}

		for _, v2 in v do
			table.insert(names, v2.Name)
		end

		setState(#v <= 0)

		return names
	end, { v }), state
end