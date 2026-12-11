local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Battlepass = ReplicatedStorage.Client.Interfaces.Lobby.Components.Battlepass

local BattlepassPreview = require(Battlepass.BattlepassPreview)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local Tooltip = require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local createElement = React.createElement

local channel = NewNetwork.Channel("Sandbox")

return function(props)
	local v = useGameStateValue("SandboxedDifficulty")
	local v2 = useGameStateValue("SandboxedGamemode")
	local v3

	if v == props.id then
		v3 = v2 == props.gamemode
	else
		v3 = false
	end

	local v4 = useSound("Click")

	local v5 = {
		innerSize = UDim2.fromScale(0.9, 0.9),
		color = v3 and Color3.fromRGB(219, 200, 113) or Color3.fromRGB(58, 58, 58),
		clicked = function()
			if props.locked then
				return
			end

			v4()
			channel:fireServer("StartGamemode", props.gamemode, props.id)
		end
	}
	local tooltip

	if props.locked then
		tooltip = createElement(Tooltip, {
			Name = props.name,
			Subject = "Gamemode",
			Header = props.name,
			Disabled = not props.enabled,
			Content = {
				{ Icon = "rbxassetid://91688211474848", Text = "Beat this gamemode to unlock!" }
			}
		})
	end

	return createElement(BattlepassPreview, v5, {
		Tooltip = tooltip,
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
			Text = props.name,
			TextWrapped = true,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromScale(1, 1),
			ZIndex = 2,
			TextSize = 18,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Bottom
		}, {
			padding = createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
				PaddingBottom = UDim.new(0, 10)
			}),
			stroke = createElement("UIStroke", { Color = Color3.new(), Thickness = 3 })
		}),
		Locked = createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			ZIndex = 999,
			BackgroundTransparency = 0.4,
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Visible = props.locked
		}, {
			uICorner = createElement("UICorner"),
			image = createElement("ImageLabel", {
				Image = "rbxassetid://1197061307",
				ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.fromScale(0.55, 0.55),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				BackgroundTransparency = 1,
				ZIndex = 999
			})
		})
	})
end