local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local PathPlacementCursorController = require(ReplicatedStorage.Client.Controllers.Game.PathPlacementCursorController)
local PursuitAbility = require(ReplicatedStorage.Client.Interfaces.Game.Components.PursuitAbility)
local PursuitStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.PursuitStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local useCharmBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmBinding)
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)
local createElement = React.createElement
local useState = React.useState
local useBinding = React.useBinding

local function render()
	local v = useCharmBinding(PursuitStore.getState)
	local value = v:getValue()
	local state, setState = useState(value.visible)
	local state2, setState2 = useState(value.model)
	local cursorPosition, v2 = useBinding((Vector3.new()))

	useReactBindings(function(p)
		setState2(p.model)
		setState(p.visible)
		local renderSteppedConnection

		if p.visible then
			renderSteppedConnection = RunService.RenderStepped:Connect(function()
				local currentPosition = PathPlacementCursorController.CurrentPosition

				if currentPosition then
					v2(currentPosition)
				end
			end)
		else
			renderSteppedConnection = nil
		end

		return function()
			if renderSteppedConnection then
				renderSteppedConnection:Disconnect()
			end
		end
	end, { v })

	return state and createElement(PursuitAbility, {
		model = state2,
		cursorPosition = cursorPosition
	})
end

return function(_)
	return createElement(render)
end