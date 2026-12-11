local CommerceService = game:GetService("CommerceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
local React = require(ReplicatedStorage.Shared.UI.React)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)
local spr = require(ReplicatedStorage.Shared.Modules.spr)
local useTagged = require(ReplicatedStorage.Client.Interfaces.Hooks.useTagged)

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks
local Components = ReplicatedStorage.Client.Interfaces.Lobby.Components

local useMerchStore = require(Hooks.useMerchStore)
local useViewEnabled = require(Hooks.useViewEnabled)

local MerchShop = require(Components.MerchShop)

local useMemo = React.useMemo
local useEffect = React.useEffect
local useState = React.useState
local createElement = React.createElement

return function(_)
	local v, v2 = useMerchStore()
	local visible, v3 = useViewEnabled("MerchStore")
	local v4 = useTagged("MerchShopDisplay")
	local state, setState = useState(0)

	useEffect(function()
		local v5 = {}

		for _, v6 in v4 do
			local button = v6:FindFirstChild("Button", true)
			local content

			if button then
				content = button:FindFirstChild("content")
			end

			local scale

			if content then
				scale = content:FindFirstChild("scale")
			end

			if button and content and scale then
				local v7 = scale
				local mouseButton1DownConnection = content.MouseButton1Down:Connect(function()
					spr.target(v7, 0.6, 4, { Scale = 0.7 })
				end)
				local v8 = scale
				local mouseButton1UpConnection = content.MouseButton1Up:Connect(function()
					v3("MerchStore")
					spr.target(v8, 0.6, 4, { Scale = 0.75 })
				end)
				local v9 = scale
				local mouseEnterConnection = button.MouseEnter:Connect(function()
					spr.target(v9, 0.6, 4, { Scale = 0.75 })
				end)
				local v10 = scale
				local mouseLeaveConnection = button.MouseLeave:Connect(function()
					spr.target(v10, 0.6, 4, { Scale = 0.7 })
				end)

				table.insert(v5, mouseButton1DownConnection)
				table.insert(v5, mouseButton1UpConnection)
				table.insert(v5, mouseEnterConnection)
				table.insert(v5, mouseLeaveConnection)
			else
				local descendantAddedConnection = nil
				descendantAddedConnection = v6.DescendantAdded:Connect(function()
					descendantAddedConnection:Disconnect()
					setState(function(p)
						return p + 1
					end)
				end)
				table.insert(v5, descendantAddedConnection)
			end
		end

		return function()
			for _, connection in v5 do
				connection:Disconnect()
			end
		end
	end, { v4, state })

	local items = useMemo(function()
		if not v then
			return {}
		end

		local result = {}

		for _, product in v2.products do
			local items = {}

			for k, item in product.items do
				local v5 = { icon = item.icon, text = item.text, banner = item.banner }

				if k == 1 then
					v5.iconSize = UDim2.fromScale(1.5, 1.5)
					v5.iconScaleType = Enum.ScaleType.Crop
				end

				table.insert(items, v5)
			end

			table.insert(result, {
				banner = product.featured and "LIMITED" or nil,
				items = items,
				clicked = function()
					v3("Hotbar")
					CommerceService:PromptCommerceProductPurchase(Players.LocalPlayer, product.id)
				end
			})
		end

		return result
	end, { v, v2 })

	useEffect(function()
		if visible and not v then
			ViewController:notifyError("You do not meet the eligibility requirements to access the Merch Store.")

			v3("Hotbar")
		elseif visible then
			v2.fetch()
		end
	end, { visible, v })

	if v then
		return createElement(MerchShop, {
			visible = visible,
			loading = v2.loading,
			items = items,
			onClose = function()
				v3("Hotbar")
			end
		})
	end

	return nil
end