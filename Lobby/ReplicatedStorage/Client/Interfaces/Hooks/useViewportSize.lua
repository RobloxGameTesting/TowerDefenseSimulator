local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)

local signal, v = Charm.signal(Vector2.zero)

local function getScreenSize()
	local currentCamera = workspace.CurrentCamera

	if currentCamera then
		return currentCamera.ViewportSize
	end

	return Vector2.new(0, 0)
end

local function updateScale() -- 1 equivalent call inferred from this helper
	v(getScreenSize())
end

local function connectCamera() -- 1 equivalent call inferred from this helper
	local currentCamera = workspace.CurrentCamera

	if not currentCamera then
		return
	end

	currentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
	updateScale() -- inferred equivalent call
end

connectCamera() -- inferred equivalent call
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(connectCamera)

return function(flag: boolean?)
	if flag then
		return ReactCharm.useSignalBinding(signal)
	end

	return ReactCharm.useSignalState(signal)
end