local CommerceService = game:GetService("CommerceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

require(ReplicatedStorage.Shared.Modules.CommerceProductInfo)
local NewsButton = require(script.Parent.NewsButton)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
local React = require(ReplicatedStorage.Shared.UI.React)
local ShopifyPurchase = require(ReplicatedStorage.Client.Interfaces.Lobby.Utility.ShopifyPurchase)

local createElement = React.createElement
local memo = React.memo
local useCallback = React.useCallback
local useEffect = React.useEffect
local useState = React.useState

local function MerchPurchaseButton(props)
	local state, setState = useState(nil)

	useEffect(function()
		local thread = task.spawn(function()
			for i = 1, 5 do
				local success, result = pcall(function()
					return CommerceService:GetCommerceProductInfoAsync(props.productId)
				end)

				if success then
					setState(result)
					break
				end

				warn(`Unable to fetch merch product {props.productId}:`, result)
				task.wait(i * 2)
			end
		end)

		return function()
			task.cancel(thread)
		end
	end, { props.productId })
	local v

	if state == nil then
		v = false
	else
		v = not (state.IsForSale and state.Item.IsPurchasable)
	end

	local text = v and "OFF SALE" or not state and "BUY NOW" or `BUY {state.Item.DisplayPrice}`

	local clicked = useCallback(function()
		if RunService:IsRunning() and not v and not ShopifyPurchase.prompt(props.productId, true) then
			Notification.Error("Unable to purchase this item right now.")
		end
	end, { props.productId, v })

	return createElement(NewsButton, {
		LayoutOrder = props.LayoutOrder,
		Size = props.Size,
		AnchorPoint = props.AnchorPoint,
		Position = props.Position,
		Text = text,
		Visible = props.Visible ~= false,
		Clicked = clicked
	})
end

return memo(MerchPurchaseButton)