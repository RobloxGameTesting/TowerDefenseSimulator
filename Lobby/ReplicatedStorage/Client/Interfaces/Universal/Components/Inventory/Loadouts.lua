local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Button = require(script.Parent.Button)
local IconButton = require(ReplicatedStorage.Client.Interfaces.Components.IconButton)
local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local Tooltip = require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)

local Maid = require(ReplicatedStorage.Shared.Modules.GuiLib.Utilities.Maid)

local PVPTowerInventoryHotbar = require(ReplicatedStorage.Client.Interfaces.Game.Components.PVP.PVPTowerInventoryHotbar)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local SearchBar = require(script.Parent.SearchBar)
local SharedGameConstants = require(ReplicatedStorage.Shared.Modules.SharedGameConstants)
require(ReplicatedStorage.Packages.Sift)
local WindowFrame = require(script.Parent.WindowFrame)
local useMediaQuery = require(ReplicatedStorage.Client.Interfaces.Hooks.useMediaQuery)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)

local createElement = React.createElement
local useEffect = React.useEffect

local function editComponent(props)
	local position, v = React.useBinding(UDim2.fromOffset(0, 0))
	local v2 = useScale(1, nil, true)
	local v3 = not useMediaQuery("medium")

	useEffect(function()
		local mouseLocation = UserInputService:GetMouseLocation()
		v((UDim2.fromOffset(mouseLocation.X, mouseLocation.Y)))
	end, { props.enabled, props.idSelected })

	return createElement("Frame", {
		BackgroundColor3 = Color3.new(),
		BackgroundTransparency = 0.1,
		Position = position,
		Size = UDim2.fromOffset(230, 160),
		Visible = props.enabled,
		ZIndex = 9999
	}, {
		uIScale = createElement("UIScale", {
			Scale = v2 * (v3 and 1.2 or 1)
		}),
		uICorner = createElement("UICorner"),
		uIStroke = createElement("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Thickness = 3,
			Transparency = 0.8
		}),
		uIList = createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			FillDirection = Enum.FillDirection.Vertical,
			Padding = UDim.new(0, 12),
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		renameButton = createElement(Button, {
			dontUseRatio = true,
			text = "Rename",
			onClick = function()
				props.onClick("rename")
			end,
			textSize = 26,
			scaleMultiplier = 0.5,
			color = Color3.new(1, 1, 1),
			size = UDim2.fromOffset(180 * (v3 and 1.5 or 1), 50 * (v3 and 1.1 or 1)),
			anchorPoint = Vector2.new(0.5, 0.5),
			position = UDim2.fromScale(0.5, 0.2)
		}),
		overRideButton = createElement(Button, {
			dontUseRatio = true,
			text = "Override",
			onClick = function()
				props.onClick("overRide")
			end,
			textSize = 26,
			scaleMultiplier = 0.5,
			color = Color3.new(1, 0.160784, 0.160784),
			size = UDim2.fromOffset(180 * (v3 and 1.5 or 1), 50 * (v3 and 1.1 or 1)),
			anchorPoint = Vector2.new(0.5, 0.5),
			position = UDim2.fromScale(0.5, 0.755)
		})
	})
end

