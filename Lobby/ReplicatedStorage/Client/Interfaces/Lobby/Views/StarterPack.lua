local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local useFFlag = require(ReplicatedStorage.Client.Interfaces.Hooks.useFFlag)
local useServerTick = require(ReplicatedStorage.Client.Interfaces.Hooks.useServerTick)
local useTagged = require(ReplicatedStorage.Client.Interfaces.Hooks.useTagged)
local useView = require(ReplicatedStorage.Client.Interfaces.Hooks.useView)

local Network = require(ReplicatedStorage.Shared.Modules.Network)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local StarterPackStore = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.StarterPackStore)
local channel = Network.Channel("Shop")
local channel2 = Network.Channel("Monetization")

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)

local React = require(ReplicatedStorage.Shared.UI.React)
local useEffect = React.useEffect
local createElement = React.createElement
local joinBindings = React.joinBindings

local StarterPack = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.StarterPack)
local starterPack = StarterPack.StarterPack

return function()
	local v = useServerTick()
	local endTime = ReactCharm.useSignalBinding(StarterPackStore.getEndTime)
	local v2 = useTagged("StarterPackBundlePortal")
	local bannerPortal = nil

	for _, surfaceGui in v2 do
		if surfaceGui:IsA("SurfaceGui") then
			bannerPortal = surfaceGui
			break
		end
	end

	local mapped = useFFlag("shop.starter-pack", RunService:IsStudio(), { isBinding = true }):map(function(p): boolean
		return not p
	end)

	local v3, v4 = useView(true)

	local mapped2 = joinBindings({ v, endTime, mapped }):map(function(list): boolean
		local v5, v6, v7 = unpack(list)

		if v7 then
			return true
		end

		return v6 < v5
	end)

	useEffect(function()
		return channel2:On("Completed", function()
			if v3:getValue() ~= "StarterPack" then
				return
			end

			v4("Hotbar")
		end)
	end, {})

	return createElement(starterPack, {
		BannerPortal = bannerPortal,
		EndTime = endTime,
		Purchase = function()
			local v5, v6 = channel:InvokeServer("StarterPackPurchase")

			if not v5 then
				Notification.Create({
					Color = Color3.fromRGB(255, 0, 0),
					Text = v6 or "Error occured while trying to start purchase. Please try again later."
				})
			end
		end,
		ToggleModal = function(flag: boolean)
			v4(flag and "StarterPack" or "Hotbar")
		end,
		ModalVisible = joinBindings({ v3, mapped2 }):map(function(list): boolean
			local v5, v6 = unpack(list)
			return v5 == "StarterPack" and not v6
		end),
		BannerVisible = joinBindings({ v3, mapped2 }):map(function(list): boolean
			local v5, v6 = unpack(list)
			return v5 == "Hotbar" and not v6
		end)
	})
end