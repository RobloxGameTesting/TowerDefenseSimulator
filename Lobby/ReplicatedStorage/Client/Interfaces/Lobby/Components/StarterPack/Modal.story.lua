local ReplicatedStorage = game:GetService("ReplicatedStorage")

local useReactBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBinding)
local useServerTick = require(ReplicatedStorage.Client.Interfaces.Hooks.useServerTick)

local Modal = require(script.Parent.Modal)
local modal = Modal.Modal
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local function Container()
	local visible = useReactBinding(true)

	local v = useServerTick()
	local v2 = workspace:GetServerTimeNow() + 259200

	return createElement(modal, {
		Visible = visible,
		Duration = v:map(function(p)
			local v3 = math.max(0, v2 - p)
			local v4 = math.floor(v3 % 60)
			local v5 = math.floor(v3 / 60 % 60)
			local v6 = math.floor(v3 / 3600)

			return string.format("%02d:%02d:%02d", v6, v5, v4)
		end),
		Purchase = function()
			warn("let us purchase!")
		end,
		LeaveModal = function()
			print("leave modal!! :D")
		end
	})
end

return function(p)
	local element = createElement(Container, {})
	React.mount(element, p)

	return function()
		root:unmount()
	end
end