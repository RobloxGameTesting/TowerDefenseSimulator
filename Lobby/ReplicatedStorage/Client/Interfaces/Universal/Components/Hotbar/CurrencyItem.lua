local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local Event = React.Event
local createElement = React.createElement
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState

local function map(p: number, p2: number, p3: number, p4: number, p5: number) -- 3 equivalent calls inferred from this helper
	return (p - p2) * (p5 - p4) / (p3 - p2) + p4
end

local function CurrencyItem(props)
	local visible = props.visible ~= false
	local onlyShowOnChange = props.onlyShowOnChange == true
	local state, setState = useState(not onlyShowOnChange)
	local v = useRef(true)
	local v2 = useRef(0)
	local v3, v4 = useSpring(state and 1 or 0, 1, 14, true)

	useEffect(function()
		v4(state and 1 or 0)
	end, { state })

	useEffect(function()
		if not onlyShowOnChange then
			return
		end

		if v.current then
			v.current = false
			return
		end

		v2.current += 1
		local current = v2.current
		setState(true)

		local thread = task.delay(5, function()
			if v2.current == current then
				setState(false)
			end
		end)

		return function()
			task.cancel(thread)
		end
	end, { props.baseValue, onlyShowOnChange })

	local mapped = v3:map(function(p)
		return 1 - p
	end)

	return createElement("TextButton", {
		AnchorPoint = Vector2.new(0, 0.5),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		BorderSizePixel = 1,
		FontFace = Font.new(
			"rbxasset://fonts/families/LegacyArial.json",
			Enum.FontWeight.Regular,
			Enum.FontStyle.Normal
		),
		LayoutOrder = props.layoutOrder or 0,
		Name = "Currency",
		Position = props.position or UDim2.new(0, 0, 0.5, 0),
		Size = props.size or UDim2.fromOffset(0, 40),
		Text = "",
		TextColor3 = Color3.fromRGB(27, 42, 53),
		TextSize = 8,
		Visible = v3:map(function(p)
			return visible and p > 0.01
		end),
		ZIndex = 1
	}, {
		DropShadow = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			BorderSizePixel = 1,
			Image = "rbxassetid://9073106548",
			ImageColor3 = Color3.fromRGB(255, 255, 255),
			ImageTransparency = v3:map(function(p)
				return map(p, 0, 1, 1, 0.2) -- inferred equivalent call
			end),
			Position = UDim2.fromScale(0.5, 0.5),
			ScaleType = Enum.ScaleType.Slice,
			Size = UDim2.new(1, 8, 1, 8),
			SliceCenter = Rect.new(39, 39, 39, 39),
			SliceScale = 1.25,
			ZIndex = -1
		}),
		Background = createElement("Frame", {
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = v3:map(function(p)
				return map(p, 0, 1, 1, 0.4) -- inferred equivalent call
			end),
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			BorderSizePixel = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 0
		}, {
			UICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
		}),
		Icon = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			BorderSizePixel = 1,
			Image = props.icon,
			ImageColor3 = Color3.fromRGB(255, 255, 255),
			ImageTransparency = mapped,
			Position = UDim2.fromScale(1, 0.5),
			Size = UDim2.fromOffset(56, 56),
			ZIndex = 1
		}),
		Amount = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			BorderSizePixel = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/SourceSansPro.json",
				Enum.FontWeight.Bold,
				Enum.FontStyle.Normal
			),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.new(1, 0, 0, 50),
			Text = props.amount,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 30,
			TextTransparency = mapped,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 1
		}, {
			UIPadding = createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 26),
				PaddingRight = UDim.new(0, 30)
			}),
			UIStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(255, 255, 255),
				Thickness = 2,
				Transparency = v3:map(function(p)
					return map(p, 0, 1, 1, 0.9) -- inferred equivalent call
				end)
			})
		}),
		Button = createElement("TextButton", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(0, 170, 255),
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			BorderSizePixel = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/LegacyArial.json",
				Enum.FontWeight.Regular,
				Enum.FontStyle.Normal
			),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(30, 30),
			Text = "",
			TextColor3 = Color3.fromRGB(27, 42, 53),
			TextSize = 8,
			Visible = not props.hideBuyButton,
			ZIndex = 1,
			[Event.Activated] = props.onClicked
		}, {
			UICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
			DropShadow = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				BorderSizePixel = 1,
				Image = "rbxassetid://9073106548",
				ImageColor3 = Color3.fromRGB(255, 255, 255),
				ImageTransparency = 0.2,
				Position = UDim2.fromScale(0.5, 0.5),
				ScaleType = Enum.ScaleType.Slice,
				Size = UDim2.new(1, 8, 1, 8),
				SliceCenter = Rect.new(39, 39, 39, 39),
				SliceScale = 1.25,
				ZIndex = -1
			}),
			Icon = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				BorderSizePixel = 1,
				Image = "rbxassetid://9230983672",
				ImageColor3 = Color3.fromRGB(255, 255, 255),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(24, 24),
				ZIndex = 2
			})
		})
	})
end

return CurrencyItem