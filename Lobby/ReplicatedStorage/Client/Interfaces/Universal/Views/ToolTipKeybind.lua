local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Keybind = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Keybind)
local React = require(ReplicatedStorage.Shared.UI.React)

local ToolTipKeybindStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.ToolTipKeybindStore)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect

local function render(p)
	local position, v = useBinding(UDim2.new())

	useEffect(function()
		local renderSteppedConnection = RunService.RenderStepped:Connect(function()
			local mouseLocation = UserInputService:GetMouseLocation()
			v(UDim2.fromOffset(mouseLocation.X + 20, mouseLocation.Y - 26))
		end)
		return function()
			renderSteppedConnection:Disconnect()
			renderSteppedConnection = nil
		end
	end, {})

	local children = {}

	for k, bind in p.binds do
		children[k] = createElement(Keybind, bind)
	end

	return createElement(
		"Frame",
		{
			Size = UDim2.fromOffset(10, 10),
			BackgroundTransparency = 1,
			Position = position,
			AnchorPoint = Vector2.new(0.5, 0.5)
		},
		{
			uIListLayout = createElement("UIListLayout", {
				Padding = UDim.new(0, 10),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Top
			})
		},
		children
	)
end

return function(_)
	local binds = useCharmSelector(ToolTipKeybindStore.getState, function(p)
		return p.binds
	end)

	if not (binds and tbl.count(binds) ~= 0) then
		return nil
	end

	return createElement(render, { binds = binds })
end