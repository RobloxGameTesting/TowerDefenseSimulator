local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Party = ReplicatedStorage.Client.Interfaces.Lobby.Components.Party

local PartyContext = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Party.PartyContext)
local React = require(ReplicatedStorage.Shared.UI.React)
local SearchBox = require(Party.SearchBox)
local ServerPlayers = require(Party.PlayerSearch.ServerPlayers)

local createElement = React.createElement
local useState = React.useState
local useContext = React.useContext

return function(p)
	local state, setState = useState(useContext(PartyContext).playerSearchText)

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = Color3.fromRGB(12, 12, 12),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.47, 0),
		Size = UDim2.new(0, 896, 1, 0),
		Visible = p.settingsVisible:map(function(p2): boolean
			return not p2
		end)
	}, {
		searchBox = createElement(SearchBox, {
			PlaceholderText = "Enter a player name",
			onTextChanged = function(p2: string)
				setState(p2)
			end
		}),
		serverPlayers = createElement(ServerPlayers, { searchText = state, players = p.players })
	})
end