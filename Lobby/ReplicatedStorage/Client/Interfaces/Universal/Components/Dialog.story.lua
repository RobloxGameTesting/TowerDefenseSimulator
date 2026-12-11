local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Dialog = require(script.Parent.Dialog)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement
local useState = React.useState
local useEffect = React.useEffect

local function Story()
	local state, _ = useState(true)

	return React.createElement(React.Fragment, {}, {
		icon = createElement(Dialog, {
			Position = UDim2.fromScale(0.5, 0.5),
			Visible = state,
			Speaker = "Lord Exo",
			Emotion = "Neutral",
			Text = "quack",
			RichText = true,
			Glitch = false,
			Blip = "Blip2",
			Flipped = true
		})
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(Story))

	return function()
		root:unmount()
	end
end