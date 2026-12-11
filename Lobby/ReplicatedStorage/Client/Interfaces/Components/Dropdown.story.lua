local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Dropdown = require(script.Parent.Dropdown)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement
local useState = React.useState

local function Component()
	local state, setState = useState({ Sledger = true })

	local function toggleItem(p)
		setState(function(p2)
			local clone = table.clone(p2)
			clone[p.Id or p.Label] = not clone[p.Id or p.Label]
			return clone
		end)
	end

	return createElement(Dropdown, {
		Items = {
			{
				Id = "Sledger",
				Label = "Sledger",
				Selected = state.Sledger == true
			},
			{
				Id = "Commander",
				Label = "Commander",
				Selected = state.Commander == true
			},
			{
				Id = "Hacker",
				Label = "Hacker",
				Selected = state.Hacker == true
			},
			{
				Id = "Ranger",
				Label = "Ranger",
				Selected = state.Ranger == true
			},
			{
				Id = "Accelerator",
				Label = "Accelerator",
				Selected = state.Accelerator == true
			},
			{
				Id = "Engineer",
				Label = "Engineer",
				Selected = state.Engineer == true
			},
			{
				Id = "Trapper",
				Label = "Trapper",
				Selected = state.Trapper == true
			},
			{
				Id = "Pyromancer",
				Label = "Pyromancer",
				Selected = state.Pyromancer == true
			}
		},
		MaxHeight = 180,
		Position = UDim2.fromOffset(32, 32),
		ShowCheckboxes = true,
		Size = UDim2.fromOffset(240, 0),
		Visible = true,
		OnItemActivated = toggleItem
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(Component))

	return function()
		root:unmount()
	end
end