local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local SelectionListStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.SelectionListStore)

local React = require(ReplicatedStorage.Shared.UI.React)
local useState = React.useState
local useEffect = React.useEffect

local function useSelectionList(p, data)
	local state, setState = useState(p)

	local title = data.Title
	local values = data.Values

	local onUpdate = data.OnUpdate
	local highlight = data.Highlight or {}
	local disabled = data.Disabled or {}

	useEffect(function()
		local selectedConnection = SelectionListStore.selected:Connect(function(p2, p3)
			if not p3 or p2.values ~= values then
				return
			end

			setState(p3)

			if onUpdate then
				onUpdate(p3)
			end
		end)

		return function()
			selectedConnection:Disconnect()
		end
	end, { values, onUpdate })

	return state, function()
		local mouseLocation = UserInputService:GetMouseLocation()

		SelectionListStore.update({
			enabled = true,
			selected = state,
			title = title,
			values = values,
			highlight = highlight,
			disabled = disabled,
			position = UDim2.fromOffset(mouseLocation.X, mouseLocation.Y - 16)
		})
	end
end

return useSelectionList