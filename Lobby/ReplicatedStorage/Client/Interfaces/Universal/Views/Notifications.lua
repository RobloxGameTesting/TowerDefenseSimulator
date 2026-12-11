local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Client = ReplicatedStorage.Client
local ViewController = Client.Interfaces.LegacyInterface.Controllers.ViewController

local React = require(ReplicatedStorage.Shared.UI.React)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)

local Notifications = require(Client.Interfaces.Universal.Components.Notifications)

local useMemo = React.useMemo
local useEffect = React.useEffect
local createElement = React.createElement

local function playSound(sound: string) -- 3 equivalent calls inferred from this helper
	local sound2 = Sound(sound)

	if sound2 then
		sound2:Play(true)
	end
end

return function()
	local onNotify = useMemo(function()
		return Signal.new()
	end, {})

	useEffect(function()
		local module = require(ViewController)
		local connection = module:getNotificationEmitter():On("notification", function(p)
			if p.sound then
				playSound(p.sound) -- inferred equivalent call
			elseif p.color == Color3.fromRGB(255, 0, 0) then
				playSound("Error") -- inferred equivalent call
			else
				playSound("Notification") -- inferred equivalent call
			end

			onNotify:Fire(p)
		end)

		return function()
			connection:Disconnect()
			onNotify:Destroy()
		end
	end, {})

	return createElement(Notifications, { onNotify = onNotify })
end