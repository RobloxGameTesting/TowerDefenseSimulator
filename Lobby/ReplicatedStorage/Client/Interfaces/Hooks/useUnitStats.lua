local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)
local useChild = require(ReplicatedStorage.Client.Interfaces.Hooks.useChild)

return function(childName: string)
	local v = useChild(useChild(ReplicatedStorage, "Content"), "Unit")

	local state, setState = React.useState({
		Default = { Health = 100 }
	})

	React.useEffect(function()
		if v == nil then
			return
		end

		local child = v:FindFirstChild(childName)

		if child == nil then
			return
		end

		local Stats = require(child:FindFirstChild("Stats"))

		setState(Stats)
	end, { childName, v })

	return state
end