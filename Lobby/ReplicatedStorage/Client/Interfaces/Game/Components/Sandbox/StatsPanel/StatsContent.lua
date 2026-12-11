local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Button = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewUpgrade.Alignments.BaseComponents.Button)

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)

local Container = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewUpgrade.Alignments.BaseComponents.Container)

local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local Icons2 = require(ReplicatedStorage.Client.Interfaces.Icons)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local Paywall = require(ReplicatedStorage.Client.Interfaces.Game.Components.Sandbox.Paywall)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local SandboxStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.SandboxStore)
local Searchbox = require(script.Parent.Parent.Searchbox)
local StatsDetectionEntry = require(script.Parent.StatsDetectionEntry)
local StatsEntry = require(script.Parent.StatsEntry)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
local Tooltip = require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)
local TowerPreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.TowerPreview)

local TowersEntry = require(ReplicatedStorage.Client.Interfaces.Game.Components.Sandbox.Towers.TowersEntry)
local fzy = require(ReplicatedStorage.Shared.Modules.fzy)
local Math = require(ReplicatedStorage.Shared.Modules.Utils.math)

local Collapsible = require(ReplicatedStorage.Client.Interfaces.Game.Components.Sandbox.Collapsible)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Troops = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Troops)
local TowerAvailability = require(ReplicatedStorage.Shared.Modules.TowerAvailability)
local useCache = require(ReplicatedStorage.Client.Interfaces.Hooks.useCache)
local useCharmBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmBinding)
local useFFlag = require(ReplicatedStorage.Client.Interfaces.Hooks.useFFlag)

local useHasSandboxGamepass = require(ReplicatedStorage.Client.Interfaces.Hooks.useHasSandboxGamepass)
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local useSpring = ReactFlow.useSpring

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local createElement = React.createElement
local useState = React.useState
local useMemo = React.useMemo
local useEffect = React.useEffect

local channel = NewNetwork.Channel("Sandbox")

local v = {
	Cooldown = true,
	Damage = true,
	Income = true,
	Range = true,
	Limit = true,
	SpawnTime = true,
	Price = true,
	Cost = true
}

local v2 = { HiddenDetection = "Hidden", LeadDetection = "Lead", FlyingDetection = "Flying" }

local v3 = { Income = "Cash", Price = "Cash", Cost = "Cash" }

local v4 = {
	Cooldown = "How fast the tower can attack.",
	Damage = "How much damage the tower does.",
	Income = "How much money the tower generates.",
	Range = "How far the tower can attack.",
	SpawnTime = "How long it takes for units to spawn.",
	Limit = "How many of this tower you can place.",
	Price = "How much it costs to place this tower.",
	Cost = "How much this upgrade costs."
}

local memo = React.memo(function(props)
	local v5, v6 = useSpring({ start = 0, speed = 12, damper = 0.8 })

	local v7, v8 = useSpring({ start = 0, speed = 10, damper = 1 })

	local imageTransparency = useTransparencyModifier(props.Transparency)(v7)

	useReactBindings(function(p)
		if p < 0.99 and p > 0.9 then
			v6({
				start = Math.pi * 1.5,
				target = 0
			})
			v8({ start = 1, target = 0 })
		end
	end, { props.Transparency })

	useEffect(function()
		v6({
			start = Math.pi * 1.5,
			target = 0
		})
		v8({ start = 1, target = 0 })
	end, { props.Name, props.Level, props.Skin, props.Path })

	return createElement(TowerPreview, {
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		ImageTransparency = imageTransparency,
		ClipsDescendants = true,
		shadow = false,
		icon = false,
		cameraOffset = CFrame.new(0, 0.2, -1.75),
		modelTransformBinding = v5:map(function(p)
			return CFrame.Angles(0, -p, 0) + Vector3.new(0, -p / 4, 0)
		end),
		tower = props.Name,
		skin = props.Skin,
		level = props.Level,
		path = props.Path
	})
end, function(data, data2): boolean
	if not data2.Skin then
		return true
	end

	return data.Name == data2.Name and data.Skin == data2.Skin and data.Level == data2.Level and data.Path == data2.Path
end)

