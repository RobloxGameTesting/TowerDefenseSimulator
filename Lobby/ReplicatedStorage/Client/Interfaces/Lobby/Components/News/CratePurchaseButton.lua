local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Network = require(ReplicatedStorage.Shared.Modules.Network)
local NewsButton = require(script.Parent.NewsButton)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
local React = require(ReplicatedStorage.Shared.UI.React)
local useProductInfo = require(ReplicatedStorage.Client.Interfaces.Hooks.useProductInfo)

local createElement = React.createElement
local memo = React.memo

local channel = Network.Channel("Shop")
local v = utf8.char(57346)

local function CratePurchaseButton(props)
	local _, v2 = useProductInfo(Enum.InfoType.Product, props.productId)
	local v3 = not (v2 and v2.PriceInRobux) and "BUY CRATE" or `{v} {v2.PriceInRobux}`

	return createElement(NewsButton, {
		LayoutOrder = props.LayoutOrder,
		Size = props.Size,
		AnchorPoint = props.AnchorPoint,
		Position = props.Position,
		Text = v2 and v2.IsForSale == false and "OFF SALE" or v3,
		Visible = props.Visible ~= false,
		Clicked = function()
			if not RunService:IsRunning() or v2 and v2.IsForSale == false then
				return
			end

			local v4, v5 = channel:InvokeServer("PromptCratePurchase", props.crateName)

			if not v4 then
				Notification.Error(type(v5) ~= "string" and "Unable to purchase this crate right now." or v5)
			end
		end
	})
end

return memo(CratePurchaseButton)