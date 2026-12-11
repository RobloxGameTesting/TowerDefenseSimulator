local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local v = Signal.new()
local ToastController = {}

function ToastController.onToastNotification(callback)
	local connection = v:Connect(callback)
	return function()
		connection:Disconnect()
	end
end

function ToastController.showToast(p)
	v:Fire(p)
end

return ToastController