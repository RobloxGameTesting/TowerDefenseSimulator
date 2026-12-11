local function onCleanup(instance, onDestroying)
	local destroyingConnection = instance.Destroying:Once(onDestroying)

	return function()
		if destroyingConnection.Connected then
			destroyingConnection:Disconnect()
		end
	end
end

return onCleanup