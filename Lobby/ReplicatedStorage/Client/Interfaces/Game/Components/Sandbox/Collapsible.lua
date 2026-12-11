local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local createElement = React.createElement

local udim = UDim.new(0, 6)

return function(props)
	local corner = props.corner or 6
	local v = corner and corner > 0
	local state, setState = React.useState(props.openedByDefault or false)
	local v2, v3 = useSpring(state and 1 or 0, 1, 30, true)

	React.useEffect(function()
		v3(state and 1 or 0)
	end, { state })

	local v4 = {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = props.layoutOrder
	}
	local v5 = {
		list = createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			FillDirection = Enum.FillDirection.Vertical,
			Padding = UDim.new(0, 10)
		}),
		textContent = createElement("TextButton", {
			BorderSizePixel = 0,
			BackgroundColor3 = v2:map(function(p)
				return Color3.fromRGB(24, 24, 24):Lerp(Color3.fromRGB(38, 50, 63), p)
			end),
			TextTransparency = 1,
			LayoutOrder = 1,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			[React.Event.MouseButton1Click] = function()
				setState(not state)
			end
		}, {
			padding = createElement("UIPadding", {
				PaddingTop = UDim.new(0, 15),
				PaddingBottom = UDim.new(0, 10),
				PaddingLeft = UDim.new(0, 5),
				PaddingRight = UDim.new(0, 5)
			}),
			uICorner = v and createElement("UICorner", { CornerRadius = UDim.new(0, corner) }),
			uIGradient = createElement("UIGradient", {
				Rotation = -90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.2, 0),
					NumberSequenceKeypoint.new(1, 0.2)
				})
			}),
			text = createElement(TextLabel, {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0.13, 0.5),
				Size = UDim2.fromOffset(0, 0),
				LayoutOrder = 100,
				ZIndex = 4,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				Text = props.name,
				TextScaled = false,
				BackgroundTransparency = 1,
				TextSize = 20,
				AutomaticSize = Enum.AutomaticSize.XY,
				FontWeight = "Black"
			}),
			openerContainer = createElement("Frame", {
				AnchorPoint = Vector2.new(0, 0),
				Position = UDim2.fromScale(0.02, -0.55),
				Size = UDim2.fromScale(0, 0),
				AutomaticSize = Enum.AutomaticSize.XY,
				BackgroundTransparency = 1
			}, {
				ratio = createElement("UIAspectRatioConstraint"),
				opener = createElement(TextLabel, {
					AnchorPoint = Vector2.new(0, 0),
					Position = UDim2.fromScale(0, 0),
					Size = UDim2.fromScale(0, 0),
					LayoutOrder = 0,
					ZIndex = 4,
					Text = state and "▼" or "▶",
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					BackgroundTransparency = 1,
					TextScaled = false,
					TextSize = 60,
					AutomaticSize = Enum.AutomaticSize.XY,
					FontWeight = "Black"
				})
			})
		}),
		content = 0
	}

	local v6 = {
		BackgroundTransparency = 0.5,
		BackgroundColor3 = Color3.fromRGB(24, 24, 24),
		BorderSizePixel = 0,
		LayoutOrder = 100,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Visible = state
	}

	local v7 = {
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, udim) }),
		uIGradient = createElement("UIGradient", {
			Rotation = -90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.2, 0),
				NumberSequenceKeypoint.new(1, 0.2)
			})
		}),
		children = 0
	}
	local children

	if state then
		children = React.createElement(React.Fragment, {}, props.content)
	end

	v7.children = children
	v5.content = createElement("Frame", v6, v7)
	return createElement("Frame", v4, v5)
end