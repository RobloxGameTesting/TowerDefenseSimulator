local HunterSkinConfigs = {}

HunterSkinConfigs["Scuba Ops"] = {
	onFire = function(p)
		p.Model.Weapon.Gun.Harpoon_Ammo.Transparency = 1
	end,
	onInit = function(data)
		local harpoon_Ammo = data.Model.Weapon.Gun.Harpoon_Ammo
		harpoon_Ammo.Transparency = 0

		for _, v in data.Animations.Fire do
			local connection = v.Controller:GetMarkerReachedSignal("Reload"):Connect(function()
				harpoon_Ammo.Transparency = 0
			end)

			data.Maid:Mark(connection)
		end
	end
}

return HunterSkinConfigs