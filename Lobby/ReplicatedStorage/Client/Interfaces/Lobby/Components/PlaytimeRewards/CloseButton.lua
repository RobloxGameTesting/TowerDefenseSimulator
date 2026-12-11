local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local function CloseButton(p)
	local state, setState = React.useState(false)
	local scale, v = useSpring(1, 0.6, 40, true)
	local v2 = useSound("Click")

	React.useEffect(function()
		if state then
			v(1.15)
		else
			v(1)
		end
	end, { state })

	return React.createElement("TextButton", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromScale(0.875, 0.08),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		Position = UDim2.fromScale(0.9, 0.077),
		BackgroundTransparency = 0,
		Text = "",
		[React.Event.MouseEnter] = function()
			setState(true)
		end,
		[React.Event.MouseLeave] = function()
			setState(false)
		end,
		[React.Event.Activated] = function()
			v2()
			p.onClick()
		end
	}, {
		UIAspectRatio = React.createElement("UIAspectRatioConstraint", {
			AspectRatio = 1,
			DominantAxis = Enum.DominantAxis.Width
		}),
		uIScale = React.createElement("UIScale", { Scale = scale }),
		Content = React.createElement(
			"Frame",
			{
				BackgroundTransparency = 0,
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.fromRGB(255, 60, 60)
			},
			{
				UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
				UIStroke = React.createElement("UIStroke", {
					Color = Color3.fromRGB(168, 58, 58),
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					LineJoinMode = Enum.LineJoinMode.Round,
					Thickness = 2
				}),
				Icon = React.createElement("ImageLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(0.545, 0.545),
					BackgroundTransparency = 1,
					Image = "http://www.roblox.com/asset/?id=9674219565",
					ImageColor3 = Color3.fromRGB(255, 255, 255)
				}, {
					UIAspectRatio = React.createElement("UIAspectRatioConstraint", {
						AspectRatio = 1,
						DominantAxis = Enum.DominantAxis.Width
					})
				})
			}
		)
	})
end

return React.memo(CloseButton)