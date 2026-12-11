local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CircularRangeRing = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewTowerRange.CircularRangeRing)
local ConsumableInfo = require(ReplicatedStorage.Client.Interfaces.Game.Components.ConsumableInfo)
local ConsumablesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.ConsumablesStore)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local useBinding = React.useBinding

local createElement = React.createElement

local function consumableUI(props)
	return createElement(function()
		local radius = useBinding(props.radius)

		local element = createElement(CircularRangeRing, {
			target = props.target,
			radius = radius,
			color = props.color,
			alwaysOnTop = true
		})

		local v = props.owner and props.replicator and createElement(ConsumableInfo, {
			ownerId = props.owner.UserId,
			adornee = props.target,
			offset = props.infoOffset,
			replicator = props.replicator,
			color3 = props.color
		})

		return createElement(React.Fragment, nil, { element, v })
	end)
end

local function render()
	local v = ReactCharm.useSignalState(ConsumablesStore.getState)
	local children = {}

	for k, v2 in v do
		children[k] = createElement(consumableUI, {
			target = v2.target,
			radius = v2.range,
			color = v2.color or Color3.fromRGB(255, 255, 255),
			owner = v2.owner,
			replicator = v2.replicator,
			infoOffset = v2.infoOffset
		})
	end

	return createElement(React.Fragment, nil, children)
end

return function()
	local create = Create("Folder", { Name = "ConsumablesUI", Parent = workspace.CurrentCamera })

	return ReactRoblox.createPortal({ rings = createElement(render) }, create)
end