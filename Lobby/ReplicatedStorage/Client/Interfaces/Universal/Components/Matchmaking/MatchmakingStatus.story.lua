local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MatchmakingStatus = require(script.Parent.MatchmakingStatus)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

local function App()
	return createElement("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, {
		Searching = createElement(MatchmakingStatus, {
			title = "SEARCHING FOR GAME...",
			text = "0:24",
			canClose = true,
			position = UDim2.new(0.5, 0, 0, 20)
		}),
		Matched = createElement(MatchmakingStatus, {
			completed = true,
			title = "GAME FOUND!",
			text = "0:47",
			canClose = false,
			position = UDim2.new(0.5, 0, 0, 130)
		})
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(App))

	return function()
		root:unmount()
	end
end