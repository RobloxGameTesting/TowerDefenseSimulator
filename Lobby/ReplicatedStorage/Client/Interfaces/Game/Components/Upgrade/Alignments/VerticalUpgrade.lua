local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Comma = require(ReplicatedStorage.Shared.UI.Comma)

local React = require(ReplicatedStorage.Shared.UI.React)
local Event = React.Event
local createElement = React.createElement
local useState = React.useState
local useEffect = React.useEffect

local useOneShot = require(ReplicatedStorage.Client.Interfaces.Hooks.useOneShot)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local Components = ReplicatedStorage.Client.Interfaces.Game.Components
local components = Components.Parent.Parent.Components
local Binding = require(Components.Binding)
local Button = require(components.Button)
local ItemPreview = require(components.ItemPreview)
local Tooltip = require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)
local Ability = require(Components.Ability)
local TowerAmmo = require(Components.TowerAmmo)
local TowerOptions = require(Components.TowerOptions)
local Unit = require(Components.Unit)

local function List(props)
	local items = props.Items or useState({})
	local padding = props.Padding or 8

	local children = {}

	for i, item in ipairs(items) do
		local name = item.Name or tostring(i)
		local label

		if item.Label then
			label = item.Label
		else
			label = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Text = item.Text or "",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				TextXAlignment = props.TextAlign or Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				AnchorPoint = Vector2.new(1, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(1, 0.5),
				Size = props.TextSize or UDim2.new(1, -30, 0.7, 0)
			}, {
				uiStroke = createElement("UIStroke", {
					ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
					Thickness = props.TextStroke or 0,
					Color = Color3.new()
				})
			})
		end

		local v = {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Size = props.ItemSize or UDim2.new(1, 0, 0.25, -4),
			LayoutOrder = i
		}
		local icon

		if item.Icon ~= nil then
			local image

			if type(item.Icon) == "string" then
				image = item.Icon
			else
				image = `rbxassetid://{item.Icon or 0}`
			end

			icon = createElement("ImageLabel", {
				Image = image,
				ScaleType = Enum.ScaleType.Fit,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Size = props.IconSize or UDim2.fromOffset(20, 20),
				Position = props.IconPosition or UDim2.fromScale(0, 0.5),
				AnchorPoint = Vector2.new(0, 0.5)
			})
		end

		children[name] = createElement("Frame", v, { icon = icon, label = label })
	end

	return createElement("Frame", {
		BackgroundColor3 = props.BackgroundColor or Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = props.BackgroundTransparency or 1,
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 1),
		Position = props.Position or UDim2.new(0.5, 0, 1, -16),
		Size = props.Size or UDim2.new(1, -16, 0, 142),
		ZIndex = props.ZIndex or 1,
		AutomaticSize = props.AutomaticSize or Enum.AutomaticSize.None,
		Visible = props.Visible
	}, {
		uIListLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, props.ItemPadding or 4),
			HorizontalAlignment = props.HorizontalAlignment or Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		components = React.createElement(React.Fragment, {}, children),
		children = React.createElement(React.Fragment, {}, props.children or {}),
		uICorner = createElement("UICorner"),
		uIStroke = createElement("UIStroke", {
			Color = Color3.fromRGB(219, 164, 164),
			Thickness = props.Stroke or 0
		}),
		uIPadding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, padding),
			PaddingLeft = UDim.new(0, padding),
			PaddingRight = UDim.new(0, padding),
			PaddingTop = UDim.new(0, padding)
		})
	})
end

