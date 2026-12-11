local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)

local useEffect = React.useEffect
local useState = React.useState

return function()
	local state, setState = useState(workspace.CurrentCamera.ViewportSize)

	useEffect(function()
		setState(workspace.CurrentCamera.ViewportSize)

		local viewportSizeChangedConnection = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			setState(workspace.CurrentCamera.ViewportSize)
		end)

		return function()
			viewportSizeChangedConnection:Disconnect()
		end
	end, {})

	return state
end