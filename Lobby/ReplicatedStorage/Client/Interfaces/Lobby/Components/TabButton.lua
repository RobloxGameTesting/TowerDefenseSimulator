local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local memo = React.memo
local createElement = React.createElement
local useSpring = ReactFlow.useSpring

local function TabButton(props)
	local v, v2 = useSpring({ target = 0, start = 0, damper = 0.8, speed = 40 })

	local image = props.icon or 6053788679
	local selectable = props.selectable or false

	local v3 = {
		Text = "",
		TextScaled = true,
		TextWrapped = true,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		LayoutOrder = props.layoutOrder,
		Position = UDim2.fromScale(0.0338, 0.5),
		Selectable = selectable,
		Size = UDim2.fromScale(0.7, 0.7),
		[React.Event.MouseEnter] = function()
			v2({ target = 1 })
		end,
		[React.Event.MouseLeave] = function()
			v2({ target = 0 })
		end,
		[React.Event.MouseButton1Down] = function()
			v2({ target = -1 })
		end,
		[React.Event.MouseButton1Up] = function()
			if props.clicked then
				props.clicked()
			end

			v2({ target = 1 })
		end
	}

	local v4 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = v:map(function(p)
			return Color3.fromRGB(38, 38, 38):Lerp(Color3.new(), p * 0.2)
		end),
		BackgroundTransparency = 0.2,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1)
	}
	local v5 = {
		uIScale = createElement("UIScale", {
			Scale = v:map(function(p)
				return 1 + p * 0.06
			end)
		}),
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.15, 0) }),
		uIStroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = props.selected and Color3.new(1, 1, 1) or Color3.fromRGB(117, 117, 117),
			Thickness = 2
		}),
		title = createElement("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Text = props.title,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 20,
			TextWrapped = true,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Position = UDim2.fromScale(0.5, 0.95),
			Size = UDim2.fromScale(0.8, 0.5),
			ZIndex = 2
		}, {
			uIStroke1 = createElement("UIStroke", {
				LineJoinMode = Enum.LineJoinMode.Miter,
				Thickness = 2,
				Transparency = 0.5
			}),
			uITextSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 20 })
		}),
		icon = 0
	}

	image = typeof(image) == "number" and `rbxassetid://{image}` or image
	v5.icon = createElement("ImageLabel", {
		Image = image,
		ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Position = v:map(function(p)
			return UDim2.fromScale(0.5, 0.4 - p * 0.1)
		end),
		Size = UDim2.fromScale(0.519, 1.45)
	}, {
		uIAspectRatioConstraint = createElement("UIAspectRatioConstraint")
	})
	return createElement("TextButton", v3, {
		content = createElement("Frame", v4, v5),
		uITextSizeConstraint1 = createElement("UITextSizeConstraint", { MaxTextSize = 8 }),
		uIAspectRatioConstraint1 = createElement("UIAspectRatioConstraint", {
			AspectRatio = 3.11,
			DominantAxis = Enum.DominantAxis.Height
		})
	})
end

return memo(TabButton)