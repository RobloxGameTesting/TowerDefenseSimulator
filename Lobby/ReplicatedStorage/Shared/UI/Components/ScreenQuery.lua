local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Shared.UI.Fusion)
local value = Fusion.Value

local MediaQuery = require(script.Parent.MediaQuery)
local ScreenStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.ScreenStore)

local isMobile = value(false)
local screenSize = value(Vector2.zero)
local deviceType = value()

MediaQuery(function(p, p2)
	ScreenStore.setScreenInfo(p, p2)
	isMobile:set(p.X <= 1200)
	screenSize:set(p)
	deviceType:set(p2)
end)

return { IsMobile = isMobile, ScreenSize = screenSize, DeviceType = deviceType }