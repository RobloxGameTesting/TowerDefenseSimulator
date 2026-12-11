local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PromptModal = require(ReplicatedStorage.Client.Interfaces.Universal.Components.PromptModal)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local function KickPlayersPrompt(props)
	local actions = {}

	for i, v in ipairs(props.players or {}) do
		actions[i] = {
			key = tostring(v.UserId),
			text = v.Name,
			color = Color3.new(0, 0.749019, 1),
			size = UDim2.fromOffset(240, 44),
			onClick = function()
				if props.onKick then
					props.onKick(v)
				end
			end
		}
	end

	table.insert(actions, {
		key = "retry",
		text = "Retry",
		size = UDim2.fromOffset(240, 44),
		onClick = props.onRetry
	})

	table.insert(actions, {
		key = "cancel",
		text = "Cancel",
		size = UDim2.fromOffset(240, 44),
		onClick = props.onCancel
	})

	return createElement(PromptModal, {
		visible = props.visible,
		noBackground = true,
		position = UDim2.fromScale(0.5, 0.5),
		anchorPoint = Vector2.new(0.5, 0.5),
		icon = "rbxassetid://10777737541",
		subject = "Matchmaking Error",
		description = "The following players have not finished the prior acts and must be kicked from the party before matchmaking:",
		actions = actions,
		playClick = props.playClick
	})
end

return KickPlayersPrompt