local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")

local Fusion = require(Shared.UI.Fusion)
local ProductInfo = require(Shared.UI:WaitForChild("ProductInfo"))
local Scale = require(Shared.UI.Components.Scale)
local New = Fusion.New
local Children = Fusion.Children
local ForPairs = Fusion.ForPairs
local value = Fusion.Value
local Computed = Fusion.Computed
local Spring = Fusion.Spring

local parent = script.Parent.Parent.Parent

local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
require(ReplicatedStorage.Shared.Data.SharedData.DailyPrice)

Controllers = parent.Controllers
SharedComponents = parent.Components
Components = script.Parent
local Icons2 = require(parent.Icons)
Icons = Icons2

local Button2 = require(SharedComponents.Button)
Button = Button2
local Transition2 = require(SharedComponents.Transition)
Transition = Transition2
local ItemCard2 = require(Components.ItemCard)
ItemCard = ItemCard2
local DailyItem2 = require(Components.DailyItem)
DailyItem = DailyItem2
local Title2 = require(Components.Title)
Title = Title2
local Comma2 = require(Shared.UI.Comma)
Comma = Comma2

local ItemController2 = require(Controllers.ItemController)
ItemController = ItemController2
local InventoryController2 = require(Controllers.InventoryController)
InventoryController = InventoryController2

local v = utf8.char(57346)

local function BigTag(data)
	local v2 = ItemController:tag(data.Name)

	if not v2 then
		return
	end

	local price = v2.info.Price

	if not price then
		return
	end

	local v3 = price.Type and Enum2.CurrencyType.ToString(price.Type)

	if not v3 then
		return
	end

	local v4

	if price.Type == Enum2.CurrencyType.Robux then
		if not price.Value then
			return
		end

		v4 = ProductInfo(price.Value, Enum.InfoType.Product)
	else
		v4 = value(price.Value)
	end

	local v5 = value(false)
	local v6 = value(false)
	local hovering = value(false)
	local clicking = value(false)

	local glow = Computed(function()
		return v5:get() or hovering:get()
	end)

	local computed = Computed(function()
		return v6:get() or clicking:get()
	end)

	local computed2 = Computed(function(): string
		if InventoryController:owns(v2) then
			return "Owned"
		end

		return "Purchase"
	end)

	local function fn()
		Sound("Click"):Play()

		if computed2:get() ~= "Purchase" then
			return
		end

		data.OnPurchase(v2)
	end

	return New("Frame")({
		Size = UDim2.new(0.4835, 0, 0.9, 0),
		BackgroundTransparency = 1,
		[Children] = ItemCard({
			Rarity = Enum2.SkinRarity.ToString(v2.rarity),
			RarityColor = v2.rarityColor:Lerp(Color3.new(), 0.4),
			Preview = value({
				Type = "Tags",
				Item = v2.name,
				Size = UDim2.fromScale(1, 0.1),
				Position = UDim2.fromScale(0.5, 0.15),
				Text = v2.name
			}),
			CameraOffset = value(CFrame.new(0.6, 1.5, 3)),
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Glow = glow,
			Visible = data.Visible,
			Clicked = fn,
			MouseEnter = function()
				v5:set(true)
			end,
			MouseLeave = function()
				v5:set(false)
			end,
			MouseDown = function()
				v6:set(true)
			end,
			MouseUp = function()
				v6:set(false)
			end,
			[Children] = {
				Scale({
					Scale = Spring(Computed(function(): number
						if computed:get() then
							return 0.95
						end

						return if glow:get() then 1.05 else 1
					end), 50, 0.8)
				}),
				Button({
					Size = UDim2.fromScale(0.8, 0.12),
					Position = UDim2.fromScale(0.5, 1.02),
					AnchorPoint = Vector2.new(0.5, 0.5),
					ClickSound = "",
					Text = Computed(function()
						local v7 = computed2:get()

						if v7 ~= "Purchase" then
							return v7
						end

						local v8 = v4:get()

						if not v8 then
							return "$???"
						end

						local priceInRobux = type(v8) == "table" and (v8.PriceInRobux or 0) or v8

						if v3 == "Robux" then
							return `{v} {Comma(priceInRobux)}`
						end

						return Comma(priceInRobux)
					end),
					Color = Computed(function()
						if computed2:get() == "Purchase" then
							return Color3.fromRGB(10, 220, 80)
						end

						return Color3.fromRGB(150, 150, 150)
					end),
					Icon = Computed(function()
						local v7 = computed2:get()

						if v7 == "Owned" then
							return ""
						end

						if v7 ~= "Purchase" then
							return Icons.Locked
						end

						if v3 == "Robux" then
							return ""
						end

						return Icons[v3] or ""
					end),
					Animate = false,
					Hovering = hovering,
					Clicking = clicking,
					Clicked = fn
				})
			}
		})
	})
