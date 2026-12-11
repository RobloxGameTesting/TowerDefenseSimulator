local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Party = ReplicatedStorage.Client.Interfaces.Lobby.Components.Party

local Invite = require(Party.Invites.Invite)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement
local useMemo = React.useMemo
local useEffect = React.useEffect
local useBinding = React.useBinding

local function createInvites(invites)
	return useMemo(function()
		local children = {}

		for k, item in invites do
			if k > 3 then
				break
			end

			table.insert(
				children,
				(createElement(Invite, {
					player = item,
					userId = item.UserId,
					displayName = item.DisplayName
				}))
			)
		end

		return children
	end, { invites })
end

return function(props)
	local v, v2 = useBinding(0)
	local v3, v4 = useBinding(0)
	local verticalAlignment, v5 = useBinding(Enum.VerticalAlignment.Center)

	useEffect(function()
		if props.isMobile then
			v2(60)
			v5(Enum.VerticalAlignment.Top)
		else
			v2(0)
			v5(Enum.VerticalAlignment.Bottom)
			v4(0.75)
		end
	end, { props.isMobile })

	return createElement("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = React.joinBindings({ v, v3 }):map(function(list)
			return UDim2.new(1, 0, list[2], list[1])
		end),
		Size = UDim2.fromOffset(370, 120),
		ZIndex = 2
	}, {
		uiScale = createElement("UIScale", { Scale = props.scale }),
		uiListLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, 8),
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = verticalAlignment
		}),
		invites = React.createElement(React.Fragment, nil, createInvites(props.invites))
	})
end