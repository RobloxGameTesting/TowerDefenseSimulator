local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SocialService = game:GetService("SocialService")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local NewsButton = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.NewsButton)
local React = require(ReplicatedStorage.Shared.UI.React)

local useEventRsvpStatus = require(Hooks.useEventRsvpStatus)

local createElement = React.createElement
local useBinding = React.useBinding

local function EventButton(props)
	local visible = props.Visible ~= false

	local v, v2 = useBinding(useEventRsvpStatus(props.eventId))

	return createElement(NewsButton, {
		LayoutOrder = props.LayoutOrder,
		Size = props.Size,
		AnchorPoint = props.AnchorPoint,
		Position = props.Position,
		Text = v:map(function(p): string
			if p == Enum.RsvpStatus.Going then
				return "NOTIFIED"
			end

			return "NOTIFY ME"
		end),
		Visible = visible,
		Clicked = function()
			if not (RunService:IsRunning() and SocialService:GetEventRsvpStatusAsync(props.eventId) ~= Enum.RsvpStatus.Going) then
				return
			end

			v2((SocialService:PromptRsvpToEventAsync(props.eventId)))
		end
	}, props.children)
end

return React.memo(EventButton)