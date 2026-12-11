local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	Skip = true,
	Gamemodes = { [Enum2.Gamemode.Tutorial] = true },
	Active = false,
	ImageID = 134547772792730,
	MapId = 131910259895968
}