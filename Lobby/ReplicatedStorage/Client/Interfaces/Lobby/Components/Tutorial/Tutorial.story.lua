local ReplicatedStorage = game:GetService("ReplicatedStorage")

local parentModule = require(script.Parent)
local tutorialWindow = parentModule.TutorialWindow
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

return function(p)
	local element = createElement(tutorialWindow, {
		Size = UDim2.fromOffset(900, 550),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5)
	})

	React.mount(element, p)

	return function()
		root:unmount()
	end
end