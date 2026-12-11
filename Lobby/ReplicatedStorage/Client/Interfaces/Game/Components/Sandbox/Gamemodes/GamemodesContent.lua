local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Collapsible = require(ReplicatedStorage.Client.Interfaces.Game.Components.Sandbox.Collapsible)
local GamemodesEntry = require(script.Parent.GamemodesEntry)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local SandboxStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.SandboxStore)
local useCharmBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmBinding)
local useGamemodes = require(ReplicatedStorage.Client.Interfaces.Hooks.useGamemodes)

local useHasSandboxGamepass = require(ReplicatedStorage.Client.Interfaces.Hooks.useHasSandboxGamepass)
local useSandboxUnlock = require(ReplicatedStorage.Client.Interfaces.Hooks.useSandboxUnlock)
local useSandboxWhitelist = require(ReplicatedStorage.Client.Interfaces.Hooks.useSandboxWhitelist)

local createElement = React.createElement

return function()
	local mapped = useCharmBinding(SandboxStore.getState):map(function(p): boolean
		return p.SelectedTab == "Gamemodes"
	end)

	local v = useSandboxUnlock("Gamemodes")
	local v2 = useHasSandboxGamepass()
	local v3 = useSandboxWhitelist("Gamemodes")
	local v4 = useGamemodes()

	local v5 = React.useMemo(function()
		local children = {}

		for k, v5 in v4 do
			local children2 = {}
			local flag = false

			for _, v6 in v5 do
				if not (v3[`{v6.gamemode}/{v6.id}`] or RunService:IsStudio()) then
					continue
				end

				flag = true
				children2[v6] = createElement(GamemodesEntry, {
					gamemode = v6.gamemode,
					name = v6.displayName,
					id = v6.id,
					locked = not v2 and not v[`{v6.gamemode}/{v6.id}`],
					enabled = true,
					idx = 1
				})
			end

			if not flag then
				continue
			end

			children2.grid = createElement("UIGridLayout", {
				CellSize = UDim2.fromOffset(138, 138),
				CellPadding = UDim2.fromOffset(0, 0),
				SortOrder = Enum.SortOrder.Name,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Top
			}, {
				ratio = createElement("UIAspectRatioConstraint")
			})

			children[k] = createElement(Collapsible, { name = k, content = children2 })
		end

		return children
	end, { v4, v3, v, v2 })

	return createElement("ScrollingFrame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Visible = mapped,
		ClipsDescendants = true,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new()
	}, {
		content = createElement(React.Fragment, {}, v5),
		padding = createElement("UIPadding", {
			PaddingTop = UDim.new(0, 5),
			PaddingBottom = UDim.new(0, 5),
			PaddingLeft = UDim.new(0, 5),
			PaddingRight = UDim.new(0, 5)
		}),
		list = createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.Name,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			FillDirection = Enum.FillDirection.Vertical
		})
	})
end