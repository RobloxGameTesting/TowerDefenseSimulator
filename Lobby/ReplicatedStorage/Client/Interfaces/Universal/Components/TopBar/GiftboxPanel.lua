local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GiftboxItem = require(script.Parent.GiftboxItem)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local function GiftboxPanel(props)
	local visible = props.visible ~= false
	local children = {}

	children.layout = createElement("UIListLayout", {
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder
	})

	children.padding = createElement("UIPadding", {
		PaddingBottom = UDim.new(0, 8),
		PaddingLeft = UDim.new(0, 8),
		PaddingRight = UDim.new(0, 8),
		PaddingTop = UDim.new(0, 8)
	})

	if #props.items == 0 then
		children.empty = createElement("TextLabel", {
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 60),
			Text = "No gifts to claim",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 18
		})
	else
		for i, item in ipairs(props.items) do
			children[`item{i}`] = createElement(GiftboxItem, {
				cover = item.cover,
				sender = item.sender,
				reward = item.reward,
				rewardIcon = item.rewardIcon,
				layoutOrder = i,
				onClaim = function()
					if props.onClaim then
						props.onClaim(item)
					end
				end
			})
		end
	end

	return createElement("Frame", {
		AnchorPoint = props.anchorPoint or Vector2.new(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.2,
		Position = props.position or UDim2.new(1, -10, 0, 48),
		Size = UDim2.new(0, 320, 0, 0),
		Visible = visible
	}, children)
end

return GiftboxPanel