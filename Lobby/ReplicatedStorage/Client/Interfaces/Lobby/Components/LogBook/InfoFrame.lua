local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
require(ReplicatedStorage.Shared.UI.ReactTypes)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local memo = React.memo
local createElement = React.createElement
local useSpring = ReactFlow.useSpring
local useEffect = React.useEffect
local useBinding = React.useBinding

local v = memo(function(props)
	return createElement("TextLabel", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		Text = props.text,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = props.size,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		TextTransparency = props.transparency(0)
	})
end)

local function InfoFrame(props)
	local v2, v3 = useBinding(32)

	local v4, v5 = useSpring({ start = 0, target = 0, speed = 15, damper = 0.6 })

	useEffect(function()
		v5({ start = 1, target = 0 })
	end, { props })

	local transparency = useTransparencyModifier(v4)

	local children = {}

	for k, v6 in props.info do
		children[k] = createElement(v, {
			text = k .. v6,
			size = props.viewportSize:map(function(p)
				return p.Y / 35
			end),
			transparency = transparency
		})
	end

	return createElement("Frame", {
		Size = v2:map(function(p)
			return UDim2.new(1, 0, 0, p)
		end),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder
	}, {
		main = createElement("Frame", {
			BackgroundColor3 = Color3.fromRGB(54, 69, 77),
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Size = v2:map(function(p)
				return UDim2.new(1, 0, 0, p)
			end),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = v4:map(function(p)
				return UDim2.fromScale(0.5, p + 0.5)
			end),
			BackgroundTransparency = transparency(0)
		}, {
			uIScale = createElement("UIScale", {
				Scale = v4:map(function(p)
					return 0 + (1 - p * 0.1)
				end)
			}),
			uIStroke = createElement("UIStroke", {
				LineJoinMode = Enum.LineJoinMode.Miter,
				Thickness = 2,
				Transparency = transparency(0.9)
			}),
			uIListLayout = createElement("UIListLayout", {
				Padding = UDim.new(0, 8),
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				[React.Change.AbsoluteContentSize] = function(p)
					v3((math.ceil(p.AbsoluteContentSize.Y + 32)))
				end
			}),
			title = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.ExtraBold,
					Enum.FontStyle.Normal
				),
				Text = props.title,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = props.viewportSize:map(function(p)
					return p.Y / 30
				end),
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				TextTransparency = transparency(0),
				BackgroundTransparency = transparency(0.8),
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 0)
			}, {
				iStroke1 = createElement("UIStroke", {
					Color = Color3.fromRGB(16, 16, 16),
					Thickness = 0,
					Transparency = transparency(0.71)
				}),
				uIPadding = createElement("UIPadding", {
					PaddingBottom = UDim.new(0, 6),
					PaddingLeft = UDim.new(0, 16),
					PaddingRight = UDim.new(0, 16),
					PaddingTop = UDim.new(0, 6)
				})
			}),
			list = createElement(React.Fragment, nil, children),
			uIPadding1 = createElement("UIPadding", {
				PaddingBottom = UDim.new(0, 16),
				PaddingLeft = UDim.new(0, 16),
				PaddingRight = UDim.new(0, 16),
				PaddingTop = UDim.new(0, 16)
			})
		})
	})
end

return memo(InfoFrame)