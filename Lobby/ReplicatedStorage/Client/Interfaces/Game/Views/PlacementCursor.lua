local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")

local React = require(ReplicatedStorage.Shared.UI.React)

local PathCursorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.PathCursorStore)
local PlacementCursor = require(ReplicatedStorage.Client.Interfaces.Game.Components.PlacementCursor)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local useCharmBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmBinding)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)

local LocalPlayer = Players.LocalPlayer
local createElement = React.createElement
local useRef = React.useRef

return function()
	local v = useCharmSelector(PathCursorStore.getState, function(p)
		return p.visible
	end)

	local size = useCharmSelector(PathCursorStore.getState, function(p)
		return p.size
	end)

	local cframe = useCharmBinding(PathCursorStore.getState, function(p)
		return CFrame.new(p.position)
	end)

	if not v then
		return nil
	end

	local element = createElement("Folder", { Name = "PlacementCursor" }, {
		cursor = createElement(PlacementCursor, { cframe = cframe, size = size })
	})

	return ReactRoblox.createPortal({ placementCursor = element }, workspace.CurrentCamera, "placementCursor")
end