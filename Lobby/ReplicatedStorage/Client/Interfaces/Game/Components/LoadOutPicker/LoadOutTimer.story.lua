local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local LoadOutTimer = require(script.Parent.LoadOutTimer)

local createElement = React.createElement
local useMemo = React.useMemo

return function(p)
	local element = createElement(function()
		local startsAt = useMemo(function()
			return tick()
		end)

		return createElement(LoadOutTimer, {
			startsAt = startsAt,
			endsAt = startsAt + 10
		}, {})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end