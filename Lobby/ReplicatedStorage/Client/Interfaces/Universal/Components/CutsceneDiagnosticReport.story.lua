local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CutsceneDiagnostics = require(ReplicatedStorage.Client.Modules.CutsceneDiagnostics)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local CutsceneDiagnosticReport = require(script.Parent.CutsceneDiagnosticReport)

local v = CutsceneDiagnostics.new()

for i = 1, 360 do
	v:Record({
		time = i / 60 + 87,
		dt = 1 / 60,
		frame = i + 5220,
		camera = CFrame.new(i, 12, 8),
		renderCamera = CFrame.new(i, 12, 8),
		fov = 70,
		cameraId = 1,
		cameraType = "Scriptable",
		paused = false,
		freecam = false
	})
end

local export = v:Export({ scene = "UI Labs illustrative capture", sourceFPS = 60 })

local function Story(p)
	local state, setState = React.useState(false)

	if state then
		return React.createElement("TextButton", {
			Size = UDim2.fromOffset(200, 40),
			Text = "Reopen diagnostics",
			[React.Event.Activated] = function()
				setState(false)
			end
		})
	else
		local createElement = React.createElement
		local report

		if p.controls.empty then
			report = CutsceneDiagnostics.new():Export({})
		else
			report = export
		end

		return createElement(CutsceneDiagnosticReport, {
			report = report,
			onClose = function()
				setState(true)
			end
		})
	end
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = { empty = false },
	story = Story
}