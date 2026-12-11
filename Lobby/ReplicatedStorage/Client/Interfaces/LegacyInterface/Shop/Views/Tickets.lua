local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local LocalPlayer = Players.LocalPlayer

local Comma = require(Shared.UI.Comma)
local Fusion = require(Shared.UI.Fusion)
local ProductInfo = require(Shared.UI.ProductInfo)
local UserPolicies = require(Shared.Modules.UserPolicies)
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
local PurchaseButton2 = require(Components.PurchaseButton)
PurchaseButton = PurchaseButton2
local Purchasables = require(script.Parent.Parent.Purchasables)
CurrencyInfo = Purchasables.Currency

local StoreController2 = require(parent.Controllers.StoreController)
StoreController = StoreController2
local ViewController2 = require(parent.Controllers.ViewController)
ViewController = ViewController2

local function playClickSound() -- 2 equivalent calls inferred from this helper
	Sound("Click"):Play()
end

local function SpinWheelOddsButton(p)
	return Button({
		AnchorPoint = Vector2.new(1, 0.5),
		ClickSound = "",
		Color = Color3.fromRGB(0, 217, 255),
		IgnoreHover = true,
		NoScale = true,
		Position = UDim2.new(0.5, 120, 1, -56),
		Size = UDim2.fromOffset(110, 40),
		TextStrokeTransparency = 0.5,
		Text = "Odds",
		Visible = p.Visible,
		ZIndex = 999,
		Clicked = function()
			playClickSound() -- inferred equivalent call

			if p.OnShowOdds then
				p.OnShowOdds()
			end
		end
	})
end

local function CurrencySection(data)
	local isMobile = data.IsMobile
	local gridLayout = data.GridLayout or value(false)
	local visible = data.Visible
	local currency = data.Currency
	local localizedName = data.LocalizedName or currency
	local showOdds = data.ShowOdds
	local onShowOdds = data.OnShowOdds

	local v = nil
	local visible2

	if onShowOdds then
		visible2 = Computed(function(): boolean
			local v2 = showOdds

			if typeof(showOdds) == "table" and showOdds.get then
				v2 = showOdds:get()
			end

			return v2 == true
		end)
	else
		visible2 = nil
	end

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
					Padding = UDim.new(0, 20),
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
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
						if gridLayout:get() then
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
										Title = string.format("x%s", Comma(data2.Currency)),
										Type = string.upper(localizedName),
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
											playClickSound() -- inferred equivalent call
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
										[Children] = { onShowOdds and SpinWheelOddsButton({
												Visible = visible2,
												OnShowOdds = onShowOdds
											}) or nil }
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

return function(props)
	local v = {}

	ViewController:init()
	StoreController:init()

	local isMobile = props.IsMobile
	local visible = props.Visible
	local delayed = props.Delayed
	local v2 = value(false)

	local v3 = UserPolicies(LocalPlayer):andThen(function(p)
		v2:set(p.ArePaidRandomItemsRestricted == false)
	end)

	table.insert(v, function()
		v3:cancel()
	end)

	local new = New("Frame")
	local v4 = {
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

	local v5 = props[Children]

	local new2 = New("UIPadding")
	local paddingBottom

	if isMobile then
		paddingBottom = UDim.new(0, 20)
	else
		paddingBottom = UDim.new(0, 0)
	end

	local paddingTop

	if isMobile then
		paddingTop = UDim.new(0, 0)
	else
		paddingTop = UDim.new(0, 20)
	end

	local v6 = new2({ PaddingBottom = paddingBottom, PaddingTop = paddingTop })

	local v7 = New("UIListLayout")({
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = isMobile and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, isMobile and 40 or 80)
	})

	local new3 = New("Frame")
	local v8 = {
		["AutomaticSize"] = Enum.AutomaticSize.XY,
		Size = UDim2.fromScale(0, 0),
		Position = UDim2.fromScale(0, 0),
		BackgroundTransparency = 1,
		LayoutOrder = 1
	}

	local v9 = New("UIListLayout")({
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		Padding = UDim.new(0, 40)
	})
	local gridSize

	if not isMobile then
		gridSize = UDim2.fromOffset(340, 153) or nil
	end

	local currencySection = CurrencySection({
		Currency = "TimescaleTickets",
		LocalizedName = "Timescale Tickets",
		Products = { 1, 2, 3, 4 },
		GridSize = gridSize,
		GridLayout = false,
		Visible = visible,
		IsMobile = isMobile
	})
	local gridSize2

	if not isMobile then
		gridSize2 = UDim2.fromOffset(340, 153) or nil
	end

	v8[Children] = {
		v9,
		currencySection,
		CurrencySection({
			Currency = "SpinTickets",
			LocalizedName = "Spin Tickets",
			Products = { 1, 2, 3, 4 },
			GridSize = gridSize2,
			GridLayout = false,
			IsMobile = isMobile,
			Visible = Computed(function()
				return visible:get() and v2:get()
			end)
		}),
		CurrencySection({
			Currency = "ReviveTickets",
			LocalizedName = "Revive Tickets",
			Products = { 1, 2, 3, 4 },
			IsMobile = isMobile,
			Visible = visible
		})
	}
	v4[Children] = { v5, v6, v7, new3(v8) }

	v4[Cleanup] = v
	return new(v4)
end