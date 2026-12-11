local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HexTileInfo = require(script.Parent.HexTileInfo)

local Charm = require(ReplicatedStorage.Packages.Charm)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local function render()
	local signal = Charm.signal(1)
	local signal2 = Charm.signal(true)
	local signal3 = Charm.signal(false)
	local signal4 = Charm.signal(1000)
	local signal5 = Charm.signal(false)
	local signal6 = Charm.signal(100)
	local signal7 = Charm.signal(5)
	local signal8 = Charm.signal(false)

	local signal9 = Charm.signal(0)
	local signal10 = Charm.signal(1000)
	local signal11 = Charm.signal(500)

	return React.createElement("Frame", {
		Size = UDim2.new(0, 860, 0, 1000),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Rotation = -90
	}, {
		hexTile = React.createElement(HexTileInfo, {
			Level = signal,
			IsHovering = signal2,
			IsHeldDown = signal3,
			Price = signal4,
			SkillCap = signal6,
			IsLocked = signal5,
			LevelsNeeded = signal7,
			IsMaxedOut = signal8,
			SkillPoints = signal9,
			SkillPointCost = signal10,
			UserSkillPoints = signal9,
			SkillPriceNumber = signal11,
			SkillEnum = Enum2.SkillTreeNode.BeefedUpMinions
		}),
		UIScale = React.createElement("UIScale", { Scale = 0.2 })
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)

	root:render(React.createElement(render))

	return function()
		root:unmount()
	end
end