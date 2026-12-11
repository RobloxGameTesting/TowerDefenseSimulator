local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DisconnectionPenaltyController = require(ReplicatedStorage.Client.Controllers.Lobby.DisconnectionPenaltyController)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)
local RejoinPrompt = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.RejoinPrompt)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useViewEnabled = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewEnabled)

local createElement = React.createElement
local useCallback = React.useCallback
local useEffect = React.useEffect

local channel = NewNetwork.Channel("Rejoin")

local function RejoinPromptView()
	local visible = useViewEnabled("Rejoin")

	local playClick = useSound("Click")
	local v = useSound("Woosh")
	local v2 = useSound("Swoosh")
	local v3 = useSound("Redeem")

	useEffect(function()
		local v4 = false

		task.spawn(function()
			local success, result = pcall(channel.invokeServer, channel, "Request")

			if v4 or not (success and result) then
				return
			end

			if DisconnectionPenaltyController.Restricted == "NOT_RESTRICTED" then
				ViewController:queueView("Rejoin")
			end
		end)

		return function()
			v4 = true
		end
	end, {})

	useEffect(function()
		if visible then
			v()
			v2()
		end
	end, { visible, v, v2 })

	local v4 = useCallback(function()
		if ViewController:getCurrentView() == "Rejoin" then
			ViewController:setView("Hotbar")
		end
	end, {})

	return createElement(RejoinPrompt, {
		visible = visible,
		onRejoin = useCallback(function()
			channel:fireServer("Request")
			v3()
			v4()
		end, { v4, v3 }),
		onCancel = useCallback(function()
			channel:fireServer("Cancel")
			v()
			v4()
		end, { v4, v }),
		playClick = playClick
	})
end

return RejoinPromptView