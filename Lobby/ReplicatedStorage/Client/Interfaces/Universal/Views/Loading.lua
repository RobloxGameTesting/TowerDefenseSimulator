local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Loader = require(ReplicatedStorage.Client.Interfaces.Components.Loader)
local React = require(ReplicatedStorage.Shared.UI.React)
local useView = require(ReplicatedStorage.Client.Interfaces.Hooks.useView)

return function(p)
	local visible

	if p.visible == nil then
		visible = useView(true):map(function(p2): boolean
			return p2 == "Loading"
		end)
	else
		visible = p.visible
	end

	return React.createElement(
		"TextButton",
		{ Size = UDim2.fromScale(1, 1), Text = "", BackgroundTransparency = 0, Visible = visible },
		{
			gradient = React.createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.new()),
					ColorSequenceKeypoint.new(1, Color3.new())
				}),
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.963855),
					NumberSequenceKeypoint.new(1, 0.0401607)
				})
			}),
			loader = React.createElement(Loader, {
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromScale(0.3, 0.3),
				BackgroundTransparency = 1,
				Visible = visible
			}, {
				aspectRatio = React.createElement("UIAspectRatioConstraint", { AspectRatio = 1 }),
				constraint = React.createElement("UISizeConstraint", {
					MaxSize = Vector2.new(250, 250),
					MinSize = Vector2.new(100, 100)
				})
			})
		}
	)
end