local function HoverImageButton(props)
	local scale, v = useSpring(1, 0.6, 60, true)
	local state, setState = useState(false)

	return createElement("ImageButton", {
		Image = props.Image,
		ImageColor3 = props.ImageColor3,
		ImageRectOffset = props.ImageRectOffset,
		ImageRectSize = props.ImageRectSize,
		AnchorPoint = props.AnchorPoint,
		BackgroundColor3 = props.BackgroundColor3,
		LayoutOrder = props.LayoutOrder,
		Position = props.Position,
		Size = props.Size,
		ZIndex = props.ZIndex,
		[Event.MouseEnter] = function()
			v(1.1)
		end,
		[Event.MouseLeave] = function()
			v(1)
		end,
		[Event.MouseButton1Down] = function()
			v(0.9)
			setState(true)
		end,
		[Event.MouseButton1Up] = function()
			v(1.1)
			setState(false)

			if state and props.Clicked then
				props.Clicked()
			end
		end
	}, {
		uiScale = createElement("UIScale", { Scale = scale }),
		children = React.createElement(React.Fragment, {}, props.children or {})
	})
end

local function PathLocked(props)
	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(150, 0, 0),
		BackgroundTransparency = 0.65,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = props.Position,
		Size = props.Size,
		Visible = props.Visible,
		ZIndex = 10
	}, {
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
		textLabel = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Text = "Upgrades Locked!",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 32,
			TextWrapped = true,
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(1, 0.5),
			Size = UDim2.fromScale(0.66, 0.9)
		}, {
			uIStroke = createElement("UIStroke", { Thickness = 4 })
		}),
		lock = createElement("ImageLabel", {
			Image = "rbxassetid://1197061307",
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.25, 0.45),
			Rotation = 5,
			Size = UDim2.fromScale(0.7, 0.7),
			ZIndex = 0
		}, {
			uIAspectRatioConstraint = createElement("UIAspectRatioConstraint")
		})
	})
end

local function UpgradeSlot(props)
	local enabled = props.Enabled == true
	local animatable = props.Animatable == true
	local maxUpgrades = props.MaxUpgrades or 4

	local v, v2 = useOneShot(0, 1, TweenInfo.new(0.3, Enum.EasingStyle.Sine), 1, true)

	local mapped = v:map(function(p)
		return p * (enabled and 1 or 0)
	end)

	useEffect(function()
		if enabled and animatable then
			v2()
		end
	end, { enabled })

	return createElement("Frame", {
		Size = UDim2.new(1 / maxUpgrades, -8, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 9,
		LayoutOrder = props.LayoutOrder
	}, {
		image = createElement("ImageLabel", {
			Image = "rbxassetid://300134974",
			ImageColor3 = Color3.fromRGB(0, 0, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			ImageTransparency = 0.8,
			ScaleType = Enum.ScaleType.Tile,
			SliceCenter = Rect.new(0, 256, 0, 256),
			TileSize = UDim2.fromOffset(90, 90),
			BackgroundColor3 = enabled and Color3.fromRGB(109, 243, 72) or Color3.fromRGB(97, 97, 97),
			Position = UDim2.fromScale(0.5, 0.5),
			ZIndex = 1
		}, {
			uiStroke = createElement("UIStroke", {
				Color = enabled and Color3.fromRGB(54, 162, 0) or Color3.fromRGB(65, 65, 65),
				Thickness = 2
			}),
			uiCorner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) })
		}),
		particle = createElement("Frame", {
			Visible = enabled,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = mapped:map(function(p)
				return UDim2.new(1, 20 * p, 1, 20 * p)
			end),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = mapped,
			Position = UDim2.fromScale(0.5, 0.5),
			LayoutOrder = props.LayoutOrder,
			ZIndex = 2
		}, {
			uiStroke = createElement("UIStroke", {
				Color = Color3.new(1, 1, 1),
				Transparency = mapped,
				Thickness = 2
			}),
			uiCorner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) })
		})
	})
end

