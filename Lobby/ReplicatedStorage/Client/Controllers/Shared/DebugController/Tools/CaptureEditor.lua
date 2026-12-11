local Players = game:GetService("Players")

require(script.Parent.Types)

local iris = nil
local CaptureEditor = {}

CaptureEditor.Name = "Capture Editor"

function CaptureEditor.canRun(): boolean
	return workspace:FindFirstChild("Type").Value == "Game"
end

function CaptureEditor.createWindows()
	iris.Window({ [iris.Args.Window.Title] = "Capture Editor" }, {
		size = iris.State(Vector2.new(400, 200)),
		position = iris.State(Vector2.new(600, 450))
	})

	iris.SameLine()

	if iris.Button({ "Toggle Players" }).clicked() then
		CaptureEditor.togglePlayers:set(not CaptureEditor.togglePlayers:get())

		for _, v in Players:GetPlayers() do
			if not v.Character then
				continue
			end

			for _, descendant in v.Character:GetDescendants() do
				if not (descendant:IsA("BasePart") or descendant:IsA("Decal") or descendant:IsA("ParticleEmitter")) then
					continue
				end

				descendant.LocalTransparencyModifier = CaptureEditor.togglePlayers:get() and 1 or 0
			end
		end
	end

	if iris.Button({ "Toggle Season Currency" }).clicked() then
		print("TODO: hide season currency")
	end

	if iris.Button({ "Toggle Cash UI" }).clicked() then
		CaptureEditor.toggleCashUI:set(not CaptureEditor.toggleCashUI:get())
	end

	iris.End()

	iris.SameLine()

	if iris.Button({ "Toggle Highlights" }).clicked() then
		CaptureEditor.toggleHighlights:set(not CaptureEditor.toggleHighlights:get())
	end

	iris.End()

	iris.End()
end

function CaptureEditor.init()
	iris = CaptureEditor.Iris

	CaptureEditor.togglePlayers = iris.State(false)
	CaptureEditor.toggleCashUI = iris.State(false)
	CaptureEditor.toggleHighlights = iris.State(false)
end

return CaptureEditor