local function loadOutComponent(props)
	local v = useScale(1, nil, true)
	local children = {}

	for i = 1, SharedGameConstants.MAX_TOWER_SLOTS do
		local tower = props.towers[i]
		local v2 = "tower" .. i
		children[v2] = createElement("Frame", {
			LayoutOrder = i,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0.19, 1),
			[React.Event.MouseEnter] = function()
				if tower then
					props.onHover(tower.name, tower.skin)
				end
			end,
			[React.Event.MouseLeave] = function()
				props.onLeave()
			end
		}, {
			hotbar = createElement(PVPTowerInventoryHotbar, {
				LayoutOrder = i,
				Container = false,
				name = tower and tower.name,
				skin = tower and tower.skin,
				towerInventory = {},
				showPrice = false,
				picked = false,
				isTower = true,
				dontAnimate = true,
				onEnter = function() end
			})
		})
	end

	local v2 = not useMediaQuery("medium")

	local v3 = {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 120),
		LayoutOrder = props.index
	}
	local v4 = {
		aspectRatio = createElement("UIAspectRatioConstraint", {
			AspectRatio = 4.236,
			AspectType = Enum.AspectType.ScaleWithParentSize
		}),
		gradientFrame = createElement("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.28,
			Position = UDim2.fromScale(0, 0.155),
			Size = UDim2.fromScale(1, 0.25)
		}, {
			uIGradient = React.createElement("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.569187, 1),
					NumberSequenceKeypoint.new(1, 1)
				})
			}),
			uICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.3, 0) }),
			glow = createElement("ImageLabel", {
				Size = UDim2.fromScale(1.06, 1.378),
				Position = UDim2.fromScale(0.52, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = "rbxassetid://102413898432149",
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(128, 128, 128, 128),
				ImageTransparency = 0.6
			}, {
				uIGradient = React.createElement("UIGradient", {
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.1, 0),
						NumberSequenceKeypoint.new(0.6, 1),
						NumberSequenceKeypoint.new(1, 1)
					})
				})
			})
		}),
		title = createElement("TextLabel", {
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.SemiBold,
				Enum.FontStyle.Normal
			),
			Position = UDim2.fromScale(0.0174745, 0.0364705),
			Size = UDim2.fromScale(0.72, 0.23),
			Text = props.title,
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = false,
			ZIndex = 9,
			TextSize = 30 * v,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left
		}, {
			uIStroke = createElement("UIStroke", {
				Color = Color3.new(0, 0, 0),
				Thickness = 0.08,
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
				Transparency = 0.5
			})
		}),
		towerInventory = createElement(
			"Frame",
			{
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.362458, 0.409603),
				Size = UDim2.fromScale(0.689966, 0.533967)
			},
			{
				React.createElement("UIAspectRatioConstraint", { AspectRatio = 5.49 }),
				uiList = createElement("UIListLayout", {
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					FillDirection = Enum.FillDirection.Horizontal,
					Padding = UDim.new(0, 6 * v),
					SortOrder = Enum.SortOrder.LayoutOrder
				})
			},
			children
		),
		buttons = 0
	}

	local v5 = {
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.98, 0.5),
		Size = UDim2.fromScale(0.26, 1)
	}
	local children2 = {
		aspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 1.196 }),
		equipButton = 0,
		editButton = 0
	}

	local v6 = {
		dontUseRatio = true,
		text = props.hasEquippedLoadout and "Equipped" or "Apply",
		onClick = function()
			props.onEquip()
		end,
		textSize = 18 * v * 1.3,
		automaticSize = Enum.AutomaticSize.None,
		size = v2 and UDim2.fromScale(1, 0.6) or UDim2.fromScale(1, 0.4),
		anchorPoint = Vector2.new(0.5, 0.5),
		position = UDim2.fromScale(0.5, 0.3),
		icon = Icons.TowersInventory,
		scaleMultiplier = 0.3,
		color = 0
	}
	local color

	if props.hasEquippedLoadout then
		color = Color3.fromRGB(255, 186, 38)
	else
		color = false
	end

	v6.color = color
	children2.equipButton = createElement(Button, v6)

	children2.editButton = createElement(Button, {
		dontUseRatio = true,
		text = "Edit",
		onClick = function()
			props.onEdit()
		end,
		automaticSize = Enum.AutomaticSize.None,
		textSize = 18 * v * 1.3,
		color = Color3.fromRGB(189, 189, 189),
		size = v2 and UDim2.fromScale(1, 0.6) or UDim2.fromScale(1, 0.4),
		anchorPoint = Vector2.new(0.5, 0.5),
		position = UDim2.fromScale(0.5, 0.78),
		scaleMultiplier = 0.3,
		icon = Icons.Pencil
	})
	v4.buttons = createElement("Frame", v5, children2)
	return createElement("Frame", v3, v4)
end

