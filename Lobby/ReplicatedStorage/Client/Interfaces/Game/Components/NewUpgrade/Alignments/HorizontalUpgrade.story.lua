local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared

local parent = script.Parent
local HorizontalUpgrade = require(parent.HorizontalUpgrade)

local React = require(Shared.UI.React)
local ReactRoblox = require(Shared.UI.ReactRoblox)

local tbl = require(Shared.Modules.Utils.table)

local Icons = require(ReplicatedStorage.Client.Interfaces.Icons)

local createElement = React.createElement
local useState = React.useState
local useBinding = React.useBinding
local useEffect = React.useEffect

local function story(_)
	local state, setState = useState(true)

	local state2, setState2 = useState("First Enemy")

	local state3, setState3 = useState({
		{ Icon = 5577896365, Value = 10 },
		{ Icon = 5577895610, Value = 200 },
		{ Icon = 5577896365, Value = 0.55 }
	})

	local state4, setState4 = useState({
		{ Icon = Icons.Attack, Tooltip = "Default DPS", Value = 363.64 },
		{ Icon = Icons.FireImmune, Tooltip = "Burn DPS", Value = 32 },
		{
			Icon = Icons.ExplosionDamage,
			PulseColor3 = Color3.fromRGB(255, 85, 85),
			TextColor3 = Color3.fromRGB(255, 85, 85),
			Tooltip = "Total DPS",
			Value = 395.64
		}
	})

	local towerActiveStats, v = useBinding({ Level = 2, TotalCost = 1000, TotalDamage = 0 })

	local towerAmmo, v2 = useBinding(60)
	local towerMaxAmmo, _ = useBinding(100)

	local towerSellValue, v3 = useBinding(12000)

	local stats = {
		{ Text = "10 → 11", Icon = 5577896365 },
		{ Text = "Hidden Detection", Icon = 12270723919 },
		{ Text = "Call to Arms (22.5% Firerate Buff)" },
		{
			Text = "Another Upgrade",
			Expand = { "First Effect", "Second Effect", "Second Effect", "Second Effect" }
		},
		{
			Text = "Upgraded Bombs",
			Expand = { "Acid Bombs", "30% Damage Buff and this is a very long long text", "0.5 Tick" }
		}
	}

	local stats2 = {
		{ Text = "20 → 40", Icon = 5577895610 },
		{ Text = "Lead Detection", Icon = 12270724694 },
		{ Text = "Call to Arms (22.5% Firerate Buff)" },
		{
			Text = "Another Upgrade",
			Expand = { "Little Different" }
		}
	}

	local state5, setState5 = useState({
		Level = 1,
		MaxLevel = 5,
		Name = "Tactical Blowback",
		Icon = 5587698246,
		Cost = 100,
		Affordable = true,
		Stats = stats
	})

	local state6, setState6 = useState({
		Level = 1,
		MaxLevel = 5,
		Name = "Tactical Blowback 2",
		Icon = 5587698246,
		Cost = 200,
		Affordable = true,
		Stats = stats2
	})

	local unitIndicators = {}
	local abilities = {}

	local powers = {}
	local unitSelectors = {}

	for k, name in { "Rifleman", "Grenadier", "Riot Guard" } do
		table.insert(unitIndicators, {
			Name = name,
			Interval = 15 + (k - 1) * 5,
			StartTick = 0,
			LayoutOrder = k
		})
	end

	local state7, setState7 = useState(1)

	table.insert(abilities, {
		Name = "Flight Pattern",
		LayoutOrder = 1,
		Price = 1000,
		Icon = 17846960799,
		CoolDown = 10,
		Level = 5,
		Selected = state7,
		OnSelected = function(p, p2)
			print("Selected Ability", p2.Name)
			setState7(p)
		end,
		OnActivated = function()
			print("Activated Ability")
		end,
		Options = {
			{ Name = "Default", Icon = 17832548233, Level = 0 },
			{ Name = "Figure8", Icon = 17858292405, Level = 2 }
		}
	})

	table.insert(abilities, {
		Name = "Emergency Order",
		LayoutOrder = 2,
		Icon = 138882912216221,
		CoolDown = 180,
		OnActivated = function()
			print("Activated Emergency Order")
		end
	})

	table.insert(abilities, {
		Name = "Bliss of Finality",
		LayoutOrder = 3,
		Icon = 85900402513558,
		CoolDown = 240,
		OnActivated = function()
			print("Activated Bliss of Finality")
		end
	})

	local state8, setState8 = useState(1)

	table.insert(powers, {
		LayoutOrder = 3,
		Level = 3,
		Selected = state8,
		OnSelected = function(p, p2)
			print("Selected Power", p2.Name)
			setState8(p)
		end,
		Options = {
			{ Name = "Fire", Icon = 15332760498, Level = 0, Value = 1 },
			{ Name = "Ice", Icon = 15332760300, Level = 2, Value = 2 },
			{ Name = "Poison", Icon = 15332760148, Level = 3, Value = 3 },
			{ Name = "Confuse", Icon = 15332760639, Level = 4, Value = 4 }
		}
	})

	local state9, setState9 = useState(3)
	local state10, setState10 = useState(1)

	table.insert(unitSelectors, {
		LayoutOrder = 4,
		Level = state9,
		Selected = state10,
		OnSelected = function(p, p2)
			print("Selected Unit", p2.Name)
			setState10(p)
			setState9(state9 + 1)
		end,
		HideSelectedName = true,
		HideOptionNames = true,
		Options = {
			{
				Name = "Rifleman",
				Icon = 17190812977,
				Level = 0,
				Value = "Rifleman",
				Tooltip = {
					Header = "Rifleman",
					Subject = "Unit",
					Content = {
						{ Text = "Shoot at enemies in bursts of rounds!" }
					}
				}
			},
			{ Name = "Grenadier", Icon = 17190813281, Level = 2, Value = "Grenadier" },
			{ Name = "Riot Guard", Icon = 17190812760, Level = 4, Value = "Riot Guard" },
			{ Name = "Field Medic", Icon = 17190813144, Level = 5, Value = "Field Medic" }
		},
		Interval = 15,
		StartTick = 0
	})

	useEffect(function()
		local flag = true

		task.spawn(function()
			task.wait(1)

			while flag do
				local clone = table.clone(towerActiveStats:getValue())
				clone.TotalDamage += math.random(1, 100)
				v(clone)

				local value = towerAmmo:getValue()
				local value2 = towerMaxAmmo:getValue()

				v2(value == value2 and 0 or math.min(value + math.random(1, 20), value2))

				if flag then
					task.wait(0.5)
				end
			end
		end)

		return function()
			flag = false
		end
	end, {})

	local function updateStats()
		local clone = table.clone(towerActiveStats:getValue())
		local clone2 = table.clone(clone)
		clone2.Level += 1
		clone2.TotalCost += math.random(1, 500)

		v(clone2)
		v3(towerSellValue:getValue() + 10000)
	end

	local function updateActiveStats()
		local function generateValue() -- 2 equivalent calls inferred from this helper
			local v4 = math.random(0, 5)
			local v5 = math.random(1, 4)

			if v5 == 1 then
				return v4 * 100
			elseif v5 == 2 then
				return v4 / 100
			elseif v5 == 3 then
				return v4 + 0.5
			end

			return v4
		end

		local clone = tbl.deepClone(state3)
		local clone2 = tbl.deepClone(state4)
		local v4 = { 5577896365, 5577895610, 5577896808, 5591343189 }

		for _ = 1, 3 do
			local v5 = math.random(1, 4)

			if v5 == 1 then
				local icon = v4[math.random(1, #v4)]
				local value = generateValue() -- inferred equivalent call
				table.insert(clone, { Icon = icon, Value = value })
			elseif v5 < 4 then
				if #clone > 1 then
					table.remove(clone, math.random(1, #clone))
				end
			else
				local v6 = clone[math.random(1, #clone)]
				v6.Value = generateValue() -- inferred equivalent call
			end
		end

		for _, v5 in ipairs(clone2) do
			v5.Value = math.round(math.random(250, 5000) / 10 * 100) / 100
		end

		setState3(clone)
		setState4(clone2)
	end

	return createElement(HorizontalUpgrade, {
		Visible = state,
		PlayerCash = useBinding(1000000),
		TowerName = "Shotgunner",
		TowerDisplayName = "Display Shotgunner",
		TowerModel = nil,
		TowerTarget = state2,
		TowerDetections = {
			{ Name = "Lead", Icon = 12270724694 },
			{ Name = "Hidden", Icon = 12270723919 },
			{ Name = "Flying", Icon = 12270724272 }
		},
		TowerStats = state3,
		TowerDPSStats = state4,
		TowerActiveStats = towerActiveStats,
		TowerSellValue = towerSellValue,
		CanEditTower = true,
		ShowTowerAmmo = true,
		TowerAmmo = towerAmmo,
		TowerMaxAmmo = towerMaxAmmo,
		TowersSelection = true,
		TowersSelectionAmount = 5,
		TowersSelected = 3,
		TopUpgradePath = state5,
		BottomUpgradePath = state5.Level > 2 and state6 or nil,
		TowerActions = {
			["Powers"] = powers,
			Abilities = abilities,
			UnitIndicators = unitIndicators,
			UnitSelectors = unitSelectors
		},
		OnSell = function()
			print("Sell Tower")

			setState(false)
			task.delay(1, function()
				setState(true)
			end)
		end,
		OnUpgrade = function(flag: boolean, flag2: boolean)
			if not flag then
				return print("You do not have enough money for this upgrade.")
			end

			if flag2 then
				print("Upgrade Bottom Path")
				local level = state6.Level % state6.MaxLevel + 1
				local v4 = level == state6.MaxLevel

				local deepCompare = tbl.deepCompare(state6.Stats, stats2)

				setState6({
					Level = level,
					MaxLevel = state6.MaxLevel,
					Name = level % 2 == 0 and "Upgrade 1" or "Upgrade 2",
					Icon = level % 2 == 0 and 3032133716 or 5587698246,
					Cost = level == 1 and 100 or state6.Cost * 15,
					Affordable = true,
					Stats = not v4 and (deepCompare and stats or stats2)
				})
			else
				print("Upgrade Main Path")
				local level = state5.Level % state5.MaxLevel + 1
				local v4 = level == state5.MaxLevel

				local deepCompare = tbl.deepCompare(state5.Stats, stats)

				setState5({
					Level = level,
					MaxLevel = state5.MaxLevel,
					Name = level % 2 == 0 and "Upgrade 1" or "Upgrade 2",
					Icon = level % 2 == 0 and 3032133716 or 5587698246,
					Cost = level == 1 and 100 or state5.Cost * 15,
					Affordable = true,
					Stats = not v4 and (deepCompare and stats2 or stats)
				})
			end

			updateActiveStats()
			updateStats()
		end,
		OnTarget = function(p: string)
			print("Selected Target", p)
			setState2(p)
		end
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(story))

	return function()
		root:unmount()
	end
end