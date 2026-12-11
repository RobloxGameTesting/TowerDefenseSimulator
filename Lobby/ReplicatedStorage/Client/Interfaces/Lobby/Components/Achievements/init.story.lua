local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local parentModule = require(script.Parent)

return function(p)
	local element = React.createElement(function()
		local achievements = {}

		for _ = 1, 20 do
			local progress = React.useBinding(Random.new():NextInteger(1, 10000))

			table.insert(achievements, {
				title = "First Contact",
				description = "Deal 10,000 Damage",
				progress = progress,
				maxProgress = 10000,
				completed = progress:getValue() >= 10000,
				rewards = {
					{ type = "stat", stat = "Coins", amount = 200 }
				}
			})
		end

		print(achievements)

		return React.createElement(parentModule, { achievements = achievements })
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end