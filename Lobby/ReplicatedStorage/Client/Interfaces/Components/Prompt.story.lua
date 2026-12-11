local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Button = require(script.Parent.Button)
local Prompt = require(script.Parent.Prompt)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

return function(p)
	local element = createElement(
		Prompt,
		{
			Title = "Match Type",
			Description = "Choose the number of players you want to play with",
			Icon = 10777737541
		},
		{
			action1 = createElement(Button, {
				Text = "1v1",
				Clicked = function()
					print("1v1")
				end
			}),
			action2 = createElement(Button, {
				Text = "2v2",
				Clicked = function()
					print("2v2")
				end
			}),
			action3 = createElement(Button, {
				Text = "4v4",
				Clicked = function()
					print("4v4")
				end
			})
		}
	)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end