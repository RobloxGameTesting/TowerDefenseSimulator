local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Client.Controllers.Shared.DebugController.Tools.Types)

local iris = nil
local TowerStatEditor = {}

TowerStatEditor.Name = "Tower Stat Editor"
TowerStatEditor._towers = {}

local function replicateStats(p: string, p2)
	local jsonEncode = HttpService:JSONEncode({ [p] = p2 })

	if not TowerStatEditor._cmdrFunction then
		TowerStatEditor._cmdrFunction = ReplicatedStorage:WaitForChild("CmdrClient"):WaitForChild("CmdrFunction")
	end

	TowerStatEditor._cmdrFunction:InvokeServer(`set_tower_stats "{jsonEncode:gsub("\"", "\\\"")}"`)
end

function TowerStatEditor.canRun(): boolean
	return workspace:FindFirstChild("Type").Value == "Game"
end

function TowerStatEditor.createWindows()
	iris.Window({
		[iris.Args.Window.Title] = "Tower Stat Editor",
		[iris.Args.Window.NoClose] = true
	}, {
		size = iris.State(Vector2.new(400, 200)),
		position = iris.State(Vector2.new(500, 200))
	})

	iris.ComboArray({ "Tower Selection" }, { index = TowerStatEditor._tower }, TowerStatEditor._allTowers)

	iris.Separator()

	iris.EditableTable({}, { table = TowerStatEditor._towerState })

	iris.End()
end

function TowerStatEditor.init()
	iris = TowerStatEditor.Iris

	local names = {}

	for _, child in ReplicatedStorage:WaitForChild("Content"):WaitForChild("Tower"):GetChildren() do
		local Stats = require(child:WaitForChild("Stats"))
		TowerStatEditor._towers[child.Name] = Stats.Stats
		table.insert(names, child.Name)
	end

	table.sort(names, function(a, b): boolean
		return a < b
	end)

	TowerStatEditor._allTowers = names

	TowerStatEditor._tower = iris.State(names[1])
	TowerStatEditor._towerState = iris.State(TowerStatEditor._towers[names[1]])

	TowerStatEditor._tower:onChange(function(p)
		TowerStatEditor._towerState:set(TowerStatEditor._towers[p])
	end)

	TowerStatEditor._towerState:onChange(function(p)
		local v = TowerStatEditor._tower:get()

		if TowerStatEditor._towers[v] ~= p then
			return
		end

		replicateStats(v, p)
	end)
end

return TowerStatEditor