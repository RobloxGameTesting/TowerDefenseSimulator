local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Interfaces = ReplicatedStorage.Client.Interfaces
local Shared = ReplicatedStorage.Shared
local Packages = ReplicatedStorage.Packages

local Components = script.Parent.Components
local BaseComponents = script.Parent.BaseComponents

local Hooks = Interfaces.Hooks

local InformationButton = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewUpgrade.Alignments.Components.InformationButton)

local React = require(Shared.UI.React)
local ReactFlow = require(Packages.ReactFlow)
local TowerSelectionAmount = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewUpgrade.Alignments.Components.TowerSelectionAmount)

local useGameRule = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameRule)

local tbl = require(Shared.Modules.Utils.table)

local useReactBindings = require(Hooks.useReactBindings)
local useScale = require(Hooks.useScale)
local useSound = require(Hooks.useSound)
local useTransparencyModifier = require(Hooks.useTransparencyModifier)

local Container = require(BaseComponents.Container)
local ImageLabel = require(BaseComponents.ImageLabel)

local TowerActiveStats = require(Components.TowerActiveStats)
local TowerDisplay = require(Components.TowerDisplay)
local TowerSellButton = require(Components.TowerSellButton)
local TowerUpgradeButton = require(Components.TowerUpgradeButton)
local TowerUpgradeStats = require(Components.TowerUpgradeStats)

local ConnectedActionPanel = require(Components.ConnectedActionPanel)
local AmmoPanel = require(Components.AmmoPanel)
local DPSPanel = require(Components.DPSPanel)
local StatsPanel = require(Components.StatsPanel)

local createElement = React.createElement
local useRef = React.useRef
local useEffect = React.useEffect
local useBinding = React.useBinding
local useMemo = React.useMemo

local useSpring = ReactFlow.useSpring
local useGroupAnimation = ReactFlow.useGroupAnimation
local useSequenceAnimation = ReactFlow.useSequenceAnimation
local useAnimation = ReactFlow.useAnimation
local Spring = ReactFlow.Spring

local memo = React.memo(function(props)
	local upgradePath = props.UpgradePath or {}

	local level = upgradePath.Level or 0
	local maxLevel = upgradePath.MaxLevel or 1

	local locked = upgradePath.Locked or false

	local name = upgradePath.Name or ""
	local icon = upgradePath.Icon or 0
	local cost = upgradePath.Cost or 0
	local costModifierText = upgradePath.CostModifierText

	local v = useGameRule("InfiniteCash")

	local stats = upgradePath.Stats or {}

	local v2, v3 = useSpring({
		start = props.Visible and 0 or 1,
		speed = 20,
		damper = 0.7
	})

	local transparency = useTransparencyModifier(props.Transparency)(v2)

	local zIndex, v4 = useBinding(1)
	local visible, v5 = useBinding(false)

	useEffect(function()
		if props.Visible then
			v3({ target = 0 })
		else
			v3({ start = 1, target = 1 })
		end

		v4(props.Visible and 2 or 1)
		v5(props.Visible)
	end, { props.Visible })

	local canAfford = useMemo(function()
		return props.Cash:map(function(p: number)
			return v or cost <= p
		end)
	end, { props.Cash, cost, v })

	return createElement(Container, {
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		ZIndex = zIndex,
		Visible = transparency:map(function(p): boolean
			return p < 0.99
		end)
	}, {
		upgradeButton = createElement(TowerUpgradeButton, {
			Size = UDim2.new(1, -2, 0, 96),
			Position = v2:map(function(p)
				return UDim2.new(0.5, 0, 0.065, 60 * p)
			end),
			AnchorPoint = Vector2.new(0.5, 0),
			IsVertical = true,
			Transparency = transparency,
			CanAfford = canAfford,
			IsActive = props.Visible,
			IsLocked = not props.CanEdit or locked,
			Level = level,
			MaxLevel = maxLevel,
			Name = name,
			Icon = icon,
			Cost = cost,
			CostModifierText = costModifierText,
			SpotlightRefName = "upgrade",
			OnUpgrade = function(flag: boolean)
				if props.OnUpgrade then
					props.OnUpgrade(flag, false)
				end
			end
		}),
		upgradeStatFrame = createElement(TowerUpgradeStats, {
			Size = UDim2.new(1, 0, 0, 112),
			Position = UDim2.new(0.5, 0, 0, 125),
			AnchorPoint = Vector2.new(0.5, 0),
			CornerRadius = 6,
			Visible = visible,
			Transparency = transparency,
			IsLocked = locked or level == maxLevel,
			IsVertical = true,
			UpgradeStats = stats
		})
	})
end, function(data, data2)
	local v = tbl.deepCompare(data.UpgradePath, data2.UpgradePath)

	if v then
		if data.Visible == data2.Visible and data.CanEdit == data2.CanEdit then
			return data.OnUpgrade == data2.OnUpgrade
		end

		return false
	end

	return v
end)

