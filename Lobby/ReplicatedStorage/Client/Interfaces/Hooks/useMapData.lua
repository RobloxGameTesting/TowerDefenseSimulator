local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local React = require(ReplicatedStorage.Shared.UI.React)

local modulesByName = {}

for _, data in ReplicatedStorage:WaitForChild("Content").Maps:GetChildren() do
	if data:IsA("Folder") then
		data = data:FindFirstChild("Data")
	end

	local module = require(data)

	if module.Gamemodes[Enum2.Gamemode.PVP] then
		modulesByName[data.Name] = module
	end
end

return function(p: string)
	local state, setState = React.useState(modulesByName.Crossroads)

	React.useEffect(function()
		setState(modulesByName[p])
	end, { p })

	return state
end