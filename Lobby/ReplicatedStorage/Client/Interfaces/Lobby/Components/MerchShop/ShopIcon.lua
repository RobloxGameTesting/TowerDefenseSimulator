local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local useFontScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useFontScale)

local Components = ReplicatedStorage.Client.Interfaces.Components

local ShopItemBanner = require(script.Parent.ShopItemBanner)
local ImageLabel = require(Components.ImageLabel)

local createElement = React.createElement
local useRef = React.useRef
return (React.memo(function(props)
	local ref = useRef()
	local textSize = useFontScale({ scale = 1.1 })

	return createElement("Frame", {
		BackgroundTransparency = 0,
		AnchorPoint = props.anchorPoint or Vector2.new(0.5, 0.5),
		Position = props.position or UDim2.fromScale(0.770672, 0.526851),
		Size = props.size or UDim2.fromScale(0.368056, 0.641129),
		BackgroundColor3 = props.color or Color3.fromRGB(64, 93, 255),
		LayoutOrder = props.layoutOrder,
		ZIndex = props.zIndex or 1,
		ref = ref
	}, {
		aspectRatio = createElement("UIAspectRatioConstraint", {
			AspectRatio = props.aspectRatio or 1,
			AspectType = Enum.AspectType.FitWithinMaxSize,
			DominantAxis = Enum.DominantAxis.Height
		}),
		corner = createElement("UICorner", {
			CornerRadius = props.cornerRadius or UDim.new(0.1, 0)
		}),
		stroke = createElement("UIStroke", {
			Color = Color3.new(1, 1, 1),
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
			Thickness = 0.01
		}),
		gradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(48, 48, 48))
			}),
			Rotation = 90
		}),
		text = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Position = UDim2.fromScale(0.4995, 1.05),
			Size = UDim2.fromScale(1.2, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = props.text,
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = false,
			TextWrapped = true,
			RichText = true,
			TextSize = textSize,
			ZIndex = 4
		}, {
			stroke = createElement("UIStroke", { Thickness = 2 })
		}),
		banner = props.banner and createElement(ShopItemBanner, { text = props.banner, zIndex = 5 }),
		iconContainer = createElement("CanvasGroup", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			ZIndex = 3
		}, {
			corner = createElement("UICorner", {
				CornerRadius = props.cornerRadius or UDim.new(0.1, 0)
			}),
			icon = createElement(ImageLabel, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = typeof(props.icon) == "number" and `rbxassetid://{props.icon}` or props.icon,
				Position = UDim2.fromScale(0.5, 0.5),
				ScaleType = props.iconScaleType or Enum.ScaleType.Fit,
				Size = props.iconSize or UDim2.fromScale(0.8, 0.8),
				ZIndex = 3
			}, {})
		}),
		shine = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = "rbxassetid://122771904830088",
			Position = UDim2.fromScale(0.5, 0.5),
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromScale(1.2, 1.2)
		})
	}, props.children)
end))