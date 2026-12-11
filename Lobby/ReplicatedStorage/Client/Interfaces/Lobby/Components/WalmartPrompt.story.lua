local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WalmartPrompt = require(script.Parent.WalmartPrompt)

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local function render()
	local visible, v = React.useBinding(true)
	local state, _ = React.useState(false)

	task.delay(1, function()
		v(true)
	end)

	return React.createElement(WalmartPrompt, {
		Visible = visible,
		onClose = function()
			v(false)

			task.delay(1, function()
				v(true)
			end)
		end,
		onPurchase = function()
			print("purchased")
		end,
		hasGamepass = state
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)

	root:render(React.createElement(render))

	return function()
		root:unmount()
	end
end