local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")

local Packages = ReplicatedStorage.Packages
local Shared = ReplicatedStorage.Shared
local Client = ReplicatedStorage.Client
local Modules = Shared.Modules
local Interfaces = Client.Interfaces

local Enum2 = require(Modules.Enum)
local React = require(Packages.React)

local Button = require(Interfaces.Universal.Components.Inventory.Button)
local Icons = require(Client.Interfaces.LegacyInterface.Icons)
local TextLabel = require(Client.Interfaces.Components.TextLabel)
local ViewController = require(Client.Interfaces.LegacyInterface.Controllers.ViewController)

local ShopProduct_Base = require(script.Parent.ShopProduct_Base)

local useFontScale = require(Client.Interfaces.Hooks.useFontScale)
local useUnscaledGuiProperty = require(Client.Interfaces.Hooks.useUnscaledGuiProperty)

local createElement = React.createElement
local memo = React.memo
local useMemo = React.useMemo
local useRef = React.useRef

local v = {
	[Enum2.ShopProductSize.Featured_Duo] = {
		aspectRatio = 2,
		productSize = UDim2.fromScale(0.93, 0.93),
		purchaseButtonAnchorPoint = Vector2.new(1, 1),
		purchaseButtonAlignment = Enum.HorizontalAlignment.Right,
		purchaseButtonSize = UDim2.fromScale(0.65, 0.15),
		purchaseButtonPosition = UDim2.fromScale(0.975, 0.94),
		productLabelSize = UDim2.fromScale(0.8, 0.11),
		productLabelPosition = UDim2.fromScale(0.5, 0.05),
		subLabelSize = UDim2.fromScale(0.75, 0.085),
		subLabelPosition = UDim2.fromScale(0.5, 0.15),
		priceLabelSize = UDim2.fromScale(1, 0.175),
		priceLabelPosition = UDim2.fromScale(0.05, 0.96),
		ownedLabelSize = UDim2.fromScale(0.9, 0.3),
		ownedLabelPosition = UDim2.fromScale(0.5, 0.6)
	},
	[Enum2.ShopProductSize.Featured_Thirds] = {
		aspectRatio = 1.6,
		purchaseButtonAlignment = Enum.HorizontalAlignment.Left,
		purchaseButtonAnchorPoint = Vector2.new(0, 1),
		purchaseButtonSize = UDim2.fromScale(0.65, 0.2),
		purchaseButtonPosition = UDim2.fromScale(0.035, 0.935),
		productSize = UDim2.fromScale(0.9, 0.9),
		productLabelSize = UDim2.fromScale(0.75, 0.11),
		productLabelPosition = UDim2.fromScale(0.04, 0.06),
		subLabelSize = UDim2.fromScale(0.9, 0.085),
		subLabelPosition = UDim2.fromScale(0.05, 0.18),
		priceLabelSize = UDim2.fromScale(1, 0.125),
		priceLabelPosition = UDim2.fromScale(0.05, 0.98),
		ownedLabelSize = UDim2.fromScale(0.9, 0.3),
		ownedLabelPosition = UDim2.fromScale(0.5, 0.6)
	}
}

local function formatImage(icon) -- 2 equivalent calls inferred from this helper
	if type(icon) == "number" then
		return `rbxassetid://{icon}`
	end

	return icon or "rbxassetid://86420908708799"
end

local function formatDescription(descriptionText: string?) -- 1 equivalent call inferred from this helper
	if type(descriptionText) == "string" and descriptionText ~= "" then
		return (descriptionText:gsub("\r\n", "\n"):gsub("\r", "\n"):gsub("\n%s*%-", "\n•"))
	end

	return "Description unavailable."
end

