local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local Notifications = require(script.Parent.Notifications)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local createElement = React.createElement
local useEffect = React.useEffect
local useMemo = React.useMemo

local v = { Coins = Color3.fromRGB(255, 223, 0), Gems = Color3.fromRGB(0, 170, 255) }

local v2 = { "Coins", "Gems" }

local function render(_)
	local onNotify = useMemo(function()
		return Signal.new()
	end, {})

	useEffect(function()
		local thread = task.spawn(function()
			while true do
				local v3 = v2[math.random(1, #v2)]
				onNotify:Fire({
					text = "This is a <font color=\"rgb(210, 170, 255)\">rich</font> notification!",
					icon = Icons[v3],
					color = v[v3],
					timeout = 5
				})

				task.wait(1)
			end
		end)

		return function()
			onNotify:Destroy()
			task.cancel(thread)
		end
	end, {})

	return createElement(Notifications, { onNotify = onNotify })
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(render), p)

	return function()
		root:unmount()
	end
end