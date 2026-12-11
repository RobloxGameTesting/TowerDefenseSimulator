local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HudButton = require(script.Parent.HudButton)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState

return function(p)
	local element = createElement(function()
		local state, setState = useState(true)
		local state2, setState2 = useState(90)

		useEffect(function()
			local thread = task.spawn(function()
				while true do
					task.wait(1)
					setState2(function(p2)
						return p2 + 1
					end)
				end
			end)

			return function()
				task.cancel(thread)
			end
		end, {})

		return (createElement(HudButton, {
			Size = UDim2.fromOffset(64, 64),
			Position = UDim2.fromOffset(100, 100),
			Visible = state,
			text = "PARTY",
			icon = 17524544403,
			level = 1,
			levelLock = 15,
			notifications = state2,
			clicked = function()
				setState(false)
				task.wait(2)
				setState(true)
			end
		}))
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end