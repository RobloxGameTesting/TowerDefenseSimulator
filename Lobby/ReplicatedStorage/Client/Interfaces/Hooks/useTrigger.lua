local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ui = ReplicatedStorage.Shared.UI
local React = require(ui.React)

local useState = React.useState
local useCallback = React.useCallback

return function()
	local state, setState = useState({})

	return state, useCallback(function()
		setState({})
	end, {})
end