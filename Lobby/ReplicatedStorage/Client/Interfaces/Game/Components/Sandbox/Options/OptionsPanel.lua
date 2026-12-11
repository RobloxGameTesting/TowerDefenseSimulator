local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BooleanOption = require(ReplicatedStorage.Client.Interfaces.Game.Components.Sandbox.Options.OptionTypes.BooleanOption)

local ButtonOption = require(ReplicatedStorage.Client.Interfaces.Game.Components.Sandbox.Options.OptionTypes.ButtonOption)

local Collapsible = require(ReplicatedStorage.Client.Interfaces.Game.Components.Sandbox.Collapsible)
local Container = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewUpgrade.Alignments.BaseComponents.Container)

local GameRules = require(ReplicatedStorage.Shared.Modules.GameRules)
local Icons = require(ReplicatedStorage.Client.Interfaces.Icons)
local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewUpgrade.Alignments.BaseComponents.ImageLabel)

local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local NumberOption = require(ReplicatedStorage.Client.Interfaces.Game.Components.Sandbox.Options.OptionTypes.NumberOption)

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local SandboxStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.SandboxStore)
local SandboxValidation = require(ReplicatedStorage.Shared.Data.SharedData.SandboxValidation)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
local useEvent = require(ReplicatedStorage.Client.Interfaces.Hooks.useEvent)
local useMouse = require(ReplicatedStorage.Client.Interfaces.Hooks.useMouse)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local function map(magnitude, p, p2, p3, p4) -- 1 equivalent call inferred from this helper
	return (magnitude - p) / (p2 - p) * (p4 - p3) + p3
end

local createElement = React.createElement
local useEffect = React.useEffect

local channel = NewNetwork.Channel("Sandbox")

local v = { number = NumberOption, button = ButtonOption, boolean = BooleanOption }

local v2 = {
	Enemies = {
		EnemySpawnAmount = { type = "number", displayName = "Spawn Amount", max = 100, min = 1 },
		EnemySpawnDelay = { type = "number", displayName = "Spawn Delay", max = 100, min = 0.01 }
	},
	Gamemodes = {
		VoteSkipEnabled = { type = "boolean", displayName = "Enable Vote Skip" },
		HiddenWave = { type = "boolean", displayName = "Hidden Wave" }
	},
	Units = {
		UnitSpawnAmount = { type = "number", displayName = "Spawn Amount", max = 100, min = 1 },
		UnitSpawnDelay = { type = "number", displayName = "Spawn Delay", max = 100, min = 0.01 }
	},
	Towers = {
		GoldenPerks = { type = "boolean", displayName = "Golden Perks" },
		Level = { type = "number", max = 10, min = 0, displayName = "Tower Level" }
	},
	Global = {
		KillAll = {
			type = "button",
			displayName = "Clear Enemies",
			color = Color3.fromRGB(126, 57, 57),
			icon = Icons.ExplosionDamage,
			iconColor = Color3.fromRGB(0, 0, 0),
			iconTransparency = 0.5,
			activate = function()
				channel:fireServer("KillAll")
			end
		},
		KillUnits = {
			type = "button",
			displayName = "Clear Units",
			color = Color3.fromRGB(126, 57, 57),
			icon = "rbxassetid://5547581690",
			iconColor = Color3.fromRGB(0, 0, 0),
			iconTransparency = 0.5,
			activate = function()
				channel:fireServer("KillUnits")
			end
		},
		KillTowers = {
			type = "button",
			displayName = "Clear Towers",
			color = Color3.fromRGB(126, 57, 57),
			icon = "rbxassetid://5547581690",
			iconColor = Color3.fromRGB(0, 0, 0),
			iconTransparency = 0.5,
			activate = function()
				channel:fireServer("KillTowers")
			end
		},
		Restart = {
			type = "button",
			displayName = "Restart Game",
			color = Color3.fromRGB(126, 57, 57),
			icon = "rbxassetid://5547581690",
			iconColor = Color3.fromRGB(0, 0, 0),
			iconTransparency = 0.5,
			activate = function()
				channel:fireServer("RestartGame")
			end
		},
		CancelTimer = {
			type = "button",
			displayName = "Cancel Timer",
			color = Color3.fromRGB(126, 57, 57),
			icon = "rbxassetid://5547581690",
			iconColor = Color3.fromRGB(0, 0, 0),
			iconTransparency = 0.5,
			activate = function()
				channel:fireServer("CancelTimer")
			end
		},
		Timescale = { type = "number", max = 10, min = 0 },
		Health = { type = "number", max = 10000000, min = 1 },
		DesiredWave = { type = "number", displayName = "Desired Wave", max = 100, min = 0 },
		Pause = { type = "boolean", displayName = "Pause" },
		Invincible = { type = "boolean", displayName = "Invincible" },
		InfiniteCash = { type = "boolean", displayName = "Infinite Cash" },
		InfiniteTowers = { type = "boolean", displayName = "Infinite Towers" },
		NoConsumableCooldowns = { type = "boolean", displayName = "Consumable Cooldowns" },
		MusicEnabled = { type = "boolean", displayName = "Music Enabled" },
		SkillsEnabled = { type = "boolean", displayName = "Skills Enabled" }
	}
}

