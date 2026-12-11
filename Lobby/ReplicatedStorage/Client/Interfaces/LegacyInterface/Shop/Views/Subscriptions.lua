game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local v = game:GetService("Players")
v = v.LocalPlayer

local Fusion = require(Shared.UI.Fusion)
require(Shared.UI.ProductInfo)
local New = Fusion.New
local value = Fusion.Value
local Children = Fusion.Children
local Cleanup = Fusion.Cleanup
local ForValues = Fusion.ForValues
local Computed = Fusion.Computed
local OnChange = Fusion.OnChange

local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)

local parent = script.Parent.Parent.Parent
Components = script.Parent.Parent.Components
SharedComponents = script.Parent.Parent.Parent.Components
local StoreController2 = require(parent.Controllers.StoreController)
StoreController = StoreController2

local Button2 = require(SharedComponents.Button)
Button = Button2
local PurchaseButton2 = require(Components.PurchaseButton)
PurchaseButton = PurchaseButton2
local Title2 = require(Components.Title)
Title = Title2
local Transition2 = require(SharedComponents.Transition)
Transition = Transition2

local Purchasables2 = require(script.Parent.Parent.Purchasables)
Purchasables = Purchasables2
local Icons2 = require(parent.Icons)
Icons = Icons2
local Comma2 = require(Shared.UI.Comma)
Comma = Comma2

local function Subscriptions(subscriptions, p)
	return ForValues(subscriptions, function(data)
		local price = data.Price

		local new = New("Frame")
		local v2 = { ["Size"] = nil, Size = p.PassSize, BackgroundTransparency = 1 }

		local purchaseButton = PurchaseButton
		local v3 = {
			Size = UDim2.new(1, 0, 1, -25),
			Type = p.Type,
			Title = data.Name,
			Description = data.Description,
			DisplayImage = 0,
			DisplayImageSize = 0,
			DisplayImagePosition = 0,
			DisplayImageAnchorPoint = 0,
			Button = 0,
			Clicked = 0
		}
		local displayImage

		if data.Image then
			displayImage = string.format("rbxassetid://%d", data.Image) or nil
		end

		v3.DisplayImage = displayImage

		v3.DisplayImageSize = data.ImageSize
		v3.DisplayImagePosition = data.ImagePosition
		v3.DisplayImageAnchorPoint = data.ImageAnchorPoint

		v3.Button = {
			Size = UDim2.fromOffset(240, 50),
			Text = `${price}`,
			Color = Color3.fromRGB(10, 220, 80),
			TextColor = Color3.new(1, 1, 1),
			TextStrokeTransparency = 1,
			[Children] = {}
		}

		function v3.Clicked()
			Sound("Click"):Play()
			StoreController:purchaseSubscription(data.SubscriptionId)
		end

		v2[Children] = { purchaseButton(v3) }
		return new(v2)
	end, function(instance)
		instance:Destroy()
	end)
end

return function(props)
	local isMobile = props.IsMobile
	local scale = props.Scale or value(1)

	local v2 = Computed(function()
		if not isMobile then
			return UDim2.fromOffset(260, 173)
		end

		local v2 = scale:get()
		return UDim2.fromOffset(320 * v2, 173 * v2)
	end)

	local new = New("ScrollingFrame")
	local v3 = {
		BackgroundTransparency = 1,
		["AnchorPoint"] = Vector2.new(0, 0),
		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(1, 0, 1, 0),
		Visible = props.Delayed,
		LayoutOrder = props.LayoutOrder,
		CanvasSize = UDim2.fromScale(1, 1),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
		BottomImage = "rbxassetid://6275896591",
		MidImage = "rbxassetid://6275893557",
		TopImage = "rbxassetid://6275890853"
	}

	local v4 = props[Children]
	local v5

	if isMobile then
		v5 = New("UIPadding")({ PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 30) })
	end

	v3[Children] = {
		v4,
		v5,
		New("UIGridLayout")({
			CellPadding = UDim2.fromOffset(20, 15),
			CellSize = v2,
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		Subscriptions(Purchasables.Subscriptions, {
			Visible = props.Visible,
			PassSize = v2,
			Type = "SUBSCRIPTION",
			Title = "Subscriptions",
			TitleIcon = Icons.ShopGamepasses,
			IsMobile = isMobile
		})
	}
	v3[Cleanup] = {}
	return new(v3)
end