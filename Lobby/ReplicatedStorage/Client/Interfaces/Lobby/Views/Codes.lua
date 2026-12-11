local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CodesPrompt = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Codes.CodesPrompt)
local Network = require(ReplicatedStorage.Shared.Modules.Network)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
local React = require(ReplicatedStorage.Shared.UI.React)

local RedeemFeedback = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Codes.RedeemFeedback)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useViewEnabled = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewEnabled)

local createElement = React.createElement
local useCallback = React.useCallback
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState

local channel = Network.Channel("Codes")

local function CodesView()
	local visible = useViewEnabled("Codes")
	local state, setState = useState("")
	local state2, setState2 = useState(false)

	local v = useRef(false)
	local v2 = useRef(true)

	local playClick = useSound("Click", true)
	local v3 = useSound("Error", true)
	local v4 = useSound("Twitter", true)

	useEffect(function()
		v2.current = true

		return function()
			v2.current = false
		end
	end, {})

	local v5 = useCallback(function(p)
		Notification.Create({ Text = p.message })

		if p.sound == "Twitter" then
			v4()
		else
			v3()
		end
	end, { v3, v4 })

	return createElement(CodesPrompt, {
		visible = visible,
		code = state,
		redeeming = state2,
		onCodeChanged = setState,
		onRedeem = useCallback(function(p: string)
			if v.current then
				return
			end

			if RedeemFeedback.isEmpty(p) then
				v5(RedeemFeedback.forEmptyCode())
				return
			end

			v.current = true
			setState2(true)

			task.spawn(function()
				local success, result = pcall(channel.InvokeServer, channel, "Redeem", p)
				v.current = false

				if not v2.current then
					return
				end

				setState2(false)

				if not success then
					warn(`Code redeem request failed: {result}`)
					return
				end

				local v6 = RedeemFeedback.forStatus(result)

				if v6 then
					v5(v6)
				end
			end)
		end, { v5 }),
		onClose = useCallback(function()
			ViewController:setView("Hotbar")
		end, {}),
		playClick = playClick
	})
end

return CodesView