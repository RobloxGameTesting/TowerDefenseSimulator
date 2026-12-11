local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local Achievement = require(script.Parent.Achievement)

return function(p)
	local element = React.createElement(function()
		local _, setState = React.useState(false)
		local progress, v = React.useBinding(0)

		React.useEffect(function()
			local flag = true
			local thread = task.spawn(function()
				while flag do
					task.wait(0.1)
					v(progress:getValue() + 100)

					if not (progress:getValue() >= 10000) then
						continue
					end

					setState(true)
					task.wait(2)
					setState(false)
					v(0)
				end
			end)

			return function()
				flag = false

				if thread then
					task.cancel(thread)
				end
			end
		end, {})

		return React.createElement(Achievement, {
			size = UDim2.fromScale(0.5, 0.5),
			position = UDim2.fromScale(0.5, 0.5),
			anchorPoint = Vector2.new(0.5, 0.5),
			progress = progress,
			maxProgress = 10000,
			name = "Test Quest",
			claimable = true,
			completed = false,
			rewards = {
				{ type = "stat", stat = "Experience", amount = 100 }
			},
			onClaim = function(p2: string?)
				print("claim", p2)
			end
		})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end