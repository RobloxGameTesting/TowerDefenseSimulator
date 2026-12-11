local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage.Shared
local Client = ReplicatedStorage.Client
local Inventory = Client.Interfaces.Universal.Components.Inventory

require(Shared.Modules.CommerceProductInfo)
local Enum2 = require(Shared.Modules.Enum)
local InventoryContext = require(Client.Interfaces.Contexts.InventoryContext)
local React = require(Shared.UI.React)

local Catalog = require(script.Catalog)
local HudCurrency = require(Client.Interfaces.Lobby.Components.Hud.HudCurrency)
local IconButton = require(Client.Interfaces.Components.IconButton)
local Icons = require(Client.Interfaces.LegacyInterface.Icons)
local MerchLayout = require(script.Components.MerchLayout)
local Navigation = require(Inventory.Navigation)
local NavButton = require(Inventory.NavButton)
local Prompt = require(Client.Interfaces.Universal.Components.Prompt)
local PurchasePrompt = require(Client.Interfaces.Universal.Components.PurchasePrompt)
local ShopNavigation = require(Client.Interfaces.Lobby.Utility.ShopNavigation)
local ShopPanel = require(Client.Interfaces.Lobby.Components.SpinWheelChances.ShopPanel)
require(Shared.Types.ShopTypes)

local arePaidRandomItemsRestricted = require(Client.Interfaces.Lobby.Utility.arePaidRandomItemsRestricted)

local createElement = React.createElement
local useBinding = React.useBinding
local useCallback = React.useCallback
local useEffect = React.useEffect
local useMemo = React.useMemo
local useRef = React.useRef
local useState = React.useState
local memo = React.memo
local useAttribute = require(Client.Interfaces.Hooks.useAttribute)
local useCache = require(Client.Interfaces.Hooks.useCache)
local useMediaQuery = require(Client.Interfaces.Hooks.useMediaQuery)

local LocalPlayer = Players.LocalPlayer

local udim = UDim2.fromScale(0.5, 0.97)

local udim2 = UDim2.fromOffset(72, 46)

local udim3 = UDim2.fromScale(0.5, 0.02)
local udim4 = UDim2.fromOffset(532, 58)
local udim5 = UDim2.fromScale(0.98, 0.095)
local udim6 = UDim2.fromOffset(36, 36)
local udim7 = UDim2.fromScale(0.045, 0.045)

local function toggleFlag(setState, p: string) -- 3 equivalent calls inferred from this helper
	setState(function(p2)
		local clone = table.clone(p2)
		clone[p] = not clone[p]
		return clone
	end)
end