local function Upgrade(props)
	local level = props.Level or 1
	local maxLevel = props.MaxLevel or 4
	local levelLocked = props.LevelLocked or false

	local children = {}

	for i = 1, maxLevel do
		children["slot" .. i] = createElement(UpgradeSlot, {
			Enabled = i <= level,
			MaxUpgrades = maxLevel,
			Animatable = props.Animatable,
			LayoutOrder = i
		})
	end

	return createElement(
		"Frame",
		{
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, 8),
			Size = UDim2.new(1, 0, 0, 170)
		},
		{
			upgradeName = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				Text = props.UpgradeName or "Unknown...",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(100, 45),
				Size = UDim2.new(1, -110, 0, 35),
				ZIndex = 2
			}, {
				uIStroke7 = createElement("UIStroke", { Thickness = 3 })
			}),
			iconBorder = createElement("Frame", {
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(10, 8),
				Selectable = true,
				Size = UDim2.fromOffset(80, 80),
				ZIndex = 3
			}, {
				uICorner4 = createElement("UICorner"),
				uIStroke4 = createElement("UIStroke", {
					Color = Color3.fromRGB(147, 147, 147),
					Thickness = 2
				}),
				upgradeIcon = createElement("ImageLabel", {
					Image = "rbxassetid://" .. (props.Icon or 0),
					ScaleType = Enum.ScaleType.Fit,
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.5, 0.5),
					Selectable = true,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 3
				})
			}),
			progress = createElement("Frame", {
				Active = true,
				AnchorPoint = Vector2.new(0.5, 1),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				LayoutOrder = 2,
				Position = UDim2.new(0.5, 0, 1, -2),
				Selectable = true,
				Size = UDim2.new(1, -8, 0, 16)
			}, {
				uIListLayout = createElement("UIListLayout", {
					Padding = UDim.new(0, 8),
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center
				}),
				slots = React.createElement(React.Fragment, {}, children)
			}),
			level = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				Text = "Lv. " .. math.min(level + 1, maxLevel),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(100, 20),
				Size = UDim2.new(1, -110, 0, 25),
				ZIndex = 2
			}, {
				uIStroke8 = createElement("UIStroke", { Thickness = 3 })
			}),
			buy = createElement("Frame", {
				Active = true,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				LayoutOrder = 2,
				Position = UDim2.new(0.5, 0, 0, 120),
				Selectable = true,
				Size = UDim2.new(1, -70, 0, 44)
			}, {
				button = createElement(Button, {
					Visible = props.Visible,
					SpotlightRefName = "upgrade",
					Color = props.Owns and not props.Locked and Color3.fromRGB(109, 243, 72) or Color3.fromRGB(150, 150, 150),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 1),
					Size = UDim2.new(1, 0, 0, 44),
					LayoutOrder = 1,
					Text = levelLocked and "Fully Upgraded" or "Upgrade: $" .. Comma(props.Cost or 0),
					Clicked = props.OnUpgrade
				}),
				bind = createElement(Binding, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(1, -8, 1, -8),
					Size = UDim2.fromOffset(32, 32),
					LayoutOrder = 2,
					Binding = "Upgrade Tower",
					DisableOnGameState = true,
					Callback = props.OnUpgrade
				}),
				uIListLayout1 = createElement("UIListLayout", {
					Padding = UDim.new(0, 12),
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center
				})
			})
		}
	)
end

