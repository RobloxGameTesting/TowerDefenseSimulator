local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local parentModule = require(script.Parent)

local PartyContext = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Party.PartyContext)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

return function(p)
	local element = createElement(function()
		local players = {
			Players.LocalPlayer,
			{
				DisplayName = "Roblox",
				Name = "Roblox",
				UserId = 1,
				WaitForChild = function()
					local intValue = Instance.new("IntValue")
					intValue.Value = 1
					return intValue
				end,
				FindFirstChild = function()
					local intValue = Instance.new("IntValue")
					intValue.Value = 1
					return intValue
				end
			},
			{
				DisplayName = "John Doe",
				Name = "JohnDoe",
				UserId = 2,
				WaitForChild = function()
					local intValue = Instance.new("IntValue")
					intValue.Value = 1337
					return intValue
				end,
				FindFirstChild = function()
					local intValue = Instance.new("IntValue")
					intValue.Value = 1337
					return intValue
				end
			}
		}

		local v = React.useContext(PartyContext)
		local clone = table.clone(players)
		table.insert(clone, 1, Players.LocalPlayer)
		v.host = Players.LocalPlayer
		v.isHost = true
		v.invites = table.clone({
			{
				DisplayName = "Roblox",
				Name = "Roblox",
				UserId = 1,
				WaitForChild = function()
					local intValue = Instance.new("IntValue")
					intValue.Value = 1
					return intValue
				end,
				FindFirstChild = function()
					local intValue = Instance.new("IntValue")
					intValue.Value = 1
					return intValue
				end
			},
			{
				DisplayName = "John Doe",
				Name = "JohnDoe",
				UserId = 2,
				WaitForChild = function()
					local intValue = Instance.new("IntValue")
					intValue.Value = 1337
					return intValue
				end,
				FindFirstChild = function()
					local intValue = Instance.new("IntValue")
					intValue.Value = 1337
					return intValue
				end
			},
			{
				DisplayName = "Roblox",
				Name = "Roblox",
				UserId = 1,
				WaitForChild = function()
					local intValue = Instance.new("IntValue")
					intValue.Value = 1
					return intValue
				end,
				FindFirstChild = function()
					local intValue = Instance.new("IntValue")
					intValue.Value = 1
					return intValue
				end
			},
			{
				DisplayName = "John Doe",
				Name = "JohnDoe",
				UserId = 2,
				WaitForChild = function()
					local intValue = Instance.new("IntValue")
					intValue.Value = 1337
					return intValue
				end,
				FindFirstChild = function()
					local intValue = Instance.new("IntValue")
					intValue.Value = 1337
					return intValue
				end
			},
			{
				DisplayName = "Roblox",
				Name = "Roblox",
				UserId = 1,
				WaitForChild = function()
					local intValue = Instance.new("IntValue")
					intValue.Value = 1
					return intValue
				end,
				FindFirstChild = function()
					local intValue = Instance.new("IntValue")
					intValue.Value = 1
					return intValue
				end
			},
			{
				DisplayName = "John Doe",
				Name = "JohnDoe",
				UserId = 2,
				WaitForChild = function()
					local intValue = Instance.new("IntValue")
					intValue.Value = 1337
					return intValue
				end,
				FindFirstChild = function()
					local intValue = Instance.new("IntValue")
					intValue.Value = 1337
					return intValue
				end
			},
			{
				DisplayName = "Roblox",
				Name = "Roblox",
				UserId = 1,
				WaitForChild = function()
					local intValue = Instance.new("IntValue")
					intValue.Value = 1
					return intValue
				end,
				FindFirstChild = function()
					local intValue = Instance.new("IntValue")
					intValue.Value = 1
					return intValue
				end
			},
			{
				DisplayName = "John Doe",
				Name = "JohnDoe",
				UserId = 2,
				WaitForChild = function()
					local intValue = Instance.new("IntValue")
					intValue.Value = 1337
					return intValue
				end,
				FindFirstChild = function()
					local intValue = Instance.new("IntValue")
					intValue.Value = 1337
					return intValue
				end
			},
			{
				DisplayName = "Roblox",
				Name = "Roblox",
				UserId = 1,
				WaitForChild = function()
					local intValue = Instance.new("IntValue")
					intValue.Value = 1
					return intValue
				end,
				FindFirstChild = function()
					local intValue = Instance.new("IntValue")
					intValue.Value = 1
					return intValue
				end
			},
			{
				DisplayName = "John Doe",
				Name = "JohnDoe",
				UserId = 2,
				WaitForChild = function()
					local intValue = Instance.new("IntValue")
					intValue.Value = 1337
					return intValue
				end,
				FindFirstChild = function()
					local intValue = Instance.new("IntValue")
					intValue.Value = 1337
					return intValue
				end
			},
			{
				DisplayName = "Roblox",
				Name = "Roblox",
				UserId = 1,
				WaitForChild = function()
					local intValue = Instance.new("IntValue")
					intValue.Value = 1
					return intValue
				end,
				FindFirstChild = function()
					local intValue = Instance.new("IntValue")
					intValue.Value = 1
					return intValue
				end
			},
			{
				DisplayName = "John Doe",
				Name = "JohnDoe",
				UserId = 2,
				WaitForChild = function()
					local intValue = Instance.new("IntValue")
					intValue.Value = 1337
					return intValue
				end,
				FindFirstChild = function()
					local intValue = Instance.new("IntValue")
					intValue.Value = 1337
					return intValue
				end
			}
		})
		v.players = clone

		local clone2 = table.clone(players)

		local clone3 = table.clone(players)
		table.remove(clone3, 1)

		local clone4 = table.clone(players)
		table.insert(clone4, {
			DisplayName = "Jane Doe",
			Name = "JaneDoe",
			UserId = 3,
			WaitForChild = function()
				local intValue = Instance.new("IntValue")
				intValue.Value = 1234
				return intValue
			end,
			FindFirstChild = function()
				local intValue = Instance.new("IntValue")
				intValue.Value = 1234
				return intValue
			end
		})

		table.insert(clone4, {
			DisplayName = "Jane Doe",
			Name = "JaneDoe2",
			UserId = 3,
			WaitForChild = function()
				local intValue = Instance.new("IntValue")
				intValue.Value = 777
				return intValue
			end,
			FindFirstChild = function()
				local intValue = Instance.new("IntValue")
				intValue.Value = 777
				return intValue
			end
		})

		v.parties = {
			{
				invited = {},
				players = clone2,
				partyParams = {
					partyLocked = false,
					maximumLevel = 500,
					maxPlayers = 4,
					membersCanInvite = false,
					minimumLevel = 0
				}
			},
			{
				invited = {},
				players = clone4,
				partyParams = {
					partyLocked = false,
					maximumLevel = 500,
					maxPlayers = 4,
					membersCanInvite = false,
					minimumLevel = 0
				}
			},
			{
				invited = {},
				players = table.clone(clone2),
				partyParams = {
					partyLocked = false,
					maximumLevel = 500,
					maxPlayers = 4,
					membersCanInvite = false,
					minimumLevel = 0
				}
			},
			{
				invited = {},
				players = table.clone(clone2),
				partyParams = {
					partyLocked = false,
					maximumLevel = 500,
					maxPlayers = 4,
					membersCanInvite = false,
					minimumLevel = 0
				}
			},
			{
				invited = {},
				players = clone3,
				partyParams = {
					partyLocked = false,
					maximumLevel = 500,
					maxPlayers = 4,
					membersCanInvite = false,
					minimumLevel = 0
				}
			}
		}

		v.currentWindow = "PartySearch"

		if v.host then
			v.currentWindow = "CurrentParty"
		end

		table.insert(players, {
			DisplayName = "Jane Doe",
			Name = "JaneDoe",
			UserId = 3,
			WaitForChild = function()
				local intValue = Instance.new("IntValue")
				intValue.Value = 1234
				return intValue
			end,
			FindFirstChild = function()
				local intValue = Instance.new("IntValue")
				intValue.Value = 1234
				return intValue
			end
		})

		v.friends = Players.LocalPlayer:GetFriendsOnline()

		return createElement(parentModule, { visible = true, scale = 1, players = players })
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end