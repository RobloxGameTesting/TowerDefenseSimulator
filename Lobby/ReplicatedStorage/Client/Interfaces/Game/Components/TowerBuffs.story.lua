local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TowerBuffs = require(script.Parent.TowerBuffs)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

local function getValue() -- 9 equivalent calls inferred from this helper
	return math.floor(math.random() * 100) / 100
end

local function render(_)
	return createElement(
		"Frame",
		{
			Size = UDim2.fromOffset(200, 200),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1
		},
		{
			content = createElement(TowerBuffs, {
				story = true,
				buffs = {
					{ name = "Cooldown", value = getValue() }, -- inferred equivalent call
					{ name = "Discount", value = getValue() }, -- inferred equivalent call
					{ name = "Fatigue", value = getValue() }, -- inferred equivalent call
					{ name = "Damage", value = getValue() }, -- inferred equivalent call
					{ name = "Hidden", value = getValue() }, -- inferred equivalent call
					{ name = "Range", value = getValue() }, -- inferred equivalent call
					{ name = "Scared", value = getValue() }, -- inferred equivalent call
					{ name = "DisableDiscount", value = getValue() }, -- inferred equivalent call
					{ name = Enum2.StatusEffect.Coordination, value = getValue() }, -- inferred equivalent call
					{ name = Enum2.StatusEffect.SharedOptics, value = 100 }
				}
			})
		}
	)
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(render))

	return function()
		root:unmount()
	end
end