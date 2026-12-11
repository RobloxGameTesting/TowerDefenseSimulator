local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local parent = script.Parent.Parent.Parent
local controllers = parent.Controllers
local Shared = ReplicatedStorage.Shared
local Shared2 = ReplicatedStorage.Client.Interfaces.Stores.Shared

local Comma = require(Shared.UI.Comma)

local CurrencyBar = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Hotbar.CurrencyBar)
local HotbarCurrencyStore = require(Shared2.HotbarCurrencyStore)
local Icons = require(parent.Icons)
local PlayerController = require(controllers.PlayerController)
local PlayerStatsStore = require(Shared2.PlayerStatsStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local ScreenStore = require(Shared2.ScreenStore)
local ViewController = require(controllers.ViewController)
local ViewStateStore = require(Shared2.ViewStateStore)

local createElement = React.createElement
local useEffect = React.useEffect

local flag = false

local function asNumber(value) -- 7 equivalent calls inferred from this helper
	return if type(value) == "number" then value else 0
end

local function getDefaultPosition(flag2: boolean) -- 2 equivalent calls inferred from this helper
	return UDim2.new(0.5, 0, 0, flag2 and -30 or -26)
end

local function setupHotbarCurrencyBindings()
	if flag then
		return
	end

	flag = true

	local localPlayer = Players.LocalPlayer
	local function syncBatteries() -- 1 equivalent call inferred from this helper
		HotbarCurrencyStore.setBatteries(localPlayer:GetAttribute("Batteries"))
	end

	syncBatteries() -- inferred equivalent call
	localPlayer:GetAttributeChangedSignal("Batteries"):Connect(syncBatteries)

	local kind = workspace:FindFirstChild("Type")
	local v

	if kind == nil then
		v = false
	else
		v = kind:IsA("ValueBase") and kind.Value == "Lobby"
	end

	if not v then
		HotbarCurrencyStore.setSpinWheelShown(false)
		return
	end

	local function syncSpinWheel() -- 1 equivalent call inferred from this helper
		HotbarCurrencyStore.setSpinWheelShown(localPlayer:GetAttribute("DailySpinShown") == true)
	end

	syncSpinWheel() -- inferred equivalent call
	localPlayer:GetAttributeChangedSignal("DailySpinShown"):Connect(syncSpinWheel)
end

local function CurrencyContainer(props)
	local v = ReactCharm.useSignalState(HotbarCurrencyStore.getState)
	local v2 = ReactCharm.useSignalState(PlayerStatsStore.getState)
	local v3 = ReactCharm.useSignalState(ScreenStore.getState)
	local v4 = ReactCharm.useSignalState(ViewStateStore.getState).currentView == "Shop"
	local spinWheelShown = v.spinWheelShown == true
	local v5 = not v4 and spinWheelShown
	local visible = v4 or spinWheelShown
	local batteries = v.batteries
	local baseValue = asNumber(v2.gems) -- inferred equivalent call
	local baseValue2 = asNumber(v2.coins) -- inferred equivalent call
	local baseValue3 = asNumber(v2.revivetickets) -- inferred equivalent call
	local baseValue4 = asNumber(v2.spintickets) -- inferred equivalent call
	local baseValue5 = asNumber(v2.timescaletickets) -- inferred equivalent call

	local v6 = props.gemsVisible

	if v6 == nil then
		v6 = asNumber(v2.level) >= 50 or baseValue > 0 -- inferred equivalent call
	end

	local function gotoPage(value: string?) -- 3 equivalent calls inferred from this helper
		if props.disableShop then
			return
		end

		ViewController:getEmitter("Shop"):Emit("Select", value or "Credits")
		ViewController:setView("Shop")
	end

	useEffect(function()
		props.host.Visible = visible
	end, { props.host, visible })

	useEffect(function()
		if props.disableShop then
			return
		end

		props.host.Position = getDefaultPosition(v3.isMobile) -- inferred equivalent call
	end, { props.disableShop, props.host, v3.isMobile })

	return createElement(CurrencyBar, {
		isMobile = v3.isMobile,
		items = {
			{
				key = "gems",
				amount = Comma(baseValue),
				baseValue = baseValue,
				hideBuyButton = props.hideBuyIcons,
				icon = Icons.Gems,
				layoutOrder = 1,
				onClicked = function()
					gotoPage() -- inferred equivalent call
				end,
				onlyShowOnChange = props.onlyShowOnChange,
				visible = not v5 and v6
			},
			{
				key = "coins",
				amount = Comma(baseValue2),
				baseValue = baseValue2,
				hideBuyButton = props.hideBuyIcons,
				icon = Icons.Coins,
				layoutOrder = 2,
				onClicked = function()
					gotoPage() -- inferred equivalent call
				end,
				onlyShowOnChange = props.onlyShowOnChange,
				visible = not (v5 or props.hideCoins)
			},
			{
				key = "battery",
				amount = Comma(asNumber(batteries)), -- inferred equivalent call
				baseValue = batteries,
				hideBuyButton = props.hideBuyIcons,
				icon = Icons.Battery,
				layoutOrder = 3,
				onClicked = function()
					gotoPage() -- inferred equivalent call
				end,
				onlyShowOnChange = true,
				visible = batteries ~= nil
			},
			{
				key = "timescale",
				amount = Comma(baseValue5),
				baseValue = baseValue5,
				hideBuyButton = props.hideBuyIcons,
				icon = Icons.Timescale,
				layoutOrder = 5,
				onClicked = function()
					if props.disableShop then
						return
					end

					ViewController:getEmitter("Shop"):Emit("Select", "Tickets")
					ViewController:setView("Shop")
				end,
				onlyShowOnChange = props.onlyShowOnChange,
				visible = not v5 and baseValue5 > 0
			},
			{
				key = "spin",
				amount = Comma(baseValue4),
				baseValue = baseValue4,
				hideBuyButton = props.hideBuyIcons,
				icon = Icons.Spin,
				layoutOrder = 6,
				onClicked = function()
					if props.disableShop then
						return
					end

					ViewController:getEmitter("Shop"):Emit("Select", "Tickets")
					ViewController:setView("Shop")
				end,
				onlyShowOnChange = props.onlyShowOnChange,
				visible = v5 or baseValue4 > 0
			},
			{
				key = "revive",
				amount = Comma(baseValue3),
				baseValue = baseValue3,
				hideBuyButton = props.hideBuyIcons,
				icon = Icons.ReviveTickets,
				layoutOrder = 7,
				onClicked = function()
					if props.disableShop then
						return
					end

					ViewController:getEmitter("Shop"):Emit("Select", "Tickets")
					ViewController:setView("Shop")
				end,
				onlyShowOnChange = props.onlyShowOnChange,
				visible = not v5 and baseValue3 > 0
			}
		}
	})
end

return function(_)
	PlayerController:init()
	setupHotbarCurrencyBindings()

	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	frame.BackgroundTransparency = 1
	frame.Position = getDefaultPosition(ScreenStore.getIsMobile()) -- inferred equivalent call
	frame.Size = UDim2.fromOffset(100, 40)
	frame.Visible = HotbarCurrencyStore.getSpinWheelShown()

	local root = ReactRoblox.createRoot(frame)

	frame.Destroying:Once(function()
		root:unmount()
	end)

	return frame
end