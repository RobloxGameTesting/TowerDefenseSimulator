local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Controllers = ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers

local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)
local ViewController = require(Controllers.ViewController)
local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect
local useCache = require(Hooks.useCache)
local useMemo = React.useMemo
local useRef = React.useRef

local RejoinMatchPopup = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.DisconnectionPenalty.RejoinMatchPopup)

local RestrictedPopup = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.DisconnectionPenalty.RestrictedPopup)

local function mapValueToOffset(p) -- 2 equivalent calls inferred from this helper
	return math.clamp((p - 0) / 30, 0, 1) * 1 + -0.5
end

local function fn(): boolean -- 2 equivalent calls inferred from this helper
	return ViewController:getCurrentView() == "RejoinMatchPopup"
end

local function fn2(): boolean -- 2 equivalent calls inferred from this helper
	return ViewController:getCurrentView() == "RestrictedPopup"
end

return function()
	local v = useCache("DisconnectionPenalty.DisconnectionStart", 0)
	local v2 = useCache("DisconnectionPenalty.PenalizedDuration", 0)
	local v3 = useCache("DisconnectionPenalty.PenalizedStart", 0)

	local timeLeft, v4 = useBinding(0)
	local offset, v5 = useBinding(-0.5)
	local visible, v6 = useBinding(function()
		return fn() -- inferred equivalent call
	end)

	local visible2, v7 = useBinding(function()
		return fn2() -- inferred equivalent call
	end)

	useEffect(function()
		return (ViewController:onViewChange(function(_)
			v6(fn()) -- inferred equivalent call
			v7(fn2()) -- inferred equivalent call
		end))
	end, {})

	local v8 = useRef(nil)
	local v9 = useRef(nil)

	useEffect(function()
		if os.time() - v < 30 then
			return
		end

		if v8.current then
			task.cancel(v8.current)
		end

		v8.current = task.spawn(function()
			v4(v2 - (os.time() - v3))

			while task.wait(1) and os.time() - v3 < v2 do
				v4(v2 - (os.time() - v3))
			end

			v4(0)

			if ViewController:getCurrentView() == "RestrictedPopup" then
				ViewController:setView("Hotbar")
			end
		end)

		return function()
			if v8.current then
				task.cancel(v8.current)
			end
		end
	end, { v2 })

	useEffect(function()
		if v9.current then
			task.cancel(v9.current)
		end

		v9.current = task.spawn(function()
			v5(mapValueToOffset(30 - (os.time() - v))) -- inferred equivalent call

			while task.wait(1) and os.time() - v < 30 do
				v5(mapValueToOffset(30 - (os.time() - v))) -- inferred equivalent call
			end

			v5(-0.5)
		end)

		return function()
			if v9.current then
				task.cancel(v9.current)
			end
		end
	end, { v })

	local function onClose() -- 1 equivalent call inferred from this helper
		ViewController:setView("Hotbar")
	end

	local function onRejoin()
		task.defer(function()
			NewNetwork.Channel("Rejoin"):fireServer("Request")
			onClose() -- inferred equivalent call
		end)
	end

	return createElement("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, {
		RejoinMatchPopup = createElement(RejoinMatchPopup, {
			Visible = visible,
			OnClose = onClose,
			OnRejoin = onRejoin,
			Offset = offset
		}),
		RestrictedPopup = createElement(RestrictedPopup, {
			Visible = visible2,
			OnClose = onClose,
			TimeLeft = timeLeft
		})
	})
end