local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local WaveTimer = require(script.Parent.WaveTimer)

local createElement = React.createElement

return function(p)
	local element = createElement(function()
		local state, setState = React.useState(15)

		React.useEffect(function()
			local thread = task.spawn(function()
				while state > 0 do
					local v = task.wait()
					setState(function(p2)
						if math.floor(p2) == 0 then
							return (math.floor(p2))
						end

						return p2 - v
					end)
				end
			end)

			return function()
				task.cancel(thread)
			end
		end, {})

		return createElement(WaveTimer, {
			size = UDim2.fromOffset(120, 60),
			anchorPoint = Vector2.new(0.5, 0),
			position = UDim2.new(0.5, 280, 0, 32),
			timeLeft = state
		})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end