local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GlowButton = require(ReplicatedStorage.Client.Interfaces.Components.GlowButton)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState

return function(p)
	local visible = p.visible
	local onActivated = p.onActivated

	local state, setState = useState(visible)

	useEffect(function()
		setState(visible)
	end, { visible })

	if state then
		return createElement(GlowButton, {
			AnchorPoint = Vector2.new(1, 1),
			Size = UDim2.fromScale(0.1, 0.1),
			Position = UDim2.new(1, -15, 1, -15),
			text = "Skip",
			textColor = Color3.fromRGB(255, 255, 255),
			color = Color3.fromRGB(83, 255, 83),
			clicked = onActivated
		}, {
			aspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 3 }),
			sizeConstraint = createElement("UISizeConstraint", {
				MaxSize = 125 * Vector2.one,
				MinSize = 40 * Vector2.one
			})
		})
	end

	return nil
end