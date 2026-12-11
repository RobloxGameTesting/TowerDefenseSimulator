local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MiniObjective = require(script.Parent.MiniObjective)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState

return function(p)
	local element = createElement(function()
		local state, setState = useState(0)

		useEffect(function()
			local flag = true
			local thread = task.spawn(function()
				while flag do
					for i = 10, 0, -1 do
						setState(i)
						task.wait(0.8)
					end
				end
			end)

			return function()
				flag = false
				task.cancel(thread)
			end
		end, {})

		return createElement(MiniObjective, {
			text = `{state}/10 Parts Repaired`,
			icon = 17662427029
		}, {})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end