local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local atom = Charm.atom(false)
local PlayerHoverHintStore = {}

function PlayerHoverHintStore.getVisible()
	return atom()
end

function PlayerHoverHintStore.setVisible(flag: boolean)
	atom(flag)
end

return PlayerHoverHintStore