local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Components = ReplicatedStorage.Client.Interfaces.Game.Components
local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local SandboxStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.SandboxStore)

local AdminsContent = require(Components.Sandbox.Admins.AdminsContent)
local ChallengesContent = require(Components.Sandbox.Challenges.ChallengesContent)
local ConsumablesContent = require(Components.Sandbox.Consumables.ConsumablesContent)
local Container = require(Components.NewUpgrade.Alignments.BaseComponents.Container)
local DraggerResizer = require(ReplicatedStorage.Client.Interfaces.Components.DraggerResizer)
local GamemodesContent = require(Components.Sandbox.Gamemodes.GamemodesContent)
local ImageLabel = require(Components.NewUpgrade.Alignments.BaseComponents.ImageLabel)
local MapsContent = require(Components.Sandbox.Maps.MapsContent)
local ModifiersContent = require(Components.Sandbox.Modifiers.ModifiersContent)
local MusicContent = require(Components.Sandbox.Music.MusicContent)
local OptionsPanel = require(Components.Sandbox.Options.OptionsPanel)
local QuickCmdsContent = require(Components.Sandbox.QuickCmds.QuickCmdsContent)
local StatsContent = require(Components.Sandbox.StatsPanel.StatsContent)
local Tab = require(Components.Sandbox.Tab)
local TowersContent = require(Components.Sandbox.Towers.TowersContent)
local UnitsContent = require(Components.Sandbox.Units.UnitsContent)
local ZombiesContent = require(Components.Sandbox.Zombies.ZombiesContent)

local useGameStateValue = require(Hooks.useGameStateValue)
local useMediaQuery = require(Hooks.useMediaQuery)
local useScale = require(Hooks.useScale)
local useSpring = require(Hooks.useSpring)
local useAnimation = ReactFlow.useAnimation
local useGroupAnimation = ReactFlow.useGroupAnimation
local useSequenceAnimation = ReactFlow.useSequenceAnimation

local createElement = React.createElement
local useEffect = React.useEffect
local Spring = ReactFlow.Spring

local LocalPlayer = Players.LocalPlayer
local v = {
	"Admins",
	"Towers",
	"Enemies",
	"Units",
	"Consumables",
	"Maps",
	"Gamemodes",
	"Modifiers",
	"Challenges",
	"Music",
	"Stats"
}

local v2 = {
	Enemies = ZombiesContent,
	Modifiers = ModifiersContent,
	Maps = MapsContent,
	Gamemodes = GamemodesContent,
	Towers = TowersContent,
	Consumables = ConsumablesContent,
	Admins = AdminsContent,
	Units = UnitsContent,
	Challenges = ChallengesContent,
	Music = MusicContent,
	Stats = StatsContent
}