local function loadoutPrompt(props)
	local v = useScale(1.3, nil, true)

	local children = {}

	for i = 1, SharedGameConstants.MAX_TOWER_SLOTS do
		local name = props.towersToDisplay[i]
		children["tower" .. i] = createElement(PVPTowerInventoryHotbar, {
			LayoutOrder = i,
			Container = false,
			name = name,
			towerInventory = {},
			showPrice = false,
			picked = false,
			isTower = true,
			levelLock = SharedGameConstants.TOWER_SLOT_LEVELS[i],
			level = props.level
		})
	end

	return props.renaming and createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.new(),
		BackgroundTransparency = 0.2,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		Visible = true,
		ZIndex = 9999
	}, {
		Padding = createElement("UIPadding", {
			PaddingTop = UDim.new(0, 15 * v),
			PaddingBottom = UDim.new(0, 15 * v),
			PaddingLeft = UDim.new(0, 15 * v),
			PaddingRight = UDim.new(0, 15 * v)
		}),
		uiList = createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			FillDirection = Enum.FillDirection.Vertical,
			Padding = UDim.new(0, 15 * v),
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		scale = createElement("UIScale", {
			Scale = 1 * v
		}),
		textLabel = React.createElement("TextLabel", {
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Position = UDim2.fromScale(0.0470588, 3.6548e-7),
			Size = UDim2.fromScale(0, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
			Text = props.makingLoadout and "Name Your New Loadout" or "Name Your Loadout",
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = false,
			TextSize = 23,
			LayoutOrder = -10,
			TextXAlignment = Enum.TextXAlignment.Left
		}),
		ButtonsContainer = createElement("Frame", {
			Size = UDim2.fromOffset(230, 83),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.8),
			AnchorPoint = Vector2.new(0.5, 0.5),
			LayoutOrder = 10
		}, {
			uiList = createElement("UIListLayout", {
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, 23 * v),
				SortOrder = Enum.SortOrder.LayoutOrder
			}),
			createElement("UIFlexItem", {
				FlexMode = Enum.UIFlexMode.Grow,
				ItemLineAlignment = Enum.ItemLineAlignment.Center
			}),
			cancelButton = createElement(Button, {
				dontUseRatio = true,
				text = "Cancel",
				onClick = function()
					props.onCancel()
				end,
				textSize = 25,
				color = Color3.fromRGB(189, 189, 189),
				size = UDim2.fromScale(0.9, 0.7),
				anchorPoint = Vector2.new(0.5, 0.5),
				position = UDim2.fromScale(0.723401, 0.820239),
				dontScale = true,
				scaleMultiplier = 0.5
			}),
			confirmButton = createElement(Button, {
				dontUseRatio = true,
				text = "Confirm",
				onClick = function()
					props.onRename()
				end,
				textSize = 25,
				size = UDim2.fromScale(0.9, 0.7),
				anchorPoint = Vector2.new(0.5, 0.5),
				position = UDim2.fromScale(0.282527, 0.820239),
				dontScale = true,
				scaleMultiplier = 0.5
			})
		}),
		towers = props.makingLoadout and createElement(
			"Frame",
			{ Size = UDim2.fromOffset(450, 80), LayoutOrder = 1, BackgroundTransparency = 1 },
			{
				uiList = createElement("UIListLayout", {
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					FillDirection = Enum.FillDirection.Horizontal,
					Padding = UDim.new(0, 10 * v),
					SortOrder = Enum.SortOrder.LayoutOrder
				})
			},
			children
		),
		nameloadout = React.createElement(
			"Frame",
			{
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.0470588, 0.251497),
				Size = UDim2.fromOffset(450, 50)
			},
			{
				textBox = React.createElement("TextBox", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.new(),
					FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(1, 1),
					Text = "",
					TextColor3 = Color3.new(1, 1, 1),
					TextScaled = false,
					TextSize = 40 * v,
					ref = props.textBoxRef,
					ClearTextOnFocus = false,
					ClipsDescendants = true,
					TextXAlignment = Enum.TextXAlignment.Left
				}, {
					uICorner = React.createElement("UICorner", {
						CornerRadius = UDim.new(0.130896, 0)
					}),
					uIPadding = createElement("UIPadding", {
						PaddingLeft = UDim.new(0, 6 * v)
					}),
					uITextSizeConstraint = React.createElement("UITextSizeConstraint")
				}),
				uIStroke = React.createElement("UIStroke", {
					Color = Color3.new(1, 1, 1),
					Thickness = 3,
					Transparency = 0.8
				}),
				uICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.131148, 0) })
			}
		),
		uICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.02, 0) }),
		uIStroke = React.createElement("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Thickness = 3,
			Transparency = 0.8
		})
	})
end

