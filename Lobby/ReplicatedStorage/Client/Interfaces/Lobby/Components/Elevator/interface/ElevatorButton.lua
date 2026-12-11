local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local Sift = require(ReplicatedStorage.Packages.Sift)

local function ElevatorButton(props)
	return React.createElement("Frame", Sift.Dictionary.merge({
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = props.color,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Position = UDim2.new(0, 104, 0.5, 0),
		Size = UDim2.fromScale(0.44, 0.6)
	}, props.native), {
		button = React.createElement("TextButton", {
			[React.Event.MouseButton1Click] = props.onClick,
			Text = "",
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Size = UDim2.fromScale(1, 1),
			ZIndex = 4
		}),
		uIStroke = React.createElement("UIStroke", {
			Color = Color3.fromRGB(255, 255, 255),
			Thickness = 2
		}),
		uICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
		textLabel = React.createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Text = props.text,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 24,
			TextWrapped = true,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1.5, 0.5)
		}, {
			uIStroke1 = React.createElement("UIStroke", { Thickness = 2 })
		}),
		dropShadow = React.createElement("ImageLabel", {
			Image = "rbxassetid://18610113607",
			ImageColor3 = Color3.fromRGB(170, 255, 127),
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(8, 8, 54, 54),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 16, 1, 16),
			ZIndex = -1
		}),
		innerGlow = React.createElement("ImageLabel", {
			Image = "rbxassetid://85104292402513",
			ImageTransparency = 0.5,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			ZIndex = 2
		}, {
			uIGradient = React.createElement("UIGradient", {
				Rotation = -90,
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
			}),
			uICorner1 = React.createElement("UICorner", { CornerRadius = UDim.new(0, 4) })
		})
	})
end

return ElevatorButton