local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AreaIndicator = require(ReplicatedStorage.Client.Interfaces.Game.Components.AreaIndicator)

local AreaIndicatorFull = require(ReplicatedStorage.Client.Interfaces.Game.Components.AreaIndicatorFull)

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

local v = { ["full"] = AreaIndicatorFull, normal = AreaIndicator }

local function render()
	local v2 = ReactCharm.useSignalState(AreaIndicatorStore.getState)

	local children = {}

	for k, v3 in v2 do
		children[k] = createElement(v[v3.type], v3)
	end

	return createElement(React.Fragment, nil, children)
end

return function()
	local create = Create("Folder", { Name = "AreaIndicators", Parent = workspace.CurrentCamera })

	return ReactRoblox.createPortal({ indicator = createElement(render) }, create)
end