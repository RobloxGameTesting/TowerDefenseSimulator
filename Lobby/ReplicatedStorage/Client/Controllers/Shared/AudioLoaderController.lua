local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Sounds = require(ReplicatedStorage.Shared.Data.Sounds)
local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)

local function initialize()
	for k, sound in Sounds do
		Sound(k, sound)
	end
end

task.spawn(initialize)

return nil