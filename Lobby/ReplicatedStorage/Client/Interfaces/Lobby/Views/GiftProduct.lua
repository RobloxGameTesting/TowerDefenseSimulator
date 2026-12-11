local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
local React = require(ReplicatedStorage.Shared.UI.React)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks
local Components = ReplicatedStorage.Client.Interfaces.Lobby.Components

local BattlepassGift = require(Components.Battlepass.BattlepassGift)

local useMediaQuery = require(Hooks.useMediaQuery)
local useNetworkCall = require(Hooks.useNetworkCall)

local useRef = React.useRef
local useState = React.useState
local useEffect = React.useEffect
local useCallback = React.useCallback
local createElement = React.createElement

local udim = UDim2.fromScale(0.5, 0.95)
local udim2 = UDim2.fromScale(0.2759, 0.475)

return function(p)
	local v = not useMediaQuery("large")
	local v2 = useRef()
	local state, setState = useState(false)
	local state2, setState2 = useState()
	local v3 = useNetworkCall("GiftProduct", true)

	useEffect(function(_)
		return ViewController:onViewChange(function(current)
			local v4 = string.match(current, "GiftProduct:(%d+)")

			if v4 then
				setState2((tonumber(v4)))
				setState(true)
			else
				v2.current = current
				setState(false)
			end
		end)
	end, {})

	local v4 = state and state2
	useEffect(function()
		if not (v and v4 and p.setIgnoreGuiInset) then
			return
		end

		local v5

		if p.screen then
			v5 = p.screen.IgnoreGuiInset
		else
			v5 = false
		end

		p.setIgnoreGuiInset(true)

		return function()
			p.setIgnoreGuiInset(v5)
		end
	end, { v, v4, p.screen, p.setIgnoreGuiInset })

	local onGift = useCallback(function(p2)
		local v5, text = v3("gift", p2, state2)

		if not v5 then
			Notification.Create({ Text = text, Color = Color3.fromRGB(255, 0, 0) })
		end
	end, { state2 })
	local closed = useCallback(function()
		ViewController:setView(v2.current or "Hotbar")
	end, {})

	local v5 = {
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Active = false
	}
	local gift

	if v4 then
		local size = if v then udim else udim2
		gift = createElement(BattlepassGift, {
			Visible = true,
			Size = size,
			onGift = onGift,
			closed = closed
		}) or nil
	end

	return createElement("Frame", v5, { gift = gift })
end