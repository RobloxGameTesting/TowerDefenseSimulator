local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

local v = { AdidasEvent = true }

local function warnViewError(p: string, p2: string, p3)
	warn(`Error occurred while {p} lobby view "{p2}": {p3}`)
end

local function mountView(parent, p)
	local name = p.Name
	local success, result = pcall(require, p)

	if not success then
		warn(`Error occurred while loading lobby view "{name}": {result}`)
	elseif typeof(result) == "function" or typeof(result) == "table" then
		local screen = Create("ScreenGui", {
			Name = `ReactLobby{name}`,
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			Parent = parent,
			DisplayOrder = (name == "Winter2024Event" or name == "CutsceneSkipButton") and 9999999 or 0
		})

		local root = ReactRoblox.createRoot(screen)
		local element = createElement(result, {
			setZIndexBehavior = function(zIndexBehavior)
				screen.ZIndexBehavior = zIndexBehavior
			end,
			setDisplayOrder = function(displayOrder)
				screen.DisplayOrder = displayOrder
			end,
			setIgnoreGuiInset = function(ignoreGuiInset)
				screen.IgnoreGuiInset = ignoreGuiInset
			end,
			setScreenInsets = function(screenInsets)
				screen.ScreenInsets = screenInsets
			end,
			screen = screen
		})

		local success2, result2 = pcall(function()
			root:render(element)
		end)

		if not success2 then
			warn(`Error occurred while rendering lobby view "{name}": {result2}`)

			screen:Destroy()
		end
	else
		local formatted = `view returned {typeof(result)} instead of React component`
		warn(`Error occurred while loading lobby view "{name}": {formatted}`)
	end
end

return {
	Init = function()
		local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

		for _, moduleScript in ipairs(script.Views:GetChildren()) do
			if not moduleScript:IsA("ModuleScript") or v[moduleScript.Name] then
				continue
			end

			task.spawn(mountView, playerGui, moduleScript)
		end
	end
}