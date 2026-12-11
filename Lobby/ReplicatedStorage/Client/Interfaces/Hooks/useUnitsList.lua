local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local useChild = require(script.Parent.useChild)
local useEvent = require(script.Parent.useEvent)

local v = Signal.new()

return function()
	local v2 = useChild(useChild(ReplicatedStorage, "Content"), "Unit")

	local state, setState = React.useState({})

	local v3 = React.useCallback(function()
		if v2 == nil then
			return
		end

		local names = {}

		for _, child in v2:GetChildren() do
			table.insert(names, child.Name)
		end

		setState(names)
	end, { v2 })

	local v4 = if v2 then v2.ChildAdded else v
	useEvent(v4, v3, { v2 })

	React.useEffect(v3, { v2 })

	return state
end