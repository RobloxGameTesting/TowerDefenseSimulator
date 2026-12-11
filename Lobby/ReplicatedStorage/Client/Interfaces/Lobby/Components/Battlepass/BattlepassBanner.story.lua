local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BattlepassBanner = require(script.Parent.BattlepassBanner)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

return function(p)
	local element = createElement(function()
		local state, setState = React.useState(true)

		React.useEffect(function()
			if state then
				return
			end

			local thread = task.spawn(function()
				task.wait(2)
				setState(true)
			end)

			return function()
				task.cancel(thread)
			end
		end, { state })

		return createElement(BattlepassBanner, {
			Visible = state,
			name = "Tyler Smells",
			clicked = function()
				setState(not state)
			end
		})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end