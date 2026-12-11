local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")

local Shared = ReplicatedStorage.Shared

local Comma = require(Shared.UI.Comma)
local Fusion = require(Shared.UI.Fusion)
local ProductInfo = require(Shared.UI.ProductInfo)
local New = Fusion.New
local value = Fusion.Value
local ForPairs = Fusion.ForPairs
local Children = Fusion.Children
local Cleanup = Fusion.Cleanup
local Computed = Fusion.Computed
local OnChange = Fusion.OnChange

local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)

local parent = script.Parent.Parent.Parent
SharedComponents = script.Parent.Parent.Parent.Components
Components = script.Parent.Parent.Components
local Icons2 = require(parent.Icons)
Icons = Icons2

local Button2 = require(SharedComponents.Button)
Button = Button2
local ShopButton2 = require(Components.ShopButton)
ShopButton = ShopButton2
local PurchaseButton2 = require(Components.PurchaseButton)
PurchaseButton = PurchaseButton2
local Tabs2 = require(Components.Tabs)
Tabs = Tabs2
local Title2 = require(Components.Title)
Title = Title2
local Purchasables = require(script.Parent.Parent.Purchasables)
CurrencyInfo = Purchasables.Currency
local Transition2 = require(SharedComponents.Transition)
Transition = Transition2

local StoreController2 = require(parent.Controllers.StoreController)
StoreController = StoreController2
local InventoryController2 = require(parent.Controllers.InventoryController)
InventoryController = InventoryController2
local ViewController2 = require(parent.Controllers.ViewController)
ViewController = ViewController2

