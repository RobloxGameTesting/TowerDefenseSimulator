local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local function getPlatform(vector2) -- 1 equivalent call inferred from this helper
	local v = "Computer"

	if not UserInputService.TouchEnabled then
		return GuiService:IsTenFootInterface() and "Console" or v
	end

	return if vector2.Y > 600 then "Tablet" else "Phone"
end

return function(callback)
	local connections = {}
	local viewportSizeChangedConnection = nil

	local function disconnectViewport() -- 2 equivalent calls inferred from this helper
		if viewportSizeChangedConnection then
			viewportSizeChangedConnection:Disconnect()
			viewportSizeChangedConnection = nil
		end
	end

	local function runCallback() -- 1 equivalent call inferred from this helper
		local currentCamera = Workspace.CurrentCamera
		local v

		if currentCamera then
			v = currentCamera.ViewportSize
		else
			v = Vector2.zero
		end

		local vector2 = Vector2.new(v.X, v.Y)
		local touchEnabled = UserInputService.TouchEnabled

		callback(vector2, getPlatform(vector2), touchEnabled) -- inferred equivalent call
	end

	local function connectCamera() -- 1 equivalent call inferred from this helper
		disconnectViewport() -- inferred equivalent call
		local currentCamera = Workspace.CurrentCamera

		if currentCamera then
			viewportSizeChangedConnection = currentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(runCallback)
		end

		runCallback() -- inferred equivalent call
	end

	table.insert(connections, UserInputService:GetPropertyChangedSignal("TouchEnabled"):Connect(runCallback))

	table.insert(connections, Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(connectCamera))
	connectCamera() -- inferred equivalent call
	return function()
		disconnectViewport() -- inferred equivalent call

		for _, connection in connections do
			connection:Disconnect()
		end
	end
end