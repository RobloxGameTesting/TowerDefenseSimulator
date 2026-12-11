local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Dropdown = require(ReplicatedStorage.Client.Interfaces.Components.Dropdown)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

return function(props)
	local items = {}

	for k, option in props.Options do
		table.insert(items, {
			Id = option,
			Label = option,
			LayoutOrder = k,
			Selected = props.ActiveFilters[option] == true
		})
	end

	return createElement(Dropdown, {
		EmptyText = "No filters",
		Items = items,
		MaxHeight = 220,
		Position = UDim2.new(0.7, 0, 0.095, 0),
		ShowCheckboxes = true,
		Size = UDim2.new(0.23, 0, 0, 0),
		Visible = props.Visible,
		ZIndex = 20,
		OnItemActivated = function(p)
			props.OnToggleFilter(p.Id or p.Label)
		end
	})
end