local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

return function(props)
	local visible = props.visible
	local barColor = props.barColor or Color3.new(0, 0, 0)
	local aspectRatio = props.aspectRatio or 7 / 3
	local zIndex = props.zIndex or 999

	local state, setState = React.useState(0)
	local state2, setState2 = React.useState(0)
	local state3, setState3 = React.useState(visible)

	React.useEffect(function()
		local function updateLetterboxSizes() -- 1 equivalent call inferred from this helper
			local viewportSize = workspace.CurrentCamera.ViewportSize
			local x = viewportSize.X
			local y = viewportSize.Y

			local v = x / aspectRatio

			if y <= v then
				setState(0)
				setState2(0)
			else
				local v2 = (y - v) / 2

				setState(v2)
				setState2(v2)
			end
		end

		updateLetterboxSizes() -- inferred equivalent call
		local viewportSizeChangedConnection = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateLetterboxSizes)

		return function()
			if viewportSizeChangedConnection and viewportSizeChangedConnection.Connected then
				viewportSizeChangedConnection:Disconnect()
			end
		end
	end, { aspectRatio })

	React.useEffect(function()
		setState3(visible)
	end, { visible })

	if state3 then
		return React.createElement(
			"Frame",
			{ Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ZIndex = zIndex },
			{
				topBar = React.createElement("Frame", {
					Position = UDim2.new(0, 0, 0, 0),
					Size = UDim2.new(1, 0, 0, state),
					BackgroundColor3 = barColor,
					BorderSizePixel = 0,
					BackgroundTransparency = 0,
					ZIndex = zIndex
				}),
				bottomBar = React.createElement("Frame", {
					Position = UDim2.new(0, 0, 1, -state2),
					Size = UDim2.new(1, 0, 0, state2),
					BackgroundColor3 = barColor,
					BorderSizePixel = 0,
					BackgroundTransparency = 0,
					ZIndex = zIndex
				})
			}
		)
	end

	return nil
end