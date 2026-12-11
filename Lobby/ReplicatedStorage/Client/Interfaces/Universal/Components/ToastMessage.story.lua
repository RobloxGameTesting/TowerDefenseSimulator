local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local ToastMessage = require(script.Parent.ToastMessage)

local createElement = React.createElement

return function(p)
	local element = createElement(ToastMessage, {
		text = "This is a toast notification!",
		native = {
			Size = UDim2.fromScale(0.8, 0.15),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5)
		}
	})

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end