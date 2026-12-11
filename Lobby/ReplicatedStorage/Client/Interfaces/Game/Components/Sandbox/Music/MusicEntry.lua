local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Battlepass = ReplicatedStorage.Client.Interfaces.Lobby.Components.Battlepass

local BattlepassPreview = require(Battlepass.BattlepassPreview)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local usePropertyValue = require(ReplicatedStorage.Client.Interfaces.Hooks.usePropertyValue)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local createElement = React.createElement

local channel = NewNetwork.Channel("Sandbox")

local function map(p, p2, p3, p4, p5)
	return (p - p2) / (p3 - p2) * (p5 - p4) + p4
end

return function(p)
	local v = usePropertyValue(Workspace.Music, "Value") == p.id

	local v2 = useSound("Click")

	return createElement(BattlepassPreview, {
		innerSize = UDim2.fromScale(0.95, 0.95),
		color = v and Color3.fromRGB(219, 200, 113) or Color3.fromRGB(58, 58, 58),
		clicked = function()
			v2()
			channel:fireServer("SetMusic", p.id)
		end
	}, {
		icon = createElement("ImageLabel", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.8, 0.8),
			ScaleType = Enum.ScaleType.Fit,
			Image = "rbxassetid://94498634385542",
			ImageTransparency = 0,
			ZIndex = 2
		}),
		name = createElement("TextLabel", {
			Text = p.id,
			TextWrapped = true,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromScale(1, 1),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Bottom,
			TextSize = 24,
			ZIndex = 3
		}, {
			padding = createElement("UIPadding", {
				PaddingBottom = UDim.new(0, 5),
				PaddingLeft = UDim.new(0, 5),
				PaddingRight = UDim.new(0, 5)
			}),
			stroke = createElement("UIStroke", {
				Color = Color3.fromRGB(0, 0, 0),
				LineJoinMode = Enum.LineJoinMode.Bevel,
				Thickness = 2,
				Transparency = 0.5
			})
		})
	})
end