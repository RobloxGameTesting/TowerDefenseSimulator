local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Button = require(script.Parent.Parent.Parent.Components.Button)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local Rewards = require(script.Parent.Rewards)

local React = require(ReplicatedStorage.Shared.UI.React)
local useState = React.useState
local createElement = React.createElement

local function Component()
	local state, setState = useState(true)

	return React.createElement(React.Fragment, {}, {
		rewards = createElement(Rewards, {
			GameMode = "Survival",
			Map = "Badlands",
			Win = true,
			Visible = state,
			Duration = 5400,
			Rewards = {
				{ Type = "Gems", Value = 800 },
				{ Type = "Tower", Tower = "Scout", Skin = "Golden" },
				{ Type = "Coins", Value = 800 },
				{ Type = "Experience", Value = 800 }
			}
		}),
		button = createElement(Button, {
			Text = state and "Hide" or "Show",
			Color = state and Color3.fromRGB(255, 0, 0) or Color3.fromRGB(0, 255, 0),
			Clicked = function()
				setState(not state)
			end
		})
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