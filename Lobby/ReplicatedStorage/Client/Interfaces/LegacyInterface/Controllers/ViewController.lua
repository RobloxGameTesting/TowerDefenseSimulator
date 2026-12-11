local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local VRService = game:GetService("VRService")

local Charm = require(ReplicatedStorage.Packages.Charm)

local FFlagController = require(ReplicatedStorage.Client.Controllers.Shared.FFlagController)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)

local MediaQuery2 = require(ReplicatedStorage.Shared.UI.Components.MediaQuery)
MediaQuery = MediaQuery2
local LazyLoader2 = require(ReplicatedStorage.Shared.UI.LazyLoader)
LazyLoader = LazyLoader2
local Emitter2 = require(ReplicatedStorage.Shared.Modules.Emitter)
Emitter = Emitter2
local ScreenStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.ScreenStore)
local ViewStateStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.ViewStateStore)

local isRunning = RunService:IsRunning()
local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
local flag = false
local flag2 = false
local Nametag

if isRunning then
	Nametag = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Elements.Nametag)
else
	Nametag = nil
end

local v = { _notifyEmitter = Emitter.new() }

v.__index = v

local v2 = {}

local function waitForNotifications() -- 1 equivalent call inferred from this helper
	while flag ~= true do
		task.wait()
	end
end

function v:init(callback)
	if flag2 then
		if callback then
			callback()
		end
	else
		flag2 = true
		self._notifyEmitter = self._notifyEmitter or Emitter.new()

		self._emitters = {}

		MediaQuery(function(p, p2)
			ScreenStore.setScreenInfo(p, p2)
		end)

		local getVisibleBlur = ViewStateStore.getVisibleBlur
		local fn

		if isRunning then
			local interfaceBlur = Instance.new("BlurEffect")
			interfaceBlur.Name = "InterfaceBlur"

			interfaceBlur:AddTag("DONT_TOUCH")
			interfaceBlur.Parent = Lighting
			local size

			if VRService.VREnabled then
				size = ViewStateStore.getBlur() / 40
			else
				size = ViewStateStore.getBlur()
			end

			interfaceBlur.Size = size

			interfaceBlur.Enabled = not VRService.VREnabled

			local v3 = nil
			fn = function(size2)
				if VRService.VREnabled then
					size2 /= 40
				end

				if v3 then
					v3:Cancel()
				end

				v3 = TweenService:Create(interfaceBlur, tweenInfo, { Size = size2 })

				v3:Play()
			end
		else
			fn = function() end
		end

		local function toggleStarterCores(flag3: boolean) -- 2 equivalent calls inferred from this helper
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, flag3)

			UserInputService.ModalEnabled = not flag3
		end

		local function updateMobileView() -- 1 equivalent call inferred from this helper
			if not ScreenStore.getIsMobile() then
				toggleStarterCores(true) -- inferred equivalent call
			end
		end

		local function updateView()
			local currentView = ViewStateStore.getCurrentView()
			local isMobile = ScreenStore.getIsMobile()

			local v3 = currentView == "Hotbar"
				or currentView == "Upgrades"
				or currentView == "Music"
				or currentView == ""
				or currentView == nil

			if isMobile then
				toggleStarterCores(v3) -- inferred equivalent call
			end

			fn(getVisibleBlur())

			if isRunning then
				Nametag.setEnabled(v3)
			end
		end

		Charm.listen(getVisibleBlur, fn)

		Charm.subscribe(ViewStateStore.getCurrentView, updateView)
		Charm.subscribe(ScreenStore.getIsMobile, function()
			updateMobileView() -- inferred equivalent call
			updateView()
		end)

		updateView()
		fn(getVisibleBlur())

		if callback then
			callback()
		end
	end
end

function v.getEnabled(_)
	return ViewStateStore.getEnabled
end

function v.setEnabled(_, p)
	ViewStateStore.setEnabled(p)
end

function v.getView(_)
	return ViewStateStore.getCurrentView
end

function v.getCurrentView(_)
	return ViewStateStore.getCurrentView()
end

function v.setBlur(_, p)
	if VRService.VREnabled then
		ViewStateStore.setBlur(0)
	else
		ViewStateStore.setBlur(p)
	end
end

function v:getNotificationEmitter()
	flag = true
	return self._notifyEmitter
end

function v:getEmitter(p)
	local emitter = self._emitters[p]

	if emitter then
		return emitter
	end

	local emitter2 = Emitter.new()
	self._emitters[p] = emitter2
	return emitter2
end

function v.getPrompts(_)
	return ViewStateStore.getPrompts
end

function v.getCurrentPrompt(_)
	return ViewStateStore.getPrompts()[1]
end

function v.getViewEnabled(_, p)
	return Charm.computed(function()
		return ViewStateStore.getEnabled() and ViewStateStore.getCurrentView() == p
	end)
end

function v.closePrompt(_, p)
	ViewStateStore.closePrompt(p)
end

function v.prompt(_, p, p2)
	if p.Override ~= true and ViewStateStore.getPrompts()[1] then
		return
	end

	for _, _ in ViewStateStore.getPrompts() do
		if p.Subject == p.Subject then
			return
		end
	end

	return ViewStateStore.addPrompt(p, p2)
end

function v:notifyError(p, p2)
	return self:notify("Error: " .. p, p2, Color3.new(1, 0, 0))
end

function v:notify(text, value, color, icon, sound)
	if not text or text == "" then
		return
	end

	if flag then
		self._notifyEmitter:Emit("notification", {
			text = text,
			timeout = value or 5,
			icon = icon,
			color = color,
			sound = sound
		})
	else
		task.spawn(function()
			waitForNotifications() -- inferred equivalent call
			self._notifyEmitter:Emit("notification", {
				text = text,
				timeout = value or 5,
				icon = icon,
				color = color,
				sound = sound
			})
		end)
	end
end

function v.onViewChange(_, p)
	return Charm.listen(ViewStateStore.getCurrentView, p)
end

local v3 = FFlagController.get("inventory.disabled", false)
local v4 = FFlagController.get("shop.disabled", false)

function v:isViewDisabledForMaintenance(p)
	if p == "Inventory" then
		return v3()
	elseif p == "Shop" then
		return v4()
	end
end

function v:setView(p)
	if self:isViewDisabledForMaintenance(p) then
		self:notifyError(`{p} is currently disabled for maintenance!`, 2)
		return
	end

	p = (p == "Hotbar" or p == "") and table.remove(v2, 1) or p

	if p == "Hotbar" or p == "Inventory" or p == "Shop" then
		local currentView = ViewStateStore.getCurrentView()

		if currentView == "Shop" and p ~= "Shop" then
			NewNetwork.Channel("Shop"):fireUnreliableServer("CloseShop")
		elseif p == "Shop" and currentView ~= "Shop" then
			NewNetwork.Channel("Shop"):fireUnreliableServer("OpenShop")
		end

		if p == "Inventory" and currentView ~= "Inventory" then
			NewNetwork.Channel("Inventory"):fireUnreliableServer("OpenInventory")
		end
	end

	ViewStateStore.setView(p)
end

function v:queueView(p)
	local currentView = ViewStateStore.getCurrentView()

	if currentView == p then
		return
	end

	if currentView == "Hotbar" or currentView == "" then
		self:setView(p)
	else
		table.insert(v2, p)
	end
end

return LazyLoader(v)