local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ProductInfoCache = require(ReplicatedStorage.Shared.Modules.ProductInfoCache)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local useFontScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useFontScale)

local createElement = React.createElement
local Event = React.Event
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState
local useSpring = ReactFlow.useSpring

local v = utf8.char(57346)

local function glossGradient()
	return createElement("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(130, 130, 130))
		}),
		Rotation = 90
	})
end

local function strokeThickness(p: number?) -- 1 equivalent call inferred from this helper
	if not p then
		return 0.02
	end

	if p > 1 then
		return p / 25
	end

	return p
end

local function labelStroke(color: Color3?, value: number?, value2: number?)
	return createElement("UIStroke", {
		Color = color or Color3.fromRGB(0, 0, 0),
		LineJoinMode = Enum.LineJoinMode.Bevel,
		StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
		Thickness = strokeThickness(value or 0.03), -- inferred equivalent call
		Transparency = value2 or 0.5
	})
end

local function textLabel(text: string, size: UDim2, textSize: number, zIndex: number, color: Color3?, p: number?, p2: number?, disabled: boolean)
	return createElement("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = size,
		Text = text,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextScaled = false,
		TextSize = textSize,
		TextTransparency = disabled and 0.2 or 0,
		TextWrapped = false,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = zIndex
	}, { Stroke = labelStroke(color, p, p2) })
end

local function currencyContent(text: string, currencyIcon: string?, text2: string?, textSize: number, zIndex: number, disabled: boolean)
	local children = {
		Layout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		})
	}

	if text2 then
		children.CurrencyGlyph = createElement("TextLabel", {
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			LayoutOrder = 1,
			Size = UDim2.new(0, 0, 1, 0),
			Text = text2,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = textSize,
			TextTransparency = disabled and 0.2 or 0,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = zIndex
		}, {
			Stroke = labelStroke(Color3.fromRGB(40, 68, 17), 3, 0)
		})
	else
		children.CurrencyIcon = createElement("ImageLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = currencyIcon or "rbxassetid://6794338720",
			ImageTransparency = disabled and 0.35 or 0,
			LayoutOrder = 1,
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromScale(1, 1),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			ZIndex = zIndex
		})
	end

	children.Value = createElement("TextLabel", {
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		LayoutOrder = 2,
		Size = UDim2.new(0, 0, 1, 0),
		Text = text,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = textSize,
		TextTransparency = disabled and 0.2 or 0,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = zIndex
	}, {
		Stroke = labelStroke(Color3.fromRGB(40, 68, 17), 3, 0)
	})

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(0, 0, 0.620000005, 0),
		ZIndex = zIndex
	}, children)
end

local function ActionButton(props)
	local variant = props.Variant or "primary"
	local disabled = props.Disabled == true
	local v2 = variant == "danger"
	local reducedMotion = props.ReducedMotion == true
	local v3 = props.ShowCurrency == true or variant == "purchase"
	local state, setState = useState(nil)
	local v4 = useRef(false)
	local scale, v5 = useSpring({ target = 1, start = 1, damper = 0.6, speed = 40 })

	local v6 = useFontScale({
		scale = props.FontScale or 1,
		size = props.TextSize or 20
	})

	if props.TextSizeIsScaled and props.TextSize then
		v6 = props.TextSize
	end

	useEffect(function()
		if disabled then
			v4.current = false
			v5({ target = 1 }, reducedMotion)
		end
	end, { disabled, reducedMotion })

	useEffect(function()
		if props.ProductId then
			local v7 = ProductInfoCache.getProductInfo(props.ProductId, Enum.InfoType.Product):andThen(function(p)
				setState(p.PriceInRobux)
			end):catch(warn)

			return function()
				v7:cancel()
			end
		end

		setState(nil)
	end, { props.ProductId })
	local v7

	if state then
		v7 = tostring(state)
	else
		v7 = props.Label
	end

	local zIndex = props.ZIndex or 1
	local backgroundColor

	if disabled then
		backgroundColor = Color3.fromRGB(68, 110, 69)
	elseif props.BackgroundColor3 then
		backgroundColor = props.BackgroundColor3
	elseif v2 then
		backgroundColor = Color3.fromRGB(220, 37, 37)
	else
		backgroundColor = Color3.fromRGB(80, 255, 83)
	end

	local color

	if props.StrokeColor then
		color = props.StrokeColor
	elseif v2 then
		color = Color3.fromRGB(163, 55, 55)
	else
		color = Color3.fromRGB(85, 255, 82)
	end

	local v8 = {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
		Position = props.Position,
		Size = props.Size,
		Visible = props.Visible,
		ZIndex = zIndex
	}

	local v9 = {
		["Active"] = nil,
		["Active"] = nil,
		Active = not disabled,
		AnchorPoint = Vector2.new(0.5, 0.5),
		AutoButtonColor = false,
		BackgroundColor3 = backgroundColor,
		BackgroundTransparency = disabled and 0.25 or 0,
		BorderSizePixel = 1,
		Image = "",
		ImageColor3 = Color3.fromRGB(89, 255, 186),
		ImageTransparency = disabled and 0.35 or 0,
		Position = UDim2.fromScale(0.5, 0.5),
		ScaleType = Enum.ScaleType.Tile,
		Selectable = not disabled,
		Size = UDim2.fromScale(1, 1),
		ZIndex = zIndex,
		ref = props.ButtonRef
	}

	local activated = Event.Activated
	local v10

	if not disabled then
		v10 = props.OnActivated
	end

	v9[activated] = v10
	v9[Event.MouseButton1Down] = not disabled and function()
		v5({ target = 0.95 }, reducedMotion)
	end or nil
	v9[Event.MouseButton1Up] = not disabled and function()
		v5({
			target = v4.current and 1.06 or 1
		}, reducedMotion)
	end or nil
	v9[Event.MouseEnter] = not disabled and function()
		v4.current = true
		v5({ target = 1.06 }, reducedMotion)
	end or nil
	v9[Event.MouseLeave] = not disabled and function()
		v4.current = false
		v5({ target = 1 }, reducedMotion)
	end or nil
	local v11 = {
		Scale = createElement("UIScale", { Scale = scale }),
		Corner = createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
		Gradient = glossGradient(),
		Stroke = createElement("UIStroke", {
			Color = color,
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
			Thickness = 0.02,
			Transparency = disabled and 0.5 or 0
		}),
		Label = 0
	}
	local label

	if v3 then
		local currencyIcon = props.CurrencyIcon
		local v12

		if props.ProductId then
			v12 = props.CurrencyGlyph or v
		else
			v12 = props.CurrencyGlyph
		end

		label = currencyContent(v7, currencyIcon, v12, v6, zIndex, disabled)
	else
		label = textLabel(v7, UDim2.new(0, 0, 0.5, 0), v6, zIndex, Color3.fromRGB(0, 0, 0), 2, 0.5, disabled)
	end

	v11.Label = label
	return createElement("Frame", v8, {
		Button = createElement("ImageButton", v9, v11)
	})
end

return ActionButton