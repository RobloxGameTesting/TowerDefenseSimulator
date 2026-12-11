local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local InventoryContext = require(ReplicatedStorage.Client.Interfaces.Contexts.InventoryContext)
local Loading = require(ReplicatedStorage.Client.Interfaces.Universal.Views.Loading)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
local React = require(ReplicatedStorage.Shared.UI.React)
local ShopRevamp = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.ShopRevamp)
local ShopPurchase = require(ReplicatedStorage.Client.Interfaces.Lobby.Utility.ShopPurchase)
local ShopifyPurchase = require(ReplicatedStorage.Client.Interfaces.Lobby.Utility.ShopifyPurchase)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)
local useCache = require(Hooks.useCache)
local useMediaQuery = require(Hooks.useMediaQuery)
local useMerchStore = require(Hooks.useMerchStore)
local useMerchStoreEnabled = require(Hooks.useMerchStoreEnabled)
local usePlayerReplicator = require(Hooks.usePlayerReplicator)
local useReplicatorValue = require(Hooks.useReplicatorValue)
local useShopData = require(Hooks.useShopData)
local useShopMarketplaceData = require(Hooks.useShopMarketplaceData)
local useViewEnabled = require(Hooks.useViewEnabled)
local useViewEvent = require(Hooks.useViewEvent)

local createElement = React.createElement
local useCallback = React.useCallback
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState

local function ShopView(props)
	local v = not useMediaQuery("large")
	local v2 = useShopData()
	local coins = useCache("Values.Coins", 0)
	local gems = useCache("Values.Gems", 0)
	local v3 = useCache("Values.Level", 0)
	local v4 = useCache("Inventory.Troops", {})
	local v5 = useReplicatorValue(usePlayerReplicator(), "VIPPlusSubscribed", false)

	local template, marketplaceData = useShopMarketplaceData(v2.template, v2.items, v4, v5 == true)
	local v6 = useMerchStoreEnabled()
	local v7, v8 = useMerchStore(v6)

	local v9, v10 = useViewEnabled("Shop")
	local v11 = useRef(0)
	local v12 = useRef(0)
	local state, setState = useState(nil)

	local v13 = useCallback(function(title)
		if type(title) ~= "string" or title == "" then
			return
		end

		v12.current += 1
		setState({ id = v12.current, title = title })
	end, {})
	useViewEvent("Shop", "Select", v13, { v13 })

	local onSectionRequestHandled = useCallback(function(p: number)
		setState(function(p2)
			return if not (p2 and p2.id == p) then p2 else nil
		end)
	end, {})

	local onClose = useCallback(function()
		v11.current = 0
		setState(nil)
		v10("Hotbar")
	end, { v10 })

	useEffect(function()
		if v9 and v7 then
			v8.fetch()
		end
	end, { v9, v7, v8.fetch })

	local onPrompt = useCallback(function(p: string)
		ShopifyPurchase.prompt(p, v6 and v7)
	end, { v6, v7 })

	local onScrollPositionChanged = useCallback(function(current: number)
		v11.current = current
	end, {})

	local onUnlockRequirementClick = useCallback(function(_: string)
		if v3 < 25 then
			Notification.Error("You must be level 25 or higher to access Special Modes.")
		else
			ViewController:getEmitter("MatchmakingPrompt"):Emit("Show", "Special Modes", nil, "Difficulty")
		end
	end, { v3 })

	useEffect(function()
		if not v9 then
			return
		end

		local screen = props.screen
		local ignoreGuiInset = screen and screen.IgnoreGuiInset
		local screenInsets = screen and screen.ScreenInsets
		local clipToDeviceSafeArea = screen and screen.ClipToDeviceSafeArea

		if props.setScreenInsets then
			props.setScreenInsets(Enum.ScreenInsets.None)
		end

		if v then
			if props.setIgnoreGuiInset then
				props.setIgnoreGuiInset(true)
			end

			if screen then
				screen.ClipToDeviceSafeArea = false
			end
		end

		return function()
			if props.setScreenInsets and screenInsets ~= nil then
				props.setScreenInsets(screenInsets)
			end

			if v and props.setIgnoreGuiInset and ignoreGuiInset ~= nil then
				props.setIgnoreGuiInset(ignoreGuiInset)
			end

			if v and screen and screen.Parent and clipToDeviceSafeArea ~= nil then
				screen.ClipToDeviceSafeArea = clipToDeviceSafeArea
			end
		end
	end, { v, v9, props.screen, props.setIgnoreGuiInset, props.setScreenInsets })

	if not v9 then
		return nil
	end

	if v2.loading then
		return createElement(Loading, { visible = true })
	end

	return createElement(InventoryContext.inventoryProvider, {}, {
		shop = createElement(ShopRevamp, {
			onClose = onClose,
			initialScrollPosition = v11.current,
			onScrollPositionChanged = onScrollPositionChanged,
			sectionRequest = state,
			onSectionRequestHandled = onSectionRequestHandled,
			template = template,
			items = v2.items,
			marketplaceData = marketplaceData,
			merch = {
				enabled = v6 and v7,
				loading = v8.loading,
				products = v8.products,
				onPrompt = onPrompt
			},
			createPurchaseHandler = ShopPurchase.createHandler,
			onUnlockRequirementClick = onUnlockRequirementClick,
			state = { coins = coins, gems = gems }
		})
	})
end

return ShopView