local function measureTextHeight(text: string, p: number, size: number)
	local getTextBoundsParams = Instance.new("GetTextBoundsParams")
	getTextBoundsParams.Font = Font.fromName("Montserrat", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
	getTextBoundsParams.Size = size
	getTextBoundsParams.Text = text
	getTextBoundsParams.Width = math.max(1, p)

	local success, result = pcall(function()
		return TextService:GetTextBoundsAsync(getTextBoundsParams)
	end)

	getTextBoundsParams:Destroy()

	if success then
		return (math.ceil(result.Y))
	end

	return size
end

local function ShopProduct_Gamepass(props)
	local product = props.product
	local color = Color3.fromRGB(35, 35, 35)
	local shopProductSize = product.shopProductSize
	local v2 = v[shopProductSize]

	local textSize = useFontScale({ scale = 1, min = 12 })
	local ref = useRef(nil)

	local v3 = shopProductSize == Enum2.ShopProductSize.Featured_Duo

	local icon = product.icon
	local iconSize = product.iconSize or UDim2.fromScale(1, 1)
	local iconPosition = product.iconPosition or UDim2.fromScale(0.5, 0.5)
	local iconAnchorPoint = product.iconAnchorPoint or Vector2.new(0.5, 0.5)
	local v4 = props.priceText == "" and "..." or props.priceText
	local text = `{utf8.char(57346)} {v4}`
	local owned = product.owned == true

	if owned then
		text = "OWNED"
	elseif product.subscriptionId then
		text = v4
	end

	local text2 = formatDescription(props.descriptionText or product.description) -- inferred equivalent call

	local v5 = useUnscaledGuiProperty(ref, "AbsoluteSize", {})

	local v6 = not v5 and 0 or v5.X - 16 - 5

	local v7 = useMemo(function()
		if v6 <= 0 then
			return 0
		end

		return measureTextHeight(text2, v6, textSize)
	end, { text2, v6, textSize })

	local v8 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 0,
		BackgroundColor3 = color,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = v2.productSize
	}
	local v9 = {
		UIScale = createElement("UIScale", { Scale = props.sequence.buttonScale }),
		UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
			AspectRatio = v2.aspectRatio,
			AspectType = Enum.AspectType.FitWithinMaxSize,
			DominantAxis = Enum.DominantAxis.Width
		}),
		Base = createElement(ShopProduct_Base, { rarityColor = color, sequence = props.sequence }),
		DuoContentFrame = v3 and createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			ZIndex = 8
		}, {
			UIListLayout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 0)
			}),
			ShowcaseFrame = createElement("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 0,
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.fromScale(0.35, 1),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				ZIndex = 8,
				LayoutOrder = 1,
				ClipsDescendants = true
			}, {
				UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.075, 0) }),
				UIGradient = createElement("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(171, 24, 27)),
						ColorSequenceKeypoint.new(0.166, Color3.fromRGB(196, 74, 28)),
						ColorSequenceKeypoint.new(0.734, Color3.fromRGB(238, 157, 29)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(253, 183, 27))
					}),
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(0.9, 0),
						NumberSequenceKeypoint.new(1, 1)
					}),
					Rotation = 0
				}),
				ProductTitle = createElement(TextLabel, {
					Name = "ProductTitle",
					Size = v2.productLabelSize,
					Position = v2.productLabelPosition,
					AnchorPoint = Vector2.new(0.5, 0),
					BackgroundTransparency = 1,
					Text = product.productName or "Product",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					FontWeight = "Bold",
					StrokeThickness = 0.125,
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
					ZIndex = 9
				}, {}),
				BackgroundShine = createElement("ImageLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(1, 1),
					Image = "rbxassetid://84257058893696",
					ImageColor3 = Color3.fromRGB(255, 255, 255),
					ImageTransparency = 0.9,
					ScaleType = Enum.ScaleType.Crop,
					ZIndex = 4
				}, {
					UIGradient = createElement("UIGradient", {
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0),
							NumberSequenceKeypoint.new(0.5, 0),
							NumberSequenceKeypoint.new(0.51, 0),
							NumberSequenceKeypoint.new(1, 1)
						}),
						Rotation = 0
					})
				}),
				PreviewImage = createElement("ImageLabel", {
					AnchorPoint = iconAnchorPoint,
					BackgroundTransparency = 1,
					Position = iconPosition,
					Size = iconSize,
					Image = formatImage(icon), -- inferred equivalent call
					ScaleType = Enum.ScaleType.Crop
				}, {
					UIScale = createElement("UIScale", { Scale = props.sequence.iconScale })
				})
			}),
			DescriptionFrame = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.65, 1),
				LayoutOrder = 2,
				ZIndex = 8
			}, {
				ProductTitle = createElement(TextLabel, {
					Name = "ProductTitle",
					Size = UDim2.fromScale(0.9, 0.1),
					Position = UDim2.fromScale(0.5, 0.05),
					AnchorPoint = Vector2.new(0.5, 0),
					BackgroundTransparency = 1,
					Text = owned and "Unlocked" or "Unlocks...",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					FontWeight = "Bold",
					StrokeThickness = 0.125,
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 9
				}, {}),
				InnerGlowImage = createElement("ImageLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(1, 1),
					Image = "rbxassetid://88103380194506",
					ImageColor3 = Color3.fromRGB(0, 0, 0),
					ImageTransparency = 0,
					ScaleType = Enum.ScaleType.Stretch,
					Visible = true,
					ZIndex = 2
				}, {
					UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.06, 0) })
				}),
				TextFrame = createElement("ScrollingFrame", {
					Size = UDim2.fromScale(0.975, 0.55),
					Position = UDim2.fromScale(0, 0.46),
					AnchorPoint = Vector2.new(0, 0.5),
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					BackgroundColor3 = Color3.fromRGB(25, 25, 25),
					BorderSizePixel = 0,
					CanvasSize = UDim2.fromOffset(0, 0),
					ElasticBehavior = Enum.ElasticBehavior.Never,
					ScrollBarThickness = 5,
					ScrollingDirection = Enum.ScrollingDirection.Y,
					VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
					ZIndex = 8,
					ref = ref
				}, {
					UIPadding = createElement("UIPadding", {
						PaddingTop = UDim.new(0, 8),
						PaddingBottom = UDim.new(0, 8),
						PaddingLeft = UDim.new(0, 8),
						PaddingRight = UDim.new(0, 8)
					}),
					UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.03, 0) }),
					DescriptionLabel = createElement(TextLabel, {
						Name = "DescriptionLabel",
						Size = UDim2.fromOffset(v6, v7),
						Position = UDim2.fromScale(0, 0),
						AnchorPoint = Vector2.new(0, 0),
						BackgroundTransparency = 1,
						Text = text2,
						TextColor3 = Color3.fromRGB(230, 230, 230),
						TextScaled = false,
						TextSize = textSize,
						TextWrapped = true,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Top,
						FontWeight = "Bold",
						ZIndex = 9
					}, {})
				})
			})
		}),
		ThirdsContentFrame = 0,
		PurchaseButtons = 0
	}

	local thirdsContentFrame = not v3

	if thirdsContentFrame then
		local v10 = {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 8,
			ClipsDescendants = true
		}

		local v11 = {
			BackgroundShine = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				Image = "rbxassetid://84257058893696",
				ImageColor3 = Color3.fromRGB(255, 255, 255),
				ImageTransparency = 0.9,
				ScaleType = Enum.ScaleType.Crop,
				ZIndex = -1
			}, {
				UIGradient = createElement("UIGradient", {
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(1, 1)
					}),
					Rotation = -90
				})
			}),
			InnerGlowImage = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				Image = "rbxassetid://88103380194506",
				ImageColor3 = Color3.fromRGB(0, 0, 0),
				ImageTransparency = 0,
				ScaleType = Enum.ScaleType.Stretch,
				Visible = true,
				ZIndex = 2
			}, {
				UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.05, 0) }),
				UIGradient = createElement("UIGradient", {
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(1, 1)
					}),
					Rotation = -90
				})
			}),
			PreviewImage = createElement("ImageLabel", {
				AnchorPoint = iconAnchorPoint,
				BackgroundTransparency = 1,
				Position = iconPosition,
				Size = iconSize,
				Image = formatImage(icon), -- inferred equivalent call
				ScaleType = Enum.ScaleType.Fit
			}, {
				UIScale = createElement("UIScale", { Scale = props.sequence.iconScale })
			}),
			ProductTitle = createElement(TextLabel, {
				Name = "ProductTitle",
				Size = v2.productLabelSize,
				Position = v2.productLabelPosition,
				AnchorPoint = Vector2.new(0, 0),
				BackgroundTransparency = 1,
				Text = product.productName or "Product",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				FontWeight = "Bold",
				StrokeThickness = 0.125,
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 9
			}, {}),
			SubLabelTitle = 0
		}

		local subLabelTitle = {
			Name = "SubLabelTitle",
			Size = v2.subLabelSize,
			Position = v2.subLabelPosition,
			AnchorPoint = Vector2.new(0, 0),
			BackgroundTransparency = 1,
			Text = 0,
			TextColor3 = 0,
			TextTransparency = 0.2,
			FontWeight = "Bold",
			StrokeThickness = 0.125,
			TextWrapped = true,
			TextScaled = true,
			StrokeSizingMode = 0,
			TextXAlignment = 0,
			ZIndex = 9
		}
		local text3

		if owned and product.subText then
			text3 = string.gsub(product.subText, "Unlocks%.%.%.$", "Unlocked")
		else
			text3 = product.subText or ""
		end

		subLabelTitle.Text = text3

		subLabelTitle.TextColor3 = Color3.fromRGB(255, 255, 255)

		subLabelTitle.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		subLabelTitle.TextXAlignment = Enum.TextXAlignment.Left
		v11.SubLabelTitle = createElement(TextLabel, subLabelTitle, {})
		thirdsContentFrame = createElement("Frame", v10, v11)
	end

	v9.ThirdsContentFrame = thirdsContentFrame

	local v10 = {
		AnchorPoint = v2.purchaseButtonAnchorPoint,
		Size = v2.purchaseButtonSize,
		Position = v2.purchaseButtonPosition,
		BackgroundTransparency = 1,
		ZIndex = 9
	}

	local v11 = {
		UIListLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = v2.purchaseButtonAlignment,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0.035, 0)
		}),
		RobuxButton = 0,
		GiftButton = 0
	}

	local v12 = {
		size = UDim2.fromScale(0.25, 1),
		textSize = 20,
		text = text,
		layoutOrder = 1,
		color = 0,
		disabled = 0,
		dontScale = true,
		dontUseRatio = true,
		scaleMultiplier = 0.5,
		zIndex = 5,
		onClick = 0
	}
	local color2

	if owned then
		color2 = Color3.fromRGB(90, 90, 90)
	else
		color2 = Color3.fromRGB(10, 220, 80)
	end

	v12.color = color2
	v12.disabled = owned

	function v12.onClick()
		if product.purchase then
			product.purchase()
		end
	end

	v11.RobuxButton = createElement(Button, v12)

	v11.GiftButton = product.giftId and createElement(Button, {
		aspectRatio = 1,
		size = UDim2.fromScale(0.25, 1),
		icon = Icons.Gift,
		iconSize = UDim2.fromScale(1, 1),
		text = "",
		color = Color3.fromRGB(10, 220, 80),
		layoutOrder = 2,
		dontScale = true,
		dontUseRatio = true,
		scaleMultiplier = 0.5,
		zIndex = 5,
		onClick = function()
			ViewController:setView(`GiftProduct:{product.giftId}`)
		end,
		padding = {
			top = UDim.new(0, 0),
			bottom = UDim.new(0, 0),
			left = UDim.new(0, 0),
			right = UDim.new(0, 0)
		}
	}) or nil
	v9.PurchaseButtons = createElement("Frame", v10, v11)
	return createElement("Frame", v8, v9)
end

return memo(ShopProduct_Gamepass)