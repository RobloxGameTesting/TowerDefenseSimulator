local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local Sift = require(ReplicatedStorage.Packages.Sift)

local useState = React.useState
local useEffect = React.useEffect

local function ElevatorSizeButton(props)
	local state, setState = useState(false)

	useEffect(function() end, { state, props.isSelected })

	local createElement = React.createElement

	local merge = Sift.Dictionary.merge
	local defaults = {
		[React.Event.MouseEnter] = function()
			setState(true)
		end,
		[React.Event.MouseLeave] = function()
			setState(false)
		end
	}
	local backgroundColor

	if props.isSelected then
		backgroundColor = Color3.fromRGB(131, 209, 137)
	else
		backgroundColor = Color3.fromRGB(158, 158, 158)
	end

	defaults.BackgroundColor3 = backgroundColor

	defaults.BorderColor3 = Color3.fromRGB(0, 0, 0)
	defaults.BorderSizePixel = 0
	defaults.Size = UDim2.fromScale(0.2, 0.6)
	return createElement("Frame", merge(defaults, props.native), {
		uICorner3 = React.createElement("UICorner", { CornerRadius = UDim.new(0.2, 0) }),
		detector = React.createElement("TextButton", {
			[React.Event.MouseButton1Click] = props.onClick,
			FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
			Text = "",
			TextColor3 = Color3.fromRGB(0, 0, 0),
			TextSize = 14,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 100
		}),
		textLabel2 = React.createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Text = props.size,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 32,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 0, 0, 32)
		}, {
			uIStroke5 = React.createElement("UIStroke", { Thickness = 4 })
		}),
		highlight = React.createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(255, 255, 255),
			Thickness = 2
		}),
		uIAspectRatioConstraint = React.createElement("UIAspectRatioConstraint")
	})
end

return ElevatorSizeButton