local ReplicatedStorage = game:GetService("ReplicatedStorage")

local parentModule = require(script.Parent)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

return function(p)
	local element = createElement(function()
		local state, setState = React.useState(true)
		local state2, setState2 = React.useState(50)

		React.useEffect(function()
			local thread = task.spawn(function()
				while task.wait(1) do
					setState2(function(p2)
						return p2 + 1
					end)
				end
			end)

			return function()
				task.cancel(thread)
			end
		end, {})

		return createElement(parentModule, {
			visible = state,
			canCancel = true,
			elapsedSeconds = state2,
			playerCountText = "1/2 Players",
			statusText = "Searching for players...",
			onCancel = function()
				setState(false)
				task.wait(2)
				setState2(0)
				setState(true)
			end
		})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end