local function Extras(props)
	local abilities = props.Abilities or {}
	local options = props.Options or {}
	local units = props.Units or {}

	local level = props.Level or 0
	local callback = props.Callback or function(_: string) end
	local onOption = props.OnOption or function(_: string, _: string, _) end
	local layoutOrder = 1
	local children = {}

	local unitSet = {}
	local children2 = {}
	local children3 = {}

	for _, ability in ipairs(abilities) do
		if level < (ability.Level or 0) then
			continue
		end

		children[tostring(layoutOrder)] = createElement(
			"Frame",
			{
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(80, 112),
				LayoutOrder = layoutOrder
			},
			{
				ability = createElement(Ability, {
					Size = UDim2.fromOffset(80, 80),
					Position = UDim2.new(0.5, 0, 0, 40),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Name = ability.DisplayName or ability.Name,
					DisplayName = ability.DisplayName or ability.Name,
					TowerName = props.TowerDisplayName or props.TowerName,
					Icon = ability.Icon,
					CoolDown = ability.Debounce or 0,
					Price = ability.Price,
					Model = props.Model,
					DisableOnGameState = true,
					Callback = function()
						return callback(ability.Name)
					end
				})
			}
		)

		layoutOrder += 1
	end

	for _, option in ipairs(options) do
		local name = option.Name or ""
		local cooldownStart = nil
		local globalOptionsSync = nil
		local cooldownInterval = nil

		if option.QueueName then
			local v = nil

			for _, unit in ipairs(units) do
				if unit.id == string.gsub(option.QueueName, " ", "_") then
					unitSet[unit] = true
					v = unit
					break
				end
			end

			if v and v.interval then
				cooldownStart = v.started
				cooldownInterval = v.interval
			end
		end

		if props.GlobalOptionsCoolDown then
			cooldownStart = props.GlobalOptionsStart
			cooldownInterval = props.GlobalOptionsCoolDown
			globalOptionsSync = props.GlobalOptionsSync
		end

		children2[tostring(layoutOrder)] = createElement(TowerOptions, {
			Name = option.QueueName and "" or name,
			TooltipKey = tostring(layoutOrder),
			Level = level,
			CooldownStart = cooldownStart,
			CooldownSync = globalOptionsSync,
			CooldownInterval = cooldownInterval,
			Icon = option.Icon,
			Values = option.Values,
			Selected = option.Selected,
			Path = props.Path,
			Cooldown = option.Cooldown,
			MaxCooldown = option.MaxCooldown,
			LayoutOrder = layoutOrder,
			Callback = function(p)
				onOption(option.Name, p.Name, p.Value)
			end
		})

		layoutOrder += 1
	end

	for _, unit in ipairs(units) do
		if unitSet[unit] then
			continue
		end

		children3[tostring(layoutOrder)] = createElement(Unit, {
			Model = props.Model,
			Icon = unit.icon,
			Interval = unit.interval,
			StartTick = unit.started,
			LayoutOrder = layoutOrder
		})

		layoutOrder += 1
	end

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = UDim2.new(1, 8, 0.5, 0),
		Size = UDim2.new(0, 0, 1, -32),
		AutomaticSize = Enum.AutomaticSize.X
	}, {
		uIListLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, 14),
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		abilities = React.createElement(React.Fragment, {}, children),
		options = React.createElement(React.Fragment, {}, children2),
		units = React.createElement(React.Fragment, {}, children3)
	})
end

local function Stat(props)
	local text = props.Value
	local animatable = props.Animatable

	local v, v2 = useOneShot(0, 1, TweenInfo.new(0.2, Enum.EasingStyle.Sine), 1, true)

	useEffect(function()
		if animatable then
			v2()
		end
	end, { text })

	return createElement("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(1, 0.5),
		Size = props.TextSize or UDim2.new(1, -30, 0.7, 0)
	}, {
		text = createElement("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Text = text,
			TextColor3 = v:map(function(p)
				return Color3.new(0, 1, 0):Lerp(Color3.new(1, 1, 1), p)
			end),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			TextXAlignment = props.TextAlign or Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = v:map(function(p)
				return UDim2.new(0.5, 0, 0.5, -10 * (1 - p))
			end)
		}, {
			uiStroke = createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
				Thickness = 2,
				Color = Color3.new()
			})
		})
	})
end

