local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

local function warnViewError(p: string, p2: string, p3)
	warn(`Error occurred while {p} NPC view "{p2}": {p3}`)
end

local function mountView(parent, p)
	local name = p.Name
	local success, result = pcall(require, p)

	if not success then
		warn(`Error occurred while loading NPC view "{name}": {result}`)
	elseif typeof(result) == "function" or typeof(result) == "table" then
		local screenGUI = Create("ScreenGui", {
			Name = `NPC VIEWS {name}`,
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			Parent = parent
		})

		local root = ReactRoblox.createRoot(screenGUI)
		local element = createElement(result, { screenGUI = screenGUI })

		local success2, result2 = pcall(function()
			root:render(element)
		end)

		if not success2 then
			warn(`Error occurred while rendering NPC view "{name}": {result2}`)

			screenGUI:Destroy()
		end
	else
		local formatted = `view returned {typeof(result)} instead of React component`
		warn(`Error occurred while loading NPC view "{name}": {formatted}`)
	end
end

return {
	Init = function()
		local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

		for _, moduleScript in script.Views:GetChildren() do
			if moduleScript:IsA("ModuleScript") then
				task.spawn(mountView, playerGui, moduleScript)
			end
		end
	end
}