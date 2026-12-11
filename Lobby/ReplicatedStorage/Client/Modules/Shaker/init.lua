local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CameraShake = require(script:WaitForChild("CameraShake"))
local SettingsController = require(ReplicatedStorage.Client.Controllers.Shared.SettingsController)
require(ReplicatedStorage.Shared.Modules.Utils.math)
require(ReplicatedStorage.Shared.Modules.Utils.table)

local v = {}
local Shaker = {}
Shaker.Instance = CameraShake.CameraShakeInstance
Shaker.Presets = CameraShake.Presets
Shaker.__index = Shaker

local lastShakeCFrame = CFrame.identity
local v2 = CameraShake.new(Enum.RenderPriority.Camera.Value + 2, function(p)
	local currentCamera = workspace.CurrentCamera

	if not currentCamera then
		return
	end

	currentCamera.CFrame *= p
	lastShakeCFrame = p
end)

function Shaker.getLastShakeCFrame()
	return lastShakeCFrame
end

function Shaker:Shake(arguments, cancelTime: number?, fadeOut: number, worldData)
	local object = setmetatable(
		{
			camera = workspace.CurrentCamera,
			arguments = arguments,
			cancelTime = cancelTime,
			fadeOut = fadeOut
		},
		Shaker
	)

	if not SettingsController.Game:Get("Camera Shake") then
		return object
	end

	v2:Start()

	object.ShakeInstance = v2:StartShake(unpack(object.arguments))

	if worldData then
		object.ShakeInstance.WorldData = worldData
	end

	if object.cancelTime then
		task.delay(object.cancelTime, function()
			object:Stop(object.fadeOut)
		end)
	end

	v[object] = true

	return object
end

function Shaker.ShakePreset(_, p: string, cancelTime: number?, fadeOut: number?, worldData)
	local object = setmetatable(
		{ camera = workspace.CurrentCamera, cancelTime = cancelTime, fadeOut = fadeOut },
		Shaker
	)

	if not SettingsController.Game:Get("Camera Shake") then
		return object
	end

	v2:Start()

	local preset = Shaker.Presets[p]
	object.ShakeInstance = preset

	if worldData then
		preset.WorldData = worldData
	end

	v2:Shake(preset)

	if object.cancelTime then
		task.delay(object.cancelTime, function()
			object:Stop(object.fadeOut)
		end)
	end

	v[object] = true

	return object
end

function Shaker:Stop(duration: number?)
	duration = duration or 0

	if not self.ShakeInstance then
		return
	end

	v[self] = nil
	self.ShakeInstance:StartFadeOut(duration)

	task.delay(duration, function()
		if not next(v) then
			v2:Stop()
		end
	end)
end

return Shaker