local enemiesModifiers = {}
local unitsModifiers = {}

v2["Enemies (Modifiers)"] = enemiesModifiers
v2["Units (Modifiers)"] = unitsModifiers

local v3 = {}
local v4 = { button = true }

for _, allowedModifier in SandboxValidation.AllowedModifiers do
	enemiesModifiers[`Enemies{allowedModifier}`] = {
		type = "boolean",
		displayName = allowedModifier
	}

	if not v3[allowedModifier] then
		unitsModifiers[`Units{allowedModifier}`] = {
			type = "boolean",
			displayName = allowedModifier
		}
	end
end

return function(_)
	local v5 = ReactCharm.useSignalState(SandboxStore.getState)

	useEvent(GameRules.Changed(), function(p, p2)
		SandboxStore.setOption(p, p2, true)
	end, {})

	local v6 = React.useMemo(function()
		local v6 = { [v5.SelectedTab] = v2[v5.SelectedTab], Global = v2.Global }
		local children = {}

		for k, v7 in v2 do
			if string.gsub(k, " %b()", "") == v5.SelectedTab then
				v6[k] = v7
			end
		end

		for k, v7 in v6 do
			local displayNames = {}
			local children2 = {}

			for k2, v8 in v7 do
				table.insert(displayNames, v8.displayName or k2)
			end

			table.sort(displayNames)

			for k2, v8 in v7 do
				local clone = table.clone(v8)
				clone.id = k2

				local index = table.find(displayNames, clone.displayName or k2)

				if not v4[clone.type] then
					local v9 = k2

					function clone.activate(p)
						SandboxStore.setOption(v9, p)
					end
				end

				children2[k2] = createElement(Container, {
					Size = UDim2.new(1, -10, 0, 30),
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.fromScale(1, 0.5),
					BackgroundColor3 = Color3.fromRGB(0, 0, 0),
					BackgroundTransparency = index % 2 == 0 and 0.25 or 1,
					CornerRadius = 8,
					StrokeTransparency = 1
				}, {
					padding = createElement("UIPadding", {
						PaddingLeft = UDim.new(0, 10),
						PaddingRight = UDim.new(0, 10),
						PaddingTop = UDim.new(0, 5),
						PaddingBottom = UDim.new(0, 5)
					}),
					content = createElement(TextLabel, {
						Text = clone.displayName or k2,
						TextColor3 = Color3.fromRGB(255, 255, 255),
						FontWeight = "Bold",
						TextScaled = true,
						BackgroundTransparency = 1,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Center,
						Size = UDim2.fromScale(1, 1),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5)
					}, {
						content = createElement(
							"Frame",
							{
								BackgroundTransparency = 1,
								AnchorPoint = Vector2.new(1, 0.5),
								Position = UDim2.fromScale(1, 0.5),
								Size = UDim2.fromScale(0.5, 1)
							},
							{
								container = createElement(v[clone.type], clone)
							}
						)
					})
				})
			end

			children2.list = createElement("UIListLayout", {
				Padding = UDim.new(0, 6),
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				VerticalAlignment = Enum.VerticalAlignment.Top
			})

			children[k == "Global" and "zzz" or k] = createElement(Collapsible, {
				name = k,
				openedByDefault = true,
				content = children2,
				corner = 0
			})
		end

		return children
	end, { v5.SelectedTab })

	local ref = React.useRef(nil)
	local state, setState = React.useState(true)

	local panelEnabled = v5.PanelEnabled

	local v7, v8 = useSpring(0, 0.8, 15, true)
	local v9, v10 = useSpring(0, 0.8, 13, true)
	local imageTransparency, v11 = useSpring(0, 1, 30, true)
	local v12, v13 = useSpring(0, 1, 30, true)

	useEffect(function()
		local v14 = v5.PanelEnabled and not next(v5.PanelDisabledModifier)
		local v15 = state and v14 and 1 or 0
		v8(v15)
		v10(v15)
	end, { state, v5.PanelEnabled, v5.PanelDisabledModifier })

	local v14, v15 = useMouse()

	useEvent(RunService.Heartbeat, function(_)
		if not ref.current then
			return
		end

		v11((math.clamp(
			map((Vector2.new(v14:getValue(), v15:getValue()) - ref.current.AbsolutePosition).Magnitude, 40, 120, 0, 1), -- inferred equivalent call
			0.25,
			1
		)))
	end, {})

	useEffect(function()
		v13(v5.PanelEnabled and 1 or 0)
	end, { v5.PanelEnabled })

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(1.005, 0.5),
		Size = UDim2.fromScale(0.4, 1),
		Visible = panelEnabled,
		ClipsDescendants = true,
		ZIndex = 1
	}, {
		expand = createElement("ImageButton", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(40, 25),
			Position = v9:map(function(p)
				return UDim2.fromScale(math.clamp(p - 1, -0.95, 0), 0.5) + UDim2.new(1, 0, 0, 0)
			end),
			BackgroundTransparency = 1,
			ZIndex = 10,
			Rotation = v9:map(function(p)
				return 90 + p * 180
			end),
			ImageColor3 = Color3.fromRGB(150, 150, 150),
			Image = "rbxassetid://13069495837",
			ImageTransparency = imageTransparency,
			[React.Event.Activated] = function()
				setState(not state)
			end,
			ref = ref
		}, {
			scale = createElement("UIScale", { Scale = 0.75 })
		}),
		content = createElement(Container, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = v7:map(function(p)
				return UDim2.new(p - 0.5, 0, 0.5, 0)
			end),
			Size = UDim2.new(1, -14, 1, -14),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.25,
			CornerRadius = 8,
			StrokeColor = Color3.fromRGB(90, 90, 90),
			StrokeThickness = 2,
			Transparency = v12:map(function(p)
				return 1 - p
			end)
		}, {
			dropShadow = createElement(ImageLabel, {
				Size = UDim2.new(1, 14, 1, 14),
				ZIndex = -1,
				Image = "rbxassetid://9239716855",
				ImageTransparency = 0.2,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(14, 14, 64, 24),
				Transparency = v12:map(function(p)
					return 1 - p
				end)
			}),
			tabContent = createElement("ScrollingFrame", {
				AnchorPoint = Vector2.new(1, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(1, 0.5),
				Size = UDim2.new(1, 0, 1, 0),
				CanvasSize = UDim2.fromScale(0, 0),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
				TopImage = "",
				BottomImage = "",
				BorderSizePixel = 0
			}, {
				list = createElement("UIListLayout", {
					Padding = UDim.new(0, 4),
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					VerticalAlignment = Enum.VerticalAlignment.Top
				}),
				createElement(React.Fragment, {}, v6)
			})
		})
	})
end