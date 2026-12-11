local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local Icons = require(ReplicatedStorage.Client.Interfaces.Icons)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local LoginWindow = require(script.Parent.LoginWindow)

local createElement = React.createElement

local function Component()
	local state, setState = React.useState(false)

	React.useEffect(function()
		local thread = task.spawn(function()
			while true do
				setState(function(p): boolean
					return not p
				end)

				task.wait(2)
			end
		end)

		return function()
			task.cancel(thread)
		end
	end, {})

	return createElement(LoginWindow, {
		Visible = state,
		day = 2,
		rewards = {
			{ title = "50 Coins", day = 0, icon = Icons.CoinsTiny, claimed = true },
			{ title = "50 Coins", day = 1, icon = Icons.CoinsTiny, claimed = true },
			{ title = "100 Gems", day = 2, icon = Icons.GemsChest, amount = 1 },
			{ title = "100 Gems", day = 3, icon = Icons.GemsChest, amount = 1 },
			{ title = "100 Gems", day = 4, icon = Icons.GemsChest, amount = 1 },
			{ title = "100 Gems", day = 5, icon = Icons.GemsChest, amount = 1 },
			{ title = "100 Gems", day = 6, icon = Icons.GemsChest, amount = 1 },
			{ title = "100 Gems", day = 7, icon = Icons.GemsChest, amount = 1 }
		}
	})
end

return function(p)
	local element = createElement(Component)
	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end