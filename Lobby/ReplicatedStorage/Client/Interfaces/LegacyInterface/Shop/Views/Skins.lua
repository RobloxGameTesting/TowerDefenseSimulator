local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared

local Fusion = require(Shared.UI.Fusion)
local New = Fusion.New
local Children = Fusion.Children
local OnChange = Fusion.OnChange
local Computed = Fusion.Computed
local value = Fusion.Value

Components = script.Parent.Parent.Components
Controllers = script.Parent.Parent.Parent.Controllers
local Icons2 = require(script.Parent.Parent.Parent.Icons)
Icons = Icons2
local Comma2 = require(Shared.UI.Comma)
Comma = Comma2

local StoreController2 = require(Controllers.StoreController)
StoreController = StoreController2
local ViewController2 = require(Controllers.ViewController)
ViewController = ViewController2

local DailyCrates2 = require(Components.DailyCrates)
DailyCrates = DailyCrates2
local DailySkins2 = require(Components.DailySkins)
DailySkins = DailySkins2
local Title2 = require(Components.Title)
Title = Title2

SharedComponents = Components.Parent.Parent.Components

local function purchaseItem(p, p2, data, p3) -- 2 equivalent calls inferred from this helper
	local purchaseDaily, v = StoreController:purchaseDaily(p, p2, p3)

	if not purchaseDaily then
		local v2 = v or string.format("Unknown error occured while purchasing %q", data.DisplayName)
		ViewController:notifyError(v2)
	end
end

local function promptPurchase(p) -- 2 equivalent calls inferred from this helper
	return function(p2, data)
		if data.Currency ~= "Robux" then
			ViewController:prompt({
				Icon = Icons.Shop,
				Override = false,
				Subject = "Confirm Purchase?",
				Description = string.format(
					"Are you sure you want to purchase <b>%q</b> for <b>%s %s</b>?",
					data.DisplayName,
					Comma(data.Price),
					data.Currency
				),
				Buttons = {
					{
						Text = "Confirm",
						Color = Color3.fromRGB(10, 220, 80),
						Clicked = function()
							ViewController:closePrompt()
							purchaseItem(p, p2, data) -- inferred equivalent call
						end
					},
					{
						Text = "Cancel",
						Color = Color3.fromRGB(39, 39, 39),
						Clicked = function()
							ViewController:closePrompt()
						end
					}
				}
			})

			return
		end

		purchaseItem(p, p2, data, true) -- inferred equivalent call
	end
end

return function(props)
	local isMobile = props.IsMobile
	local visible = props.Visible or value(true)

	local rotation = StoreController:getRotation("Skins")
	local rotation2 = StoreController:getRotation("Crates")
	local nextRotation = StoreController:getNextRotation()
	local canPurchaseRandomItemsState = StoreController:getCanPurchaseRandomItemsState()
	local visible2 = Computed(function()
		return visible:get() and canPurchaseRandomItemsState:get()
	end)

	local expanded = Computed(function(): boolean
		return not canPurchaseRandomItemsState:get()
	end)

	local skins = Computed(function()
		local v = rotation:get()

		local result = {}

		for i = 1, math.min(canPurchaseRandomItemsState:get() and 3 or 5, #v) do
			result[i] = v[i]
		end

		return result
	end)

	local new = New("Frame")
	local v = {
		["BackgroundTransparency"] = nil,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.new(0, 0, 0, 40),
		Size = isMobile and UDim2.new(1, 0, 0, 0) or UDim2.new(1, 0, 1, -80),
		AutomaticSize = isMobile and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
		LayoutOrder = props.LayoutOrder,
		Visible = props.Delayed,
		[OnChange("AbsoluteSize")] = props.OnSize
	}

	local v2 = props[Children]

	local v3 = isMobile and New("UIListLayout")({
		Name = "UIListLayout",
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		Padding = UDim.new(0, 20)
	}) or nil

	local v4 = isMobile and New("UIPadding")({ PaddingBottom = UDim.new(0, 40) }) or nil

	local dailySkins = DailySkins
	local v5 = dailySkins({
		IsMobile = isMobile,
		Visible = visible,
		Expanded = expanded,
		Skins = skins,
		LayoutOrder = 1,
		OnPurchase = promptPurchase("Skin") -- inferred equivalent call
	})

	local new2 = New("Frame")
	local v6 = {
		["Size"] = isMobile and UDim2.fromOffset(750, 280) or UDim2.fromOffset(0, 0),
		Position = isMobile and UDim2.fromScale(0, 0) or UDim2.fromScale(1, 0),
		AutomaticSize = isMobile and Enum.AutomaticSize.None or Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		Visible = visible2
	}

	local dailyCrates = DailyCrates
	v6[Children] = { dailyCrates({
			Visible = visible2,
			IsMobile = isMobile,
			Position = UDim2.new(1, 0, 0, 50),
			Crates = rotation2,
			OnPurchase = promptPurchase("Crate"), -- inferred equivalent call
			[Children] = { Title({
					Icon = "rbxassetid://8471992395",
					Text = Computed(function()
						return "Restock in " .. nextRotation:get()
					end),
					Position = UDim2.fromOffset(0, -50),
					AnchorPoint = Vector2.new(0, 0),
					Size = UDim2.fromOffset(275, 40)
				}) }
		}) }
	v[Children] = { v2, v3, v4, v5, new2(v6) }
	return new(v)
end