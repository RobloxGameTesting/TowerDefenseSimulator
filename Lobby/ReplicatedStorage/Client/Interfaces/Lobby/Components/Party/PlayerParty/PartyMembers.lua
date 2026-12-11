local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Party = ReplicatedStorage.Client.Interfaces.Lobby.Components.Party

local Member = require(Party.PlayerParty.Member)

local PartyContext = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Party.PartyContext)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local function createMembers(players)
	return React.useMemo(function()
		local children = {}

		for k, item in players do
			if k == 1 then
				continue
			end

			local level = item:FindFirstChild("Level")
			local level2 = level and level.Value or 0

			table.insert(
				children,
				(createElement(Member, {
					memberUserId = item.UserId,
					memberDisplayName = item.DisplayName,
					level = level2
				}))
			)
		end

		return children
	end, { players })
end

return function(_)
	local v = React.useContext(PartyContext)

	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, 160),
		Size = UDim2.new(0, 384, 1, -180)
	}, {
		uiListLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		partyMembers = React.createElement(React.Fragment, nil, createMembers(v.players))
	})
end