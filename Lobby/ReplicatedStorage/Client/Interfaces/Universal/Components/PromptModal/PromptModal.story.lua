local ReplicatedStorage = game:GetService("ReplicatedStorage")

local parentModule = require(script.Parent)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

local function App()
	local state, setState = React.useState(true)

	return createElement(parentModule, {
		visible = state,
		icon = "rbxassetid://13691899952",
		subject = "Mercenary Base Refund",
		description = "You are eligible for a refund of your Mercenary Base. Would you like to proceed?",
		stats = {
			{ key = "coins", icon = "rbxassetid://9245490334", value = "2,500" }
		},
		actions = {
			{
				key = "yes",
				text = "Yes",
				color = Color3.fromRGB(10, 220, 80),
				onClick = function()
					setState(false)
					task.delay(1, function()
						setState(true)
					end)
				end
			},
			{
				key = "no",
				text = "No",
				color = Color3.fromRGB(39, 39, 39),
				onClick = function()
					setState(false)
					task.delay(1, function()
						setState(true)
					end)
				end
			}
		}
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(App))

	return function()
		root:unmount()
	end
end