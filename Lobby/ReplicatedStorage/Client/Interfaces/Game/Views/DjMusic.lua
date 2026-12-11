local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DjMusicPrompt = require(ReplicatedStorage.Client.Interfaces.Game.Components.DjMusicPrompt)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local React = require(ReplicatedStorage.Shared.UI.React)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useViewEnabled = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewEnabled)

local createElement = React.createElement
local useCallback = React.useCallback
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState

local channel = Network.Channel("Troops")

local function DjMusicView(p)
	local setDisplayOrder = p.setDisplayOrder
	local visible = useViewEnabled("Music")
	local state, setState = useState("")
	local state2, setState2 = useState(nil)
	local state3, setState3 = useState(false)

	local v = useRef(false)
	local v2 = useRef(true)

	local v3 = useSound("Error")

	useEffect(function()
		setDisplayOrder(10)
	end, { setDisplayOrder })

	useEffect(function()
		v2.current = true

		return function()
			v2.current = false
		end
	end, {})

	return createElement(DjMusicPrompt, {
		visible = visible,
		audioId = state,
		songTitle = state2,
		requesting = state3,
		onAudioIdChanged = setState,
		onPlay = useCallback(function(p2: string)
			if v.current then
				return
			end

			local v4 = tonumber(p2)

			if not v4 then
				v3()
				return
			end

			v.current = true
			setState3(true)

			task.spawn(function()
				local success, result = pcall(channel.InvokeServer, channel, "Execute", {
					Tower = _G.Troop,
					Name = "Music",
					Data = { v4 }
				})
				local v5

				if success and result then
					local success2, productInfo = pcall(MarketplaceService.GetProductInfo, MarketplaceService, v4)
					v5 = not (success2 and productInfo and productInfo.Name) and "Untitled Song" or productInfo.Name
				end

				v.current = false

				if not v2.current then
					return
				end

				setState3(false)

				if v5 then
					setState2(v5)
				else
					v3()
				end
			end)
		end, { v3 }),
		onClose = useCallback(function()
			ViewController:setView("")
		end, {})
	})
end

return DjMusicView