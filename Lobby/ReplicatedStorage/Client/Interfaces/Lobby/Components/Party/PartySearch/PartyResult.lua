local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Party = ReplicatedStorage.Client.Interfaces.Lobby.Components.Party

local JoinButton = require(Party.PartySearch.JoinButton)

local PartyContext = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Party.PartyContext)
local PartyLevelCap = require(Party.PartySearch.PartyLevelCap)
local PlayerIcon = require(Party.PartySearch.PlayerIcon)
local React = require(ReplicatedStorage.Shared.UI.React)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local createElement = React.createElement
local useContext = React.useContext

local function createPlayers(players)
	return React.useMemo(function()
		local children = {}

		for _, item in players do
			local level = item:FindFirstChild("Level")
			local level2 = level and level.Value or "???"

			table.insert(children, (createElement(PlayerIcon, {
				userId = item.UserId,
				level = level2
			})))
		end

		return children
	end, { players })
end

return function(p)
	local player = p.party.players[1]
	local v = useContext(PartyContext)

	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(7, 7, 7),
		BackgroundTransparency = 0.5,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = UDim2.new(1, -20, 0, 128)
	}, {
		join = createElement(JoinButton, {
			party = p.party,
			host = player,
			onClick = function()
				v.joinParty(player)
			end
		}),
		partyMembers = createElement("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.85,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.new(0, 32, 0.5, 16),
			Size = UDim2.fromOffset(352, 80)
		}, {
			players = React.createElement(React.Fragment, nil, createPlayers(p.party.players)),
			uiGradient = createElement("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.2, 0.25),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(0.8, 0.25),
					NumberSequenceKeypoint.new(1, 1)
				})
			}),
			uiListLayout = createElement("UIListLayout", {
				Padding = UDim.new(0, 16),
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center
			})
		}),
		partyHeader = createElement(TextLabel, {
			FontWeight = "Heavy",
			Text = `{player.DisplayName}'s Party ({#p.party.players}/{p.party.partyParams.maxPlayers})`,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			Size = UDim2.new(1, 0, 0, 32),
			AnchorPoint = Vector2.zero,
			StrokeThickness = 2,
			BackgroundColor3 = Color3.fromRGB(255, 170, 0),
			Position = UDim2.fromScale(0, 0),
			BackgroundTransparency = 0
		}, {
			levelCap = createElement(PartyLevelCap, { party = p.party }),
			uiPadding = createElement("UIPadding", {
				PaddingBottom = UDim.new(0, 4),
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 8),
				PaddingTop = UDim.new(0, 4)
			})
		}),
		uiGradient = createElement("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.65, 0),
				NumberSequenceKeypoint.new(1, 1)
			})
		})
	})
end