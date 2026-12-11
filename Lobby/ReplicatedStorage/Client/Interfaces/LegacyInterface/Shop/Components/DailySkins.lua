local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")

local Fusion = require(Shared.UI.Fusion)
local ProductInfo = require(Shared.UI:WaitForChild("ProductInfo"))
local Scale = require(Shared.UI.Components.Scale)
local New = Fusion.New
local Children = Fusion.Children
local ForValues = Fusion.ForValues
local value = Fusion.Value
local Computed = Fusion.Computed
local Spring = Fusion.Spring

local parent = script.Parent.Parent.Parent

local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local DailyPrice = require(ReplicatedStorage.Shared.Data.SharedData.DailyPrice)

Controllers = parent.Controllers
SharedComponents = parent.Components
Components = script.Parent
local Icons2 = require(parent.Icons)
Icons = Icons2

local Button2 = require(SharedComponents.Button)
Button = Button2
local Title2 = require(Components.Title)
Title = Title2
local ItemCard2 = require(Components.ItemCard)
ItemCard = ItemCard2
local Transition2 = require(SharedComponents.Transition)
Transition = Transition2
local Comma2 = require(Shared.UI.Comma)
Comma = Comma2

local ItemController2 = require(Controllers.ItemController)
ItemController = ItemController2
local InventoryController2 = require(Controllers.InventoryController)
InventoryController = InventoryController2

local v = utf8.char(57346)

local function getTowerPreview(p)
	local preview = (p.info or {}).Preview or {}

	return {
		Name = p.name,
		Offset = preview.Offset,
		Rotation = preview.Rotation,
		Zoom = preview.Zoom
	}
end

