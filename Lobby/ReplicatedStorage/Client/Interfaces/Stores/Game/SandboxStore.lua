local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Charm = require(ReplicatedStorage.Packages.Charm)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local initial = {
	PanelEnabled = false,
	PanelDisabledModifier = {},
	SelectedTab = "Enemies",
	SearchTerm = "",
	EnemySpawnAmount = 1,
	EnemySpawnDelay = 1,
	UnitSpawnAmount = 1,
	UnitSpawnDelay = 1,
	Timescale = 1,
	Health = 100,
	Invincible = true,
	InfiniteCash = true,
	InfiniteTowers = false,
	NoConsumableCooldowns = false,
	MusicEnabled = true,
	VoteSkipEnabled = true,
	SkillsEnabled = true,
	Pause = false,
	GoldenPerks = false,
	DesiredWave = 0,
	Level = 0
}

local signal, v = Charm.signal(initial)

local SandboxStore = {}
SandboxStore.getState = signal
SandboxStore.Initial = initial
local v2 = false
local flag = false

function SandboxStore.updateStateRaw(items)
	local clone = tbl.deepClone(signal())

	for k, item in pairs(items) do
		clone[k] = item
	end

	v(clone)
end

function SandboxStore.setPanelEnabled(panelEnabled: boolean)
	assert(panelEnabled ~= nil, "Enabled is nil")

	local clone = tbl.deepClone(signal())
	clone.PanelEnabled = panelEnabled
	v(clone)
end

function SandboxStore.setDisabledModifier(p: string, flag2: boolean)
	assert(flag2 ~= nil, "Enabled is nil")
	assert(p, "id is nil")

	local clone = tbl.deepClone(signal())
	clone.PanelDisabledModifier[p] = flag2 or nil
	v(clone)
end

function SandboxStore.setSelected(selectedTab: string)
	assert(selectedTab, "Selected is nil")

	local clone = tbl.deepClone(signal())
	clone.SelectedTab = selectedTab
	clone.SearchTerm = ""
	v(clone)
end

function SandboxStore.toggle()
	local clone = tbl.deepClone(signal())
	clone.PanelEnabled = not clone.PanelEnabled
	v(clone)
end

function SandboxStore.setSearchTerm(searchTerm: string)
	assert(searchTerm, "Term is nil")

	local clone = tbl.deepClone(signal())
	clone.SearchTerm = searchTerm
	v(clone)
end

function SandboxStore.setOption(p: string, p2, flag2: boolean?)
	assert(p, `ID {p} is nil`)
	assert(p2 ~= nil, `Value {p2} is nil (ID: {p})`)

	local clone = tbl.deepClone(signal())
	clone[p] = p2
	v(clone)

	if not flag2 then
		NewNetwork.Channel("Sandbox"):fireServer("SetOption", p, p2)
	end
end

local function setupChannel()
	if flag then
		return
	end

	flag = true

	NewNetwork.Channel("Sandbox"):onEvent("ForceOptions", function(p)
		p.PanelEnabled = nil
		p.PanelDisabledModifier = nil
		p.SelectedTab = nil
		p.SearchTerm = nil

		SandboxStore.updateStateRaw(p)
	end)
end

function SandboxStore.start()
	if v2 or not RunService:IsClient() then
		return
	end

	v2 = true

	task.spawn(function()
		while not GameState.State.AcceptingConnections do
			task.wait()
		end

		if GameState.State.GameMode == "Sandbox" and not flag then
			flag = true

			NewNetwork.Channel("Sandbox"):onEvent("ForceOptions", function(p)
				p.PanelEnabled = nil
				p.PanelDisabledModifier = nil
				p.SelectedTab = nil
				p.SearchTerm = nil

				SandboxStore.updateStateRaw(p)
			end)
		end

		GameState.Replicator:GetStateChangedSignal("GameMode"):Connect(function()
			if GameState.State.GameMode == "Sandbox" then
				if flag then
					return
				end

				flag = true

				NewNetwork.Channel("Sandbox"):onEvent("ForceOptions", function(p)
					p.PanelEnabled = nil
					p.PanelDisabledModifier = nil
					p.SelectedTab = nil
					p.SearchTerm = nil

					SandboxStore.updateStateRaw(p)
				end)
			end
		end)
	end)

	GameState.Replicator.Changed:Connect(function(p, timescale)
		if p == "TimeScale" then
			SandboxStore.updateStateRaw({
				Timescale = timescale,
				Pause = timescale == 0
			})
		elseif p == "HealthPerTeam" then
			local v3 = timescale[Enum2.Team.Player]

			if not v3 then
				return
			end

			SandboxStore.updateStateRaw({ Health = v3.Current })
		end
	end)
end

SandboxStore.start()

return SandboxStore