local function createLoadoutButton(p)
	local v, v2 = ReactFlow.useSpring({ start = 1, target = 1, damper = 0.6, speed = 25 })

	return createElement("Frame", {
		BackgroundColor3 = Color3.new(),
		BackgroundTransparency = 1,
		LayoutOrder = p.layoutOrder + -100,
		Size = UDim2.new(0.98, 0, 0, 120)
	}, {
		uIAspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 7.32 }),
		main = createElement("Frame", {
			BackgroundColor3 = Color3.new(),
			BackgroundTransparency = 0.4,
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.new(1, 0, 1, 0)
		}, {
			uIGradient = createElement("UIGradient", {
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(1, 0.33125)
				})
			}),
			glowFrame = createElement("ImageLabel", {
				Size = UDim2.fromScale(1.06, 1.378),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = "rbxassetid://102413898432149",
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(128, 128, 128, 128),
				ImageTransparency = v:map(function(p2)
					return 1 - (p2 - 1) * 4
				end)
			}, {
				uIGradient = createElement("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(140, 148, 179))
					}),
					Rotation = 90
				})
			}),
			scale = createElement("UIScale", {
				Scale = v:map(function(p2)
					return p2 * 0.95
				end)
			}),
			button = createElement("ImageButton", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 1, 0),
				Image = "",
				ScaleType = Enum.ScaleType.Fit,
				[React.Event.Activated] = p.onClick,
				[React.Event.MouseEnter] = function()
					v2({ target = 1.05 })
				end,
				[React.Event.MouseLeave] = function()
					v2({ target = 1 })
				end,
				[React.Event.MouseButton1Down] = function()
					v2({ target = 0.9 })
				end,
				[React.Event.MouseButton1Up] = function()
					v2({ target = 1.05 })
				end
			}),
			imageLabel = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = "rbxassetid://97263782771522",
				Position = UDim2.fromScale(0.5, 0.5),
				ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.fromScale(1, 0.6)
			}, {
				uIGradient = createElement("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(140, 148, 179))
					}),
					Rotation = 90
				})
			}),
			uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.1, 0) }),
			uIStroke = createElement("UIStroke", {
				Color = Color3.new(1, 1, 1),
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
				Thickness = 0.02,
				Transparency = 0.79
			})
		})
	})
end