local memo2 = React.memo(function(props)
	return createElement(
		"Frame",
		{
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.new(1, -20, 1, 0),
			BackgroundTransparency = 1
		},
		{
			backDrop = createElement(Container, {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.fromRGB(54, 70, 86),
				BackgroundTransparency = 0.5,
				ZIndex = -1,
				GradientRotation = 90,
				GradientColor = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(0.32, Color3.fromRGB(62, 62, 62)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(33, 33, 33))
				}),
				StrokeColor = Color3.fromRGB(158, 158, 158),
				StrokeThickness = 1,
				StrokeGradientRotation = 90,
				StrokeGradientColor = ColorSequence.new(Color3.new(1, 1, 1)),
				StrokeGradientTransparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.4, 0.8),
					NumberSequenceKeypoint.new(0.7, 1),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Transparency = props.Transparency
			}, {
				imageGlow = createElement(ImageLabel, {
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.5, 0.5),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Size = props.Transparency:map(function(p)
						return UDim2.fromScale(1 - p, 1 - p)
					end),
					Image = "rbxassetid://5948620849",
					AspectRatio = 1,
					Transparency = props.Transparency
				})
			}),
			towerIcon = createElement(memo, {
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Transparency = props.Transparency,
				Name = props.Name,
				Skin = props.Skin,
				Level = props.Level,
				Path = props.Path
			})
		}
	)
end)

