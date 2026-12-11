local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(script.Parent.Types)

local iris = nil
local PlacementEditor = {}

PlacementEditor.Name = "Placement Editor"

local function runCommand(p: string) -- 2 equivalent calls inferred from this helper
	task.spawn(function()
		if not PlacementEditor._cmdrFunction then
			PlacementEditor._cmdrFunction = ReplicatedStorage:WaitForChild("CmdrClient"):WaitForChild("CmdrFunction")
		end

		if p == "save_placement" then
			PlacementEditor.savePlacementJson:set(PlacementEditor._cmdrFunction:InvokeServer(p))
		else
			PlacementEditor._cmdrFunction:InvokeServer(p)
		end
	end)
end

function PlacementEditor.canRun(): boolean
	return workspace:FindFirstChild("Type").Value == "Game"
end

function PlacementEditor.createWindows()
	iris.Window({ [iris.Args.Window.Title] = "Placement Editor", [iris.Args.Window.NoClose] = true }, {
		size = iris.State(Vector2.new(400, 200)),
		position = iris.State(Vector2.new(600, 450))
	})

	local value = iris.InputText({ [iris.Args.InputText.Text] = "Placement JSON" }, {
		text = PlacementEditor.placementJson
	}).state.text.value

	if value then
		PlacementEditor.placementJson:set("")
		runCommand(`load_placement {value}`) -- inferred equivalent call
	end

	if iris.Button({ "Save" }).clicked() then
		runCommand("save_placement") -- inferred equivalent call
	end

	iris.InputText(
		{
			[iris.Args.InputText.Text] = "Placement Output",
			[iris.Args.InputText.ReadOnly] = true,
			[iris.Args.InputText.MultiLine] = true
		},
		{ text = PlacementEditor.savePlacementJson }
	)

	iris.End()
end

function PlacementEditor.init()
	iris = PlacementEditor.Iris

	PlacementEditor.placementJson = iris.State("")
	PlacementEditor.savePlacementJson = iris.State("")
end

return PlacementEditor