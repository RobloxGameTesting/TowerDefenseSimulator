local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AdminsEntry = require(script.Parent.AdminsEntry)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local SandboxStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.SandboxStore)
local useCharmBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmBinding)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)
local usePlayers = require(ReplicatedStorage.Client.Interfaces.Hooks.usePlayers)

local createElement = React.createElement

local LocalPlayer = Players.LocalPlayer

return function()
	local mapped = useCharmBinding(SandboxStore.getState):map(function(p): boolean
		return p.SelectedTab == "Admins"
	end)

	local v = usePlayers()
	local v2 = useGameStateValue("OwnedAdmins", {})
	local v3 = useGameStateValue("SandboxAdmins", {})

	local v4 = React.useMemo(function()
		local v4 = v2[tostring(LocalPlayer.UserId)] or {}
		local children = {}

		for _, v5 in v do
			local userId = v5.UserId

			children[userId] = createElement(AdminsEntry, {
				id = userId,
				enabled = true,
				owned = v4[tostring(userId)] or false,
				selected = v3[tostring(userId)] or false,
				idx = 1
			})
		end

		return children
	end, { v, v2, v3 })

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
		content = React.createElement(React.Fragment, {}, v4),
		padding = createElement("UIPadding", {
			PaddingTop = UDim.new(0, 10),
			PaddingBottom = UDim.new(0, 10),
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10)
		}),
		grid = createElement("UIGridLayout", {
			CellSize = UDim2.fromOffset(138, 138),
			CellPadding = UDim2.fromOffset(15, 15),
			SortOrder = Enum.SortOrder.Name,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Top
		}, {
			ratio = createElement("UIAspectRatioConstraint")
		})
	})
end