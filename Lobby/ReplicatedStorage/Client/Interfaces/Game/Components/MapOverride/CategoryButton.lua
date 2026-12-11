local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local useEffect = React.useEffect

local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

return function(props)
	local transparency, v = useSpring(props.Selected and 0 or 1, 1, 20, true)

	useEffect(function()
		v(props.Selected and 0 or 1)
	end, { props.Selected })

	local onClicksByActivated = {
		["FontFace"] = nil,
		["FontFace"] = nil,
		["FontFace"] = nil,
		["FontFace"] = nil,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		Text = props.CatagoryName,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 14,
		AutomaticSize = Enum.AutomaticSize.X
	}
	local backgroundColor

	if props.Selected then
		backgroundColor = Color3.fromRGB(0, 170, 255)
	else
		backgroundColor = Color3.fromRGB(189, 189, 189)
	end

	onClicksByActivated.BackgroundColor3 = backgroundColor

	onClicksByActivated.LayoutOrder = props.LayoutOrder
	onClicksByActivated.Size = UDim2.fromScale(0, 1)

	onClicksByActivated[React.Event.Activated] = props.OnClick
	return createElement("TextButton", onClicksByActivated, {
		corner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
		stroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(255, 255, 255),
			Transparency = transparency
		}),
		padding = createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8)
		})
	})
end