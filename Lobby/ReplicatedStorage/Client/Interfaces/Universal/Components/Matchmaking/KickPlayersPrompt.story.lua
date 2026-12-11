local ReplicatedStorage = game:GetService("ReplicatedStorage")

local KickPlayersPrompt = require(script.Parent.KickPlayersPrompt)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

local players = {
	{ Name = "CommanderZero", UserId = 101 },
	{ Name = "ScoutMain", UserId = 202 }
}

local function App()
	return createElement(KickPlayersPrompt, {
		visible = true,
		players = players,
		onCancel = function() end,
		onKick = function(_) end,
		onRetry = function() end
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(App))

	return function()
		root:unmount()
	end
end