local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local memo = React.memo
local createElement = React.createElement
local useEffect = React.useEffect

local function Button(props)
	local scale, v = ReactFlow.useSpring({ target = 1, start = 1, speed = 40, damper = 0.6 })

	local v2, v3 = ReactFlow.useSpring({ target = 1, start = 1, speed = 10, damper = 0.6 })

	local v4, v5 = ReactFlow.useSpring({ target = 1, start = 1, speed = 10, damper = 0.6 })

	local v6 = useTransparencyModifier(v4)

	useEffect(function()
		local thread = task.delay(props.zIndex / 10, function()
			if props.visible then
				v3({ target = 0 })
				v5({ target = 0 })
			else
				v3({ target = -0.2 })
				v5({ target = 1 })
			end
		end)

		return function()
			task.cancel(thread)
		end
	end, { props.visible })

	return createElement("Frame", {
		BackgroundColor3 = Color3.new(),
		Position = UDim2.fromScale(0.128183, 0.154256),
		Size = UDim2.fromScale(0.161551, 0.581818),
		BackgroundTransparency = 1,
		LayoutOrder = props.zIndex or 1
	}, { createElement("Frame", {
			BackgroundColor3 = Color3.new(),
			Size = UDim2.fromScale(1, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = v6(0),
			Position = v2:map(function(p)
				return UDim2.fromScale(0.5, 0.5 + p * 4)
			end)
		}, {
			uICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.15, 0) }),
			textLabel = React.createElement("TextLabel", {
				BackgroundTransparency = 1,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				Size = UDim2.fromScale(1, 1),
				Text = props.text,
				TextColor3 = Color3.new(1, 1, 1),
				TextScaled = true,
				ZIndex = 2,
				TextTransparency = v6(0)
			}, {
				uIPadding = React.createElement("UIPadding", {
					PaddingBottom = UDim.new(0.1, 0),
					PaddingLeft = UDim.new(0.1, 0),
					PaddingRight = UDim.new(0.1, 0),
					PaddingTop = UDim.new(0.1, 0)
				})
			}),
			uIStroke = React.createElement("UIStroke", {
				Color = props.selected and Color3.new(1, 1, 1) or Color3.fromRGB(92, 92, 92),
				Thickness = 2,
				Transparency = v6(0)
			}),
			selection = props.selected and React.createElement(
				"Frame",
				{
					BackgroundColor3 = Color3.new(1, 1, 1),
					BackgroundTransparency = v6(0.4),
					Size = UDim2.fromScale(1, 1)
				},
				{
					uICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.15, 0) }),
					uIGradient = React.createElement("UIGradient", {
						Rotation = -90,
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0.4375),
							NumberSequenceKeypoint.new(0.268171, 0.725),
							NumberSequenceKeypoint.new(1, 1)
						})
					})
				}
			),
			uIScale = React.createElement("UIScale", { Scale = scale }),
			textButton = React.createElement("TextButton", {
				BackgroundTransparency = 1,
				FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
				Size = UDim2.fromScale(1, 1),
				Text = "",
				TextColor3 = Color3.new(),
				TextScaled = true,
				[React.Event.Activated] = function()
					if props.onClick then
						props.onClick()
					end
				end,
				[React.Event.MouseEnter] = function()
					v({ target = 1.1 })
				end,
				[React.Event.MouseLeave] = function()
					v({ target = 1 })
				end,
				[React.Event.MouseButton1Down] = function()
					v({ target = 0.9 })
				end,
				[React.Event.MouseButton1Up] = function()
					v({ target = 1.1 })
				end
			})
		}) })
end

return memo(Button)