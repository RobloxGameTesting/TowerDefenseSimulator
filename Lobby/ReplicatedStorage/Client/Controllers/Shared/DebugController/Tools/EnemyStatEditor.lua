local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Client.Controllers.Shared.DebugController.Tools.Types)

local iris = nil
local EnemyStatEditor = {}

EnemyStatEditor.Name = "Enemy Stat Editor"

EnemyStatEditor._enemies = {}

local function replicateStats(value: string, p)
	local match = value:match("^Legacy - (.+)$")
	local v

	if match then
		value = match
		v = false
	else
		v = true
	end

	local jsonEncode = HttpService:JSONEncode({ [value] = p })

	if not EnemyStatEditor._cmdrFunction then
		EnemyStatEditor._cmdrFunction = ReplicatedStorage:WaitForChild("CmdrClient"):WaitForChild("CmdrFunction")
	end

	EnemyStatEditor._cmdrFunction:InvokeServer(`set_enemy_stats {v} "{jsonEncode:gsub("\"", "\\\"")}"`)
end

function EnemyStatEditor.canRun(): boolean
	return workspace:FindFirstChild("Type").Value == "Game"
end

function EnemyStatEditor.createWindows()
	iris.Window({
		[iris.Args.Window.Title] = "Enemy Stat Editor",
		[iris.Args.Window.NoClose] = true
	}, {
		size = iris.State(Vector2.new(400, 200)),
		position = iris.State(Vector2.new(600, 450))
	})

	iris.ComboArray({ "Enemy Selection" }, { index = EnemyStatEditor._enemy }, EnemyStatEditor._allEnemies)

	iris.Separator()

	iris.EditableTable({}, { table = EnemyStatEditor._enemyState })

	iris.End()
end

function EnemyStatEditor.init()
	if workspace:FindFirstChild("Type").Value ~= "Game" then
		return
	end

	iris = EnemyStatEditor.Iris

	local content = ReplicatedStorage:WaitForChild("Content")
	local values = {}

	for _, childName in { "Enemies", "NewEnemies" } do
		local v = childName == "Enemies"

		for _, child in content:WaitForChild(childName):GetChildren() do
			if child:FindFirstChild("Stats") then
				local Stats = require(child.Stats)
				local formatted = `{v and "Legacy - " or ""}{child.Name}`

				EnemyStatEditor._enemies[formatted] = Stats
				table.insert(values, formatted)
			else
				warn("WARNING: Enemy " .. child.Name .. " does not have a Stats module")
			end
		end
	end

	table.sort(values, function(a, b): boolean
		return a < b
	end)

	EnemyStatEditor._allEnemies = values

	EnemyStatEditor._enemy = iris.State(values[1])
	EnemyStatEditor._enemyState = iris.State(EnemyStatEditor._enemies[values[1]])

	EnemyStatEditor._enemy:onChange(function(p)
		EnemyStatEditor._enemyState:set(EnemyStatEditor._enemies[p])
	end)

	EnemyStatEditor._enemyState:onChange(function(p)
		local v = EnemyStatEditor._enemy:get()

		if EnemyStatEditor._enemies[v] ~= p then
			return
		end

		replicateStats(v, p)
	end)
end

return EnemyStatEditor