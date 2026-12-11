local ReplicatedStorage = game:GetService("ReplicatedStorage")

local module = require("./LiveEventDisplay")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local function render()
	local eventTimeLeft, v = React.useBinding(50000)

	React.useEffect(function()
		local thread = task.spawn(function()
			while eventTimeLeft:getValue() > 0 do
				local v2 = task.wait(1)
				v(eventTimeLeft:getValue() - v2)

				if eventTimeLeft:getValue() < 0 then
					v(0)
					break
				end
			end
		end)

		return function()
			task.cancel(thread)
		end
	end, {})

	return React.createElement(module, {
		eventTitle = "Live Event",
		eventImageId = 100669068520755,
		eventTimeLeft = eventTimeLeft,
		eventId = "123456"
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)

	root:render(React.createElement(render))

	return function()
		root:unmount()
	end
end