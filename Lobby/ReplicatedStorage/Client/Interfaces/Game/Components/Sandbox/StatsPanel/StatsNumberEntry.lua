local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseComponents = ReplicatedStorage.Client.Interfaces.Game.Components.NewUpgrade.Alignments.BaseComponents

local React = require(ReplicatedStorage.Shared.UI.React)

local Button = require(BaseComponents.Button)
local Container = require(BaseComponents.Container)

local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local useSpring = ReactFlow.useSpring
local createElement = React.createElement

local function valueOrNaN(p, min: number) -- 1 equivalent call inferred from this helper
	return if p == p then p else min
end

return function(props)
	local text2, v = React.useBinding(props.baseValue)
	local ref = React.useRef(nil)

	local v2, v3 = useSpring({ start = 0, speed = 20, damper = 1 })

	local v4, v5 = useSpring({ start = 0, speed = 20, damper = 1 })

	local v6 = useSound("Beep")
	local v7 = useSound("New Upgrade Hover")

	local v8 = React.useCallback(function(p)
		local v8 = math.clamp(valueOrNaN(p, props.min or -1e999), props.min or -1e999, props.max or 1e999) -- inferred equivalent call

		if v8 == p then
			v5({ force = 20 })
			v6()
		else
			v7()
			v3({ force = 20 })
		end

		v(v8)

		props.activate(v8)
	end, { props.activate, props.min, props.max })

	React.useEffect(function()
		v(props.baseValue)
	end, { props.baseValue })

	local v9, v10 = useSpring({ start = 1, speed = 20, damper = 1 })

	local mapped = React.joinBindings({ v9, v4, v2 }):map(function(list)
		local item = list[1]
		local item2 = list[2]
		local item3 = list[3]

		return Color3.fromRGB(255, 255, 255):Lerp(Color3.fromRGB(168, 64, 64), (math.clamp(item3, 0, 1))):Lerp(
			Color3.fromRGB(73, 168, 64),
			(math.clamp(item2, 0, 1))
		):Lerp(
			Color3.fromRGB(168, 64, 64),
			(math.clamp(1 - item, 0, 1))
		)
	end)

	return createElement("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, {
		list = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 10)
		}),
		previousButton = createElement(Button, {
			Size = UDim2.fromOffset(28, 28),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(52, 52, 52),
			Image = "rbxassetid://6764432408",
			ImageColor3 = Color3.fromRGB(156, 156, 156),
			ImageRectSize = Vector2.new(50, 50),
			ImageRectOffset = Vector2.new(0, 550),
			CornerRadius = 8,
			StrokeColor = Color3.fromRGB(116, 116, 116),
			StrokeThickness = 2,
			LayoutOrder = 0,
			AutoButtonAnimate = true,
			PressSound = "New Click",
			HoverSound = "New Hover",
			HoverSizeScale = 1.2,
			DepressSizeScale = 0.85,
			[React.Event.Activated] = function()
				local current = ref.current

				if not current then
					return
				end

				local text = tonumber(current.Text)

				if text then
					v8(text - (props.increment or 1))
				end
			end
		}),
		forwardButton = createElement(Button, {
			Size = UDim2.fromOffset(28, 28),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(52, 52, 52),
			Image = "rbxassetid://6764432408",
			ImageColor3 = Color3.fromRGB(156, 156, 156),
			ImageRectSize = Vector2.new(50, 50),
			ImageRectOffset = Vector2.new(0, 500),
			CornerRadius = 8,
			StrokeColor = Color3.fromRGB(116, 116, 116),
			StrokeThickness = 2,
			AutoButtonAnimate = true,
			LayoutOrder = 2,
			PressSound = "New Click",
			HoverSound = "New Hover",
			HoverSizeScale = 1.2,
			DepressSizeScale = 0.85,
			[React.Event.Activated] = function()
				local current = ref.current

				if not current then
					return
				end

				local text = tonumber(current.Text)

				if text then
					v8(text + (props.increment or 1))
				end
			end
		}),
		createElement(Container, {
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.5,
			Size = UDim2.fromScale(0.6, 1),
			CornerRadius = 8,
			LayoutOrder = 1,
			StrokeColor = Color3.fromRGB(90, 90, 90),
			StrokeThickness = 2
		}, {
			padding = createElement("UIPadding", {
				PaddingTop = UDim.new(0, 2),
				PaddingBottom = UDim.new(0, 2),
				PaddingLeft = UDim.new(0, 2),
				PaddingRight = UDim.new(0, 2)
			}),
			content = createElement("TextBox", {
				ClearTextOnFocus = false,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Text = text2,
				Font = Enum.Font.GothamMedium,
				TextScaled = true,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				ref = ref,
				TextColor3 = mapped,
				[React.Change.Text] = function(p)
					local text = tonumber(p.Text)

					v10({
						target = text ~= nil and (props.min or -1e999) <= text and text <= (props.max or 1e999) and 1 or 0
					})
				end,
				[React.Event.FocusLost] = function(p)
					local text = tonumber(p.Text)

					if text then
						v8(text)
						return
					end

					v7()
					p.Text = tostring(text:getValue() or props.min)
				end
			}, {
				uICorner = createElement("UICorner"),
				uIGradient = createElement("UIGradient", {
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(0.2, 0),
						NumberSequenceKeypoint.new(1, 0.2)
					})
				}),
				stroke = createElement("UIStroke", {
					Color = Color3.fromRGB(115, 116, 128),
					LineJoinMode = Enum.LineJoinMode.Round,
					Transparency = 0
				})
			})
		})
	})
end