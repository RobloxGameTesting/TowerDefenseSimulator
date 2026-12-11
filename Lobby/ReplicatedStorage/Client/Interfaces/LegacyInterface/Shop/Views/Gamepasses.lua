local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared

local FFlag = require(ReplicatedStorage.Shared.UI.FFlag)
local Fusion = require(Shared.UI.Fusion)
local ProductInfo = require(Shared.UI.ProductInfo)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)
local New = Fusion.New
local value = Fusion.Value
local Children = Fusion.Children
local Cleanup = Fusion.Cleanup
local ForValues = Fusion.ForValues
local Computed = Fusion.Computed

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

local fFlag = FFlag("shop.real-prices", false)
local fFlag2 = FFlag("shop.top-passes", {})

local function Gamepasses(towers, p)
	return ForValues(towers, function(data)
		local gamepassId = data.GamepassId
		local gamepassGiftId = data.GamepassGiftId
		local productInfo = ProductInfo(gamepassId, Enum.InfoType.GamePass)

		local price = data.Price
		local computed = Computed(function()
			local v = productInfo:get()

			if v then
				return v.PriceInRobux or price
			end

			return price
		end)

		local visible = Computed(function()
			if fFlag:get() then
				return false
			end

			local v = computed:get()
			return v and v < price
		end)

		local layoutOrder = Computed(function(): number
			local v = fFlag2:get()
			return if table.find(v, gamepassId) ~= nil then 0 else 1
		end)

		local size = Computed(function()
			local v = fFlag2:get()
			local v2 = table.find(v, gamepassId) ~= nil

			local v3 = p.PassSize:get()

			if v2 then
				return (UDim2.new(0.45, 0, 0, v3.Y.Offset * 1.8))
			end

			return v3
		end)

		local size2 = Computed(function()
			local v = fFlag2:get()

			if table.find(v, gamepassId) ~= nil then
				return (UDim2.fromOffset(280, 50))
			end

			return (UDim2.fromOffset(240, 50))
		end)

		local new = New("Frame")

		local purchaseButton = PurchaseButton
		local v = {}
		v.Size = UDim2.new(1, 0, 1, -25)
		v.Type = p.Type

		v.Title = data.Name
		v.Description = data.Description
		local displayImage

		if data.Image then
			displayImage = string.format("rbxassetid://%d", data.Image) or nil
		end

		v.DisplayImage = displayImage

		v.DisplayImageSize = data.ImageSize
		v.DisplayImagePosition = data.ImagePosition
		v.DisplayImageAnchorPoint = data.ImageAnchorPoint

		v.Button = {
			Size = size2,
			Text = Computed(function()
				return " " .. Comma(computed:get())
			end),
			Color = Color3.fromRGB(10, 220, 80),
			TextColor = Color3.new(1, 1, 1),
			TextStrokeTransparency = 0.5,
			[Children] = { New("TextLabel")({
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Bold,
						Enum.FontStyle.Normal
					),
					RichText = true,
					Size = UDim2.fromScale(0, 0.5),
					TextColor3 = Color3.fromRGB(255, 45, 38),
					TextScaled = true,
					TextSize = 14,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundTransparency = 1,
					LayoutOrder = 4,
					Visible = visible,
					Text = "<s>" .. Comma(price) .. "</s>",
					[Children] = {
						New("UIStroke")({
							LineJoinMode = Enum.LineJoinMode.Miter,
							Thickness = 2,
							Transparency = 0.5
						}),
						New("UIPadding")({ PaddingLeft = UDim.new(0, 2) })
					}
				}) }
		}

		function v.Clicked()
			Sound("Click"):Play()
			StoreController:purchaseGamepass(data.GamepassId)
		end

		v[Children] = {
			Button({
				Visible = gamepassGiftId ~= nil,
				Size = UDim2.fromScale(0.12, 0.12),
				SizeConstraint = Enum.SizeConstraint.RelativeXX,
				Position = UDim2.fromScale(0.1, 0.18),
				Color = Color3.fromRGB(10, 220, 80),
				Icon = Icons.Gift,
				ZIndex = 999,
				Clicked = function()
					ViewController:setView(`GiftProduct:{gamepassGiftId}`)
				end
			}),
			New("TextLabel")({
				Visible = visible,
				Text = Computed(function()
					return string.format("%d%% OFF!", (math.floor((1 - computed:get() / price) * 100)))
				end),
				Size = UDim2.fromScale(0, 0.15),
				Position = UDim2.fromScale(0.5, 0.82),
				AnchorPoint = Vector2.new(0.5, 1),
				TextColor3 = Color3.fromRGB(255, 45, 38),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				LayoutOrder = 4,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				[Children] = { New("UIStroke")({
						LineJoinMode = Enum.LineJoinMode.Miter,
						Thickness = 2,
						Transparency = 0.5
					}) }
			})
		}
		return new({
			Size = size,
			BackgroundTransparency = 1,
			LayoutOrder = layoutOrder,
			[Children] = { purchaseButton(v) }
		})
	end, function(instance)
		instance:Destroy()
	end)
end

