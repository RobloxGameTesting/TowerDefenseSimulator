local ReplicatedStorage = game:GetService("ReplicatedStorage")

local parentModule = require(script.Parent)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState

return function(p)
	local element = createElement(function()
		local state, setState = useState(true)
		local state2, setState2 = useState(false)

		useEffect(function()
			local flag = true
			local thread = task.spawn(function()
				while flag do
					task.wait(8)
					setState2(true)

					task.wait(4)
					setState(false)
				end
			end)

			return function()
				flag = false
				task.cancel(thread)
			end
		end, {})

		return createElement(parentModule, {
			Visible = state,
			completed = state2,
			icon = 17662427029
		}, {})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end