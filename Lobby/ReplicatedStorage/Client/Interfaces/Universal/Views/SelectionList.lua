local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SelectionListStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.SelectionListStore)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useViewportSize = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewportSize)

local SelectionList = require(ReplicatedStorage.Client.Interfaces.Components.SelectionList)

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local createElement = React.createElement
local Event = React.Event

return function(_)
	local v = ReactCharm.useSignalState(SelectionListStore.getState)

	local v2 = useSound("Click")
	local v3 = useViewportSize()

	local v4 = v.position.Y.Offset > v3.Y / 2

	return createElement("TextButton", {
		Text = "",
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Visible = v.enabled,
		Active = v.enabled,
		ZIndex = 999,
		[Event.Activated] = function()
			SelectionListStore.update({})

			SelectionListStore.selected:Fire(v, nil)
		end
	}, {
		menu = createElement(SelectionList, {
			AnchorPoint = Vector2.new(0.5, v4 and 1 or 0),
			Position = v.position,
			Values = v.values,
			Disabled = v.disabled,
			Highlight = v.highlight,
			Selected = v.selected,
			Title = v.title,
			Clicked = function(p)
				SelectionListStore.update({})

				v2()
				SelectionListStore.selected:Fire(v, p)
			end
		})
	})
end