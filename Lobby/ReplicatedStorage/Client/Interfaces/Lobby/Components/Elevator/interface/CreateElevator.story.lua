local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.React)

local CreateElevator = require(script.Parent.CreateElevator)

local react = React.React
local ReactRoblox = React.ReactRoblox

local createElement = react.createElement
local useState = react.useState

return {
	react = react,
	reactRoblox = ReactRoblox,
	story = function()
		local state, setState = useState(1)

		return createElement(CreateElevator, {
			size = state,
			sizes = { 1, 2, 3, 4 },
			onSetSize = setState,
			onCreate = print
		})
	end
}