return function()
	local v5 = useFFlag(TowerAvailability.FLAG_KEY, {})
	local v6 = useHasSandboxGamepass()
	local v7 = useCharmBinding(SandboxStore.getState)
	local state, setState = useState(false)
	local _, v8 = useSpring({ start = 0, speed = 20, damper = 1 })

	local v9, v10 = useSpring({ start = 0, speed = 20, damper = 1 })

	useEffect(function()
		v8({
			target = state and 1 or 0
		})
		v10({ target = 0 })
	end, { state })

	local v11, v12 = useSpring({ start = 0, speed = 20, damper = 1 })

	local transparency, v13 = useSpring({ start = 1, speed = 20, damper = 1 })

	local v14 = useSound("GoldenPerks")

	local state2, setState2 = useState(Enum.SortOrder.Name)
	local state3, setState3 = useState(false)
	local state4, setState4 = useState(0)
	local state5, setState5 = useState(nil)

	local v15, v16 = React.useBinding(state4)

	useEffect(function()
		v12({
			target = state3 and 1 or 0
		})
	end, { state3 })

	local v17 = React.useCallback(function()
		setState5(nil)
		setState2(Enum.SortOrder.Name)
		setState3(false)
		setState4(0)
	end, { setState5, setState2, setState3, setState4 })

	local mapped = v7:map(function(p): boolean
		v13({
			start = 1,
			target = p.SelectedTab == "Stats" and 0 or 1
		})

		return p.SelectedTab == "Stats"
	end)

	local v18 = useCache("Inventory.Troops", {})

	local state6, setState6 = useState("Scout")

	if not TowerAvailability.isWhitelisted(state6, v5) then
		state6 = nil
	end

	local v19 = useMemo(function()
		return v18[state6]
	end, { state6, v18 })

	local v20, v21 = useMemo(function()
		if not state6 then
			return {}, nil
		end

		local troops = Troops(state6)

		if troops then
			return troops.Stats.Default, troops.Stats.Golden
		end

		return {}, nil
	end, { state6 })

	local v22 = useMemo(function()
		local children = {}

		for i = 1, #(v20.Upgrades or {}) + 1 do
			children[tostring(i)] = createElement("Frame", {
				Size = UDim2.fromScale(1, 0.5),
				BackgroundTransparency = 0,
				LayoutOrder = i + 10,
				BackgroundColor3 = v15:map(function(p)
					if p == i - 1 then
						return (Color3.fromRGB(255, 255, 255))
					end

					return (Color3.fromRGB(27, 27, 27))
				end)
			}, {
				corner = createElement("UICorner", { CornerRadius = UDim.new(0, 5) }),
				ratio = createElement("UIAspectRatioConstraint", { AspectRatio = 2 })
			})
		end

		return children
	end, { v20 })

	useEffect(function()
		if not v21 and state3 then
			setState3(false)
		end
	end, { v21 })

	useEffect(function()
		v17()
	end, { state6, v17 })

	local v23 = useMemo(function()
		if not state6 then
			return {}
		end

		local children = {}
		local v23 = state4 == 0
		local v24
		v24 = state3 and v21 or v20
		local v25

		if v23 then
			v25 = v24.Defaults
		else
			v25 = v24.Upgrades[state4] or {}
		end

		for _, v26 in { v25, v25.Stats } do
			local function renderStats(p, p2: number?)
				local detections = p.Detections or {}

				local v27 = p2 and `Path {state4}{string.char(64 + p2)}` or ""

				for k, name in v2 do
					children[`{v27}Detections{k}`] = createElement(StatsDetectionEntry, {
						name = name,
						value = detections[k] or false,
						icon = Icons2[name],
						onConfirm = function(p3)
							channel:fireServer("SetDetection", state6, state3, v23 and "Defaults" or state4, k, p3, p2)
						end
					})
				end
			end

			if v26[1] then
				for k, v27 in v26 do
					renderStats(v27, k)
					renderStats(v27.Stats, k)
				end
			else
				renderStats(v26)
			end
		end

		return children
	end, { v20, v21, state3, state4, state6 })

	local v24 = useMemo(function()
		if not state6 then
			return {}
		end

		local children = {}
		local v24 = state4 == 0
		v16(state4)
		local v25
		v25 = state3 and v21 or v20
		local v26

		if v24 then
			v26 = v25.Defaults
		else
			v26 = v25.Upgrades[state4] or {}
		end

		for _, v27 in { v26, v26.Stats } do
			local function renderStats(items, p: number?)
				for k, item in items do
					if not v[k] then
						continue
					end

					local formatted = `{p and `Path {state4}{string.char(64 + p)}` or ""}{k}`
					local name

					if p then
						name = `Path {state4}{string.char(64 + p)}: {k}` or k
					else
						name = k
					end

					children[formatted] = createElement(StatsEntry, {
						name = name,
						statName = k,
						description = v4[k] or "",
						value = item,
						icon = Icons[v3[k] or k],
						onConfirm = function(p2)
							channel:fireServer("SetStats", state6, state3, v24 and "Defaults" or state4, k, p2, p)
						end
					})
				end
			end

			if v27[1] then
				for k, v28 in v27 do
					renderStats(v28, k)
					renderStats(v28.Stats, k)
				end
			else
				renderStats(v27)
			end
		end

		return children
	end, { v20, v21, state3, state4, state6 })

	local v25 = useMemo(function()
		local result = {}

		for k, _ in v18 do
			if TowerAvailability.isWhitelisted(k, v5) then
				table.insert(result, k)
			end
		end

		return result
	end, { v18, v5 })

	local v26 = useMemo(function()
		local v26 = state5 ~= nil
		local result = {}

		for _, v27 in v25 do
			if not (not v26 or state5[v27]) then
				continue
			end

			local troops = Troops(v27)

			if not troops then
				continue
			end

			local v28 = Enum2.TowerCategory.ToString(troops.Properties.Category) or "Exclusive"

			if not result[v28] then
				result[v28] = {}
			end

			table.insert(result[v28], v27)
		end

		return result
	end, { v25, state5 })

	local v27 = useMemo(function()
		local children = {}

		for k, v27 in v26 do
			local children2 = {}
			local flag = false

			for _, name in v27 do
				local v28 = name
				children2[name] = createElement(TowersEntry, {
					name = name,
					skin = v18[name].Skin or "Default",
					enabled = state,
					ignoreSelected = true,
					onClick = function()
						setState6(v28)
						setState(false)
					end,
					idx = 1,
					Size = UDim2.fromScale(1, 1)
				})
				flag = true
			end

			if not flag then
				continue
			end

			children2.grid = createElement("UIGridLayout", {
				CellSize = UDim2.fromOffset(138, 138),
				CellPadding = UDim2.fromOffset(15, 15),
				SortOrder = state2,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Top
			}, {
				ratio = createElement("UIAspectRatioConstraint")
			})

			children[k] = createElement(Collapsible, {
				name = k,
				content = children2,
				layoutOrder = tonumber(Enum2.TowerCategory[k]) or 0
			})
		end

		return children
	end, { v18, state5, state, v26 })

	local v28 = React.useCallback(function(callback)
		local set = {}

		for _, v28 in v25 do
			if callback(v28) then
				set[v28] = true
			end
		end

		setState5(set)
	end, { v18 })

	if not v6 then
		return createElement(Paywall)
	end

	return createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Visible = mapped,
		ClipsDescendants = true
	}, {
		towerSelectionOverlay = createElement("ImageButton", {
			BackgroundTransparency = state and 0 or 1,
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			ZIndex = 100,
			ImageTransparency = 1,
			Visible = state,
			AutoButtonColor = false,
			Active = true
		}, {
			padding = createElement("UIPadding", {
				PaddingTop = UDim.new(0, 5),
				PaddingBottom = UDim.new(0, 5),
				PaddingLeft = UDim.new(0, 5),
				PaddingRight = UDim.new(0, 5)
			}),
			searchbox = createElement(Searchbox, {
				Text = "Search for Towers",
				OnSearch = function(p)
					if p == "" then
						setState5(nil)
						setState2(Enum.SortOrder.Name)
					else
						local filtered = fzy.filter(p, v25, false, true)
						table.sort(filtered, function(a, b): boolean
							return a[3] > b[3]
						end)

						v28(function(p2): boolean
							for _, v29 in filtered do
								if v25[v29[1]] == p2 and v29[2] then
									return true
								end
							end

							return false
						end)

						setState2(Enum.SortOrder.LayoutOrder)
					end
				end
			}),
			selection = createElement("ScrollingFrame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 1, -45),
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(0.5, 1),
				Visible = mapped,
				ClipsDescendants = true,
				HorizontalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
				CanvasSize = UDim2.fromScale(1, 0),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				TopImage = "",
				BottomImage = "",
				BorderSizePixel = 0
			}, {
				padding = createElement("UIPadding", {
					PaddingTop = UDim.new(0, 15),
					PaddingBottom = UDim.new(0, 10),
					PaddingLeft = UDim.new(0, 12),
					PaddingRight = UDim.new(0, 0)
				}),
				list = createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Top,
					FillDirection = Enum.FillDirection.Vertical,
					Padding = UDim.new(0, 10)
				}),
				content = React.createElement(React.Fragment, {}, v27)
			})
		}),
		towerContent = createElement(
			"Frame",
			{
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 1, 0)
			},
			{
				leftContent = createElement(
					"Frame",
					{
						Size = UDim2.fromScale(0.5, 1),
						Position = UDim2.fromScale(0, 0),
						BackgroundTransparency = 1
					},
					{
						view = createElement("Frame", {
							Size = UDim2.fromScale(1, 0.85),
							Position = UDim2.new(0.5, 0, 0, 10),
							AnchorPoint = Vector2.new(0.5, 0),
							BackgroundTransparency = 1,
							LayoutOrder = 0
						}, {
							viewport = state6 and createElement(memo2, {
								Size = UDim2.new(1, -20, 1, 0),
								Transparency = transparency,
								Name = state6,
								Level = state4,
								Skin = v19 and v19.Skin or "Default",
								Path = 1
							}),
							viewportSelectionButton = createElement("ImageButton", {
								Size = UDim2.fromScale(1, 1),
								AutoButtonColor = false,
								ZIndex = 200,
								ImageTransparency = 1,
								BackgroundColor3 = Color3.fromRGB(27, 27, 27),
								BorderSizePixel = 0,
								BackgroundTransparency = v9:map(function(p)
									return Math.map(p, 0, 1, 1, 0.5)
								end),
								[React.Event.Activated] = function()
									setState(not state)
								end,
								[React.Event.MouseEnter] = function()
									if state then
										return
									end

									v10({ target = 1 })
								end,
								[React.Event.MouseLeave] = function()
									if state then
										return
									end

									v10({ target = 0 })
								end
							}, {
								switchTowerText = createElement(TextLabel, {
									Size = UDim2.fromScale(0.5, 0.5),
									BackgroundTransparency = 1,
									Text = "Switch Tower",
									FontWeight = "Bold",
									TextColor3 = Color3.fromRGB(255, 255, 255),
									TextTransparency = v9:map(function(p)
										return Math.map(p, 0, 1, 1, 0.5)
									end),
									StrokeColor = Color3.fromRGB(0, 0, 0),
									StrokeThickness = 2,
									StrokeTransparency = v9:map(function(p)
										return Math.map(p, 0, 1, 1, 0.5)
									end)
								})
							}),
							towerTitle = createElement(TextLabel, {
								Size = UDim2.fromScale(1, 0.1),
								Position = UDim2.fromScale(0.5, 0),
								AnchorPoint = Vector2.new(0.5, 0),
								Transparency = transparency,
								LayoutOrder = 1,
								ZIndex = 2,
								Text = state6 or "",
								FontWeight = "Black",
								StrokeThickness = 4
							})
						}),
						towerLevel = createElement(TextLabel, {
							Size = UDim2.fromScale(1, 0.06),
							Position = UDim2.fromScale(0.5, 0.83),
							AnchorPoint = Vector2.new(0.5, 0),
							Transparency = transparency,
							LayoutOrder = 1,
							ZIndex = 2,
							Text = `Level {state4}`,
							FontWeight = "Black",
							StrokeThickness = 4
						}),
						goldenPerksSelection = createElement(Button, {
							Size = UDim2.fromScale(0.12, 0.12),
							Position = UDim2.fromScale(0.95, 0.04),
							AnchorPoint = Vector2.new(1, 0),
							Visible = v21 ~= nil,
							LayoutOrder = 3,
							Transparency = transparency,
							ZIndex = 201,
							AspectRatio = 1,
							Image = Icons.GoldenPerks,
							ImageColor3 = v11:map(function(p)
								return Color3.fromRGB(0, 0, 0):Lerp(Color3.fromRGB(255, 255, 255), p)
							end),
							CornerRadius = 8,
							StrokeThickness = 4,
							StrokeColor = Color3.new(1, 1, 1),
							StrokeGradientColor = ColorSequence.new({
								ColorSequenceKeypoint.new(0, Color3.fromRGB(59, 59, 59)),
								ColorSequenceKeypoint.new(1, Color3.fromRGB(26, 26, 26))
							}),
							StrokeGradientRotation = 90,
							BackgroundColor3 = Color3.fromRGB(27, 27, 27),
							BorderSizePixel = 0,
							[React.Event.Activated] = function()
								v14()
								setState3(not state3)
							end
						}, {
							Tooltip = createElement(Tooltip, {
								Name = "GoldenPerks",
								Header = state3 and "Edit Regular Stats" or "Edit Golden Perks Stats",
								Disabled = false
							})
						}),
						levelSelection = createElement(
							Container,
							{
								Size = UDim2.fromScale(1, 0.1),
								Position = UDim2.fromScale(0.5, 0.88),
								AnchorPoint = Vector2.new(0.5, 0),
								LayoutOrder = 2
							},
							{
								list = createElement("UIListLayout", {
									SortOrder = Enum.SortOrder.LayoutOrder,
									HorizontalAlignment = Enum.HorizontalAlignment.Center,
									VerticalAlignment = Enum.VerticalAlignment.Center,
									FillDirection = Enum.FillDirection.Horizontal,
									Padding = UDim.new(0, 20)
								}),
								previousButton = createElement(Button, {
									Size = UDim2.fromOffset(28, 28),
									AnchorPoint = Vector2.new(0.5, 0.5),
									BackgroundColor3 = Color3.fromRGB(52, 52, 52),
									Image = "rbxassetid://6764432408",
									ImageColor3 = Color3.fromRGB(156, 156, 156),
									ImageRectSize = Vector2.new(50, 50),
									ImageRectOffset = Vector2.new(0, 550),
									CornerRadius = 8,
									StrokeColor = Color3.fromRGB(116, 116, 116),
									StrokeThickness = 2,
									AutoButtonAnimate = true,
									PressSound = "New Click",
									HoverSound = "New Hover",
									HoverSizeScale = 1.2,
									DepressSizeScale = 0.85,
									[React.Event.Activated] = function()
										setState4(Math.clamp(state4 - 1, 0, #(v20.Upgrades or {})))
									end
								}),
								levelIndicators = createElement(
									"Frame",
									{
										Size = UDim2.fromScale(0, 0.7),
										AutomaticSize = Enum.AutomaticSize.X,
										BackgroundTransparency = 1,
										LayoutOrder = 1
									},
									{
										list = createElement("UIListLayout", {
											SortOrder = Enum.SortOrder.LayoutOrder,
											HorizontalAlignment = Enum.HorizontalAlignment.Left,
											VerticalAlignment = Enum.VerticalAlignment.Center,
											FillDirection = Enum.FillDirection.Horizontal,
											Padding = UDim.new(0, 5)
										}),
										children = React.createElement(React.Fragment, {}, v22)
									}
								),
								forwardButton = createElement(Button, {
									Size = UDim2.fromOffset(28, 28),
									AnchorPoint = Vector2.new(0.5, 0.5),
									BackgroundColor3 = Color3.fromRGB(52, 52, 52),
									Image = "rbxassetid://6764432408",
									ImageColor3 = Color3.fromRGB(156, 156, 156),
									ImageRectSize = Vector2.new(50, 50),
									ImageRectOffset = Vector2.new(0, 500),
									CornerRadius = 8,
									StrokeColor = Color3.fromRGB(116, 116, 116),
									StrokeThickness = 2,
									AutoButtonAnimate = true,
									LayoutOrder = 2,
									PressSound = "New Click",
									HoverSound = "New Hover",
									HoverSizeScale = 1.2,
									DepressSizeScale = 0.85,
									[React.Event.Activated] = function()
										setState4(Math.clamp(state4 + 1, 0, #(v20.Upgrades or {})))
									end
								})
							}
						)
					}
				),
				rightContent = createElement(
					"Frame",
					{
						AnchorPoint = Vector2.new(1, 0),
						Size = UDim2.fromScale(0.5, 1),
						Position = UDim2.fromScale(1, 0),
						BackgroundTransparency = 1
					},
					{
						statsContainer = createElement(Container, {
							Size = UDim2.fromScale(1, 1),
							Position = UDim2.fromScale(0.5, 1),
							AnchorPoint = Vector2.new(0.5, 1),
							BackgroundColor3 = Color3.fromRGB(27, 27, 27),
							BackgroundTransparency = 0.5,
							BorderSizePixel = 0,
							ZIndex = -1,
							StrokeColor = Color3.fromRGB(90, 90, 90),
							StrokeThickness = 2
						}, {
							stats = createElement("ScrollingFrame", {
								BackgroundTransparency = 1,
								Size = UDim2.fromScale(1, 1),
								Position = UDim2.fromScale(0, 0),
								Visible = mapped,
								ClipsDescendants = true,
								AutomaticCanvasSize = Enum.AutomaticSize.Y,
								VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
								CanvasSize = UDim2.new(),
								TopImage = "",
								BottomImage = "",
								BorderSizePixel = 0
							}, {
								content = React.createElement(React.Fragment, {}, v24),
								detections = createElement(Container, {
									LayoutOrder = 9999,
									Size = UDim2.fromScale(1, 0.25),
									BackgroundColor3 = Color3.fromRGB(27, 27, 27),
									BackgroundTransparency = 0.5,
									BorderSizePixel = 0,
									CornerRadius = 8,
									StrokeColor = Color3.fromRGB(90, 90, 90),
									StrokeThickness = 2
								}, {
									list = createElement("UIListLayout", {
										SortOrder = Enum.SortOrder.LayoutOrder,
										HorizontalAlignment = Enum.HorizontalAlignment.Center,
										VerticalAlignment = Enum.VerticalAlignment.Center,
										FillDirection = Enum.FillDirection.Horizontal,
										Padding = UDim.new(0, 10)
									}),
									padding = createElement("UIPadding", {
										PaddingTop = UDim.new(0, 10),
										PaddingBottom = UDim.new(0, 10),
										PaddingLeft = UDim.new(0, 10),
										PaddingRight = UDim.new(0, 10)
									}),
									children = React.createElement(React.Fragment, {}, v23)
								}),
								padding = createElement("UIPadding", {
									PaddingTop = UDim.new(0, 10),
									PaddingBottom = UDim.new(0, 10),
									PaddingLeft = UDim.new(0, 10),
									PaddingRight = UDim.new(0, 10)
								}),
								list = createElement("UIListLayout", {
									SortOrder = Enum.SortOrder.Name,
									HorizontalAlignment = Enum.HorizontalAlignment.Center,
									VerticalAlignment = Enum.VerticalAlignment.Top,
									FillDirection = Enum.FillDirection.Vertical,
									Padding = UDim.new(0, 12)
								})
							})
						})
					}
				)
			}
		)
	})
end