return function(data)
	ItemController:init()

	local isMobile = data.IsMobile
	local visible = data.Visible or value(true)
	local expanded = data.Expanded or value(false)

	local function isExpanded() -- 3 equivalent calls inferred from this helper
		if type(expanded) == "table" and expanded.get then
			return expanded:get()
		end

		return expanded == true
	end

	local new = New("Frame")

	local function fn(p, p2) -- 4 equivalent calls inferred from this helper
		return if isMobile then p else p2
	end

	local v2 = {}
	v2.Size = data.Size or Computed(function()
		if isExpanded() then -- inferred equivalent call
			return fn(UDim2.fromOffset(1180, 390), UDim2.fromScale(1, 0.85)) -- inferred equivalent call
		end

		return fn(UDim2.fromOffset(770, 390), UDim2.fromScale(0.648, 0.85)) -- inferred equivalent call
	end)

	local position = data.Position

	if not position then
		local udim = UDim2.new(0.5, 0, 0, 370)
		position = UDim2.fromScale(0, 0)
		position = fn(udim, position) -- inferred equivalent call
	end

	v2.Position = position
	local anchorPoint = data.AnchorPoint

	if not anchorPoint then
		local vector2 = Vector2.new(0.5, 0)
		anchorPoint = Vector2.zero
		anchorPoint = fn(vector2, anchorPoint) -- inferred equivalent call
	end

	v2.AnchorPoint = anchorPoint
	v2.LayoutOrder = data.LayoutOrder
	v2.BackgroundTransparency = 1

	v2[Children] = {
		Title({
			Text = "Daily Tower Skins",
			Icon = "rbxassetid://9674090511",
			Position = UDim2.fromOffset(0, 0),
			AnchorPoint = Vector2.new(0, 0)
		}),
		New("Frame")({
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			[Children] = {
				New("UIPadding")({
					PaddingLeft = UDim.new(0, 0),
					PaddingRight = UDim.new(0, 0),
					PaddingTop = UDim.new(0, 50),
					PaddingBottom = UDim.new(0, -50)
				}),
				New("UIListLayout")({
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = Computed(function()
						return UDim.new(isExpanded() and 0.025 or 0.033, 0) -- inferred equivalent call
					end),
					HorizontalAlignment = data.IsMobile and Enum.HorizontalAlignment.Center or Enum.HorizontalAlignment.Left
				}),
				ForValues(data.Skins or {}, function(data2)
					local skin = ItemController:skin(data2.Troop, data2.Skin)
					local crate = ItemController:crate(data2.Crate)
					local tower = skin.tower

					if not (tower and skin and crate) then
						return
					end

					local v3 = value(false)
					local v4 = value(false)
					local hovering = value(false)
					local clicking = value(false)

					local glow = Computed(function()
						return v3:get() or hovering:get()
					end)

					local computed = Computed(function()
						return v4:get() or clicking:get()
					end)

					local computed2 = Computed(function(): string
						if not (data.OnPurchase and InventoryController:owns(tower)) then
							return "Locked"
						end

						if InventoryController:owns(skin) then
							return "Owned"
						end

						return "Purchase"
					end)

					local dailyPrice = DailyPrice(data2.Troop, data2.Skin, data2.Crate)

					if not dailyPrice then
						return
					end

					local currency = dailyPrice.Type and Enum2.CurrencyType.ToString(dailyPrice.Type)

					if not currency then
						return
					end

					local v5

					if dailyPrice.Type == Enum2.CurrencyType.Robux then
						if not dailyPrice.Value then
							return
						end

						v5 = ProductInfo(dailyPrice.Value, Enum.InfoType.Product)
					else
						v5 = value(dailyPrice.Value)
					end

					local function fn2()
						Sound("Click"):Play()

						if computed2:get() ~= "Purchase" then
							return
						end

						data.OnPurchase(data2, {
							Name = data2.Skin,
							DisplayName = string.format("%s %s", data2.Skin, tower.name),
							Tower = tower.name,
							Price = dailyPrice.Value,
							Currency = currency
						})
					end

					return New("Frame")({
						Size = Computed(function()
							return UDim2.fromScale(isExpanded() and 0.18 or 0.3, 0.9) -- inferred equivalent call
						end),
						BackgroundTransparency = 1,
						[Children] = ItemCard({
							Name = tower.name,
							Skin = skin.displayName or skin.name,
							Rarity = tostring(skin.info.Rarity),
							RarityColor = skin.info.RarityColor:Lerp(Color3.new(), 0.4),
							Preview = value({ Type = "Towers", Item = tower.name, Skin = skin.name }),
							Size = UDim2.fromScale(1, 1),
							Position = UDim2.fromScale(0.5, 0.5),
							AnchorPoint = Vector2.new(0.5, 0.5),
							Glow = glow,
							Visible = visible,
							Clicked = fn2,
							MouseEnter = function()
								v3:set(true)
							end,
							MouseLeave = function()
								v3:set(false)
							end,
							MouseDown = function()
								v4:set(true)
							end,
							MouseUp = function()
								v4:set(false)
							end,
							[Children] = {
								Scale({
									Scale = Spring(Computed(function(): number
										if computed:get() then
											return 0.95
										end

										if glow:get() then
											return 1.05
										end

										return 1
									end), 50, 0.8)
								}),
								Button({
									Size = UDim2.fromScale(0.8, 0.12),
									Position = UDim2.fromScale(0.5, 1.02),
									AnchorPoint = Vector2.new(0.5, 0.5),
									ClickSound = "",
									Text = Computed(function()
										local v6 = computed2:get()

										if v6 ~= "Purchase" then
											return v6
										end

										local v7 = v5:get()

										if not v7 then
											return "$???"
										end

										local priceInRobux = type(v7) == "table" and (v7.PriceInRobux or 0) or v7

										if currency == "Robux" then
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
										local v6 = computed2:get()

										if v6 == "Owned" then
											return ""
										end

										if v6 ~= "Purchase" then
											return Icons.Locked
										end

										if currency == "Robux" then
											return ""
										end

										return Icons[currency] or ""
									end),
									Animate = false,
									Hovering = hovering,
									Clicking = clicking,
									Clicked = fn2
								})
							}
						})
					})
				end, function(instance)
					instance:Destroy()
				end)
			}
		})
	}
	return new(v2)
end