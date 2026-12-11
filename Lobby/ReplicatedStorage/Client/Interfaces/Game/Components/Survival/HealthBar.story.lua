local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HealthBar = require(script.Parent.HealthBar)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

local color = Color3.fromHex("2DE266")
local color2 = Color3.fromHex("2D9FE2")

return function(p)
	local element = createElement(function()
		local state, setState = React.useState(100)
		local state2, setState2 = React.useState(50)

		React.useEffect(function()
			local thread = task.spawn(function()
				while true do
					task.wait(3)
					setState((math.floor(100 * math.random())))
					setState2((math.floor(50 * math.random())))
				end
			end)

			return function()
				task.cancel(thread)
			end
		end, {})

		return createElement(HealthBar, {
			size = UDim2.fromOffset(480, 32),
			position = UDim2.new(0.5, 0, 0, 36),
			anchorPoint = Vector2.new(0.5, 0),
			health = state,
			maxHealth = 100,
			color = color,
			shieldColor = color2,
			shield = state2
		})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end