local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local signal, v = Charm.signal({ deviceType = nil, isMobile = false, screenSize = Vector2.zero })
local ScreenStore = {}
ScreenStore.getState = signal

function ScreenStore.getDeviceType()
	return signal().deviceType
end

function ScreenStore.getIsMobile()
	return signal().isMobile
end

function ScreenStore.getScreenSize()
	return signal().screenSize
end

function ScreenStore.setScreenInfo(screenSize: Vector2, deviceType: string?)
	local v2 = signal()
	local isMobile = screenSize.X <= 1200

	if v2.screenSize == screenSize and v2.deviceType == deviceType and v2.isMobile == isMobile then
		return
	end

	v({ deviceType = deviceType, isMobile = isMobile, screenSize = screenSize })
end

return ScreenStore