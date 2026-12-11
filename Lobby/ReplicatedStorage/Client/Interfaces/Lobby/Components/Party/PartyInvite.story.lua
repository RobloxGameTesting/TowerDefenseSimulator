local ReplicatedStorage = game:GetService("ReplicatedStorage")

local InviteContainer = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Party.Invites.InviteContainer)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

return function(p)
	local element = createElement(function()
		return createElement(InviteContainer, {
			invites = {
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
				}
			}
		})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end