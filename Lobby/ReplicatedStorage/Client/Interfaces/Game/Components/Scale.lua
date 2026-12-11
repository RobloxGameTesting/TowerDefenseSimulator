local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement
local useState = React.useState
local useEffect = React.useEffect

return function(p)
	local state, setState = useState(1)
	local currentCamera = workspace.CurrentCamera

	useEffect(function()
		local v = state

		local function onResize()
			local x = currentCamera.ViewportSize.X
			local y = currentCamera.ViewportSize.Y
			local v2

			if y < x then
				v2 = 1 / 720 * y
			else
				v2 = 1 / 720 * x
			end

			v = v2

			setState((math.clamp(v, p.Min or 0, p.Max or 1e999)))
		end

		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(onResize)
		local x = currentCamera.ViewportSize.X
		local y = currentCamera.ViewportSize.Y

		if y < x then
			v = 1 / 720 * y
		else
			v = 1 / 720 * x
		end

		local min = p.Min or 0
		local max = p.Max or 1e999
		setState((math.clamp(v, min, max)))
	end, {})

	return createElement("UIScale", { Scale = state })
end