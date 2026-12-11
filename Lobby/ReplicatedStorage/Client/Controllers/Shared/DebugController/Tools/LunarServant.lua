local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(script.Parent.Types)

local iris = nil
local LunarServant = {}

LunarServant.Name = "Lunar Servant"

local function runCommand(p: string) -- 3 equivalent calls inferred from this helper
	task.spawn(function()
		if not LunarServant._cmdrFunction then
			LunarServant._cmdrFunction = ReplicatedStorage:WaitForChild("CmdrClient"):WaitForChild("CmdrFunction")
		end

		LunarServant.lastResult:set((tostring(LunarServant._cmdrFunction:InvokeServer(p))))
	end)
end

function LunarServant.canRun(): boolean
	return workspace:FindFirstChild("Type").Value == "Game"
end

function LunarServant.createWindows()
	iris.Window({ [iris.Args.Window.Title] = "Lunar Servant" }, {
		size = iris.State(Vector2.new(320, 140)),
		position = iris.State(Vector2.new(600, 300))
	})

	iris.SameLine()

	if iris.Button({ "Spawn" }).clicked() then
		runCommand("spawn_enemy \"Lunar Servant\"") -- inferred equivalent call
	end

	if iris.Button({ "Staff Throw" }).clicked() then
		runCommand("lunar_servant_cast StaffThrow") -- inferred equivalent call
	end

	if iris.Button({ "Summon" }).clicked() then
		runCommand("lunar_servant_cast Summon") -- inferred equivalent call
	end

	iris.End()

	iris.Text({ LunarServant.lastResult:get() })
	iris.Text({ "Gizmos > Lunar Servant Throw draws the hit area." })

	iris.End()
end

function LunarServant.init()
	iris = LunarServant.Iris
	LunarServant.lastResult = iris.State("Staff Throw needs a tower within range of the boss.")
end

return LunarServant