local memo2 = React.memo(function(props)
	local topUpgradePath = props.TopUpgradePath or {}
	local bottomUpgradePath = props.BottomUpgradePath or {}

	local level = topUpgradePath.Level or 0
	local maxLevel = topUpgradePath.MaxLevel or 1
	local locked = topUpgradePath.Locked or false

	local level2 = bottomUpgradePath.Level or 1
	local maxLevel2 = bottomUpgradePath.MaxLevel or 1
	local locked2 = bottomUpgradePath.Locked or false

	local name = topUpgradePath.Name or ""
	local icon = topUpgradePath.Icon or 0
	local cost = topUpgradePath.Cost or 0
	local costModifierText = topUpgradePath.CostModifierText

	local name2 = bottomUpgradePath.Name or ""
	local icon2 = bottomUpgradePath.Icon or 0
	local cost2 = bottomUpgradePath.Cost or 0
	local costModifierText2 = bottomUpgradePath.CostModifierText

	local stats = topUpgradePath.Stats or {}
	local stats2 = bottomUpgradePath.Stats or {}

	local zIndex, v = useBinding(1)

	local v2, v3 = useSpring({
		start = props.Visible and 0 or 1,
		speed = 20,
		damper = 0.7
	})

	local transparency = useTransparencyModifier(props.Transparency)(v2)

	local visible, v4 = useBinding(false)
	local visible2, v5 = useBinding(false)

	if visible:getValue() and #stats == 0 then
		v4(false)
	end

	if visible2:getValue() and #stats2 == 0 then
		v5(false)
	end

	useEffect(function()
		if props.Visible then
			v3({ target = 0 })
		else
			v3({ start = 1, target = 1 })
		end

		v(props.Visible and 2 or 1)

		v4(false)
		v5(false)
	end, { props.Visible })

	local v6 = useRef(false)

	useReactBindings(function(p, p2, current)
		if props.OnStatsHover then
			if p2 or current then
				current = p < 0.99
			end

			if current == v6.current then
				return
			end

			v6.current = current
			props.OnStatsHover(current)
		end
	end, { transparency, visible, visible2 })

	local v7 = useGameRule("InfiniteCash")

	local canAfford = useMemo(function()
		return props.Cash:map(function(p: number)
			return v7 or cost <= p
		end)
	end, { props.Cash, cost, v7 })
	local canAfford2 = useMemo(function()
		return props.Cash:map(function(p: number)
			return v7 or cost2 <= p
		end)
	end, { props.Cash, cost2, v7 })

	return createElement(Container, {
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		ZIndex = zIndex,
		Visible = transparency:map(function(p): boolean
			return p < 0.99
		end)
	}, {
		topUpgradeButton = createElement(TowerUpgradeButton, {
			Size = UDim2.new(1, 0, 0, 96),
			Position = v2:map(function(p)
				return UDim2.new(0.5, 0, 0.065, 60 * p)
			end),
			AnchorPoint = Vector2.new(0.5, 0),
			IsVertical = true,
			IsBottomPath = false,
			ZIndex = 1,
			Transparency = transparency,
			CanAfford = canAfford,
			IsActive = props.Visible,
			IsLocked = not props.CanEdit or locked,
			Level = level,
			MaxLevel = maxLevel,
			Name = name,
			Icon = icon,
			Cost = cost,
			CostModifierText = costModifierText,
			OnUpgrade = function(flag: boolean)
				if props.OnUpgrade then
					props.OnUpgrade(flag, false)
				end
			end,
			OnHover = function(flag: boolean)
				if flag and #stats > 0 then
					v4(true)
				else
					v4(false)
				end
			end
		}),
		bottomUpgradeButton = createElement(TowerUpgradeButton, {
			Size = UDim2.new(1, 0, 0, 96),
			Position = v2:map(function(p)
				return UDim2.new(0.5, 0, 0.6, -60 * p)
			end),
			AnchorPoint = Vector2.new(0.5, 0),
			IsVertical = true,
			IsBottomPath = true,
			ZIndex = 1,
			Transparency = transparency,
			CanAfford = canAfford2,
			IsActive = props.Visible,
			IsLocked = not props.CanEdit or locked2,
			Level = level2,
			MaxLevel = maxLevel2,
			Name = name2,
			Icon = icon2,
			Cost = cost2,
			CostModifierText = costModifierText2,
			OnUpgrade = function(flag: boolean)
				if props.OnUpgrade then
					props.OnUpgrade(flag, true)
				end
			end,
			OnHover = function(flag: boolean)
				if flag and #stats2 > 0 then
					v5(true)
				else
					v5(false)
				end
			end
		}),
		topUpgradeStatsPanel = createElement(TowerUpgradeStats, {
			Size = UDim2.fromOffset(274, 0),
			Position = UDim2.new(1, 36, 0, 63),
			AnchorPoint = Vector2.new(0, 0.5),
			ZIndex = 2,
			CornerRadius = 6,
			FloatingPanel = true,
			IsVertical = true,
			Visible = visible,
			Transparency = transparency,
			IsLocked = locked,
			UpgradeStats = stats
		}),
		bottomUpgradeStatsPanel = createElement(TowerUpgradeStats, {
			Size = UDim2.fromOffset(274, 0),
			Position = UDim2.new(1, 36, 0, 183),
			AnchorPoint = Vector2.new(0, 0.5),
			ZIndex = 2,
			CornerRadius = 6,
			FloatingPanel = true,
			IsVertical = true,
			Visible = visible2,
			Transparency = transparency,
			IsLocked = locked2,
			UpgradeStats = stats2
		})
	})
end, function(data, data2)
	local v = tbl.deepCompare(data.TopUpgradePath, data2.TopUpgradePath)
		and tbl.deepCompare(data.BottomUpgradePath, data2.BottomUpgradePath)

	if v then
		if data.Visible == data2.Visible and data.CanEdit == data2.CanEdit then
			return data.OnUpgrade == data2.OnUpgrade
		end

		return false
	end

	return v
end)

