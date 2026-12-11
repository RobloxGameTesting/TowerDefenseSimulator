local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)

local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local ViewStateStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.ViewStateStore)

local function updateView(p: string)
	ViewController:setView(p)
end

local function useViewEnabled(p: string, flag: boolean?)
	local function getEnabled(): boolean
		return ViewStateStore.getCurrentView() == p
	end

	if flag then
		return ReactCharm.useSignalBinding(getEnabled, { p }), updateView
	end

	return ReactCharm.useSignalState(getEnabled, { p }), updateView
end

return useViewEnabled