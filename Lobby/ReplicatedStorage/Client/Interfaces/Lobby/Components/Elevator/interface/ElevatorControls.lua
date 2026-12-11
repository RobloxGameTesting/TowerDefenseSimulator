local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local ElevatorButton = require(script.Parent.ElevatorButton)
local useMediaQuery = require(ReplicatedStorage.Client.Interfaces.Hooks.useMediaQuery)

local createElement = React.createElement

local function ElevatorControls(props)
	local formatted = `{props.isReady and "UNREADY" or "READY"} ({props.ready or 0}/{props.size or 0})`

	local canLeave = props.canLeave ~= false
	local onLeave

	if canLeave then
		onLeave = props.onLeave
	end

	local v = not useMediaQuery("large")

	local createElement2 = React.createElement
	local v2 = {
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.4,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.new(0.5, 0, 1, -140 * (v and 0.65 or 1)),
		Size = UDim2.fromScale(0.293, 0.104)
	}
	local children = {
		ready = createElement(ElevatorButton, {
			color = Color3.fromRGB(43, 235, 0),
			onClick = props.onToggleReady,
			text = formatted
		}),
		leave = 0,
		list = 0,
		uICorner4 = 0,
		uIStroke4 = 0,
		uIAspectRatioConstraint = 0,
		sizeConstraint = 0
	}
	local color

	if canLeave then
		color = Color3.fromRGB(240, 0, 0)
	else
		color = Color3.fromRGB(128, 128, 128)
	end

	children.leave = createElement(ElevatorButton, {
		color = color,
		onClick = onLeave,
		text = "LEAVE",
		native = { LayoutOrder = 1 }
	})

	children.list = React.createElement("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0.05)
	})

	children.uICorner4 = React.createElement("UICorner")

	children.uIStroke4 = React.createElement("UIStroke", { Color = Color3.fromRGB(255, 255, 255) }, {
		uIGradient2 = React.createElement("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
		})
	})

	children.uIAspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
		AspectRatio = 5
	})

	children.sizeConstraint = React.createElement("UISizeConstraint", {
		MaxSize = Vector2.new(350, 100)
	})
	return createElement2("Frame", v2, children)
end

return ElevatorControls