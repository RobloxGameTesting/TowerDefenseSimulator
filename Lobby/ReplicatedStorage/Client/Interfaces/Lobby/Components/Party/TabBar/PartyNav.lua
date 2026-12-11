local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Navbar = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Navbar)

local PartyContext = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Party.PartyContext)
local React = require(ReplicatedStorage.Shared.UI.React)
local TabButton = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Quests.TabButton)

local createElement = React.createElement

return function(p)
	local v = React.useContext(PartyContext)
	local host = v.host

	return createElement(Navbar, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromScale(0, 0.1),
		Scale = p.scale,
		OnExitActivated = function()
			v.setView("Hotbar")
		end
	}, {
		invites = createElement(TabButton, {
			Icon = "rbxassetid://1595670871",
			LayoutOrder = 1,
			Title = "Invites",
			Size = UDim2.fromScale(3.1245, 0.75),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			OnActivated = function()
				p.updateWindow("Invites")
			end
		}),
		party = createElement(TabButton, {
			Icon = "rbxassetid://6319112949",
			LayoutOrder = 0,
			Title = "Party",
			Size = UDim2.fromScale(3.1245, 0.75),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			OnActivated = function()
				local v2 = host == nil and "PartySearch" or "CurrentParty"
				p.updateWindow(v2)
			end
		})
	})
end