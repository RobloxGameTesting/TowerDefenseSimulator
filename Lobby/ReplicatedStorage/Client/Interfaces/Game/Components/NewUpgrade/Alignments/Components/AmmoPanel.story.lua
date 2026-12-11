local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AmmoPanel = require(script.Parent.AmmoPanel)
local React = require(ReplicatedStorage.Shared.UI.React)

local function Story(p)
	local controls = p.controls
	local v = controls.rebooting and 0 or controls.ammo
	local ammo, v2 = React.useBinding(v)
	local maxAmmo, v3 = React.useBinding(controls.maxAmmo)

	React.useEffect(function()
		v2(v)
		v3(controls.maxAmmo)
	end, { v, controls.maxAmmo, v2, v3 })
	local ammoText

	if controls.charge then
		local v4 = math.clamp(v / math.max(1, controls.maxAmmo), 0, 1)
		ammoText = controls.rebooting and "Rebooting" or string.format("%d%%", (math.floor(v4 * 100)))
	end

	return React.createElement(AmmoPanel, {
		Size = UDim2.fromOffset(230, 16),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Visible = controls.visible,
		Ammo = ammo,
		MaxAmmo = maxAmmo,
		ammoText = ammoText
	})
end

return {
	react = React,
	reactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox),
	controls = {
		ammo = 30,
		maxAmmo = 60,
		charge = true,
		rebooting = false,
		visible = true
	},
	story = Story
}