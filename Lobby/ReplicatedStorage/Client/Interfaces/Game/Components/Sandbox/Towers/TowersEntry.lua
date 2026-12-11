local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Battlepass = ReplicatedStorage.Client.Interfaces.Lobby.Components.Battlepass

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local BattlepassPreview = require(Battlepass.BattlepassPreview)
local Hotbar = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Elements.Hotbar)
local Icons = require(ReplicatedStorage.Client.Interfaces.Icons)
local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local SandboxStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.SandboxStore)
local Tooltip = require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)
local useCharmBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmBinding)

local usePlayerReplicatorValue = require(ReplicatedStorage.Client.Interfaces.Hooks.usePlayerReplicatorValue)
local useRightClickMenu = require(ReplicatedStorage.Client.Interfaces.Hooks.useRightClickMenu)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local channel = Network.Channel("Streaming")
local channel2 = NewNetwork.Channel("Sandbox")

local LocalPlayer = Players.LocalPlayer

local createElement = React.createElement

local v = {
	Cooldown = true,
	Damage = true,
	Income = true,
	Range = true,
	SpawnTime = true
}

return function(props)
	local image = React.useMemo(function()
		local asset = Asset("Troops", props.name)

		local skinData = asset.Properties.SkinData or {}
		local v2 = skinData[props.skin] or skinData.Default

		return if v2 then v2.Icon else asset.Preview.Icon
	end, { props.name, props.skin })

	local v2 = React.useMemo(function()
		local asset = Asset("Troops", props.name)

		local defaults = asset and asset.Stats.Default.Defaults

		if not defaults then
			return {}
		end

		local defaults2 = {}

		for k, default in defaults do
			if v[k] then
				defaults2[k] = default
			end
		end

		return defaults2
	end, { props.name })

	local ref = React.useRef(nil)

	local v3, v4 = useSpring(props.enabled and 1 or 0, 1, 30 - props.idx * 1.5, true)

	local v5 = useCharmBinding(SandboxStore.getState)

	local v6 = useSound("Click")

	local v7 = usePlayerReplicatorValue(LocalPlayer, "EquippedTowers", {})
	local index = table.find(v7, props.name)

	React.useEffect(function()
		v4(props.enabled and 1 or 0)
	end, { props.enabled })

	local mapped = v3:map(function(p)
		return 1 - p
	end)

	useRightClickMenu(ref, {
		[index and "Unequip" or "Equip"] = function()
			channel2:fireServer("EquipTower", not index, props.name)
		end
	}, not props.ignoreSelected)

	local v8 = {
		Size = props.Size,
		color = index and Color3.fromRGB(219, 200, 113) or Color3.fromRGB(58, 58, 58),
		reference = ref,
		clicked = function()
			v6()

			if props.onClick then
				props.onClick()
				return
			end

			channel:FireServer("SelectTower", props.name, props.skin)
			Hotbar.Clicked:Fire(props.name, props.skin, v5:getValue().GoldenPerks)
		end
	}
	local v9 = { Tooltip = 0, icon = 0 }
	local v10 = {
		Name = props.name,
		Subject = "Tower Stats",
		Header = props.name,
		Disabled = not props.enabled,
		Content = 0
	}
	local content

	if v2 then
		content = {}

		for k, v11 in v2 do
			table.insert(content, { Bullet = false, Icon = Icons[k], Text = tostring(v11) })
		end
	else
		content = {}
	end

	v10.Content = content
	v9.Tooltip = createElement(Tooltip, v10)

	v9.icon = createElement(ImageLabel, {
		Image = image,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, -8),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 2,
		ImageTransparency = mapped
	})
	return createElement(BattlepassPreview, v8, v9)
end