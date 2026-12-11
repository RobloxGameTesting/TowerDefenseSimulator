local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Keybind = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Keybind)
local KeybindsStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.KeybindsStore)
local MobileButton = require(ReplicatedStorage.Client.Interfaces.Game.Components.MobileButton)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)

local createElement = React.createElement

local function renderKeybinds()
	local children = {}

	for _, keybind in ReactCharm.useSignalState(KeybindsStore.getState).keybinds do
		children[keybind.ActionText] = createElement(Keybind, keybind)
	end

	return createElement(React.Fragment, nil, children)
end

local function mobile()
	local children = {}

	for _, keybind in ReactCharm.useSignalState(KeybindsStore.getState).keybinds do
		children[keybind.ActionText] = createElement(MobileButton, keybind)
	end

	return createElement(
		"Frame",
		{
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1
		},
		createElement(React.Fragment, nil, children)
	)
end

local function render()
	local v = useCharmSelector(KeybindsStore.getState, function(p)
		return p.enabled
	end)

	local v2 = useCharmSelector(KeybindsStore.getState, function(p)
		return p.inputType
	end)

	if not v then
		return nil
	end

	if v2 == "Mobile" then
		return React.createElement(mobile)
	end

	return createElement("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.new(1, -50, 1, -50),
		Size = UDim2.fromOffset(466, 278)
	}, {
		uIListLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, 10),
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Bottom
		}),
		uIScale = createElement("UIScale", { Scale = 0.8 }),
		binds = createElement(renderKeybinds)
	})
end

return function(p)
	p.setDisplayOrder(3)

	return createElement(render)
end