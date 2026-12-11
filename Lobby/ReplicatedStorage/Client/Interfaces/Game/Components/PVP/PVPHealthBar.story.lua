local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PVPHealthBar = require(script.Parent.PVPHealthBar)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

return function(p)
	local element = createElement(function()
		local state, setState = React.useState(100)
		local state2, setState2 = React.useState(100)

		React.useEffect(function()
			local thread = task.spawn(function()
				while true do
					task.wait(3)
					setState((math.floor(100 * math.random())))
					setState2((math.floor(100 * math.random())))
				end
			end)

			return function()
				task.cancel(thread)
			end
		end, {})

		return createElement(PVPHealthBar, {
			size = UDim2.fromOffset(480, 32),
			position = UDim2.new(0.5, 0, 0, 36),
			anchorPoint = Vector2.new(0.5, 0),
			leftHealth = state,
			rightHealth = state2,
			maxHealth = 100,
			modifiers = {
				{ modifier = 22, amount = 4 },
				{ modifier = 25, amount = 4 }
			}
		})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end