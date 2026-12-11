local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DangerAlert = require(script.Parent.DangerAlert)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement
local useState = React.useState
local useEffect = React.useEffect

local function render(_)
	local state, setState = useState(true)

	useEffect(function()
		local thread = task.spawn(function()
			while true do
				task.wait(5)
				setState(function(p): boolean
					return not p
				end)
			end
		end)

		return function()
			task.cancel(thread)
		end
	end, {})

	return createElement(DangerAlert, { visible = state, text = "MOVE YOUR TOWERS!" })
end

return function(p)
	local root = ReactRoblox.createRoot(p)

	root:render(createElement(render), p)

	return function()
		root:unmount()
	end
end