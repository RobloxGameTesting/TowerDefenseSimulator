local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Charm = require(ReplicatedStorage.Packages.Charm)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local SettingsStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.SettingsStore)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local all = {}
local HotKey = {}
HotKey.__index = HotKey

local function getSetting(p: string, p2) -- 2 equivalent calls inferred from this helper
	local v = p2 or SettingsStore.getState()

	if not v.Game then
		return nil
	end

	local v2 = v.Game[p]

	if type(v2) == "string" then
		return Enum.KeyCode[v2]
	end

	return v2
end

local function isValidInputType(userInputType): boolean -- 2 equivalent calls inferred from this helper
	return userInputType == Enum.UserInputType.Keyboard or userInputType == Enum.UserInputType.Gamepad1
end

function HotKey.new(name: string, consoleKeyCode, flag: boolean?)
	local v = {
		Name = name,
		KeyCode = getSetting(name), -- inferred equivalent call
		ConsoleKeyCode = consoleKeyCode,
		KeyCodeChanged = Signal.new(),
		Pressed = Signal.new(),
		Maid = Maid.new()
	}
	local object = setmetatable(v, HotKey)

	object.Maid:Mark(function()
		object.KeyCodeChanged:Destroy()
		object.Pressed:Destroy()
	end)

	object.Maid:Mark(Charm.listen(SettingsStore.getState, function(p)
		local setting = getSetting(name, p) -- inferred equivalent call

		if setting ~= object.KeyCode then
			object.KeyCode = setting
			object.KeyCodeChanged:Fire(setting)
		end
	end))

	object.Maid:Mark(UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if not flag and gameProcessed or not isValidInputType(input.UserInputType) then -- inferred equivalent call
			return
		end

		if input.KeyCode == object.KeyCode or input.KeyCode == object.ConsoleKeyCode then
			object.Pressed:Fire(true)
		end
	end))

	object.Maid:Mark(UserInputService.InputEnded:Connect(function(input, gameProcessed)
		if not flag and gameProcessed or not isValidInputType(input.UserInputType) then -- inferred equivalent call
			return
		end

		if input.KeyCode == object.KeyCode or input.KeyCode == object.ConsoleKeyCode then
			object.Pressed:Fire(false)
		end
	end))

	all[name] = object
	object.Maid:Mark(function()
		if all[name] == object then
			all[name] = nil
		end
	end)

	return object
end

function HotKey:Destroy()
	self.Maid:Sweep()
end

function HotKey.GetAll()
	return all
end

return HotKey