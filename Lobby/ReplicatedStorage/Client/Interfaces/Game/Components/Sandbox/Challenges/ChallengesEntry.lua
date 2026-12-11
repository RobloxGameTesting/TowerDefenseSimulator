local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Battlepass = ReplicatedStorage.Client.Interfaces.Lobby.Components.Battlepass

local BattlepassPreview = require(Battlepass.BattlepassPreview)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local createElement = React.createElement

local channel = NewNetwork.Channel("Sandbox")

return function(p)
	local v = useGameStateValue("SandboxedChallenge") == p.id

	local v2 = useSound("Click")

	return createElement(BattlepassPreview, {
		innerSize = UDim2.fromScale(1, 1),
		color = v and Color3.fromRGB(219, 200, 113) or Color3.fromRGB(58, 58, 58),
		clicked = function()
			v2()
			channel:fireServer("StartChallenge", p.id, p.id)
		end
	}, {
		icon = createElement("ImageLabel", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.8, 0.8),
			Image = "rbxassetid://6053790733",
			ImageTransparency = 0,
			ZIndex = 2
		}),
		name = createElement("TextLabel", {
			Text = p.name,
			TextWrapped = true,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromScale(1, 1),
			ZIndex = 3,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Bottom,
			TextSize = 18
		}, {
			padding = createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
				PaddingBottom = UDim.new(0, 10)
			}),
			stroke = createElement("UIStroke", { Color = Color3.new(), Thickness = 3 })
		})
	})
end