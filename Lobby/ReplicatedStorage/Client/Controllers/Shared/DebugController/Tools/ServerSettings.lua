local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)
require(script.Parent.Types)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local v = nil

local iris = nil
local ServerSettings = {}

ServerSettings.Name = "Server Settings"

local function runCommand(p: string) -- 9 equivalent calls inferred from this helper
	task.spawn(function()
		if not ServerSettings._cmdrFunction then
			ServerSettings._cmdrFunction = ReplicatedStorage:WaitForChild("CmdrClient"):WaitForChild("CmdrFunction")
		end

		ServerSettings._cmdrFunction:InvokeServer(p)
	end)
end

function ServerSettings.createWindows()
	iris.Window({ [iris.Args.Window.Title] = "Server Settings", [iris.Args.Window.NoClose] = true }, {
		size = iris.State(Vector2.new(400, 200)),
		position = iris.State(Vector2.new(600, 450))
	})

	if iris.SliderNum({ "Time-Scale", 0.1, 0, 20 }, { number = ServerSettings.timeScale }).numberChanged() then
		runCommand(`time-scale {ServerSettings.timeScale:get()}`) -- inferred equivalent call
	end

	if iris.InputNum({
		[iris.Args.InputNum.Text] = "Desired Wave",
		[iris.Args.InputNum.NoButtons] = true,
		[iris.Args.InputNum.Min] = 0,
		[iris.Args.InputNum.Max] = 60,
		[iris.Args.InputNum.Increment] = 1,
		[iris.Args.InputNum.Format] = { "%d" }
	}, { number = ServerSettings.desiredWave }) then
		runCommand(`wave {ServerSettings.desiredWave:get()}`) -- inferred equivalent call
	end

	iris.SameLine()

	if iris.Button({ "Cancel Timer" }).clicked() then
		runCommand("cancel_timer") -- inferred equivalent call
	end

	if iris.Button({ "God Mode" }).clicked() then
		runCommand("god") -- inferred equivalent call
	end

	if iris.Button({ "Uncap Towers" }).clicked() then
		runCommand("disable_tower_limit true") -- inferred equivalent call
	end

	iris.End()

	iris.SameLine()

	if iris.Button({ "Kill All" }).clicked() then
		runCommand("kill_all") -- inferred equivalent call
	end

	if iris.Button({ "Win Game" }).clicked() then
		runCommand("end_game Win") -- inferred equivalent call
	end

	if iris.Button({ "Lose Game" }).clicked() then
		runCommand("end_game Lose") -- inferred equivalent call
	end

	iris.End()

	iris.Text({ "Modifiers" })
	iris.Table({
		4,
		[iris.Args.Table.RowBg] = false,
		[iris.Args.Table.BordersOuter] = false,
		[iris.Args.Table.BordersInner] = false
	})
	local v2 = 1

	for _ = 1, 10 do
		for _ = 1, 4 do
			iris.NextColumn()

			local str = Enum2.GameModifier.ToString(v2)

			if not str then
				break
			end

			if tbl.find(ServerSettings.modifiers:get(), v2) then
				iris.Text({ str })
			elseif iris.Button({ str }).clicked() then
				runCommand(`add_modifier {str}`) -- inferred equivalent call
			end

			v2 += 1
		end
	end

	iris.End()

	iris.End()
end

function ServerSettings.init()
	iris = ServerSettings.Iris
	v = TagReplicator.getReplicatorEntityFromFolder(ReplicatedStorage:WaitForChild("Modifiers"))

	ServerSettings.timeScale = iris.State(GameState.State.TimeScale)
	ServerSettings.desiredWave = iris.State(0)
	ServerSettings.modifiers = iris.State({})

	v.Changed:Connect(function(p, p2)
		local v2 = tonumber(p)

		if not v2 then
			return
		end

		local v3 = p2 == true
		local v4 = ServerSettings.modifiers:get()

		if v3 then
			if not tbl.find(v4, v2) then
				tbl.insert(v4, v2)
				ServerSettings.modifiers:set(v4)
			end
		else
			tbl.remove(v4, tbl.find(v4, v2))
			ServerSettings.modifiers:set(v4)
		end
	end)

	for k in v:GetAllStates() do
		local v2 = tonumber(k)

		if not v2 then
			continue
		end

		local v3 = ServerSettings.modifiers:get()

		if tbl.find(v3, v2) then
			continue
		end

		tbl.insert(v3, v2)
		ServerSettings.modifiers:set(v3)
	end

	GameState.Replicator:GetStateChangedSignal("TimeScale"):Connect(function(p: number)
		ServerSettings.timeScale:set(p)
	end)
end

return ServerSettings