local function Stats(p)
	local v = {
		Cooldown = 5577896365,
		Damage = 5577895610,
		Cash = 5547581690,
		Income = 5547581690,
		Range = 5577896808
	}
	local items = {}

	for k, v2 in pairs(p.Stats or {}) do
		local icon = v[k]

		if icon and v2 ~= 0 and v2 then
			table.insert(items, {
				Icon = icon,
				Name = k,
				Label = createElement(Stat, { Value = v2, Animatable = p.Animatable })
			})
		end
	end

	return createElement(List, {
		Visible = next(items) ~= nil,
		Size = UDim2.fromOffset(80, 0),
		Position = UDim2.fromOffset(-8, 32),
		AnchorPoint = Vector2.new(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor = Color3.new(),
		BackgroundTransparency = 0.3,
		Stroke = 1,
		Padding = 4,
		TextStroke = 2,
		TextAlign = Enum.TextXAlignment.Center,
		TextSize = UDim2.new(1, -36, 0.7, 0),
		ItemSize = UDim2.new(1, 0, 0, 32),
		IconSize = UDim2.fromOffset(26, 26),
		Items = items
	}, {
		title = createElement("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Text = "STATS:",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			LayoutOrder = -1,
			Size = UDim2.new(0.7, 0, 0, 24)
		}, {
			uIStroke = createElement("UIStroke", { Thickness = 2 }),
			frame = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 1),
				BackgroundColor3 = Color3.fromRGB(109, 109, 109),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, 1),
				Size = UDim2.new(1.2, 0, 0, 2)
			})
		})
	})
end

local function Bottom(props)
	local level = props.Level or 0
	local maxLevel = props.MaxLevel or 5
	local levelLocked = maxLevel <= level
	local owns = props.Owns

	local formatted = `{props.Tower} Stat Extras`
	local tooltips = props.Tooltips or {}
	local children = {}

	for i, tooltip in ipairs(tooltips) do
		children[`toolTip{i}`] = createElement("TextButton", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Medium,
				Enum.FontStyle.Normal
			),
			RichText = true,
			Text = tooltip.ButtonText or "More Info",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 18,
			TextStrokeTransparency = 0,
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(125, 210, 255),
			BackgroundTransparency = 0.6,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(0, 30),
			LayoutOrder = 9999 + i
		}, {
			uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
			uIPadding = createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 8)
			}),
			borderStroke = createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = Color3.fromRGB(255, 255, 255)
			}),
			element = createElement(Tooltip, {
				Name = `{formatted} {i}`,
				Header = tooltip.Header,
				Subject = tooltip.Subject,
				Content = tooltip.Content
			})
		})
	end

	return createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		LayoutOrder = 3,
		Position = UDim2.fromOffset(290, 0),
		Size = UDim2.fromOffset(300, 0)
	}, {
		uIListLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, 10),
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		uIPadding = createElement("UIPadding", { PaddingTop = UDim.new(0, 5) }),
		upgrade = createElement(Upgrade, {
			Cost = props.Cost,
			Owns = owns,
			Level = level,
			MaxLevel = maxLevel,
			Icon = props.UpgradeIcon,
			UpgradeName = props.UpgradeName,
			Animatable = props.Animatable,
			OnUpgrade = props.OnUpgrade,
			LevelLocked = levelLocked,
			Visible = props.Visible,
			Locked = props.Locked
		}),
		description = createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			Size = UDim2.fromScale(1, 0)
		}, {
			content = createElement(List, {
				Visible = not levelLocked,
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				Position = UDim2.fromScale(0.5, 0),
				Size = UDim2.new(1, -16, 0, 142),
				Stroke = 1,
				IconSize = UDim2.fromOffset(25, 25),
				IconPosition = UDim2.new(0, 0, 0.5, 0),
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				ItemSize = UDim2.new(1, 0, math.min(0.35, 1 / #props.Extras), -4),
				Items = props.Extras
			}, {
				toolTips = React.createElement(React.Fragment, {}, children)
			}),
			pathLocked = createElement(PathLocked, {
				Position = UDim2.fromScale(0.5, 0),
				Size = UDim2.new(1, -16, 0, 142),
				Visible = not owns or levelLocked
			})
		}),
		sell = createElement("Frame", {
			Active = true,
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			LayoutOrder = 3,
			Position = UDim2.new(0.5, 0, 0, 272),
			Selectable = true,
			Size = UDim2.new(1, 0, 0, 40)
		}, {
			uIListLayout = createElement("UIListLayout", {
				Padding = UDim.new(0, 12),
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center
			}),
			button = createElement(Button, {
				Visible = props.Visible,
				SpotlightRefName = "sell",
				Color = props.Owns and not props.Locked and Color3.fromRGB(255, 60, 60) or Color3.fromRGB(150, 150, 150),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 1),
				Size = UDim2.new(1, -112, 0, 44),
				LayoutOrder = 2,
				Text = "Sell: $" .. Comma(props.SellPrice or 0),
				Clicked = props.OnSell
			}),
			bind = createElement(Binding, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(1, -8, 1, -8),
				Size = UDim2.fromOffset(32, 32),
				LayoutOrder = 1,
				Binding = "Sell Tower",
				DisableOnGameState = true,
				Callback = props.OnSell
			})
		})
	})