return React.memo(function(props)
	local scale = math.max(0.5, useScale(1.2))

	local v = props.BottomUpgradePath ~= nil
	local visible

	if props.TowerDPSStats == nil then
		visible = false
	else
		visible = #props.TowerDPSStats > 0
	end

	local faded, v2 = useBinding(false)

	local v3, v4 = useGroupAnimation({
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
				thirdProgress = Spring({ target = 0, speed = 20, damper = 1 }),
				displayProgress = Spring({ start = 1, target = 0, speed = 20, damper = 0.7 }),
				upgradesProgress = Spring({ start = 1, target = 0, speed = 18, damper = 0.7 }),
				activeStatsProgress = Spring({ start = 1, target = 0, speed = 13, damper = 0.6 }),
				sellButtonProgress = Spring({ start = 1, target = 0, speed = 12, damper = 0.6 }),
				rightPanelProgress = Spring({ start = 1, target = 0, speed = 15, damper = 0.6 }),
				ammoPanelProgress = Spring({ start = 1, target = 0, speed = 20, damper = 0.6 })
			}
		}),
		disabled = useAnimation({
			progress = Spring({ target = 1, speed = 20, damper = 1 }),
			secondProgress = Spring({ target = 1, speed = 35, damper = 1 }),
			thirdProgress = Spring({ target = 1, speed = 50, damper = 1 }),
			containerSize = Spring({ target = 0, speed = 20, damper = 0.8 }),
			containerPosition = Spring({ target = 1, speed = 25, damper = 0.8 }),
			rightPanelProgress = Spring({ target = 1, speed = 17, damper = 0.6 })
		})
	}, {
		progress = 1,
		secondProgress = 1,
		thirdProgress = 1,
		containerSize = 0,
		containerPosition = 1,
		displayProgress = 1,
		activeStatsProgress = 1,
		sellButtonProgress = 1,
		upgradesProgress = 1,
		rightPanelProgress = 1,
		ammoPanelProgress = 1
	})

	useEffect(function()
		v4(props.Visible and "enabled" or "disabled")
	end, { props.Visible })

	local v5 = useRef(false)
	local v6 = useRef(props.TowerModel)

	local v7 = useSound("New Upgrade Open", true)
	local v8 = useSound("New Upgrade Close", true)

	useEffect(function()
		if props.Visible and (not v5.current or props.TowerModel and v6.current ~= props.TowerModel) then
			v7()
		elseif not props.Visible and v5.current then
			v8()
		end

		v5.current = props.Visible
		v6.current = props.TowerModel
	end, { props.Visible, props.TowerModel })

	local visible2 = v3.progress:map(function(p): boolean
		return p < 0.99
	end)

	if props.TowerInformationEnabled then
		visible2 = React.joinBindings({ v3.progress, props.TowerInformationEnabled }):map(function(list): boolean
			return list[1] < 0.99 and not list[2]
		end)
	end

	local v9 = props.ShowTotalCash and 22 or 0

	return createElement(Container, {
		Size = UDim2.fromOffset(290, v9 + 580),
		Position = v3.containerPosition:map(function(p)
			return UDim2.new(0, 16, 0.5, 0) - UDim2.fromScale(p / 5, 0)
		end),
		AnchorPoint = Vector2.new(0, 0.5),
		LayoutOrder = props.LayoutOrder,
		Visible = visible2,
		Scale = scale
	}, {
		InformationButton = createElement(InformationButton, {
			Position = UDim2.fromScale(1, 0),
			Transparency = v3.thirdProgress,
			OnToggle = function()
				props.ToggleInformation()
			end,
			Visible = props.Visible
		}),
		backgroundFrame = createElement(Container, {
			Size = v3.containerSize:map(function(p)
				return UDim2.fromScale(p, 1)
			end),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.25,
			CornerRadius = 8,
			StrokeColor = Color3.fromRGB(90, 90, 90),
			StrokeThickness = 2,
			Transparency = v3.progress
		}, {
			dropShadow = createElement(ImageLabel, {
				Size = UDim2.new(1, 14, 1, 14),
				ZIndex = -1,
				Image = "rbxassetid://9239716855",
				ImageTransparency = 0.2,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(14, 14, 64, 24),
				Transparency = v3.progress
			})
		}),
		controlPanel = createElement(Container, { Size = UDim2.new(1, -24, 1, 0) }, {
			selectionAmount = props.TowersSelection and createElement(TowerSelectionAmount, {
				amount = props.TowersSelectionAmount or 0,
				selected = props.TowersSelected or 0,
				Position = UDim2.new(0.5, 0, 0, -10),
				AnchorPoint = Vector2.new(0.5, 1),
				Size = UDim2.new(1, -32, 0, 16),
				Transparency = v3.secondProgress
			}),
			ammoFrame = createElement(AmmoPanel, {
				Size = v3.ammoPanelProgress:map(function(p)
					return UDim2.new(1, -32, 0, 16) - UDim2.fromScale(p / 2, 0)
				end),
				Position = UDim2.new(0.5, 0, 0, -10),
				AnchorPoint = Vector2.new(0.5, 1),
				Visible = props.Visible and props.ShowTowerAmmo,
				Transparency = v3.thirdProgress,
				Ammo = props.TowerAmmo or useBinding(0),
				MaxAmmo = props.TowerMaxAmmo or useBinding(0),
				ammoText = props.ammoText
			}),
			displayFrame = createElement(TowerDisplay, {
				Size = UDim2.new(1, 0, 0, 188),
				Position = v3.displayProgress:map(function(p)
					return UDim2.new(0.5, 0, 0, 16) + UDim2.fromScale(0, -p / 8)
				end),
				AnchorPoint = Vector2.new(0.5, 0),
				CornerRadius = 6,
				Transparency = v3.secondProgress,
				TowerName = props.TowerName,
				TowerDisplayName = props.TowerDisplayName,
				TowerModel = props.TowerModel,
				TowerLevel = props.TowerLevel,
				TowerPath = props.TowerPath,
				TowerDetections = props.TowerDetections,
				TowerTarget = props.TowerTarget,
				hideTargetingMode = props.hideTargetingMode,
				CanEditTower = props.CanEditTower,
				OnTarget = props.OnTarget
			}),
			statsFrame = createElement(TowerActiveStats, {
				Size = UDim2.new(1, 0, 0, v9 + 52),
				Position = v3.activeStatsProgress:map(function(p)
					return UDim2.new(0.5, 0, 0, 215) + UDim2.fromScale(0, -p / 5)
				end),
				AnchorPoint = Vector2.new(0.5, 0),
				CornerRadius = 6,
				Transparency = v3.secondProgress,
				Stats = props.TowerActiveStats,
				ShowTotalCash = props.ShowTotalCash,
				CashOnly = props.CashOnly
			}),
			sellPanel = createElement(TowerSellButton, {
				Size = UDim2.new(1, 0, 0, 32),
				Position = v3.sellButtonProgress:map(function(p)
					return UDim2.new(0.5, 0, 1, -32) + UDim2.fromScale(-p / 2, 0)
				end),
				Transparency = v3.thirdProgress,
				SellValue = props.TowerSellValue,
				IsLocked = props.Hologram or not (props.CanEditTower and props.CanSellTower),
				OnSell = props.OnSell,
				CanSell = props.Visible and props.CanEditTower and props.CanSellTower
			})
		}),
		singleUpgradePanel = createElement(memo, {
			Size = UDim2.new(1, -24, 0, 235),
			Position = v3.upgradesProgress:map(function(p)
				return UDim2.new(0.5, 0, 0, v9 + 280) + UDim2.fromScale(-p / 2, 0)
			end),
			AnchorPoint = Vector2.new(0.5, 0),
			Visible = props.Visible and not v,
			Transparency = v3.thirdProgress,
			CanEdit = props.Hologram ~= true and props.CanEditTower,
			Cash = props.PlayerCash,
			Hologram = props.Hologram,
			UpgradePath = props.TopUpgradePath,
			OnUpgrade = props.OnUpgrade
		}),
		multiUpgradePanel = createElement(memo2, {
			Size = UDim2.new(1, -24, 0, 235),
			Position = v3.upgradesProgress:map(function(p)
				return UDim2.new(0.5, 0, 0, v9 + 278) + UDim2.fromScale(-p / 2, 0)
			end),
			AnchorPoint = Vector2.new(0.5, 0),
			Visible = props.Visible and v,
			Transparency = v3.thirdProgress,
			CanEdit = props.Hologram ~= true and props.CanEditTower,
			Cash = props.PlayerCash,
			Hologram = props.Hologram,
			TopUpgradePath = props.TopUpgradePath,
			BottomUpgradePath = props.BottomUpgradePath,
			OnUpgrade = props.OnUpgrade,
			OnStatsHover = function(flag: boolean)
				v2(flag)
			end
		}),
		rightPanel = createElement(Container, {
			Size = UDim2.new(0, 64, 1, 0),
			Position = v3.rightPanelProgress:map(function(p)
				return UDim2.new(1, 16, 0.5, 0) + UDim2.fromScale(0, p / 5)
			end),
			AnchorPoint = Vector2.new(0, 0.5)
		}, {
			uiListLayout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 20)
			}),
			statsPanelContainer = createElement(
				Container,
				{
					Size = UDim2.fromScale(1, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					LayoutOrder = 1
				},
				{
					statsPanel = createElement(StatsPanel, {
						Size = UDim2.fromOffset(95, 0),
						Position = UDim2.new(0, 0, 0, 0),
						AnchorPoint = Vector2.new(0, 0),
						LayoutOrder = 1,
						Stats = props.TowerStats,
						ShowTooltips = true,
						IsVertical = true,
						Transparency = v3.rightPanelProgress
					})
				}
			),
			dpsPanelContainer = createElement(
				Container,
				{
					Size = UDim2.fromScale(1, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					LayoutOrder = 2,
					Visible = visible
				},
				{
					dpsPanel = createElement(DPSPanel, {
						Size = UDim2.fromOffset(95, 0),
						Position = UDim2.new(0, 0, 0, 0),
						AnchorPoint = Vector2.new(0, 0),
						LayoutOrder = 1,
						Stats = props.TowerDPSStats or {},
						Visible = visible,
						TooltipsEnabled = props.Visible and visible,
						TooltipName = `UpgradeDPS_{props.TowerName or "Tower"}`,
						Transparency = v3.rightPanelProgress
					})
				}
			),
			actionPanel = createElement(ConnectedActionPanel, {
				Size = UDim2.new(0, 64, 1, -32),
				Position = UDim2.new(0, 0, 0, 0),
				AnchorPoint = Vector2.new(0, 0),
				LayoutOrder = 3,
				Faded = faded,
				Transparency = v3.rightPanelProgress,
				TowerName = props.TowerName,
				TowerDisplayName = props.TowerDisplayName,
				TowerActions = props.TowerActions,
				BuildTowerActions = props.BuildTowerActions,
				UID = props.UID
			}),
			children = createElement(React.Fragment, {}, props.children)
		})
	})
