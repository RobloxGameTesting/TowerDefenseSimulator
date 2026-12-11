local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared

local Fusion = require(Shared.UI.Fusion)
local New = Fusion.New
local Children = Fusion.Children
local OnChange = Fusion.OnChange
local Computed = Fusion.Computed
local Observer = Fusion.Observer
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
local ItemController2 = require(Controllers.ItemController)
ItemController = ItemController2

local DailyTags2 = require(Components.DailyTags)
DailyTags = DailyTags2
local Title2 = require(Components.Title)
Title = Title2

SharedComponents = Components.Parent.Parent.Components

local function purchaseItem(p, name, price) -- 2 equivalent calls inferred from this helper
	local purchaseDaily, v = StoreController:purchaseDaily(p, name, price)

	if not purchaseDaily then
		local v2 = v or string.format("Unknown error occured while purchasing %q", p)
		ViewController:notifyError(v2)
	end
end

local function promptPurchase(p) -- 2 equivalent calls inferred from this helper
	return function(p2)
		local price = ItemController:getPrice(p2)
		local purchaseType = ItemController:getPurchaseType(p2)

		if purchaseType ~= "Robux" then
			ViewController:prompt({
				Icon = Icons.Shop,
				Override = false,
				Subject = "Confirm Purchase?",
				Description = string.format(
					"Are you sure you want to purchase <b>%q</b> for <b>%s %s</b>?",
					p2.name,
					Comma(price),
					purchaseType
				),
				Buttons = {
					{
						Text = "Confirm",
						Color = Color3.fromRGB(10, 220, 80),
						Clicked = function()
							ViewController:closePrompt()
							purchaseItem(p, p2.name) -- inferred equivalent call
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

		purchaseItem(p, p2.name, price) -- inferred equivalent call
	end
end

return function(props)
	local isMobile = props.IsMobile
	local visible = props.Visible or value(true)

	local rotation = StoreController:getRotation("Tags")
	local nextRotation = StoreController:getNextRotation()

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

	local v3 = New("UIListLayout")({
		Name = "UIListLayout",
		FillDirection = isMobile and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal,
		HorizontalAlignment = isMobile and Enum.HorizontalAlignment.Center or Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, isMobile and 80 or 20)
	})

	local dailyTags = DailyTags
	local v4 = {
		Title = "Daily Nametags",
		TitleIcon = 9674090511,
		TitleAnchorPoint = not isMobile and Vector2.new(0, 0),
		TitlePosition = not isMobile and UDim2.new(0, 0, 0, 0),
		Size = 0,
		Visible = 0,
		IsMobile = 0,
		OnPurchase = 0,
		Tags = 0
	}
	local size

	if isMobile then
		size = UDim2.fromOffset(450, 390)
	end

	v4.Size = size

	v4.Visible = visible
	v4.IsMobile = isMobile
	v4.OnPurchase = promptPurchase("Tag") -- inferred equivalent call
	v4.Tags = Computed(function()
		local v5 = rotation:get() or {}
		return { v5[1], v5[2] }
	end)
	local v5 = dailyTags(v4)

	local new2 = New("Frame")
	local v6 = {
		["Size"] = nil,
		Size = UDim2.new(isMobile and 0 or 0.53, isMobile and 550 or 0, isMobile and 0 or 1, isMobile and 400 or 0),
		BackgroundTransparency = 1
	}

	local dailyTags2 = DailyTags
	v6[Children] = { dailyTags2({
			Title = Computed(function()
				return "Restock in " .. nextRotation:get()
			end),
			TitleAnchorPoint = not isMobile and Vector2.new(1, 0),
			TitlePosition = not isMobile and UDim2.new(1, -10, 0, 0),
			Visible = visible,
			IsMobile = isMobile,
			Position = UDim2.fromOffset(0, 0),
			Size = isMobile and UDim2.fromScale(1, 1) or UDim2.new(0, 636, 1, 0),
			AnchorPoint = Vector2.new(0, 0),
			OnPurchase = promptPurchase("Tag"), -- inferred equivalent call
			Small = true,
			Tags = Computed(function()
				local result = {}

				for k, v7 in rotation:get() or {} do
					if not (k <= 2) then
						table.insert(result, v7)
					end
				end

				return result
			end)
		}) }
	v[Children] = { v2, v3, v5, new2(v6) }
	return new(v)
end