end

local function Top(props)
	local animatable = props.Animatable
	local spent = props.Spent or 0
	local damage = props.Damage or 0
	local tower = props.Tower
	local towerDisplayName = props.TowerDisplayName or tower
	local level = props.Level

	local v, v2 = useOneShot(0, 1, TweenInfo.new(0.2, Enum.EasingStyle.Sine), 1, true)

	useEffect(function()
		if animatable then
			v2()
		end
	end, { level })

	return createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Size = UDim2.fromOffset(290, 0)
	}, {
		uIPadding = createElement("UIPadding", { PaddingBottom = UDim.new(0, 10) }),
		ammo = createElement(TowerAmmo, { Ammo = props.Ammo, MaxAmmo = props.MaxAmmo }),
		detections = createElement(List, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(32, 54),
			Size = UDim2.fromOffset(24, 24),
			ZIndex = 3,
			Padding = 0,
			IconSize = UDim2.fromScale(1, 1),
			ItemSize = UDim2.fromOffset(24, 24),
			Items = props.Detections or {}
		}),
		stats = createElement(List, {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 212),
			Size = UDim2.new(1, -32, 0, 48),
			Stroke = 1,
			ZIndex = 4,
			ItemSize = UDim2.new(1, -16, 0, 14),
			TextSize = UDim2.fromScale(1, 1),
			ItemPadding = 6,
			TextStroke = 2,
			Items = {
				{
					Text = "Total Damage: " .. Comma(damage)
				},
				{
					Text = "Total Spent: $" .. Comma(spent)
				}
			}
		}),
		targetting = createElement("Frame", {
			Active = true,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0, 190),
			Selectable = true,
			Size = UDim2.fromOffset(180, 32),
			ZIndex = 4
		}, {
			title = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Text = "Targets:",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 20,
				TextWrapped = true,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
				Position = UDim2.fromScale(0.5, -0.1),
				Size = UDim2.new(1, -64, 0.5, 0)
			}, {
				uIStroke3 = createElement("UIStroke", {
					LineJoinMode = Enum.LineJoinMode.Miter,
					Thickness = 3
				})
			}),
			next = createElement(HoverImageButton, {
				Image = "rbxassetid://6764432408",
				ImageColor3 = Color3.fromRGB(156, 156, 156),
				ImageRectOffset = Vector2.new(0, 500),
				ImageRectSize = Vector2.new(50, 50),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(244, 244, 244),
				LayoutOrder = 2,
				Position = UDim2.fromScale(1, 0.5),
				Size = UDim2.fromOffset(32, 32),
				ZIndex = 2,
				Clicked = props.RotateTargetRight
			}, {
				uICorner4 = createElement("UICorner"),
				uIStroke1 = createElement("UIStroke", {
					Color = Color3.fromRGB(159, 159, 159),
					Thickness = 2
				})
			}),
			value = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				Text = props.Target,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 20,
				TextWrapped = true,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
				Position = UDim2.fromScale(0.5, 0.6),
				Size = UDim2.new(1, -64, 0.8, 0)
			}, {
				uIStroke4 = createElement("UIStroke", {
					LineJoinMode = Enum.LineJoinMode.Miter,
					Thickness = 3
				})
			}),
			button = createElement("TextButton", {
				FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
				Text = "",
				TextColor3 = Color3.fromRGB(0, 0, 0),
				TextSize = 14,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, -40, 0, 50),
				ZIndex = 3,
				[Event.Activated] = props.RotateTargetRight
			}),
			previous = createElement(HoverImageButton, {
				Image = "rbxassetid://6764432408",
				ImageColor3 = Color3.fromRGB(156, 156, 156),
				ImageRectOffset = Vector2.new(0, 550),
				ImageRectSize = Vector2.new(50, 50),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(244, 244, 244),
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.fromOffset(32, 32),
				ZIndex = 2,
				Clicked = props.RotateTargetLeft
			}, {
				uICorner1 = createElement("UICorner"),
				uIStroke2 = createElement("UIStroke", {
					Color = Color3.fromRGB(159, 159, 159),
					Thickness = 2
				})
			})
		}),
		towerIcon = createElement("ImageLabel", {
			Image = "rbxassetid://" .. (props.TowerIcon or 0),
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0, 4),
			Selectable = true,
			Size = UDim2.fromOffset(200, 200),
			ZIndex = 3
		}, {}),
		pattern = createElement("ImageLabel", {
			Image = "rbxassetid://300134974",
			ImageTransparency = 0.75,
			ScaleType = Enum.ScaleType.Tile,
			SliceCenter = Rect.new(0, 256, 0, 256),
			TileSize = UDim2.fromOffset(30, 30),
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0, 34),
			Size = UDim2.new(1, -32, 0, 160),
			ClipsDescendants = true
		}, {
			uICorner3 = createElement("UICorner", { CornerRadius = UDim.new(0.2, 0) }),
			container = createElement("Frame", {
				Position = UDim2.fromScale(0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.15),
				Size = UDim2.fromScale(2.5, 2.5),
				SizeConstraint = Enum.SizeConstraint.RelativeYY,
				BackgroundTransparency = 1
			}, {
				icon = createElement(ItemPreview, {
					Position = props.TowerIconOverride or UDim2.fromScale(0, 0),
					Size = UDim2.fromScale(1, 1),
					IgnoreShadow = true,
					CameraOffset = CFrame.new(0, 0, 0),
					HidePreviewText = true,
					Preview = { Type = "Towers", Item = tower, Skin = "Default" }
				})
			}),
			glow = createElement("ImageLabel", {
				Image = "rbxassetid://5948620849",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1.2, 1.2)
			}, {
				uIAspectRatioConstraint = createElement("UIAspectRatioConstraint")
			})
		}),
		towerName = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Text = (props.OwnerName and props.OwnerName .. "'s " or "") .. towerDisplayName,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0, 8),
			Size = UDim2.fromOffset(200, 36),
			ZIndex = 2
		}, {
			uIStroke3 = createElement("UIStroke", { Thickness = 3 })
		}),
		level = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(126, 126, 126),
			Position = UDim2.fromOffset(8, 8),
			Rotation = -8,
			Size = UDim2.fromOffset(36, 36)
		}, {
			uICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
			borderStroke = createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = Color3.fromRGB(255, 255, 255),
				Thickness = 2
			}),
			content = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				Text = props.Level,
				TextColor3 = Color3.fromRGB(245, 245, 245),
				TextScaled = true,
				TextSize = 16,
				TextWrapped = true,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = v:map(function(p)
					return UDim2.new(0.5, 0, 0.5, -10 * (level > 0 and 1 - p or 0))
				end),
				Size = UDim2.fromScale(1, 1)
			}, {
				uIStroke = createElement("UIStroke", { Thickness = 3 })
			}),
			uIPadding = createElement("UIPadding", {
				PaddingBottom = UDim.new(0, 4),
				PaddingLeft = UDim.new(0, 4),
				PaddingRight = UDim.new(0, 4),
				PaddingTop = UDim.new(0, 4)
			})
		})
	})
