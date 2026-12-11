local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PVPWaitingScreen = require(script.Parent.PVPWaitingScreen)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

return function(p)
	local element = createElement(function()
		local state, setState = React.useState(10)

		local state2, setState2 = React.useState("Waiting for Players...")
		local state3, setState3 = React.useState(true)

		React.useEffect(function()
			local thread = task.spawn(function()
				setState2("Initializing...")
				task.wait(4)

				setState2("Waiting for Players...")
				setState3(false)

				for i = 10, 0, -1 do
					setState(i)
					task.wait(1)
				end

				setState3(true)
				setState2("Loading Game...")
			end)

			return function()
				task.cancel(thread)
			end
		end, {})

		return createElement(PVPWaitingScreen, {
			counter = state,
			loading = state3,
			status = state2
		})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end