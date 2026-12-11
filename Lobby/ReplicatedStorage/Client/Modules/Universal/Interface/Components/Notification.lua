local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Client = ReplicatedStorage:WaitForChild("Client")

local Network = require(ReplicatedStorage.Shared.Modules.Network)
local channel = Network.Channel("Notification")

local ViewController = Client.Interfaces.LegacyInterface.Controllers.ViewController

local v = { Default = 6171724661, Income = 5547581690, Health = 6562597552 }

local function resolveIcon(value)
	if typeof(value) == "string" then
		return v[value] or value
	end

	return value
end

local Notification = {
	Create = function(options)
		local v2 = options or {}

		local module = require(ViewController)

		local text = v2.Text or v2.text
		local timeout = v2.Timeout or v2.timeout or v2.Duration or v2.duration
		local color = v2.Color or v2.color
		local v3 = v2.Icon or v2.icon
		v3 = typeof(v3) == "string" and v[v3] or v3

		module:notify(text, timeout, color, v3, v2.Sound or v2.sound)
	end,
	Error = function(p: string, p2: number?)
		local module = require(ViewController)
		module:notifyError(p, p2)
	end
}

channel:On("Create", Notification.Create)
channel:On("Error", Notification.Error)

return Notification