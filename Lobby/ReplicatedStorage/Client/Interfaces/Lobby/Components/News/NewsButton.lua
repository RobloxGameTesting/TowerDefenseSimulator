local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local useScale = require(Hooks.useScale)
local useSound = require(Hooks.useSound)
local useSpring = require(Hooks.useSpring)

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect
local useRef = React.useRef
local memo = React.memo

local color = Color3.fromRGB(80, 255, 86)
local rbxassetfontsfamiliesGothamSSmjson = Font.new(
	"rbxasset://fonts/families/GothamSSm.json",
	Enum.FontWeight.Bold,
	Enum.FontStyle.Normal
)

local function renderPrices(prices, mapped, textStrokeColor: Color3, zIndex: number?)
	local children = {
		layout = createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		})
	}

	local v = #prices > 1

	for k, item in prices do
		local v2 = {
			BackgroundTransparency = 1,
			LayoutOrder = k,
			Size = UDim2.fromScale(1, 1 / #prices),
			ZIndex = zIndex
		}

		local children2 = {
			layout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 5),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center
			}),
			icon = createElement("ImageLabel", {
				BackgroundTransparency = 1,
				Image = item.icon,
				ImageTransparency = mapped,
				LayoutOrder = 1,
				Size = UDim2.fromScale(0.85, 0.85),
				SizeConstraint = Enum.SizeConstraint.RelativeYY,
				ZIndex = zIndex
			}),
			amount = 0
		}

		local v3 = {
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			FontFace = rbxassetfontsfamiliesGothamSSmjson,
			LayoutOrder = 2,
			Size = UDim2.fromScale(0, 1),
			Text = 0,
			TextColor3 = 0,
			TextSize = 0,
			TextStrokeColor3 = 0,
			TextStrokeTransparency = 0,
			TextTransparency = 0,
			ZIndex = 0
		}
		local text

		if k > 1 then
			text = `+ {item.text}`
		else
			text = item.text
		end

		v3.Text = text
		v3.TextColor3 = Color3.new(1, 1, 1)
		v3.TextSize = v and 21 or 30
		v3.TextStrokeColor3 = textStrokeColor
		v3.TextStrokeTransparency = mapped
		v3.TextTransparency = mapped
		v3.ZIndex = zIndex
		children2.amount = createElement("TextLabel", v3)
		children[k] = createElement("Frame", v2, children2)
	end

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.8, v and 0.8 or 0.5),
		ZIndex = zIndex
	}, children)
end

local function NewsButton(props)
	local visible = props.Visible ~= false
	local v = props.Clicked ~= nil
	local color2 = props.Color or props.BackgroundColor3 or color
	local lerped = color2:Lerp(Color3.new(1, 1, 1), 0.25)
	local lerped2 = color2:Lerp(Color3.new(0, 0, 0), 0.7)

	local v2 = useSound("Click")

	local v3, v4 = useSpring(1, 0.6, 40, true)
	local v5, v6 = useSpring(0, 0.8, 20, true)
	local mapped = v5:map(function(p)
		return 1 - p
	end)

	local v7, v8 = ReactFlow.useSpring({ speed = 2, damper = 0.5, start = 2, target = 6 })

	local v9, v10 = useBinding(false)
	local v11 = useRef(tick())
	local v12 = useScale(1)

	useEffect(function()
		if not visible then
			return
		end

		local renderSteppedConnection = RunService.RenderStepped:Connect(function()
			if tick() - v11.current > 4 then
				v11.current = tick()
				v8({ force = 5 })
			end
		end)

		return function()
			renderSteppedConnection:Disconnect()
		end
	end, { visible })

	useEffect(function()
		v6(visible and 1 or 0)
	end, { visible })

	local v13 = {
		LayoutOrder = props.LayoutOrder,
		Size = props.Size or UDim2.new(0.6, 0, 0, 75),
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 1),
		BackgroundTransparency = 1,
		Position = props.Position or UDim2.new(0.5, 0, 1, -105),
		ZIndex = props.ZIndex,
		Visible = v5:map(function(p): boolean
			return p > 0.01
		end)
	}
	local children

	if props.children then
		children = createElement(React.Fragment, {}, props.children) or nil
	end

	local v14 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = color2,
		BorderColor3 = lerped2,
		ImageColor3 = lerped,
		ScaleType = Enum.ScaleType.Tile,
		Active = v,
		Selectable = v,
		TileSize = UDim2.fromOffset(45, 45),
		BackgroundTransparency = mapped,
		Size = UDim2.fromScale(1, 1),
		ZIndex = props.ZIndex,
		Position = mapped:map(function(p)
			return UDim2.fromScale(0.5, 0.5) + UDim2.fromOffset(0, 40 * p)
		end),
		[React.Event.MouseButton1Down] = function()
			v4(1 - 0.1 * v12)
		end,
		[React.Event.MouseButton1Up] = function()
			v4(v9:getValue() and 1 + 0.1 * v12 or 1)
		end,
		[React.Event.Activated] = function()
			if props.Clicked then
				v2()
				props.Clicked()
			end
		end,
		[React.Event.MouseEnter] = function()
			v4(1 + 0.1 * v12)
			v10(true)
		end,
		[React.Event.MouseLeave] = function()
			v4(1)
			v10(false)
		end
	}
	local v15 = {
		scale = createElement("UIScale", {
			Scale = v3:map(function(p)
				return p * 0.7
			end)
		}),
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
		dropShadow = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = lerped2,
			Image = "rbxassetid://18610113607",
			ImageColor3 = color2,
			ImageTransparency = mapped,
			Position = UDim2.fromScale(0.5, 0.5),
			ScaleType = Enum.ScaleType.Slice,
			Size = UDim2.new(1, 16, 1, 16),
			SliceCenter = Rect.new(8, 8, 54, 54),
			Visible = v9:map(function(p)
				return p
			end),
			ZIndex = (props.ZIndex or 0) - 1
		}),
		uIGradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(130, 130, 130))
			}),
			Rotation = 90
		}),
		uIStroke1 = createElement("UIStroke", {
			Color = Color3.fromRGB(255, 255, 255),
			Transparency = mapped,
			Thickness = React.joinBindings({ v5, v7 }):map(function(list)
				return list[2] * list[1] * 2
			end)
		}),
		prices = 0,
		textLabel1 = 0
	}
	local prices

	if props.Prices then
		prices = renderPrices(props.Prices, mapped, lerped2, props.ZIndex)
	end

	v15.prices = prices

	v15.textLabel1 = not props.Prices and createElement("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		FontFace = rbxassetfontsfamiliesGothamSSmjson,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.8, 0.5),
		Text = props.Text == nil and "" or props.Text,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextTransparency = mapped,
		TextScaled = true,
		TextSize = 14,
		TextWrapped = true,
		ZIndex = props.ZIndex
	}, {
		uIStroke2 = createElement("UIStroke", {
			Color = lerped2,
			LineJoinMode = Enum.LineJoinMode.Bevel,
			Transparency = mapped,
			Thickness = 3
		})
	})
	return createElement("Frame", v13, {
		children = children,
		content = createElement("ImageButton", v14, v15)
	})
end

return memo(NewsButton)