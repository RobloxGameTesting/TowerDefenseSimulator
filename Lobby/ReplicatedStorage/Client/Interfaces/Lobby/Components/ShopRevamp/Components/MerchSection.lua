local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Client = ReplicatedStorage.Client
local Modules = Shared.Modules
local Interfaces = Client.Interfaces

require(Modules.CommerceProductInfo)
local Loader = require(Interfaces.Components.Loader)
local React = require(Shared.UI.React)
local TextLabel = require(Interfaces.Components.TextLabel)

local MerchLayout = require(script.Parent.MerchLayout)
local ShopProduct = require(script.Parent.ShopProduct)

local createElement = React.createElement

local function createSubSection(children, layoutOrder: number, p: number, props)
	return createElement("Frame", {
		LayoutOrder = layoutOrder,
		Size = UDim2.new(1, 0, 0, p * MerchLayout.CARD_HEIGHT + (p - 1) * MerchLayout.VERTICAL_GAP),
		BackgroundTransparency = 1
	}, {
		UIGridLayout = createElement("UIGridLayout", {
			CellPadding = UDim2.new(props.cellPaddingX, 0, 0, MerchLayout.VERTICAL_GAP),
			CellSize = UDim2.new(props.cellSizeX, 0, 0, MerchLayout.CARD_HEIGHT),
			FillDirectionMaxCells = props.maxCells,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		Cards = createElement(React.Fragment, nil, children)
	})
end

local function MerchSection(props)
	local calculated = MerchLayout.calculate(props.products, props.visibleRows)
	local children = {}
	local children2 = {}

	for k, multipleProduct in calculated.multipleProducts do
		if calculated.visibleMultipleCount < k then
			break
		end

		children[multipleProduct.id] = createElement(ShopProduct, {
			Name = multipleProduct.id,
			LayoutOrder = k,
			Size = UDim2.fromScale(0.2, 1),
			componentType = "Merch",
			merchProduct = multipleProduct,
			price = multipleProduct.price,
			purchase = function()
				props.onPrompt(multipleProduct.id)
			end
		})
	end

	for k, singleProduct in calculated.singleProducts do
		if calculated.visibleSingleCount < k then
			break
		end

		children2[singleProduct.id] = createElement(ShopProduct, {
			Name = singleProduct.id,
			LayoutOrder = k,
			Size = UDim2.fromScale(0.2, 1),
			componentType = "Merch",
			merchProduct = singleProduct,
			price = singleProduct.price,
			purchase = function()
				props.onPrompt(singleProduct.id)
			end
		})
	end

	local text = not props.loading and #props.products == 0 and "No merchandise available" or nil

	local v = {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromScale(0.925, 1)
	}
	local v2 = {
		LoaderSprite = props.loading and createElement(Loader, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(80, 80),
			Visible = true,
			enabled = true
		}) or nil,
		LoadMessage = 0,
		Products = 0
	}
	local loadMessage

	if text then
		loadMessage = createElement(TextLabel, {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 0.1),
			FontWeight = "Bold",
			Text = text,
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = true
		}) or nil
	end

	v2.LoadMessage = loadMessage
	local products

	if not (props.loading or text) then
		local v3 = { BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1) }
		local v4 = {
			UIPadding = createElement("UIPadding", {
				PaddingTop = UDim.new(0, MerchLayout.VERTICAL_GAP)
			}),
			UIListLayout = createElement("UIListLayout", {
				Padding = UDim.new(0, MerchLayout.VERTICAL_GAP),
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Top
			}),
			MultipleProductSection = 0,
			SingleProductSection = 0
		}
		local multipleProductSection

		if calculated.visibleMultipleCount > 0 then
			multipleProductSection = createSubSection(children, 1, calculated.visibleMultipleRows, {
					maxCells = 2,
					cellSizeX = 0.5,
					cellPaddingX = -0.07
				})
				or nil
		end

		v4.MultipleProductSection = multipleProductSection

		v4.SingleProductSection = calculated.visibleSingleCount > 0
			and createSubSection(children2, 2, calculated.visibleSingleRows, {
				maxCells = 3,
				cellSizeX = 0.32,
				cellPaddingX = -0.03
			})
			or nil
		products = createElement("Frame", v3, v4) or nil
	end

	v2.Products = products
	return createElement("Frame", v, v2)
end

return MerchSection