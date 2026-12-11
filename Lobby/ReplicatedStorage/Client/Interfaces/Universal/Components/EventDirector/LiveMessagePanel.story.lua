local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Controls = require(script.Parent.Controls)
local LiveMessagePanel = require(script.Parent.LiveMessagePanel)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local Theme = require(script.Parent.Theme)

local function Story(p)
	local state, setState = React.useState("Preview only. Sending never broadcasts from this story.")
	return React.createElement(Controls.Scroll, {
		size = UDim2.fromOffset(p.controls.smallScreen and 320 or 390, 460)
	}, {
		Panel = React.createElement(LiveMessagePanel, {
			busy = p.controls.pending,
			canSend = not p.controls.unavailable,
			canBroadcast = not p.controls.studio,
			initialOpen = true,
			onSend = function(p2)
				setState("Preview received: " .. p2)
			end
		}),
		Result = React.createElement(Controls.Text, { text = state, color = Theme.muted, order = 2 })
	})
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = { smallScreen = false, pending = false, unavailable = false, studio = false },
	story = Story
}