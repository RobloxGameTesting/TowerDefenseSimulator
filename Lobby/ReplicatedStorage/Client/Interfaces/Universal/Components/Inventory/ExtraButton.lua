local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)

local createElement = React.createElement

local function ExtraButton(props)
	local value = props.color.Keypoints[1].Value
	local value2 = props.color.Keypoints[2].Value

	local scale, v = ReactFlow.useSpring({ target = 1, start = 1, damper = 0.6, speed = 43 })

	local v2 = useSound("Click")

	return createElement("ImageButton", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Position = props.position or UDim2.fromScale(0.117901, -0.2),
		Selectable = true,
		Active = true,
		Size = props.size or UDim2.fromScale(0.221503, 0.4),
		[React.Event.MouseEnter] = function()
			v({ target = 1.1 })
		end,
		[React.Event.MouseLeave] = function()
			v({ target = 1 })
		end,
		[React.Event.MouseButton1Down] = function()
			v({ target = 0.9 })

			props.onClick()
			v2()
		end,
		[React.Event.MouseButton1Up] = function()
			v({ target = 1.1 })
		end
	}, {
		AspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 3 }),
		uIStroke = createElement("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Thickness = 3,
			Enabled = props.selected == true
		}),
		uIScale = createElement("UIScale", { Scale = scale }),
		imageLabel = props.icon and createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = props.icon or "rbxassetid://8429448520",
			Position = UDim2.fromScale(0.8, 0.499999),
			ScaleType = Enum.ScaleType.Fit,
			Size = props.iconSize or UDim2.fromScale(0.3, 1),
			ImageColor3 = props.imageColor,
			ImageTransparency = props.imageTransparency
		}),
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.1, 0) }),
		textLabel = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.fromScale(0.0823254, 0.5),
			Size = UDim2.fromScale(0.80161, 0.535202),
			Text = props.text,
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = true,
			TextXAlignment = Enum.TextXAlignment.Left
		}, {
			uIStroke = createElement("UIStroke", { Thickness = 2, Transparency = 0.39 })
		}),
		uIGradient = createElement("UIGradient", {
			Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, value), ColorSequenceKeypoint.new(1, value2) }),
			Rotation = 90
		})
	}, props.children)
end

return React.memo(ExtraButton)