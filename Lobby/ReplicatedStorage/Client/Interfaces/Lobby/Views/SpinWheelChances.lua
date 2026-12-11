local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local module = require("../Components/SpinWheelChances/Disclosure")
local React = require(ReplicatedStorage.Shared.UI.React)
local module2 = require("../Components/SpinWheelChances/ShopPanel")
local useFFlag = require(ReplicatedStorage.Client.Interfaces.Hooks.useFFlag)
local usePolicies = require(ReplicatedStorage.Client.Interfaces.Hooks.usePolicies)
local useTagged = require(ReplicatedStorage.Client.Interfaces.Hooks.useTagged)
local useViewEnabled = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewEnabled)
local useViewEvent = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewEvent)

local createElement = React.createElement
local memo = React.memo

local LocalPlayer = Players.LocalPlayer

local function getShownRewardKeys()
	local dailySpinShownRewardKeys = LocalPlayer:GetAttribute("DailySpinShownRewardKeys")

	if typeof(dailySpinShownRewardKeys) ~= "string" then
		return nil
	end

	local success, result = pcall(function()
		return HttpService:JSONDecode(dailySpinShownRewardKeys)
	end)

	return if success and typeof(result) == "table" then result else nil
end

return memo(function(p)
	if p.setDisplayOrder then
		p.setDisplayOrder(2001)
	end

	local v, v2 = usePolicies()
	local v3 = useFFlag("daily.disabled", false)
	local v4 = useFFlag("daily.spin", true)
	local v5 = useTagged("ChancesFrame")
	local v6 = useTagged("ChancesModel")
	local ref = React.useRef({})
	local v7, v8 = useViewEnabled("SpinWheelChances")
	local state, setState = React.useState(getShownRewardKeys)
	local ref2 = React.useRef("Shop")

	local v9 = not v and v2.ArePaidRandomItemsRestricted == true

	useViewEvent("SpinWheelChances", "Open", function(value: string?)
		ref2.current = value or "Shop"
	end, {})

	React.useLayoutEffect(function()
		for _, v10 in v6 do
			ref.current[v10] = true
		end

		for k in ref.current do
			local parent

			if v9 then
				parent = workspace
			end

			k.Parent = parent
		end
	end, { v9, v6 })

	React.useEffect(function()
		local dailySpinShownRewardKeysChangedConnection = LocalPlayer:GetAttributeChangedSignal("DailySpinShownRewardKeys"):Connect(function()
			setState(getShownRewardKeys())
		end)

		setState(getShownRewardKeys())

		return function()
			dailySpinShownRewardKeysChangedConnection:Disconnect()
		end
	end, {})

	if workspace.Type.Value ~= "Lobby" or v3 or not (v4 and v9) then
		return nil
	end

	local children = {}

	for k, part in v5 do
		if part:IsA("BasePart") then
			children[`ChancesFrame_{k}`] = createElement(module, {
				part = part,
				shownRewardKeys = state
			})
		end
	end

	if v7 then
		children.ShopPanel = createElement(module2, {
			OnClose = function()
				v8(ref2.current or "Shop")
			end
		})
	end

	return createElement(React.Fragment, {}, children)
end)