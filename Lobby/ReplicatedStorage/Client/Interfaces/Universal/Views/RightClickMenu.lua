local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local BaseComponents = ReplicatedStorage.Client.Interfaces.Game.Components.NewUpgrade.Alignments.BaseComponents
local Stores = ReplicatedStorage.Client.Interfaces.Stores

local Container = require(BaseComponents.Container)
local ImageLabel = require(BaseComponents.ImageLabel)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local RightClickMenuStore = require(Stores.Shared.RightClickMenuStore)
local TextLabel = require(BaseComponents.TextLabel)
local useEvent = require(ReplicatedStorage.Client.Interfaces.Hooks.useEvent)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local createElement = React.createElement
local useBinding = React.useBinding
local memo = React.memo
local Event = React.Event

local v = memo(function(props)
	local icon = props.icon
	local name = props.name

	local callback = props.callback

	local v = useSound("Click")
	local v2, v3 = useBinding(false)
	local v4, v5 = useBinding(false)

	return createElement("TextButton", {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = v4:map(function(p): number
			return if p then 0.8 else 1
		end),
		Text = "",
		[Event.MouseButton1Down] = function()
			v3(true)
		end,
		[Event.MouseButton1Up] = function()
			local v6 = v2:getValue() and v4:getValue()

			v3(false)
			v()

			if v6 then
				callback()
				RightClickMenuStore.update({ Enabled = false })
			end
		end,
		[Event.MouseEnter] = function()
			v5(true)
		end,
		[Event.MouseLeave] = function()
			v5(false)
		end
	}, {
		corner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
		padding = createElement("UIPadding", {
			PaddingTop = UDim.new(0, 6),
			PaddingBottom = UDim.new(0, 6),
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8)
		}),
		list = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		icon = icon and createElement(ImageLabel, {
			Size = UDim2.fromScale(1, 1),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			BackgroundTransparency = 1,
			Image = icon,
			ScaleType = Enum.ScaleType.Fit
		}),
		text = createElement(TextLabel, {
			Text = name,
			TextSize = 18,
			TextScaled = false,
			FontWeight = "SemiBold",
			Size = UDim2.fromScale(1, 0),
			Position = UDim2.fromScale(0, 0),
			AnchorPoint = Vector2.new(0, 0),
			TextXAlignment = Enum.TextXAlignment.Left,
			AutomaticSize = Enum.AutomaticSize.Y
		}, {})
	})
end)

return function()
	local v2 = ReactCharm.useSignalState(RightClickMenuStore.getState)

	local ref = React.useRef(nil)

	local v3 = React.useMemo(function()
		local children = {}

		for k, value in v2.Values do
			children[k] = createElement(v, { name = k, callback = value })
		end

		return children
	end, { v2.Values })

	useEvent(UserInputService.InputBegan, function(p)
		if p.UserInputType == Enum.UserInputType.MouseButton1 then
			local current = ref.current

			if not current then
				return
			end

			local vector2 = Vector2.new(p.Position.X, p.Position.Y)

			local absolutePosition = current.AbsolutePosition
			local v4 = current.AbsolutePosition + current.AbsoluteSize

			if
				vector2.X < absolutePosition.X
				or vector2.X > v4.X
				or vector2.Y < absolutePosition.Y
				or vector2.Y > v4.Y
			then
				RightClickMenuStore.update({ Enabled = false })
			end
		end
	end, { v2.Enabled })

	return createElement(Container, {
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0,
		CornerRadius = 4,
		StrokeColor = Color3.fromRGB(56, 56, 56),
		StrokeThickness = 1,
		Size = UDim2.fromOffset(250, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Visible = v2.Enabled,
		Position = v2.Position,
		AnchorPoint = Vector2.new(0, 0),
		reference = ref
	}, {
		padding = createElement("UIPadding", {
			PaddingTop = UDim.new(0, 4),
			PaddingLeft = UDim.new(0, 4),
			PaddingRight = UDim.new(0, 4),
			PaddingBottom = UDim.new(0, 4)
		}),
		scale = createElement("UIScale", { Scale = 1 }),
		list = createElement("UIListLayout", {
			Padding = UDim.new(0, 5),
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Top
		}),
		options = React.createElement(React.Fragment, {}, v3)
	})
end