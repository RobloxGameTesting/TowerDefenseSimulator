local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local BattlepassWindow = require(script.Parent.BattlepassWindow)

local createElement = React.createElement

return function(p)
	local element = createElement(
		BattlepassWindow,
		{ title = "Krampus' Revenge", subTitle = "3 Weeks, 2 Days Left" },
		{}
	)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end