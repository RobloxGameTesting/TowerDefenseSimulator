local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Party = ReplicatedStorage.Client.Interfaces.Lobby.Components.Party
local ListInvite = require(Party.Invites.ListInvite)

local PartyContext = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Party.PartyContext)
local React = require(ReplicatedStorage.Shared.UI.React)
local SearchBox = require(Party.SearchBox)

local createElement = React.createElement
local useState = React.useState
local useMemo = React.useMemo

local function createInvites(invites, state)
	return useMemo(function()
		local v = state
		local children = {}

		for _, item in invites do
			local name = item.Name

			if not (v == "" or string.match(name:lower(), v:lower())) then
				continue
			end

			local level = item:FindFirstChild("Level")
			local level2 = level and level.Value or 0

			table.insert(
				children,
				(createElement(ListInvite, {
					player = item,
					displayName = item.DisplayName,
					userId = item.UserId,
					level = level2
				}))
			)
		end

		return children
	end, { invites, state })
end

return function(p)
	local invites = React.useContext(PartyContext).invites

	local state, setState = useState("")

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = Color3.fromRGB(12, 12, 12),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.new(0, 896, 1, 0),
		Visible = p.currentWindow:map(function(p2): boolean
			return p2 == "Invites"
		end)
	}, {
		uiGradient = createElement("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.65, 0),
				NumberSequenceKeypoint.new(1, 1)
			})
		}),
		uiListLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, 16),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		invitesList = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(30, 30, 30),
			BackgroundTransparency = 0.2,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(640, 384)
		}, {
			list = createElement("ScrollingFrame", {
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				BottomImage = "rbxassetid://6275896591",
				ElasticBehavior = Enum.ElasticBehavior.Never,
				MidImage = "rbxassetid://6275893557",
				TopImage = "rbxassetid://6275890853",
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0, 0.5),
				Selectable = false,
				Size = UDim2.new(1, 20, 1, -16),
				ZIndex = 2,
				CanvasSize = UDim2.fromScale(0, 0)
			}, {
				uiListLayout = createElement("UIListLayout", {
					Padding = UDim.new(0, 8),
					SortOrder = Enum.SortOrder.LayoutOrder
				}),
				invites = React.createElement(React.Fragment, nil, createInvites(invites, state))
			}),
			inviteSearchBox = createElement(SearchBox, {
				position = UDim2.fromOffset(0, -32),
				size = UDim2.fromOffset(240, 24),
				zIndex = 3,
				placeholderText = "Enter a player name",
				onTextChanged = setState
			})
		})
	})
end