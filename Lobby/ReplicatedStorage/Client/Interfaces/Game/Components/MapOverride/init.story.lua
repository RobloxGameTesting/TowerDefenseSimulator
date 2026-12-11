local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Content = ServerStorage.Content

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local IntermissionData = require(ReplicatedStorage.Shared.Modules.IntermissionData)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local parentModule = require(script.Parent)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

local categories = {
	[Enum2.Difficulty.Easy] = "Easy",
	[Enum2.Difficulty.Normal] = "Normal",
	[Enum2.Difficulty.Hard] = "Hard",
	[Enum2.Difficulty.Insane] = "Insane"
}

local modulesByName = {}

for _, moduleScript in Content.Maps:GetChildren() do
	local module = require(moduleScript)

	if not (module.MapType == Enum2.MapType.Community or module.Gamemodes[Enum2.Gamemode.Survival] and IntermissionData.MAPS[moduleScript.Name]) then
		continue
	end

	modulesByName[moduleScript.Name] = module
end

return function(p)
	local element = createElement(parentModule, { Categories = categories, Maps = modulesByName })

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end