return function(props)
	local isMobile = props.IsMobile
	local scale = props.Scale or value(1)

	local passSize = Computed(function()
		if not isMobile then
			return UDim2.fromOffset(260, 173)
		end

		local v = scale:get()
		return UDim2.fromOffset(320 * v, 173 * v)
	end)

	local new = New("ScrollingFrame")
	local v = {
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

	local v2 = props[Children]

	local v3 = New("UIPadding")({
		PaddingTop = UDim.new(0, 20),
		PaddingLeft = UDim.new(0, 20),
		PaddingRight = UDim.new(0, 20)
	})

	local v4 = New("Frame")({
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 0),
		LayoutOrder = 999
	})

	local v5 = New("UIListLayout")({
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 20),
		Wraps = true,
		HorizontalFlex = Enum.UIFlexAlignment.SpaceEvenly,
		VerticalFlex = Enum.UIFlexAlignment.None
	})

	local gamepasses = Purchasables.Gamepasses
	local v6 = {
		Visible = props.Visible,
		PassSize = passSize,
		Type = "GAMEPASS",
		Title = "Game Passes",
		TitleIcon = Icons.ShopGamepasses,
		IsMobile = isMobile
	}
	v[Children] = {
		v2,
		v3,
		v4,
		v5,
		ForValues(gamepasses, function(data)
			local gamepassId = data.GamepassId
			local gamepassGiftId = data.GamepassGiftId
			local productInfo = ProductInfo(gamepassId, Enum.InfoType.GamePass)

			local price = data.Price
			local computed = Computed(function()
				local v7 = productInfo:get()

				if v7 then
					return v7.PriceInRobux or price
				end

				return price
			end)

			local visible = Computed(function()
				if fFlag:get() then
					return false
				end

				local v7 = computed:get()
				return v7 and v7 < price
			end)

			local layoutOrder = Computed(function(): number
				local v7 = fFlag2:get()

				if table.find(v7, gamepassId) ~= nil then
					return 0
				end

				return 1
			end)

			local size = Computed(function()
				local v7 = fFlag2:get()
				local v8 = table.find(v7, gamepassId) ~= nil

				local v9 = v6.PassSize:get()

				if v8 then
					return (UDim2.new(0.45, 0, 0, v9.Y.Offset * 1.8))
				end

				return v9
			end)

			local size2 = Computed(function()
				local v7 = fFlag2:get()

				if table.find(v7, gamepassId) ~= nil then
					return (UDim2.fromOffset(280, 50))
				end

				return (UDim2.fromOffset(240, 50))
			end)

			local new2 = New("Frame")

			local purchaseButton = PurchaseButton
			local v7 = {}
			v7.Size = UDim2.new(1, 0, 1, -25)
			v7.Type = v6.Type

			v7.Title = data.Name
			v7.Description = data.Description
			local displayImage

			if data.Image then
				displayImage = string.format("rbxassetid://%d", data.Image) or nil
			end

			v7.DisplayImage = displayImage

			v7.DisplayImageSize = data.ImageSize
			v7.DisplayImagePosition = data.ImagePosition
			v7.DisplayImageAnchorPoint = data.ImageAnchorPoint

			v7.Button = {
				Size = size2,
				Text = Computed(function()
					return " " .. Comma(computed:get())
				end),
				Color = Color3.fromRGB(10, 220, 80),
				TextColor = Color3.new(1, 1, 1),
				TextStrokeTransparency = 0.5,
				[Children] = { New("TextLabel")({
						FontFace = Font.new(
							"rbxasset://fonts/families/GothamSSm.json",
							Enum.FontWeight.Bold,
							Enum.FontStyle.Normal
						),
						RichText = true,
						Size = UDim2.fromScale(0, 0.5),
						TextColor3 = Color3.fromRGB(255, 45, 38),
						TextScaled = true,
						TextSize = 14,
						TextWrapped = true,
						TextXAlignment = Enum.TextXAlignment.Left,
						AutomaticSize = Enum.AutomaticSize.X,
						BackgroundTransparency = 1,
						LayoutOrder = 4,
						Visible = visible,
						Text = "<s>" .. Comma(price) .. "</s>",
						[Children] = {
							New("UIStroke")({
								LineJoinMode = Enum.LineJoinMode.Miter,
								Thickness = 2,
								Transparency = 0.5
							}),
							New("UIPadding")({ PaddingLeft = UDim.new(0, 2) })
						}
					}) }
			}

			function v7.Clicked()
				Sound("Click"):Play()
				StoreController:purchaseGamepass(data.GamepassId)
			end

			v7[Children] = {
				Button({
					Visible = gamepassGiftId ~= nil,
					Size = UDim2.fromScale(0.12, 0.12),
					SizeConstraint = Enum.SizeConstraint.RelativeXX,
					Position = UDim2.fromScale(0.1, 0.18),
					Color = Color3.fromRGB(10, 220, 80),
					Icon = Icons.Gift,
					ZIndex = 999,
					Clicked = function()
						ViewController:setView(`GiftProduct:{gamepassGiftId}`)
					end
				}),
				New("TextLabel")({
					Visible = visible,
					Text = Computed(function()
						return string.format("%d%% OFF!", (math.floor((1 - computed:get() / price) * 100)))
					end),
					Size = UDim2.fromScale(0, 0.15),
					Position = UDim2.fromScale(0.5, 0.82),
					AnchorPoint = Vector2.new(0.5, 1),
					TextColor3 = Color3.fromRGB(255, 45, 38),
					TextScaled = true,
					TextSize = 14,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundTransparency = 1,
					LayoutOrder = 4,
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Bold,
						Enum.FontStyle.Normal
					),
					[Children] = { New("UIStroke")({
							LineJoinMode = Enum.LineJoinMode.Miter,
							Thickness = 2,
							Transparency = 0.5
						}) }
				})
			}
			return new2({
				Size = size,
				BackgroundTransparency = 1,
				LayoutOrder = layoutOrder,
				[Children] = { purchaseButton(v7) }
			})
		end, function(instance)
			instance:Destroy()
		end),
		Gamepasses(Purchasables.Towers, {
			Visible = props.Visible,
			PassSize = passSize,
			Type = "TOWER",
			Title = "Tower Passes",
			TitleIcon = Icons.ShopTowerGamepass,
			TitlePosition = UDim2.fromOffset(-20, 0),
			IsMobile = isMobile
		})
	}
	v[Cleanup] = {}
	return new(v)
end