local function Shop(props)
	local v = useMediaQuery("large")
	local v2

	if props.compact == nil then
		v2 = not v
	else
		v2 = props.compact
	end

	local v3 = useRef(nil)
	local v4 = useRef(false)
	local v5 = useRef({})
	local v6, v7 = useBinding(nil)
	local state, setState = useState(Vector2.zero)
	local state2, setState2 = useState({})
	local state3, setState3 = useState(MerchLayout.DEFAULT_VISIBLE_ROWS)
	local state4, setState4 = useState({})
	local state5, setState5 = useState({})
	local inventory = InventoryContext.useInventory()
	local towerExp = useCache("TowerExp", {})
	local sandboxAccess = useAttribute(LocalPlayer, "SandboxAccess", false) == true
	local state6, setState6 = useState(false)
	local state7, setState7 = useState(false)
	local v8 = math.max(props.initialScrollPosition or 0, 0)

	local coins = props.state and props.state.coins or 0
	local gems = props.state and props.state.gems or 0

	useEffect(function()
		local v9 = false

		task.spawn(function()
			local v10 = arePaidRandomItemsRestricted()

			if not v9 then
				setState6(v10)
			end
		end)

		return function()
			v9 = true
		end
	end, {})

	local onSpinTicketPreview = useCallback(function()
		setState7(true)
	end, {})

	local v9 = useCallback(function()
		setState7(false)
	end, {})

	local v10 = useMemo(function()
		return Catalog.createSectionSpecs(props.template or {})
	end, { props.template })

	local sectionSpecs = useMemo(function()
		local result = {}
		local v11 = false
		local v12 = not (props.merch == nil) and props.merch.enabled
		local v13 = {
			key = "Merch",
			title = "Merch",
			icon = 138497422942213,
			isMerch = true,
			components = {},
			itemsPerRow = 2,
			shopProductSize = Enum2.ShopProductSize.Card
		}

		for _, v14 in v10 do
			if v14.title ~= "Towers" or Catalog.hasAvailableTowerProducts(v14, props.items or {}, inventory) then
				table.insert(result, v14)
			end

			if not (v14.title == "Passes" and v12) then
				continue
			end

			table.insert(result, v13)
			v11 = true
		end

		if v12 and not v11 then
			table.insert(result, v13)
		end

		return result
	end, {
		v10,
		props.items,
		props.merch and props.merch.enabled,
		inventory
	})

	local onShowMore = useCallback(function(p: string)
		toggleFlag(setState2, p) -- inferred equivalent call
	end, {})

	local onToggleSubsection = useCallback(function(p: string)
		toggleFlag(setState5, p) -- inferred equivalent call
	end, {})

	local onShowMoreSubsection = useCallback(function(p: string)
		toggleFlag(setState4, p) -- inferred equivalent call
	end, {})

	local v11 = useCallback(function(p: string)
		local current = v3.current

		if not current then
			return
		end

		local scrollOffset = ShopNavigation.findScrollOffset(v5.current, p)

		if not scrollOffset then
			return
		end

		local tween = TweenService:Create(
			current,
			TweenInfo.new(0.45, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
			{
				CanvasPosition = Vector2.new(0, (math.clamp(scrollOffset, 0, 1e999)))
			}
		)

		tween:Play()

		return tween
	end, {})

	local v12 = useCallback(function(p: number)
		local v12 = sectionSpecs[1] and sectionSpecs[1].title or nil

		local v13 = p + 30
		local v14 = -1e999

		for _, v15 in v5.current do
			if not (v15.sectionTitle and v15.offset <= v13 and v14 <= v15.offset) then
				continue
			end

			v12 = v15.sectionTitle
			v14 = v15.offset
		end

		if v6:getValue() ~= v12 then
			v7(v12)
		end
	end, { sectionSpecs })
	local v13 = useCallback(function(p: number)
		v12(p)

		if props.onScrollPositionChanged then
			props.onScrollPositionChanged(p)
		end
	end, { props, v12 })

	useEffect(function()
		if v4.current or state.X <= 0 or state.Y <= 0 then
			return
		end

		if props.sectionRequest then
			v4.current = true
			return
		end

		local flag = false
		task.defer(function()
			if flag then
				return
			end

			local current = v3.current

			if not current then
				return
			end

			current.CanvasPosition = Vector2.new(0, v8)
			v4.current = true
		end)

		return function()
			flag = true
		end
	end, { state, v8, props.sectionRequest })

	useEffect(function()
		local sectionRequest = props.sectionRequest

		if not sectionRequest or state.X <= 0 or state.Y <= 0 then
			return
		end

		local v14 = v11(sectionRequest.title)

		if not v14 then
			return
		end

		local completedConnection = v14.Completed:Connect(function(p)
			if p == Enum.PlaybackState.Completed and props.onSectionRequestHandled then
				props.onSectionRequestHandled(sectionRequest.id)
			end
		end)

		return function()
			completedConnection:Disconnect()
			v14:Cancel()
		end
	end, { state, props.onSectionRequestHandled, props.sectionRequest, v11, sectionSpecs })

	useEffect(function()
		v7(sectionSpecs[1] and sectionSpecs[1].title or nil)
	end, { sectionSpecs })

	local children = {}

	for k, v14 in sectionSpecs do
		children[`{v14.key}Button`] = createElement(NavButton, {
			icon = v14.icon or "",
			title = v14.title,
			layoutOrder = k,
			buttonSize = v2 and 0.7 or nil,
			size = v2 and udim2 or nil,
			enabled = v6:map(function(p): boolean
				return v14.title == p
			end),
			onClick = function()
				if v14.title == v6:getValue() then
					return
				end

				v11(v14.title)
			end
		})
	end

	if not v2 then
		children.otherChildren = {
			aspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 0.26 })
		}
	end

	return createElement(PurchasePrompt, {
		render = function(purchasePrompt)
			local shopRows = Catalog.buildShopRows({
				sectionSpecs = sectionSpecs,
				items = props.items or {},
				marketplaceData = props.marketplaceData or {},
				merch = props.merch,
				inventory = inventory,
				towerExp = towerExp,
				entitlements = { SandboxAccess = sandboxAccess },
				expandedSections = state2,
				visibleMerchRows = state3,
				expandedSubsections = state4,
				collapsedSubsections = state5,
				onShowMore = onShowMore,
				onShowMoreMerch = setState3,
				onToggleSubsection = onToggleSubsection,
				onShowMoreSubsection = onShowMoreSubsection,
				purchasePrompt = purchasePrompt,
				createPurchaseHandler = props.createPurchaseHandler,
				onUnlockRequirementClick = props.onUnlockRequirementClick,
				showSpinTicketPreview = state6,
				onSpinTicketPreview = onSpinTicketPreview,
				scrollingFrameRef = v3
			}, state)

			v5.current = shopRows
			local v14 = v2 and 78 or 0
			local children2 = {}

			for _, shopRow in shopRows do
				children2[shopRow.key] = createElement("Frame", {
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.5, 0) + UDim2.fromOffset(-state.X / 2, shopRow.offset + v14),
					Size = UDim2.fromOffset(state.X, shopRow.height)
				}, { Content = shopRow.element })
			end

			local shopRow = shopRows[#shopRows]

			local v15 = v14 + (shopRow and shopRow.offset + shopRow.height or 0)

			local fragment = React.Fragment
			local children3 = {
				SpinTicketPreviewPrompt = state7 and createElement(Prompt, {
					actions = {},
					content = createElement(ShopPanel, { OnClose = v9 }),
					description = "",
					items = {},
					onModalClicked = v9,
					title = ""
				}) or nil,
				CameraModal = createElement("TextButton", {
					AutoButtonColor = false,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Modal = true,
					Selectable = false,
					Size = UDim2.fromScale(1, 1),
					Text = "",
					ZIndex = -1
				}),
				DimBackground = createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(0, 0, 0),
					BackgroundTransparency = 0.25,
					BorderSizePixel = 0,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(1, 1),
					ZIndex = 0
				}),
				CurrencyHolder = 0,
				ShopFrame = 0
			}
			local anchorPoint

			if v2 then
				anchorPoint = Vector2.new(0.5, 1)
			else
				anchorPoint = Vector2.new(1, 0)
			end

			local automaticSize

			if v2 then
				automaticSize = Enum.AutomaticSize.X
			else
				automaticSize = Enum.AutomaticSize.None
			end

			local position

			if v2 then
				position = udim
			else
				position = UDim2.fromScale(0.95, 0.1)
			end

			local size

			if v2 then
				size = UDim2.fromOffset(0, 50)
			else
				size = UDim2.fromScale(0.07, 0.07)
			end

			local fillDirection

			if v2 then
				fillDirection = Enum.FillDirection.Horizontal
			else
				fillDirection = Enum.FillDirection.Vertical
			end

			local v16 = {
				FillDirection = fillDirection,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = 0,
				VerticalAlignment = 0,
				Padding = 0
			}
			local horizontalAlignment

			if v2 then
				horizontalAlignment = Enum.HorizontalAlignment.Center
			else
				horizontalAlignment = Enum.HorizontalAlignment.Right
			end

			v16.HorizontalAlignment = horizontalAlignment
			local verticalAlignment

			if v2 then
				verticalAlignment = Enum.VerticalAlignment.Center
			else
				verticalAlignment = Enum.VerticalAlignment.Top
			end

			v16.VerticalAlignment = verticalAlignment
			local padding

			if v2 then
				padding = UDim.new(0, 24)
			else
				padding = UDim.new(0.08, 0)
			end

			v16.Padding = padding
			local children4 = {
				UIListLayout = createElement("UIListLayout", v16),
				CoinsLabel = 0,
				GemsLabel = 0
			}

			local v17 = {
				currency = coins,
				Size = 0,
				AutomaticSize = 0,
				AnchorPoint = 0,
				icon = 0,
				name = "Coins",
				phone = 0,
				textScale = 0,
				LayoutOrder = 0,
				getExtra = true,
				onExtraClick = 0
			}
			local size2

			if v2 then
				size2 = UDim2.fromOffset(0, 50)
			else
				size2 = UDim2.fromScale(0, 0.8)
			end

			v17.Size = size2

			v17.AutomaticSize = Enum.AutomaticSize.X
			v17.AnchorPoint = Vector2.new(0.5, 0.5)
			v17.icon = Icons.Coins

			v17.phone = v2
			v17.textScale = v2 and 1.5 or nil

			function v17.onExtraClick()
				local currencySection = ShopNavigation.getCurrencySection("Coins")

				if currencySection then
					v11(currencySection)
				end
			end

			children4.CoinsLabel = createElement(HudCurrency, v17)

			local v18 = {
				currency = gems,
				Size = 0,
				AutomaticSize = 0,
				AnchorPoint = 0,
				icon = 0,
				name = "Gems",
				phone = 0,
				textScale = 0,
				LayoutOrder = 1,
				getExtra = true,
				onExtraClick = 0,
				textColor = 0,
				textStrokeColor = 0
			}
			local size3

			if v2 then
				size3 = UDim2.fromOffset(0, 50)
			else
				size3 = UDim2.fromScale(0, 0.8)
			end

			v18.Size = size3

			v18.AutomaticSize = Enum.AutomaticSize.X
			v18.AnchorPoint = Vector2.new(0.5, 0.5)
			v18.icon = Icons.Gems

			v18.phone = v2
			v18.textScale = v2 and 1.5 or nil

			function v18.onExtraClick()
				local currencySection = ShopNavigation.getCurrencySection("Gems")

				if currencySection then
					v11(currencySection)
				end
			end

			v18.textColor = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(244, 201, 246)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(235, 100, 234))
			})

			v18.textStrokeColor = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(107, 36, 94)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(102, 38, 99))
			})
			children4.GemsLabel = createElement(HudCurrency, v18)
			children3.CurrencyHolder = createElement("Frame", {
				AnchorPoint = anchorPoint,
				AutomaticSize = automaticSize,
				BackgroundTransparency = 1,
				Position = position,
				Size = size,
				ZIndex = 2
			}, children4)

			local v19 = {
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(0.5, 1),
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = 1
			}
			local uiAspectRatioConstraint

			if not v2 then
				uiAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
					AspectRatio = 0.9
				}) or nil
			end

			local position2

			if v2 then
				position2 = udim5
			else
				position2 = UDim2.fromScale(1.125, 0.05)
			end

			local size4 = if v2 then udim6 else udim7
			local children5 = {
				UIAspectRatioConstraint = uiAspectRatioConstraint,
				CloseButton = createElement(IconButton, {
					Position = position2,
					Size = size4,
					AspectRatio = 1,
					AnchorPoint = Vector2.new(1, 0.5),
					Color = Color3.fromRGB(255, 60, 60),
					Clicked = props.onClose,
					ZIndex = 2
				}),
				NavBar = 0,
				ContentFrame = 0
			}
			local anchorPoint2

			if v2 then
				anchorPoint2 = Vector2.new(0.5, 0)
			else
				anchorPoint2 = Vector2.new(1, 0.5)
			end

			local position3

			if v2 then
				position3 = udim3
			else
				position3 = UDim2.fromScale(-0.15, 0.5)
			end

			local size5

			if v2 then
				size5 = udim4
			else
				size5 = UDim2.fromScale(1, 0) + UDim2.fromOffset(0, 100)
			end

			local v20 = {
				anchorPoint = anchorPoint2,
				position = position3,
				size = size5,
				flipped = not v2,
				childPadding = 0,
				cornerRadius = 0,
				paddingX = 0,
				paddingY = 0,
				unscaled = 0,
				padding = 0
			}
			local childPadding

			if v2 then
				childPadding = UDim.new(0, -8)
			else
				childPadding = UDim.new(0, 25)
			end

			v20.childPadding = childPadding
			v20.cornerRadius = UDim.new(0.3, 0)
			v20.paddingX = v2 and 0 or nil
			v20.paddingY = v2 and 0 or nil
			v20.unscaled = v2
			local padding2 = {
				left = v2 and UDim.new(0, 5) or nil,
				right = v2 and UDim.new(0, 5) or nil,
				top = 0,
				bottom = 0
			}
			local top

			if v2 then
				top = UDim.new(0, 4)
			else
				top = UDim.new(0, -4)
			end

			padding2.top = top
			local bottom

			if v2 then
				bottom = UDim.new(0, 4)
			else
				bottom = UDim.new(0, -4)
			end

			padding2.bottom = bottom
			v20.padding = padding2
			children5.NavBar = createElement(Navigation, v20, children)

			local v21 = {}
			v21.Active = true
			v21.AnchorPoint = Vector2.new(0.5, 0)
			v21.BackgroundTransparency = 1
			v21.BorderSizePixel = 0
			v21.CanvasSize = UDim2.fromOffset(0, v15)
			v21.Position = UDim2.fromScale(0.5, 0)
			v21.ScrollBarThickness = 0
			v21.ScrollingDirection = Enum.ScrollingDirection.Y
			local size6

			if v2 then
				size6 = UDim2.fromScale(0.9, 1)
			else
				size6 = UDim2.fromScale(2, 1.2)
			end

			v21.Size = size6
			v21.ref = v3
			v21[React.Change.AbsoluteWindowSize] = function(p)
				local absoluteWindowSize = p.AbsoluteWindowSize
				local v22

				if v2 then
					v22 = absoluteWindowSize.X * 1.15
				else
					v22 = absoluteWindowSize.X * 0.7
				end

				local v23

				if v2 then
					v23 = absoluteWindowSize.Y * 2.5
				else
					v23 = absoluteWindowSize.Y
				end

				setState(Vector2.new(v22, v23))
			end
			v21[React.Change.CanvasPosition] = function(p)
				v13(p.CanvasPosition.Y)
			end

			children5.ContentFrame = createElement("ScrollingFrame", v21, children2)
			children3.ShopFrame = createElement("Frame", v19, children5)
			return createElement(fragment, nil, children3)
		end
	})
end

return memo(Shop)