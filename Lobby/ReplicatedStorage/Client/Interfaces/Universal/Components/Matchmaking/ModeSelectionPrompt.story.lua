local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local ModeSelectionPrompt = require(script.Parent.ModeSelectionPrompt)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

local function App()
	return createElement(ModeSelectionPrompt, {
		visible = true,
		anchorPoint = Vector2.new(0.5, 0.5),
		position = UDim2.fromScale(0.5, 0.5),
		icon = Icons.Party,
		mode = "pvp",
		gameId = 1176784616,
		maxPlayers = 4,
		isPrivateServer = true,
		onCancel = function() end,
		onSelect = function(_) end
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(App))

	return function()
		root:unmount()
	end
end