end, function(p, data)
	if data.Valid == false then
		if p.Visible == data.Visible then
			return true
		end

		for k, _ in pairs(p) do
			if k ~= "Visible" then
				data[k] = p[k]
			end
		end

		return false
	else
		local v

		if
			p.Visible == data.Visible
			and p.ammoText == data.ammoText
			and p.TowerName == data.TowerName
			and p.TowerDisplayName == data.TowerDisplayName
			and p.TowerModel == data.TowerModel
			and p.TowerLevel == data.TowerLevel
			and p.TowerPath == data.TowerPath
			and p.CanEditTower == data.CanEditTower
			and p.CanSellTower == data.CanSellTower
			and p.TowerShowAmmo == data.TowerShowAmmo
			and p.TowerTarget == data.TowerTarget
			and p.hideTargetingMode == data.hideTargetingMode
			and p.TowerActions == data.TowerActions
			and p.BuildTowerActions == data.BuildTowerActions
			and p.UID == data.UID
		then
			v = (p.TowerStats == data.TowerStats or tbl.deepCompare(p.TowerStats, data.TowerStats))
				and (p.TowerDPSStats == data.TowerDPSStats or tbl.deepCompare(p.TowerDPSStats, data.TowerDPSStats))
				and tbl.shallowCompare(p.TowerDetections, data.TowerDetections)

			if v then
				if
					type(p.TopUpgradePath) == type(data.TopUpgradePath)
					and type(p.BottomUpgradePath) == type(data.BottomUpgradePath)
					and (not p.TopUpgradePath or p.TopUpgradePath.Level == data.TopUpgradePath.Level)
					and (not p.BottomUpgradePath or p.BottomUpgradePath.Level == data.BottomUpgradePath.Level)
					and p.Hologram == data.Hologram
					and p.TowersSelection == data.TowersSelection
					and p.TowersSelectionAmount == data.TowersSelectionAmount
				then
					return p.TowersSelected == data.TowersSelected
				end

				return false
			end
		else
			return false
		end

		return v
	end
end)