local function render()
	local v3 = useGameStateValue("GameMode")
	local v4 = ReactCharm.useSignalState(SandboxStore.getState)

	local v5, v6 = useGroupAnimation({
		enabled = useSequenceAnimation({
			{
				timestamp = 0,
				progress = Spring({ target = 0, speed = 25, damper = 1 }),
				containerSize = Spring({ target = 1, speed = 20, damper = 0.65 }),
				containerPosition = Spring({ target = 0, speed = 25, damper = 0.7 })
			},
			{
				timestamp = 0.1,
				secondProgress = Spring({ target = 0, speed = 25, damper = 1 }),
				thirdProgress = Spring({ target = 0, speed = 20, damper = 1 })
			}
		}),
		disabled = useAnimation({
			progress = Spring({ target = 1, speed = 20, damper = 1 }),
			secondProgress = Spring({ target = 1, speed = 35, damper = 1 }),
			thirdProgress = Spring({ target = 1, speed = 50, damper = 1 }),
			containerSize = Spring({ target = 0, speed = 20, damper = 0.8 }),
			containerPosition = Spring({ target = 1, speed = 25, damper = 0.8 })
		})
	}, {
		progress = 1,
		secondProgress = 1,
		thirdProgress = 1,
		containerSize = 0,
		containerPosition = 1
	})

	local v7, v8 = useSpring(0, 1, 30, true)
	local scale = useScale()

	useEffect(function()
		local v9 = v4.PanelEnabled

		if next(v4.PanelDisabledModifier) then
			v9 = false
		end

		v8(v9 and 1 or 0)
		v6(v9 and "enabled" or "disabled")
	end, { v4.PanelEnabled, v4.PanelDisabledModifier })

	local v9 = useGameStateValue("SandboxAdminGamepassOwners", {})[tostring(LocalPlayer.UserId)]

	useEffect(function()
		if v4.SelectedTab == "Admins" and not v9 then
			SandboxStore.setSelected("Enemies")
		end
	end, { v4.SelectedTab, v9 })

	local v10 = React.useMemo(function()
		local children = {}

		for k, _ in v2 do
			if k ~= "Admins" or v9 then
				children[k] = createElement(Tab, {
					id = k,
					layoutOrder = table.find(v, k),
					onClick = function(p)
						SandboxStore.setSelected(p)
					end
				})
			end
		end

		return children
	end, { v9 })

	local v11 = React.useMemo(function()
		local children = {}

		for k, v11 in v2 do
			if (k ~= "Admins" or v9) and k == v4.SelectedTab then
				children[k] = createElement(v11)
			end
		end

		return children
	end, { v9, v4.SelectedTab })

	local v12 = useMediaQuery("xlarge")
	local v13 = v3 == "Sandbox" and v9 and v12

	return createElement("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, {
		quickCmds = v13 and createElement(QuickCmdsContent, {}),
		window = createElement(DraggerResizer, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.4, 0, 0.5, 0),
			Size = UDim2.fromOffset(988, 658),
			allowResizing = false,
			title = "Admin GUI",
			visible = v4.PanelEnabled and not next(v4.PanelDisabledModifier),
			ResizePosition = UDim2.fromScale(1, 1),
			children = {
				uiScale = createElement("UIScale", { Scale = scale }),
				container = createElement(Container, {
					Size = UDim2.fromScale(1, 1),
					AnchorPoint = Vector2.new(0.5, 0),
					Position = UDim2.fromScale(0.5, 0),
					BackgroundColor3 = Color3.fromRGB(0, 0, 0),
					BackgroundTransparency = 1,
					Transparency = v5.progress
				}, {
					scale = createElement("UIScale", { Scale = v5.containerSize }),
					dropShadow = createElement(ImageLabel, {
						Size = UDim2.new(1, 12, 1, 12),
						ZIndex = -1,
						Image = "rbxassetid://9239716855",
						ImageTransparency = 0.2,
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(14, 14, 64, 24),
						Transparency = v5.progress
					}),
					background = createElement("ImageLabel", {
						BackgroundTransparency = 1,
						BorderColor3 = Color3.fromRGB(0, 0, 0),
						BorderSizePixel = 0,
						Image = "rbxassetid://76824295248156",
						ImageColor3 = Color3.fromRGB(24, 24, 24),
						Rotation = 180,
						Position = UDim2.fromScale(0.5, 0.5),
						AnchorPoint = Vector2.new(0.5, 0.5),
						ScaleType = Enum.ScaleType.Slice,
						Size = UDim2.fromScale(1, 1),
						SliceCenter = Rect.new(50, 50, 50, 50),
						ZIndex = 1
					}, {}),
					aspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 1.5 }),
					content = createElement("Frame", {
						AnchorPoint = Vector2.new(0.5, 0),
						BackgroundTransparency = 1,
						Position = UDim2.fromScale(0.5, 0),
						Size = v7:map(function(p)
							return UDim2.fromScale(1, p)
						end),
						ZIndex = 2
					}, {
						tabs = createElement("ScrollingFrame", {
							Size = UDim2.fromScale(0.95, 0.1),
							Position = UDim2.fromScale(0.5, 0.01),
							AnchorPoint = Vector2.new(0.5, 0),
							BackgroundTransparency = 1,
							ClipsDescendants = true,
							CanvasSize = UDim2.fromScale(0, 0),
							AutomaticCanvasSize = Enum.AutomaticSize.X,
							ScrollBarThickness = 2,
							HorizontalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
							BorderSizePixel = 0,
							ScrollBarImageTransparency = 0.5
						}, {
							padding = createElement("UIPadding", {
								PaddingTop = UDim.new(0, 3),
								PaddingLeft = UDim.new(0, 2),
								PaddingBottom = UDim.new(0, 5),
								PaddingRight = UDim.new(0, 2)
							}),
							list = createElement("UIListLayout", {
								FillDirection = Enum.FillDirection.Horizontal,
								HorizontalAlignment = Enum.HorizontalAlignment.Left,
								VerticalAlignment = Enum.VerticalAlignment.Bottom,
								SortOrder = Enum.SortOrder.LayoutOrder,
								Padding = UDim.new(0, 10)
							}),
							content = React.createElement(React.Fragment, {}, v10)
						}),
						options = createElement(OptionsPanel, {}),
						tabContent = createElement(Container, {
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.fromScale(0.5, 0.55),
							BackgroundColor3 = Color3.fromRGB(0, 0, 0),
							BackgroundTransparency = 0.75,
							Size = UDim2.new(0.95, 0, 0.85, -10),
							CornerRadius = 8,
							StrokeColor = Color3.fromRGB(90, 90, 90),
							StrokeThickness = 2,
							Transparency = v5.containerSize:map(function(p)
								return 1 - p
							end)
						}, {
							content = createElement(React.Fragment, {}, v11)
						})
					})
				})
			}
		})
	})
end

return function()
	if useGameStateValue("GameMode") == "Sandbox" then
		return createElement(render)
	end
end