local function Credits(data)
	local isMobile = data.IsMobile
	local hasGems = data.HasGems or value(false)
	local gridLayout = data.GridLayout or value(false)
	local visible = data.Visible
	local currency = data.Currency

	local v = nil

	local computed = Computed(function()
		if gridLayout:get() and not isMobile then
			return UDim2.fromOffset(50, 50)
		end

		return UDim2.fromOffset(40, 40)
	end)

	local automaticSize = Computed(function()
		return gridLayout:get() and Enum.AutomaticSize.Y or Enum.AutomaticSize.XY
	end)

	return New("Frame")({
		BackgroundTransparency = 1,
		Size = Computed(function()
			return UDim2.fromScale(gridLayout:get() and 1 or 0, 0)
		end),
		Position = UDim2.fromScale(0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		AutomaticSize = automaticSize,
		Visible = visible,
		[Children] = New("Frame")({
			BackgroundTransparency = 1,
			AutomaticSize = automaticSize,
			Size = Computed(function()
				return UDim2.fromScale(gridLayout:get() and 1 or 0, 0)
			end),
			[Children] = {
				New("UIListLayout")({
					Padding = UDim.new(0, isMobile and 20 or 40),
					HorizontalAlignment = isMobile and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder
				}),
				New("Frame")({
					Position = UDim2.new(0, 0, 0, 70),
					BackgroundTransparency = 1,
					Size = Computed(function()
						if gridLayout:get() then
							return UDim2.new(0, isMobile and 740 or 780, 1, 0)
						end

						return UDim2.fromOffset(0, 120)
					end),
					AutomaticSize = Computed(function()
						local v2 = gridLayout:get()

						if hasGems and not hasGems:get() and v2 then
							return Enum.AutomaticSize.Y
						end

						if v2 then
							return Enum.AutomaticSize.None
						end

						return Enum.AutomaticSize.XY
					end),
					[Children] = {
						Computed(function()
							if v then
								v:Destroy()
							end

							if gridLayout:get() then
								v = New("UIGridLayout")({
									CellPadding = data.GridPadding or computed,
									CellSize = data.GridSize or UDim2.fromOffset(340, 153),
									HorizontalAlignment = Enum.HorizontalAlignment.Center,
									SortOrder = Enum.SortOrder.LayoutOrder
								})
							else
								v = New("UIListLayout")({
									Padding = isMobile and UDim.new(0, 50) or UDim.new(0, 25),
									FillDirection = isMobile and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal,
									HorizontalAlignment = isMobile and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Center,
									VerticalAlignment = isMobile and Enum.VerticalAlignment.Top or Enum.VerticalAlignment.Center,
									SortOrder = Enum.SortOrder.LayoutOrder
								})
							end

							return v
						end),
						ForPairs(CurrencyInfo[currency], function(p, data2)
							local productInfo = ProductInfo(data2.ProductId, Enum.InfoType.Product)

							local giftId = data2.GiftId
							local robux = data2.Robux
							local computed2 = Computed(function()
								local v2 = productInfo:get()

								if v2 then
									return v2.PriceInRobux or robux
								end

								return robux
							end)

							return p, New("Frame")({
								Size = isMobile and UDim2.fromOffset(340, 153) or UDim2.fromOffset(260, 153),
								BackgroundTransparency = 1,
								[Children] = { PurchaseButton({
										Size = UDim2.fromScale(1, 1),
										Position = UDim2.fromScale(0.5, 0.5),
										AnchorPoint = Vector2.new(0.5, 0.5),
										Title = string.format("$%s", Comma(data2.Currency)),
										Type = string.upper(currency),
										DisplayImage = string.format("rbxassetid://%d", data2.Image),
										DisplayImageSize = data2.ImageSize,
										DisplayImagePosition = data2.ImagePosition,
										Button = {
											Color = Color3.fromRGB(10, 220, 80),
											Size = UDim2.fromOffset(240, 50),
											TextStrokeTransparency = 0.5,
											Text = Computed(function()
												return " " .. Comma(computed2:get())
											end)
										},
										Clicked = function()
											Sound("Click"):Play()

											local purchaseCurrency, v2 = StoreController:purchaseCurrency(currency, data2.Currency)

											if not purchaseCurrency then
												local v3 = v2
													or string.format(
														"Unknown error occured while purchasing \"%s %s\"",
														currency,
														data2.Currency
													)

												ViewController:notifyError(v3)
											end
										end,
										[Children] = { Button({
												Visible = giftId ~= nil,
												Size = UDim2.fromScale(0.12, 0.12),
												SizeConstraint = Enum.SizeConstraint.RelativeXX,
												Position = UDim2.fromScale(0.1, 0.18),
												Color = Color3.fromRGB(10, 220, 80),
												Icon = Icons.Gift,
												ZIndex = 999,
												Clicked = function()
													ViewController:setView(`GiftProduct:{giftId}`)
												end
											}) }
									}) }
							})
						end, function(_, instance)
							instance:Destroy()
						end)
					}
				})
			}
		})
	})
end

local function Title(p)
	local isMobile = p.IsMobile

	local v = value(Vector2.zero)

	local v2 = New("TextLabel")({
		LayoutOrder = isMobile and 0 or 2,
		Font = Enum.Font.SourceSansSemibold,
		Text = "Purchasing credits supports future development of the game and studio. Thank you!",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextScaled = not isMobile,
		TextSize = isMobile and 24 or 14,
		TextWrapped = true,
		AnchorPoint = Vector2.new(0, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = isMobile and 0.5 or 1,
		SizeConstraint = Enum.SizeConstraint.RelativeXY,
		Size = Computed(function()
			local v2 = v:get()

			if isMobile then
				return UDim2.fromOffset((v2 and v2.X or 0) + 20, 32)
			end

			return UDim2.fromScale(0.8, 0.1)
		end),
		[Children] = {
			New("UICorner")({ CornerRadius = UDim.new(0, 8) }),
			New("UIStroke")({ Thickness = 2, Transparency = 0.6 })
		}
	})

	task.defer(function()
		local vector2 = Vector2.new(9000000000, 32)

		v:set((TextService:GetTextSize(v2.Text, v2.TextSize, v2.Font, vector2)))
	end)

	return v2
end

return function(props)
	ViewController:init()
	StoreController:init()

	local isMobile = props.IsMobile
	local visible = props.Visible
	local delayed = props.Delayed

	local hasGems = InventoryController:showGems()

	local new = New("Frame")
	local v = {
		["BackgroundTransparency"] = nil,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 20),
		Size = isMobile and UDim2.fromOffset(0, 0) or UDim2.new(1, 0, 1, -120),
		AutomaticSize = isMobile and Enum.AutomaticSize.XY or Enum.AutomaticSize.None,
		Visible = delayed,
		LayoutOrder = props.LayoutOrder,
		[OnChange("AbsoluteSize")] = props.OnSize
	}

	local v2 = props[Children]

	local v3 = New("UIPadding")({ PaddingBottom = UDim.new(0, 20) })

	local v4 = New("UIListLayout")({
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = isMobile and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Center,
		VerticalAlignment = isMobile and Enum.VerticalAlignment.Top or Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, isMobile and 40 or 80)
	})

	local new2 = New("Frame")
	local v5 = {
		["AutomaticSize"] = Enum.AutomaticSize.XY,
		Size = UDim2.fromScale(0, 0),
		Position = UDim2.fromScale(0, 0),
		BackgroundTransparency = 1,
		LayoutOrder = 1
	}

	local v6 = New("UIListLayout")({
		FillDirection = isMobile and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
		HorizontalAlignment = isMobile and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		Padding = isMobile and UDim.new(0, 40) or UDim.new(0, 80)
	})

	local v7 = {
		Currency = "Coins",
		Products = { 1, 2, 3, 4 },
		HasGems = hasGems,
		GridSize = 0,
		GridLayout = 0,
		Visible = 0,
		IsMobile = 0
	}
	local gridSize

	if not isMobile then
		gridSize = UDim2.fromOffset(340, 153) or nil
	end

	v7.GridSize = gridSize

	v7.GridLayout = Computed(function(): boolean
		return not hasGems:get()
	end)

	v7.Visible = visible
	v7.IsMobile = isMobile
	v5[Children] = {
		v6,
		Credits(v7),
		Credits({
			Currency = "Gems",
			Products = { 1, 2, 3, 4 },
			IsMobile = isMobile,
			Visible = Computed(function()
				return visible:get() and hasGems:get()
			end)
		})
	}
	v[Children] = {
		v2,
		v3,
		v4,
		new2(v5),
		Title({ IsMobile = isMobile, LayoutOrder = 0 })
	}
	v[Cleanup] = {}
	return new(v)
end