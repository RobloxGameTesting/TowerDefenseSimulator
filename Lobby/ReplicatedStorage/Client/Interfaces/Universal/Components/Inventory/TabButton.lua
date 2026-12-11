local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local createElement = React.createElement

local function TabButton(props)
	local scale, v = ReactFlow.useSpring({ start = 1, target = 1, damper = 0.6, speed = 30 })

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.new(),
		BackgroundTransparency = 0.6,
		Position = UDim2.fromScale(0.63, 0.5),
		Size = UDim2.fromScale(0.13, 0.67)
	}, {
		uIScale = createElement("UIScale", { Scale = scale }),
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.258065, 0) }),
		uIStroke = createElement("UIStroke", { Color = Color3.fromRGB(65, 78, 93), Thickness = 2 }),
		holder = createElement(
			"Frame",
			{
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.fromScale(1, 1)
			},
			{
				textLabel = createElement("TextLabel", {
					AnchorPoint = Vector2.new(0, 0.5),
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundTransparency = 1,
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Bold,
						Enum.FontStyle.Normal
					),
					Position = UDim2.fromScale(-0.125032, 0.5),
					Size = UDim2.fromScale(0, 0.5),
					Text = props.text,
					TextColor3 = Color3.new(1, 1, 1),
					TextScaled = true
				}),
				uIListLayout = createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					Padding = UDim.new(0.03, 0),
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center
				}),
				imageLabel = createElement("ImageLabel", {
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundTransparency = 1,
					Image = `rbxassetid://{props.icon}`,
					LayoutOrder = -1,
					Position = UDim2.fromScale(0.0770532, 0.5),
					ScaleType = Enum.ScaleType.Fit,
					Size = UDim2.fromScale(0.4, 3)
				})
			}
		),
		textButton = createElement("TextButton", {
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
			Size = UDim2.fromScale(1, 1),
			Text = "",
			TextColor3 = Color3.new(),
			Selectable = true,
			Active = true,
			[React.Event.Activated] = function()
				props.onClick()
			end,
			[React.Event.MouseButton1Down] = function()
				v({ target = 0.9 })
			end,
			[React.Event.MouseButton1Up] = function()
				v({ target = 1.1 })
			end,
			[React.Event.MouseEnter] = function()
				v({ target = 1.1 })
			end,
			[React.Event.MouseLeave] = function()
				v({ target = 1 })
			end
		})
	})
end

return React.memo(TabButton)