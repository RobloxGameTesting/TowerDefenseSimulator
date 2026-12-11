local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Charm = require(ReplicatedStorage.Packages.Charm)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local SpotlightStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.SpotlightStore)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

local value = workspace:WaitForChild("Type").Value

local v = {
	Game = { GlitchEffectTextEvent = false },
	Lobby = { Communications = true, Hotbar = true }
}

local function shouldSkipView(moduleScript) -- 1 equivalent call inferred from this helper
	local v2 = v[value]
	return v2 and v2[moduleScript.Name]
end

local function warnViewError(p: string, p2: string, p3)
	warn(`Error occurred while {p} universal view "{p2}": {p3}`)
end

local function mountView(parent, p, p2)
	local name = p.Name
	local success, result = pcall(require, p)

	if not success then
		warn(`Error occurred while loading universal view "{name}": {result}`)
	elseif typeof(result) == "function" or typeof(result) == "table" then
		local screen

		if p2[name] then
			screen = p2[name]
		else
			screen = Create("ScreenGui", {
				Name = `ReactUniversal{name}`,
				ResetOnSpawn = false,
				ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
				DisplayOrder = name == "QAWatermark" and 9999 or name == "SelectionList" and 9999 or 1001,
				Parent = parent
			})
		end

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
			warn(`Error occurred while rendering universal view "{name}": {result2}`)

			screen:Destroy()
		end
	else
		local formatted = `view returned {typeof(result)} instead of React component`
		warn(`Error occurred while loading universal view "{name}": {formatted}`)
	end
end

local Universal = {}

function Universal.OnSpotlight(callback)
	local function onSpotlight()
		callback(SpotlightStore.getState().selected)
	end

	callback(SpotlightStore.getState().selected)

	return Charm.listen(function()
		return SpotlightStore.getState().selected
	end, onSpotlight)
end

function Universal.Init()
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

	local v2 = {
		Dialog = Create("ScreenGui", {
			Name = "ReactOverridesDialog",
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			IgnoreGuiInset = true,
			DisplayOrder = 1002,
			Parent = playerGui
		}),
		TopBar = Create("ScreenGui", {
			Name = "ReactOverridesTopBar",
			ResetOnSpawn = false,
			IgnoreGuiInset = true,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets,
			Parent = playerGui
		}),
		Vote = Create("ScreenGui", {
			Name = "ReactOverridesVote",
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			DisplayOrder = 1000,
			Parent = playerGui
		}),
		CurseVoteView = Create("ScreenGui", {
			Name = "ReactOverridesCurseVoteView",
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			DisplayOrder = 99999,
			IgnoreGuiInset = true,
			Parent = playerGui
		}),
		Tooltips = Create("ScreenGui", {
			Name = "ReactOverridesTooltips",
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			DisplayOrder = 10000,
			Parent = playerGui
		}),
		Spotlight = Create("ScreenGui", {
			Name = "ReactOverridesSpotlight",
			ResetOnSpawn = false,
			IgnoreGuiInset = true,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			DisplayOrder = 10000,
			Parent = playerGui
		}),
		Loading = Create("ScreenGui", {
			Name = "ReactOverridesLoading",
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			IgnoreGuiInset = true,
			DisplayOrder = 100000,
			Parent = playerGui
		}),
		Modifiers = Create("ScreenGui", {
			Name = "ReactOverridesModifiers",
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			IgnoreGuiInset = true,
			DisplayOrder = -1000,
			Parent = playerGui
		}),
		Notifications = Create("ScreenGui", {
			Name = "ReactOverridesNotifications",
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			IgnoreGuiInset = true,
			DisplayOrder = 10000,
			Parent = playerGui
		}),
		SoftShutdown = Create("ScreenGui", {
			Name = "SoftShutdown",
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			IgnoreGuiInset = true,
			DisplayOrder = 1000000,
			Parent = playerGui
		}),
		PlayerCountdown = Create("ScreenGui", {
			Name = "PlayerCountdown",
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			IgnoreGuiInset = true,
			DisplayOrder = 10000,
			Parent = playerGui
		})
	}

	for _, moduleScript in ipairs(script.Views:GetChildren()) do
		if not moduleScript:IsA("ModuleScript") or shouldSkipView(moduleScript) then -- inferred equivalent call
			continue
		end

		task.spawn(mountView, playerGui, moduleScript, v2)
	end
end

return Universal