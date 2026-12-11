local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CurseVotedFor = require(script.Parent.CurseVotedFor)
require(script.Parent.CutsceneSubtitle)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

local function app()
	local state, setState = React.useState(true)
	React.useEffect(function()
		task.spawn(function()
			wait(2)
			setState(false)
		end)
	end, {})

	return createElement(CurseVotedFor, {
		colors = { Color3.fromRGB(161, 92, 255), Color3.fromRGB(81, 184, 255) },
		description = "Towers have -60% range for 3 waves.",
		enabled = state,
		index = 1,
		modifier = "Vision"
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(app))

	return function()
		root:unmount()
	end
end