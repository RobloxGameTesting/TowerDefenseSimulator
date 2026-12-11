local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared

local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local Policy = require(ReplicatedStorage.Shared.UI.Policy)
local Purchasables = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Shop.Purchasables)
local Sift = require(ReplicatedStorage.Packages.Sift)
local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)

local Fusion = require(Shared.UI.Fusion)
local New = Fusion.New
local Children = Fusion.Children
local OnChange = Fusion.OnChange
local value = Fusion.Value

Components = script.Parent.Parent.Components
local FeaturedItems2 = require(Components.FeaturedItems)
FeaturedItems = FeaturedItems2
local Ad2 = require(Components.Ad)
Ad = Ad2
local AdSlideshow2 = require(Components.AdSlideshow)
AdSlideshow = AdSlideshow2
local PurchaseButton2 = require(Components.PurchaseButton)
PurchaseButton = PurchaseButton2

SharedComponents = Components.Parent.Parent.Components
local Transition2 = require(SharedComponents.Transition)
Transition = Transition2

Controllers = script.Parent.Parent.Parent.Controllers
local StoreController2 = require(Controllers.StoreController)
StoreController = StoreController2
local ViewController2 = require(Controllers.ViewController)
ViewController = ViewController2

local function GetSubscriptionPrice(subscriptionId: string) -- 1 equivalent call inferred from this helper
	local subscriptionPrice = value("...")

	task.spawn(function()
		local success, result = pcall(function()
			return MarketplaceService:GetSubscriptionProductInfoAsync(subscriptionId)
		end)

		if success then
			local priceInRobux = result.PriceInRobux
			local v

			if priceInRobux and priceInRobux > 0 then
				v = `{utf8.char(57346)} {Comma(priceInRobux)}`
			else
				v = result.DisplayPrice or "Unavailable"
			end

			if v ~= "Unavailable" then
				v ..= " / month"
			end

			subscriptionPrice:set(v)
		else
			warn("Failed to load subscription product info:", result)
			subscriptionPrice:set("Unavailable")
		end
	end)

	return subscriptionPrice
end

local function Layout(props)
	local useAutomatic = props.UseAutomatic
	local automaticSize

	if props.Horizontal then
		automaticSize = Enum.AutomaticSize.X
	elseif props.Vertical then
		automaticSize = Enum.AutomaticSize.Y
	else
		automaticSize = Enum.AutomaticSize.XY
	end

	local fillDirection

	if props.Horizontal then
		fillDirection = Enum.FillDirection.Horizontal
	else
		fillDirection = Enum.FillDirection.Vertical
	end

	local new = New("Frame")
	local v = {}
	v.BackgroundTransparency = 1
	v.Size = props.Size or UDim2.fromScale(0, 0)

	if useAutomatic then
		automaticSize = Enum.AutomaticSize.XY
	end

	v.AutomaticSize = automaticSize
	v.Position = props.Position
	v.AnchorPoint = props.AnchorPoint
	v.Visible = props.Visible

	v[Children] = {
		New("UIListLayout")({
			FillDirection = fillDirection,
			HorizontalAlignment = props.HorizontalAlignment,
			VerticalAlignment = props.VerticalAlignment,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, props.Padding)
		}),
		props[Children]
	}
	return new(v)
end

local function HorizontalLayout(props)
	return Layout({
		Horizontal = true,
		Size = props.Size,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		Padding = 20,
		UseAutomatic = props.UseAutomatic,
		[Children] = props[Children]
	})
end

return function(props)
	ViewController:init()

	local currentTab = props.CurrentTab or value("")

	if not props.Visible then
		value(true)
	end

	local featuredItems = StoreController:getFeaturedItems()
	local emitter = ViewController:getEmitter("Inventory")

	local where = Sift.Array.findWhere(Purchasables.Subscriptions, function(p): boolean
		return p.Name == "V.I.P+ Subscription"
	end)

	local subscription = Purchasables.Subscriptions[where]
	local text = GetSubscriptionPrice(subscription.SubscriptionId) -- inferred equivalent call

	local new = New("Frame")
	local v = {
		["BackgroundTransparency"] = nil,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.fromScale(0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		Visible = props.Delayed,
		LayoutOrder = props.LayoutOrder,
		[OnChange("AbsoluteSize")] = props.OnSize
	}

	local v2 = props[Children]

	local horizontalLayout = HorizontalLayout({
		UseAutomatic = true,
		[Children] = {
			AdSlideshow({}),
			FeaturedItems({
				IsSmall = props.IsMobile,
				Items = featuredItems,
				OpenItem = function(p)
					emitter:Emit("Select", p.Type .. "s", p.Value)
					ViewController:setView("Inventory")
				end
			})
		}
	})
	local size

	if props.IsMobile == true then
		size = UDim2.fromScale(1, 0) or nil
	end

	local v3 = Ad({
		IsLarge = props.IsMobile,
		AdType = "Ad3",
		Clicked = function()
			currentTab:set("Gamepasses")
		end
	})
	local v4

	if not props.IsMobile then
		v4 = Ad({
			Icon = "rbxassetid://11857757188",
			AdType = "Ad4",
			Clicked = function()
				currentTab:set("Credits")
			end
		}) or nil
	end

	v[Children] = {
		v2,
		Layout({
			Vertical = true,
			UseAutomatic = true,
			Padding = 20,
			[Children] = {
				horizontalLayout,
				HorizontalLayout({
					UseAutomatic = true,
					Size = size,
					[Children] = {
						v3,
						v4,
						PurchaseButton({
							Size = UDim2.fromOffset(340, 155),
							Type = "Subscription",
							Title = subscription.Name,
							Description = subscription.Description,
							DisplayImage = string.format("rbxassetid://%d", subscription.Image),
							DisplayImageSize = subscription.ImageSize,
							DisplayImagePosition = subscription.ImagePosition,
							DisplayImageAnchorPoint = subscription.ImageAnchorPoint,
							Visible = Policy("IsEligibleToPurchaseSubscription", false),
							Button = {
								Size = UDim2.fromOffset(240, 50),
								Text = text,
								Color = Color3.fromRGB(10, 220, 80),
								TextColor = Color3.new(1, 1, 1),
								TextStrokeTransparency = 1,
								[Children] = {}
							},
							Clicked = function()
								Sound("Click"):Play()
								StoreController:purchaseSubscription(subscription.SubscriptionId)
							end
						})
					}
				})
			}
		})
	}
	return new(v)
end