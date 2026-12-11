local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Battlepass = ReplicatedStorage.Client.Interfaces.Lobby.Components.Battlepass

local BattlepassPreview = require(Battlepass.BattlepassPreview)
local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local Tooltip = require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)
local UsernameFromId = require(ReplicatedStorage.Shared.Modules.UsernameFromId)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)
local useSurvivalMapData = require(ReplicatedStorage.Client.Interfaces.Hooks.useSurvivalMapData)
local createElement = React.createElement

local channel = NewNetwork.Channel("Sandbox")

local function map(p, p2, p3, p4, p5)
	return (p - p2) / (p3 - p2) * (p5 - p4) + p4
end

return function(props)
	local v, imageLoading = useSurvivalMapData(props.name)

	local v2 = useGameStateValue("MapName") == props.name

	local v3 = useSound("Click")

	local v4 = React.useMemo(function()
		local result = {}

		if v.Creator == nil then
			return result
		end

		for _, v4 in v.Creator do
			table.insert(result, UsernameFromId(v4))
		end

		return result
	end, { v })

	local v5 = {
		innerSize = UDim2.fromScale(0.95, 0.95),
		color = v2 and Color3.fromRGB(219, 200, 113) or Color3.fromRGB(58, 58, 58),
		clicked = function()
			if props.locked then
				return
			end

			v3()
			channel:fireServer("SwitchMap", props.name)
		end
	}

	local v6 = {
		Name = props.name,
		Subject = "Map",
		Header = props.name,
		Disabled = not props.enabled,
		Content = 0
	}
	local content

	if props.locked then
		content = props.communityMap and {
			{
				Icon = "rbxassetid://91688211474848",
				Text = "You need the Admin mode gamepass to unlock this map!"
			}
		} or {
			{
				Icon = "rbxassetid://91688211474848",
				Text = "Beat this map on any gamemode to unlock!"
			}
		}
	else
		content = {
			{
				Text = imageLoading and "Loading..." or `{#v4 > 1 and "Creators" or "Creator"}: {table.concat(v4, ", ")}`
			}
		}
	end

	v6.Content = content
	return createElement(BattlepassPreview, v5, {
		Tooltip = createElement(Tooltip, v6),
		icon = createElement(ImageLabel, {
			Image = `rbxassetid://{v.ImageID}`,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.96, 0.96),
			ZIndex = 2,
			imageLoading = imageLoading
		}, { uICorner = createElement("UICorner") }),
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