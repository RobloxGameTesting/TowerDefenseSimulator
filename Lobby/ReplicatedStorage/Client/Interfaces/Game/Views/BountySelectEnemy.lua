local ReplicatedStorage = game:GetService("ReplicatedStorage")

local KingpinBountyCrosshair = require(ReplicatedStorage.Client.Interfaces.Game.Components.KingpinBountyCrosshair)
local KingpinStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.KingpinStore)
local NPCReplicator = require(ReplicatedStorage.Client.Modules.Replicators.NPCReplicator)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local SelectClonedTower = require(ReplicatedStorage.Client.Interfaces.Game.Components.SelectClonedTower)
local useAtom = require(ReplicatedStorage.Client.Interfaces.Hooks.useAtom)
local useDeviceType = require(ReplicatedStorage.Client.Interfaces.Hooks.useDeviceType)
local useMouse = require(ReplicatedStorage.Client.Interfaces.Hooks.useMouse)

local createElement = React.createElement
local createPortal = ReactRoblox.createPortal

local color = Color3.fromRGB(34, 255, 0)
local color2 = Color3.fromRGB(255, 34, 0)
local color3 = Color3.fromRGB(96, 0, 0)
local udim = UDim2.fromScale(3, 3)

local v = {
	Cancel = {
		Key = Enum.KeyCode.Q,
		ActionText = "Cancel",
		Layout = 2,
		ScaleMultiplier = 0.4,
		useBackground = false
	}
}

local v2 = {
	Cancel = {
		Key = Enum.KeyCode.ButtonB,
		ActionText = "Cancel",
		Layout = 2,
		ScaleMultiplier = 0.4,
		useBackground = false
	}
}

local function getBountyBillboard(resetKey, bountyReward: number?, color4: Color3?, strokeColor: Color3?)
	local npc = NPCReplicator.GetNPCFromFolder(resetKey)

	if not (npc and npc.Model and npc.Model.Parent) then
		return nil
	end

	local primaryPart = npc.PrimaryPart or npc.Model.PrimaryPart

	if not primaryPart then
		return nil
	end

	local height = npc.Height or npc.Model:GetExtentsSize().Y / 2

	return createElement("BillboardGui", {
		Active = true,
		Adornee = primaryPart,
		AlwaysOnTop = true,
		Brightness = 2,
		LightInfluence = 0,
		MaxDistance = 250,
		Size = udim,
		StudsOffsetWorldSpace = Vector3.new(0, height + 1.25, 0),
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	}, {
		crosshair = createElement(KingpinBountyCrosshair, {
			BountyReward = bountyReward,
			Color = color4,
			ResetKey = resetKey,
			StrokeColor = strokeColor
		})
	})
end

local function render()
	local v3, v4 = useMouse()
	local v5 = useDeviceType()
	local v6 = useAtom(KingpinStore.bountySelection)
	local v7 = useAtom(KingpinStore.kingpinBounties)
	local selected = v6.selected

	local binds = v5 == "PC" and v or v2

	local mapped = React.joinBindings({ v3, v4 }):map(function(list)
		return UDim2.fromOffset(list[1] + 50, list[2] - 4)
	end)

	local highlight = nil
	local selectionBillboard = nil

	if selected then
		local v8 = v7[selected]
		local v9 = v8 ~= nil
		local v10 = v6.canSelect == false
		local v11 = if v10 then color2 else color
		local npc = NPCReplicator.GetNPCFromFolder(selected)

		if npc and npc.Model and npc.Model.Parent then
			highlight = createElement("Highlight", {
				DepthMode = Enum.HighlightDepthMode.Occluded,
				FillColor = v11,
				OutlineColor = v11,
				FillTransparency = 0.6,
				OutlineTransparency = 0,
				Adornee = npc.Model
			})

			local v12 = v6.reward

			if not v12 then
				v12 = if v9 then v8.amount else nil
			end

			local v13

			if v10 then
				v13 = color2
			end

			local v14

			if v10 then
				v14 = color3
			end

			selectionBillboard = getBountyBillboard(selected, v12, v13, v14)
		end
	end

	local bountyBillboards = {}

	for k, v8 in v7 do
		if k == selected then
			continue
		end

		local bountyBillboard = getBountyBillboard(k, v8.amount, nil, nil)

		if bountyBillboard then
			bountyBillboards[k] = bountyBillboard
		end
	end

	return createElement(React.Fragment, nil, {
		world = createPortal(
			{
				highlight = highlight,
				selectionBillboard = selectionBillboard,
				bountyBillboards = createElement(React.Fragment, nil, bountyBillboards)
			},
			workspace.CurrentCamera,
			"bountyTargetSelection"
		),
		window = v6.enabled and createElement(SelectClonedTower, {
			Position = mapped,
			HeaderText = not v6.enemyName and "Select Enemy" or `Select {v6.enemyName}`,
			HeaderColor = Color3.fromRGB(255, 220, 100),
			Binds = binds
		})
	})
end

return function()
	return createElement(render, {})
end