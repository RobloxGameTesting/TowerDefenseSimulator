local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("UserInputService")

local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
require(script.Parent.Types)

local iris = nil
local SystemsProfiler = {}

SystemsProfiler.Name = "Systems Profiler"

local v = { "Custom", "RenderStepped", "Heartbeat", "Stepped", "PreSimulation" }

local seenStates = {}

local function getSeenStates()
	for _, v2 in v do
		local profile = Scheduler.profiles[v2]

		if not profile then
			continue
		end

		for k in profile do
			if not seenStates[k] then
				seenStates[k] = true
			end
		end
	end

	return seenStates
end

function SystemsProfiler.canRun(): boolean
	return true
end

function SystemsProfiler.createWindows()
	iris.Window({
		[iris.Args.Window.Title] = SystemsProfiler.Name,
		[iris.Args.Window.NoClose] = true
	}, {
		size = iris.State(Vector2.new(400, 200)),
		position = iris.State(Vector2.new(600, 450))
	})

	iris.Text("Press Shift + F4 to pause/resume")

	for _, v2 in v do
		local state = iris.State({})
		local state2 = iris.State(false)
		local profile = Scheduler.profiles[v2]

		if not profile then
			continue
		end

		iris.CollapsingHeader({ `{v2} Systems` }, { isUncollapsed = state2 })

		if state2:get() then
			if not SystemsProfiler._paused:get() then
				local v3 = {}

				for k, v4 in profile do
					if not Scheduler.disabledSystems[k] then
						table.insert(v3, { name = k, value = v4.average })
					end
				end

				state:set(v3)
			end

			iris.PlotTimeGraph({ "" }, { values = state })
		end

		iris.End()
	end

	iris.End()

	iris.Window({ [iris.Args.Window.Title] = "Toggle Systems", [iris.Args.Window.NoClose] = true }, {
		size = iris.State(Vector2.new(400, 200)),
		position = iris.State(Vector2.new(600, 700))
	})

	for k in getSeenStates() do
		local state = iris.State(Scheduler.disabledSystems[k] ~= true)
		iris.Checkbox({ k }, { isChecked = state })

		if state:changed() then
			Scheduler.disabledSystems[k] = state:get() == false
		end
	end

	iris.End()
end

function SystemsProfiler.init()
	iris = SystemsProfiler.Iris

	SystemsProfiler._disabled = iris.State({})
	SystemsProfiler._paused = iris.State(false)

	ContextActionService:BindAction("TOGGLE_SCHEDULER_PAUSED", function(_, p, object)
		if p ~= Enum.UserInputState.Begin or not object:IsModifierKeyDown(Enum.ModifierKey.Shift) then
			return
		end

		SystemsProfiler._paused:set(not SystemsProfiler._paused:get())
	end, false, Enum.KeyCode.F4)
end

return SystemsProfiler