end

local function SmallTag(data)
	local v2 = ItemController:tag(data.Name)

	if not v2 then
		return
	end

	local price = v2.info.Price

	if not price then
		return
	end

	local v3 = price.Type and Enum2.CurrencyType.ToString(price.Type)

	if not v3 then
		return
	end

	local v4

	if price.Type == Enum2.CurrencyType.Robux then
		if not price.Value then
			return
		end

		v4 = ProductInfo(price.Value, Enum.InfoType.Product)
	else
		v4 = value(price.Value)
	end

	local computed = Computed(function(): string
		if InventoryController:owns(v2) then
			return "Owned"
		end

		return "Purchase"
	end)

	return DailyItem({
		Name = "",
		PurchaseColor = Computed(function()
			if computed:get() == "Purchase" then
				return Color3.fromRGB(10, 220, 80)
			end

			return Color3.fromRGB(150, 150, 150)
		end),
		Currency = Computed(function()
			local v5 = computed:get()

			if v5 == "Owned" then
				return ""
			elseif v5 == "Purchase" then
				return v3
			end

			return Icons.Locked
		end),
		Amount = Computed(function()
			if computed:get() == "Owned" then
				return "Owned"
			end

			return `{Comma(v4:get())}`
		end),
		Rarity = Enum2.SkinRarity.ToString(v2.rarity),
		RarityColor = v2.rarityColor:Lerp(Color3.new(), 0.4),
		Size = data.IsMobile and UDim2.fromOffset(180, 180) or nil,
		PreviewSize = UDim2.fromScale(0.8, 0.8),
		Preview = value({
			Type = "Tags",
			Item = v2.name,
			Text = v2.name,
			Size = UDim2.fromScale(1, 0.15),
			Position = UDim2.fromScale(0.5, -0.15)
		}),
		Clicked = function()
			Sound("Click"):Play()

			if computed:get() == "Owned" then
				return
			end

			if data.OnPurchase then
				data.OnPurchase(v2)
			end
		end
	})
end

return function(data)
	ItemController:init()

	local isMobile = data.IsMobile
	local small = data.Small == true
	local visible = data.Visible or value(true)

	local new = New("Frame")
	local size = data.Size

	local function fn(p, p2) -- 3 equivalent calls inferred from this helper
		return if isMobile then p else p2
	end

	if not size then
		size = UDim2.new(small and 0.5 or 0.45, 0, 0, 390)
		size = fn(size, UDim2.fromScale(0.45, 0.85)) -- inferred equivalent call
	end

	local position = data.Position

	if not position then
		local udim = UDim2.new(0.5, 0, 0, 370)
		position = UDim2.fromScale(0, 0)
		position = fn(udim, position) -- inferred equivalent call
	end

	local anchorPoint = data.AnchorPoint

	if not anchorPoint then
		local vector2 = Vector2.new(0.5, 0)
		anchorPoint = Vector2.zero
		anchorPoint = fn(vector2, anchorPoint) -- inferred equivalent call
	end

	return new({
		Size = size,
		Position = position,
		AnchorPoint = anchorPoint,
		AutomaticSize = data.AutomaticSize,
		LayoutOrder = data.LayoutOrder,
		BackgroundTransparency = 1,
		[Children] = {
			Title({
				Text = data.Title,
				Icon = `rbxassetid://{data.TitleIcon or 9674090511}`,
				Position = data.TitlePosition or UDim2.new(0.5, 0, 0, 0),
				AnchorPoint = data.TitleAnchorPoint or Vector2.new(0.5, 0)
			}),
			New("Frame")({
				Size = UDim2.new(1, 0, 1, -50),
				Position = UDim2.fromOffset(0, 50),
				BackgroundTransparency = 1,
				[Children] = {
					data.Small ~= true and New("UIListLayout")({
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0.033, 0),
						HorizontalAlignment = data.IsMobile and Enum.HorizontalAlignment.Center or Enum.HorizontalAlignment.Left
					}) or New("UIGridLayout")({
						CellPadding = isMobile and UDim2.fromOffset(0, 0) or UDim2.fromOffset(10, 10),
						CellSize = isMobile and UDim2.fromScale(0.333, 0.5) or UDim2.fromScale(0.32, 0.4)
					}),
					ForPairs(data.Tags or {}, function(layoutOrder, name)
						local v2 = {
							Name = name,
							LayoutOrder = layoutOrder,
							Visible = visible,
							Big = data.Big,
							OnPurchase = data.OnPurchase
						}
						local v3

						if data.Small == true then
							v3 = SmallTag(v2)
						else
							v3 = BigTag(v2)
						end

						return layoutOrder, v3
					end, function(_, instance)
						instance:Destroy()
					end)
				}
			})
		}
	})
end