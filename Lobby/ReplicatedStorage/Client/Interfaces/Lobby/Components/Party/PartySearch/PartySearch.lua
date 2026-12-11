local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Party = ReplicatedStorage.Client.Interfaces.Lobby.Components.Party

local PartyContext = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Party.PartyContext)
local PartyResult = require(Party.PartySearch.PartyResult)
local React = require(ReplicatedStorage.Shared.UI.React)
local SearchBox = require(Party.SearchBox)
require(ReplicatedStorage.Client.Controllers.Lobby.PartyController.types)

local createElement = React.createElement
local useMemo = React.useMemo
local useState = React.useState

local function createParties(parties, state: string, isHost: boolean)
	return useMemo(function()
		local children = {}

		for _, item in parties do
			local displayName = (item.players and item.players[1]).DisplayName
			local partyParams = item.partyParams
			local partyLocked = partyParams and partyParams.partyLocked

			if isHost or partyLocked or #item.players >= partyParams.maxPlayers then
				continue
			end

			if not (state == "" or string.find(displayName:lower(), state:lower(), 1, true)) then
				continue
			end

			table.insert(children, (createElement(PartyResult, { party = item })))
		end

		return children
	end, { parties, state, isHost })
end

return function(p)
	local v = React.useContext(PartyContext)

	local parties = v.parties
	local state, setState = useState("")

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = Color3.fromRGB(12, 12, 12),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.new(0, 896, 1, 0),
		Visible = p.visible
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
		parties = createElement("Frame", {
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
				CanvasSize = UDim2.fromScale(0, 0),
				ZIndex = 2
			}, {
				uiListLayout = createElement("UIListLayout", {
					Padding = UDim.new(0, 8),
					SortOrder = Enum.SortOrder.LayoutOrder
				}),
				searchResults = React.createElement(React.Fragment, nil, createParties(parties, state, v.isHost))
			}),
			searchBox = createElement(SearchBox, {
				position = UDim2.fromOffset(0, -32),
				size = UDim2.fromOffset(240, 24),
				zIndex = 3,
				placeholderText = "Enter a party name",
				onTextChanged = function(p2: string)
					setState(p2)
				end
			})
		})
	})
end