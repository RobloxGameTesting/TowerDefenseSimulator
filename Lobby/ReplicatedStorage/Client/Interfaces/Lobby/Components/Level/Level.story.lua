local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Experience = require(ReplicatedStorage.Shared.Modules.Experience)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local parentModule = require(script.Parent)

local createElement = React.createElement
local useEffect = React.useEffect

return function(p)
	local element = createElement(function()
		local state, setState = React.useState(1)
		local state2, setState2 = React.useState(0)
		local state3, setState3 = React.useState(Experience(state))

		useEffect(function()
			local flag = true

			local thread = task.spawn(function()
				while flag do
					task.wait(1)
					setState2(function(p2)
						return p2 + 10
					end)
				end
			end)

			return function()
				flag = false

				task.cancel(thread)
			end
		end, {})

		useEffect(function()
			setState3(Experience(state))
		end, { state })

		useEffect(function()
			if state3 <= state2 then
				setState(function(p2)
					return p2 + 1
				end)

				setState2(function(_)
					return state2 - state3
				end)
			end
		end, { state2, state3 })

		return (createElement(parentModule, {
			size = UDim2.fromScale(0.787, 0.333),
			position = UDim2.fromScale(0.5, 0.917),
			exp = state2,
			maxExp = state3,
			level = state
		}))
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end