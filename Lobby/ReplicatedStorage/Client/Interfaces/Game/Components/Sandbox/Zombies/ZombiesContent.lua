local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Collapsible = require(ReplicatedStorage.Client.Interfaces.Game.Components.Sandbox.Collapsible)
local Content = require(ReplicatedStorage.Shared.Modules.Content)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local SandboxStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.SandboxStore)
local SandboxValidation = require(ReplicatedStorage.Shared.Data.SharedData.SandboxValidation)
local Searchbox = require(script.Parent.Parent.Searchbox)
local ZombieEntry = require(script.Parent.ZombieEntry)
local fzy = require(ReplicatedStorage.Shared.Modules.fzy)
local useCharmBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmBinding)
local useEnemies = require(ReplicatedStorage.Client.Interfaces.Hooks.useEnemies)

local useHasSandboxGamepass = require(ReplicatedStorage.Client.Interfaces.Hooks.useHasSandboxGamepass)
local useSandboxUnlock = require(ReplicatedStorage.Client.Interfaces.Hooks.useSandboxUnlock)
local useSandboxWhitelist = require(ReplicatedStorage.Client.Interfaces.Hooks.useSandboxWhitelist)

local createElement = React.createElement
local useState = React.useState
local useMemo = React.useMemo

local v = { Legacy = 2, Modern = 1 }

local content = Content("NewEnemies")

local function getEnemyDisplayName(childName: string)
	local child = content:FindFirstChild(childName)
	local stats = child and child:FindFirstChild("Stats")

	if not (stats and stats:IsA("ModuleScript")) then
		return nil
	end

	local success, result = pcall(require, stats)

	if success and typeof(result) == "table" then
		return result.DisplayName
	end

	return nil
end

local function isCurrentEnemy(childName: string): boolean
	return content:FindFirstChild(childName) ~= nil
end

return function()
	local v2 = useCharmBinding(SandboxStore.getState)

	local state, setState = useState(Enum.SortOrder.Name)
	local state2, setState2 = useState(nil)

	local mapped = v2:map(function(p): boolean
		return p.SelectedTab == "Enemies"
	end)

	local v3 = useSandboxWhitelist("Enemies")
	local v4 = useSandboxUnlock("Enemies")
	local v5 = useHasSandboxGamepass()
	local v6 = useEnemies()

	local v7 = useMemo(function()
		local v7 = SandboxValidation.withEnemyDisplayNameAliases(v4, getEnemyDisplayName, isCurrentEnemy)
		local v8 = state2 ~= nil
		local children = {}
		local children2 = {}

		for _, enemyName in v6 do
			if not (not v8 or state2[enemyName]) then
				continue
			end

			local legacy = string.sub(enemyName, #enemyName - 6) == " Legacy"
			local v9

			if legacy then
				v9 = string.sub(enemyName, 1, #enemyName - 7)
			else
				v9 = enemyName
			end

			if not (v3[v9] or v7[v9]) then
				continue
			end

			local v10 = legacy and "Legacy" or "Modern"
			local children3 = children[v10] or {}
			local displayName

			if legacy then
				displayName = string.sub(enemyName, 1, #enemyName - 7)
			else
				displayName = enemyName
			end

			children3[enemyName] = createElement(ZombieEntry, {
				enemyName = enemyName,
				displayName = displayName,
				legacy = legacy,
				enabled = true,
				locked = not v5 and not v7[enemyName],
				idx = 1
			})

			children[v10] = children3
		end

		for k, content2 in children do
			content2.grid = createElement("UIGridLayout", {
				CellSize = UDim2.fromOffset(145, 145),
				CellPadding = UDim2.fromOffset(10, 10),
				SortOrder = state,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Top
			}, {
				ratio = createElement("UIAspectRatioConstraint")
			})

			children2[k] = createElement(Collapsible, {
				name = k,
				content = content2,
				layoutOrder = v[k]
			})
		end

		return children2
	end, { v6, state2, v3, v4, v5 })

	local v8 = React.useCallback(function(callback)
		local set = {}

		for _, v8 in v6 do
			if callback(v8) then
				set[v8] = true
			end
		end

		setState2(set)
	end, { v6 })

	return createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Visible = mapped,
		ClipsDescendants = true
	}, {
		searchbox = createElement(Searchbox, {
			Text = "Search for Enemies",
			OnSearch = function(p: string)
				if p == "" then
					setState2(nil)

					setState(Enum.SortOrder.Name)
				else
					local filtered = fzy.filter(p, v6, false, true)
					table.sort(filtered, function(a, b): boolean
						return a[3] > b[3]
					end)

					v8(function(p2): boolean
						for _, v9 in filtered do
							if v6[v9[1]] == p2 and v9[2] then
								return true
							end
						end

						return false
					end)

					setState(Enum.SortOrder.LayoutOrder)
				end
			end
		}),
		content = createElement("ScrollingFrame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, -45),
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(0.5, 1),
			Visible = mapped,
			ClipsDescendants = true,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(),
			TopImage = "",
			BottomImage = "",
			BorderSizePixel = 0
		}, {
			content = React.createElement(React.Fragment, {}, v7),
			padding = createElement("UIPadding", {
				PaddingTop = UDim.new(0, 5),
				PaddingBottom = UDim.new(0, 5),
				PaddingLeft = UDim.new(0, 5),
				PaddingRight = UDim.new(0, 5)
			}),
			list = createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				FillDirection = Enum.FillDirection.Vertical
			})
		})
	})
end