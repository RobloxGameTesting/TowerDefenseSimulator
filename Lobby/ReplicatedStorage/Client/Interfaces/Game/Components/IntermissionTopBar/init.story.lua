local ReplicatedStorage = game:GetService("ReplicatedStorage")

local parentModule = require(script.Parent)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

local function convertTime(p) -- 1 equivalent call inferred from this helper
	local v = (p - p % 60) / 60
	local v2 = p - v * 60

	if v > 99 then
		return nil
	end

	return string.format("%02i", v) .. ":" .. string.format("%02i", v2)
end

return function(p)
	local element = createElement(parentModule, {
		TimeLeft = 11,
		TimeLeftConverted = convertTime(11), -- inferred equivalent call
		StatusText = "test"
	})

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end