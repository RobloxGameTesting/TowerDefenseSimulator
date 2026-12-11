local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.React)

local ElevatorControls = require(script.Parent.ElevatorControls)

local react = React.React
local ReactRoblox = React.ReactRoblox

local createElement = react.createElement
local useState = react.useState

return {
	react = react,
	reactRoblox = ReactRoblox,
	story = function(p)
		local state, setState = useState(false)

		return createElement(ElevatorControls, {
			isReady = state,
			canLeave = p.controls.canLeave,
			size = p.controls.size,
			ready = p.controls.ready,
			onToggleReady = function()
				setState(function(p2): boolean
					return not p2
				end)
			end
		})
	end,
	controls = { ready = 1, players = 4, canLeave = true }
}