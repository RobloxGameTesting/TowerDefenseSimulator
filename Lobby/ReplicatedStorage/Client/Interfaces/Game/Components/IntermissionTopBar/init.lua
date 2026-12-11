local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

local Arena = require(script.Arena)
local Scale = require(script.Parent.Scale)
local Status = require(script.Status)
local Timer = require(script.Timer)

return function(props)
	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = props.Position or UDim2.fromScale(0.5, 0),
		Size = UDim2.fromOffset(640, 120)
	}, {
		status = createElement(Status, { StatusText = props.StatusText }),
		timer = createElement(Timer, {
			TimeLeft = props.TimeLeft,
			TimeLeftConverted = props.TimeLeftConverted
		}),
		scale = createElement(Scale, { Max = 1 }),
		subStatus = props.IsRanked and props.IsPVP and props.ArenaText and createElement(Arena, {
			ArenaText = props.ArenaText,
			Position = UDim2.fromScale(0.5, -0.25),
			Size = UDim2.fromOffset(0, 25),
			TextSize = 25,
			PrimaryColor = Color3.fromRGB(161, 255, 200),
			SubColor = Color3.fromRGB(177, 255, 209),
			HideBanner = true
		})
	})
end