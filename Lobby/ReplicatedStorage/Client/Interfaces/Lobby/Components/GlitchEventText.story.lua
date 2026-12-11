local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GlitchEventText = require(script.Parent.GlitchEventText)

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local function render()
	return React.createElement(GlitchEventText, {
		text = "'What happens when someone learns the true scope of their existence?'"
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)

	root:render(React.createElement(render))

	return function()
		root:unmount()
	end
end