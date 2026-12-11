local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HudPartyMember = require(script.Parent.HudPartyMember)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement
local useCallback = React.useCallback
local useEffect = React.useEffect
local useState = React.useState

return function(p)
	local element = createElement(function()
		local state, setState = useState(true)

		local clicked = useCallback(function()
			setState(false)
			task.wait(2)
			setState(true)
		end, {})

		return createElement(
			"Frame",
			{
				Size = UDim2.fromOffset(0, 50),
				Position = UDim2.fromOffset(20, 20),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1
			},
			{
				listLayout = createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Horizontal,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, 10)
				}),
				tyler = createElement(HudPartyMember, {
					Visible = state,
					clicked = clicked,
					glow = true,
					icon = "rbxthumb://type=AvatarHeadShot&id=11643&w=180&h=180",
					Size = UDim2.fromOffset(50, 50),
					LayoutOrder = 1
				}),
				mewious = createElement(HudPartyMember, {
					Visible = state,
					clicked = clicked,
					icon = "rbxthumb://type=AvatarHeadShot&id=49601674&w=180&h=180",
					Size = UDim2.fromOffset(50, 50),
					strokeColor = Color3.fromRGB(255, 255, 255),
					LayoutOrder = 2
				}),
				add = createElement(HudPartyMember, {
					Visible = state,
					Size = UDim2.fromOffset(50, 50),
					clicked = clicked,
					icon = 16885338903,
					iconSize = UDim2.fromScale(0.5, 0.5),
					strokeColor = Color3.fromRGB(255, 255, 255),
					LayoutOrder = 3
				})
			}
		)
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end