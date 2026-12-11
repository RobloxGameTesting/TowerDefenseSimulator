local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local NewsButton = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.NewsButton)
local React = require(ReplicatedStorage.Shared.UI.React)

local useProductInfo = require(Hooks.useProductInfo)

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect

local function GamepassButton(props)
	local visible = props.Visible ~= false

	local v, v2 = useProductInfo(Enum.InfoType.GamePass, props.gamepassId)

	local text, v3 = useBinding("Off Sale")

	useEffect(function()
		if v then
			return
		end

		if v2 and v2.PriceInRobux then
			v3(`{utf8.char(57346)} {v2.PriceInRobux}`)
		end
	end, { v })

	return createElement(NewsButton, {
		LayoutOrder = props.LayoutOrder,
		Size = props.Size,
		AnchorPoint = props.AnchorPoint,
		Position = props.Position,
		Text = text,
		Visible = visible,
		Clicked = function()
			if not RunService:IsRunning() then
				return
			end

			MarketplaceService:PromptGamePassPurchase(Players.LocalPlayer, props.gamepassId)
		end
	})
end

return React.memo(GamepassButton)