return (React.memo(function(props)
	local state, setState = React.useState("")
	local state2, setState2 = React.useState(false)
	local state3, setState3 = React.useState(nil)
	local state4, setState4 = React.useState(false)
	local state5, setState5 = React.useState(false)

	local state6, setState6 = React.useState(nil)

	useEffect(function()
		local v = Maid.new()

		v:Mark(UserInputService.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 and state2 == true then
				setState2(false)
			end
		end))

		return function()
			v:Sweep()
		end
	end, { state2, state3 })

	local v = React.useMemo(function()
		local children = {}

		for k, loadout in props.loadouts do
			if not string.find(loadout.Name:lower(), state:lower(), 1, true) then
				continue
			end

			local hasEquippedLoadout = true

			for _, tower in loadout.Towers do
				if not table.find(props.towerInventory, tower.name) then
					hasEquippedLoadout = false
					break
				end
			end

			if #props.towerInventory ~= #loadout.Towers then
				hasEquippedLoadout = false
			end

			children[loadout.Name .. k] = createElement(loadOutComponent, {
				towers = loadout.Towers,
				title = loadout.Name,
				index = k,
				onHover = function(p, header)
					setState6({ Name = p, Header = header, Subject = p })
				end,
				onLeave = function()
					setState6(nil)
				end,
				hasEquippedLoadout = hasEquippedLoadout,
				onEquip = function()
					props.onEquipLoadout(loadout, k)
				end,
				onEdit = function()
					if state3 == k and state2 then
						setState2(false)
						setState3(nil)
					else
						setState3(k)

						if not state2 then
							setState2(true)

							return
						end

						setState2(false)
						task.defer(function()
							setState2(true)
						end)
					end
				end
			})
		end

		return children
	end, { props.towerInventory, props.loadouts, state })

	local v2 = useScale(1, nil, true)
	local ref = React.useRef(nil)

	React.useEffect(function()
		local v3 = Maid.new()

		if state4 and ref.current then
			for k, loadout in props.loadouts do
				if k == state3 then
					ref.current.Text = loadout.Name
					break
				end
			end

			ref.current:CaptureFocus()
		end

		if ref.current then
			v3:Mark(ref.current:GetPropertyChangedSignal("Text"):Connect(function()
				if #ref.current.Text > 50 then
					ref.current.Text = string.sub(ref.current.Text, 1, 50)
				end
			end))
		end

		return function()
			v3:Sweep()
		end
	end, { ref, state4, state3, state5 })

	local children = {}

	if state == "" then
		for i = 1, props.numLoadoutsCanCreate - #props.loadouts do
			children["createLoadout" .. i] = createElement(createLoadoutButton, {
				layoutOrder = 90000,
				onClick = function()
					setState5(true)
				end
			})
		end
	end

	local v3 = not useMediaQuery("medium")

	return createElement(React.Fragment, nil, {
		tooltip = state6 and createElement(Tooltip, {
			Name = state6.Name,
			Header = state6.Header,
			Subject = state6.Subject
		}),
		modal = createElement("TextButton", {
			ZIndex = 998,
			Modal = true,
			Text = "",
			AutoButtonColor = false,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 0.3,
			BackgroundColor3 = Color3.new(0, 0, 0)
		}),
		editFrame = createElement(editComponent, {
			enabled = state2,
			idSelected = state3,
			onClick = function(p)
				if p == "rename" then
					setState4(true)
				elseif p == "overRide" then
					props.onOverrideLoadout(state3)
				end
			end,
			ZIndex = 999
		}),
		editLoadout = createElement(loadoutPrompt, {
			renaming = state4 or state5,
			textBoxRef = ref,
			makingLoadout = state5,
			towersToDisplay = props.towersToDisplay,
			level = props.level,
			onRename = function()
				if state4 then
					props.onRenameLoadout(state3, ref.current.Text)
				end

				if state5 then
					props.createLoadout(ref.current.Text)
				end

				setState4(false)
				setState5(false)
			end,
			onCancel = function()
				setState4(false)
				setState5(false)
			end,
			ZIndex = 999
		}),
		main = createElement("Frame", {
			Position = UDim2.fromScale(0.5, 0.536671),
			Size = UDim2.fromScale(0.512, 0.7),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Visible = not (state4 or state5),
			ZIndex = 999
		}, {
			uIScale = createElement("UIScale", {
				Scale = v3 and 1.5 or 1
			}),
			uIAspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
				AspectRatio = 1.75,
				AspectType = Enum.AspectType.ScaleWithParentSize,
				DominantAxis = Enum.DominantAxis.Height
			}),
			windowFrame = createElement(WindowFrame, {
				size = UDim2.fromScale(0.455, 0.7),
				position = UDim2.fromScale(0.5, 0.5),
				anchorPoint = Vector2.new(0.5, 0.5),
				filterSize = UDim2.fromScale(1.036, 0.107),
				filterBackgroundTransparency = 0.2
			}, {
				otherChildren = {
					scrollingFrame = createElement("ScrollingFrame", {
						Active = true,
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						BottomImage = "",
						Position = UDim2.fromScale(0.500246, 0.55329),
						ScrollBarThickness = 2,
						ScrollingDirection = Enum.ScrollingDirection.Y,
						Size = UDim2.fromScale(0.985791, 0.893421),
						TopImage = "",
						BorderSizePixel = 0,
						CanvasSize = UDim2.new(0, 0, 0, 0)
					}, {
						uIListLayout = React.createElement("UIListLayout", {
							HorizontalAlignment = Enum.HorizontalAlignment.Center,
							Padding = UDim.new(0, 12 * v2),
							SortOrder = Enum.SortOrder.LayoutOrder,
							[React.Change.AbsoluteContentSize] = function(p)
								local absoluteContentSize = p.AbsoluteContentSize
								p.Parent.CanvasSize = UDim2.new(0, 0, 0, absoluteContentSize.Y + 25 * v2)
							end
						}),
						uIPadding = React.createElement("UIPadding", {
							PaddingTop = UDim.new(0, 12 * v2)
						})
					}, v, children)
				},
				title = createElement("TextLabel", {
					BackgroundTransparency = 1,
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Bold,
						Enum.FontStyle.Normal
					),
					Position = UDim2.fromScale(0.0412625, 0.147443),
					Size = UDim2.fromScale(0.438976, 0.685893),
					Text = "Loadouts",
					TextColor3 = Color3.new(1, 1, 1),
					TextScaled = true,
					ZIndex = 99,
					TextXAlignment = Enum.TextXAlignment.Left
				}),
				searchBar = createElement(SearchBar, {
					position = UDim2.fromScale(0.66, 0.5),
					onSearch = function(p)
						setState2(false)
						setState(p)
					end
				}),
				CloseButton = createElement(IconButton, {
					Color = Color3.fromRGB(255, 45, 70),
					LayoutOrder = 3,
					Position = UDim2.fromScale(0.95, 0.5),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Size = UDim2.fromScale(0.7, 0.7),
					Clicked = props.onClose
				}, {
					uiAspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
						AspectRatio = 1
					})
				})
			})
		})
	})
end))