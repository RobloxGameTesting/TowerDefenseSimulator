local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)
local useViewportSize = require(script.Parent.useViewportSize)

return function()
	local state, setState = React.useState(1)
	local v = useViewportSize()

	React.useEffect(function()
		local y = (Vector2.new(1920, 1080) / v).Y
		setState((math.min(y * 1.1, 1)))
	end, { v })

	return state
end