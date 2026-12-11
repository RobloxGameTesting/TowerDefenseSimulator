local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local Radio = require(ReplicatedStorage.Client.Interfaces.Game.Components.Radio)
local React = require(ReplicatedStorage.Shared.UI.React)
local useNetworkCall = require(Hooks.useNetworkCall)
local useNetworkEvent = require(Hooks.useNetworkEvent)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)

local createElement = React.createElement
local useState = React.useState
local memo = React.memo(function()
	local state, setState = useState(false)
	local state2, setState2 = useState(nil)
	local state3, setState3 = useState(true)

	local v = useSound("Radio Correct")
	local v2 = useSound("Radio Incorrect")

	local function fn() -- 1 equivalent call inferred from this helper
		setState2(UDim2.fromScale(0.5, 1.5))
		task.delay(0.5, function()
			setState(false)
		end)
	end

	useNetworkEvent("Outpost32Map", "PromptRadio", function()
		setState(true)
	end)

	local v3 = useNetworkCall("Outpost32Map")

	if state then
		return createElement(Radio, {
			Position = state2,
			onClose = function()
				fn() -- inferred equivalent call
				v3("CloseRadio")
			end,
			onSend = function(value, callback, callback2)
				if not state3 then
					return
				end

				local lower = value:gsub("%s+", ""):gsub("%W", ""):lower()

				if lower == "" then
					v2()
					callback()
				elseif lower == "operationice" then
					v3("RadioPassword", value)
					callback2()
					setState3(false)
					v()
					task.delay(2.9, fn)
				else
					v2()
					callback()
				end
			end
		})
	end

	return nil
end)

return function(_)
	if workspace.Type.Value == "Game" then
		return createElement(memo)
	end

	return nil
end