end

return function(props)
	local owns = props.Owns
	local visible = props.Visible
	local level = props.Level
	local tower = props.Tower
	local damage = props.Damage
	local spent = props.Spent
	local onOption = props.OnOption
	local onUpgrade = props.OnUpgrade
	local onSell = props.OnSell
	local nextUpgrade = props.NextUpgrade
	local statChanges = props.StatChanges
	local stats = props.Stats
	local animatable = props.Animatable == nil or props.Animatable

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.fromRGB(17, 17, 17),
		BackgroundTransparency = 0.1,
		Position = UDim2.new(0, 20, 0.5, 0),
		Size = UDim2.fromOffset(300, 660),
		Visible = visible
	}, {
		scale = createElement("UIScale", { Scale = useScale(1.2) }),
		dropShadow = createElement("ImageLabel", {
			Image = "rbxassetid://9239716855",
			ImageTransparency = 0.2,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(14, 14, 64, 24),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 14, 1, 14),
			ZIndex = -1
		}),
		uICorner = createElement("UICorner"),
		uIStroke = createElement("UIStroke", { Color = Color3.fromRGB(90, 90, 90), Thickness = 2 }),
		content = createElement(
			"Frame",
			{
				AutomaticSize = Enum.AutomaticSize.XY,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 0)
			},
			{
				uIListLayout = createElement("UIListLayout", {
					Padding = UDim.new(0, 0),
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder
				}),
				top = createElement(Top, {
					Tower = tower,
					TowerDisplayName = props.TowerDisplayName,
					Level = level,
					Spent = spent,
					Damage = damage,
					Owns = owns,
					Detections = props.Detections,
					Target = props.TargetName or "First",
					RotateTargetRight = props.UpdateTargetLeft,
					RotateTargetLeft = props.UpdateTargetRight,
					Animatable = animatable,
					Ammo = props.Ammo,
					MaxAmmo = props.MaxAmmo,
					TowerIconOverride = props.TowerIconOverride,
					OwnerName = props.OwnerName,
					Visible = props.Visible,
					Locked = props.Locked
				}),
				divider = createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 0.5,
					BorderSizePixel = 0,
					LayoutOrder = 2,
					Position = useScale(0.99, UDim2.new(0.5, 0, 0.5, -60)),
					Size = UDim2.new(1, -20, 0, 2)
				}),
				bottom = createElement(Bottom, {
					Level = level,
					MaxLevel = props.MaxUpgrades,
					Owns = owns,
					Cost = nextUpgrade.Cost,
					OnUpgrade = onUpgrade,
					UpgradeName = nextUpgrade and nextUpgrade.Title or nextUpgrade.Title,
					UpgradeIcon = nextUpgrade and nextUpgrade.Image or nextUpgrade.Image,
					Tooltips = nextUpgrade and nextUpgrade.Tooltips,
					Tower = props.Tower,
					Extras = statChanges,
					SellPrice = props.SellPrice,
					OnSell = onSell,
					Animatable = animatable,
					Visible = props.Visible,
					Locked = props.Locked
				})
			}
		),
		info = createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0, 0),
			AnchorPoint = Vector2.new(0, 0),
			Position = UDim2.fromScale(1.04, 0)
		}, {
			uIListLayout = createElement("UIListLayout", {
				Padding = UDim.new(0, 15),
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				SortOrder = Enum.SortOrder.LayoutOrder
			}),
			stats = createElement(Stats, { Stats = stats, Animatable = animatable }),
			extras = createElement(Extras, {
				Model = props.Model,
				Callback = props.OnAbility,
				Abilities = props.Abilities,
				Units = props.Units,
				Options = props.Options,
				OnOption = onOption,
				Level = level,
				GlobalOptionsCoolDown = props.GlobalOptionsCoolDown,
				GlobalOptionsStart = props.GlobalOptionsStart
			})
		})
	})
end