local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Controls = require(script.Parent.Controls)
local LiveMessage = require(ReplicatedStorage.Shared.Modules.LiveEvents.LiveMessage)
local React = require(ReplicatedStorage.Shared.UI.React)
local Theme = require(script.Parent.Theme)

local createElement = React.createElement

local function LiveMessagePanel(props)
	local state, setState = React.useState(props.initialOpen == true)
	local state2, setState2 = React.useState("")
	local v = LiveMessage.validate(state2)
	local v2 = {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Size = UDim2.fromScale(1, 0)
	}
	local v3 = {
		Layout = createElement("UIListLayout", {
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		Toggle = createElement(Controls.Button, {
			text = state and "Close live message" or "Send Live Message",
			selected = state,
			order = 1,
			onActivated = function()
				setState(not state)
			end
		}),
		Audience = state and createElement(Controls.Text, {
			text = props.canSend and (props.canBroadcast and "Broadcasts to every lobby and every live-event match." or "Studio preview: only this server will see the message.") or "Live messages are unavailable in this server.",
			color = Theme.muted,
			order = 2
		}),
		Message = 0,
		Send = 0
	}
	local message

	if state then
		local input = Controls.Input
		local v4 = {
			label = `Message (up to {LiveMessage.MaxLength} characters)`,
			value = state2,
			error = 0,
			disabled = 0,
			onChanged = 0,
			order = 3
		}
		local err

		if state2 ~= "" then
			err = v
		end

		v4.error = err
		v4.disabled = props.busy or not props.canSend
		v4.onChanged = setState2
		message = createElement(input, v4)
	else
		message = state
	end

	v3.Message = message

	v3.Send = state and createElement(Controls.Button, {
		text = props.busy and "Sending..." or props.canBroadcast and "Send to lobbies and event matches" or "Preview message",
		primary = true,
		disabled = props.busy or not props.canSend or v ~= nil,
		order = 4,
		onActivated = function()
			if not props.busy and props.canSend and not v then
				props.onSend(state2)
			end
		end
	})
	return createElement("Frame", v2, v3)
end

return LiveMessagePanel