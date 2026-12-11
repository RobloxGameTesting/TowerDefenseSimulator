local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RejoinMatchPopup = require(script.Parent.RejoinMatchPopup)

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local function render()
	local visible, _ = React.useBinding(true)
	local offset, _ = React.useBinding(Vector2.new(0.1, 0))

	return React.createElement(RejoinMatchPopup, { Visible = visible, Offset = offset })
end

return function(p)
	local root = ReactRoblox.createRoot(p)

	root:render(React.createElement(render))

	return function()
		root:unmount()
	end
end