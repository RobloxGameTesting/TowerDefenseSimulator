local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage.Client.Modules

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local PlayerReplicator = require(Modules.Replicators.PlayerReplicator)
require(script.Parent.Types)

local v = nil

local iris = nil
local LoadoutEditor = {}

LoadoutEditor.Name = "Loadout Editor"

local function runCommand(p: string) -- 2 equivalent calls inferred from this helper
	task.spawn(function()
		if not LoadoutEditor._cmdrFunction then
			LoadoutEditor._cmdrFunction = ReplicatedStorage:WaitForChild("CmdrClient"):WaitForChild("CmdrFunction")
		end

		LoadoutEditor._cmdrFunction:InvokeServer(p)
	end)
end

function LoadoutEditor.canRun(): boolean
	return workspace:FindFirstChild("Type").Value == "Game"
end

function LoadoutEditor.createWindows()
	iris.Window({ [iris.Args.Window.Title] = "Loadout Editor", [iris.Args.Window.NoClose] = true }, {
		size = iris.State(Vector2.new(400, 200)),
		position = iris.State(Vector2.new(600, 450))
	})

	local v2 = LoadoutEditor._type:get()
	local v3 = v2 == "Towers" and "tower" or "consumable"

	local searchTowers = v2 == "Towers" and (LoadoutEditor._searchTowers or LoadoutEditor._towers)
		or LoadoutEditor._searchConsumables
		or LoadoutEditor._consumables

	local v4 = (v2 == "Towers" and LoadoutEditor._equippedTowers or LoadoutEditor._equippedConsumables):get()

	iris.ComboArray({ "Loadout" }, { index = LoadoutEditor._type }, { "Towers", "Consumables" })

	iris.Text("Equipped Loadout")
	iris.SameLine()

	for _, v5 in v4 do
		if not iris.Button({ v5 }).clicked() then
			continue
		end

		runCommand(`unequip_{v3} {v5}`) -- inferred equivalent call
	end

	iris.End()

	iris.Text(`All {v2}`)
	iris.InputText({ "Search" }, { text = LoadoutEditor._search })

	for _, searchTower in searchTowers do
		if not iris.Button({ searchTower, UDim2.fromScale(1, 0) }).clicked() then
			continue
		end

		runCommand(`equip_{v3} {searchTower}`) -- inferred equivalent call
	end

	iris.End()
end

function LoadoutEditor.init()
	iris = LoadoutEditor.Iris

	v = PlayerReplicator.GetLocalPlayer():expect()
	local replicator = v.Replicator

	LoadoutEditor._type = iris.State("Towers")
	LoadoutEditor._search = iris.State("")

	LoadoutEditor._towers = {}
	LoadoutEditor._consumables = {}

	LoadoutEditor._searchTowers = nil
	LoadoutEditor._searchConsumables = nil

	LoadoutEditor._equippedTowers = iris.State(v.EquippedTowers or {})
	LoadoutEditor._equippedConsumables = iris.State(v.EquippedConsumables or {})

	replicator:GetStateChangedSignal("EquippedTowers"):Connect(function(p)
		LoadoutEditor._equippedTowers:set(p)
	end)

	replicator:GetStateChangedSignal("EquippedConsumables"):Connect(function(p)
		LoadoutEditor._equippedConsumables:set(p)
	end)

	local function applySearch(p: string)
		local v2 = p or LoadoutEditor._search:get()

		if v2 == "" then
			LoadoutEditor._searchTowers = nil
			LoadoutEditor._searchConsumables = nil
		else
			local towers = {}
			local consumables = {}

			for _, tower in LoadoutEditor._towers do
				if not tower:lower():find(v2:lower()) then
					continue
				end

				table.insert(towers, tower)
			end

			for _, consumable in LoadoutEditor._consumables do
				if not consumable:lower():find(v2:lower()) then
					continue
				end

				table.insert(consumables, consumable)
			end

			table.sort(towers, function(a, b): boolean
				return a < b
			end)

			table.sort(consumables, function(a, b): boolean
				return a < b
			end)

			LoadoutEditor._searchTowers = towers
			LoadoutEditor._searchConsumables = consumables
		end
	end

	LoadoutEditor._search:onChange(applySearch)

	for k, v2 in { Tower = "_towers", Consumables = "_consumables" } do
		local content = Content(k)
		local names = {}

		LoadoutEditor[v2] = names

		for _, child in content:GetChildren() do
			if not table.find(names, child.Name) then
				table.insert(names, child.Name)
			end
		end

		content.ChildAdded:Connect(function(child)
			if not table.find(names, child.Name) then
				table.insert(names, child.Name)
				applySearch()
			end
		end)
	end
end

return LoadoutEditor