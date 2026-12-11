local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local Wave = require(script.Parent.Wave)

local createElement = React.createElement

return function(p)
	local element = createElement(function()
		local state, setState = React.useState(16)
		local state2, setState2 = React.useState(false)

		React.useEffect(function()
			local thread = task.spawn(function()
				while true do
					task.wait(3)
					setState2(math.random(1, 2) == 1)
					setState(function(p2)
						return p2 + 1
					end)
				end
			end)

			return function()
				task.cancel(thread)
			end
		end, {})

		return createElement(Wave, {
			size = UDim2.fromOffset(120, 60),
			position = UDim2.new(0.5, -305, 0, 32),
			anchorPoint = Vector2.new(0.5, 0),
			wave = state,
			hiddenWave = state2
		})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end