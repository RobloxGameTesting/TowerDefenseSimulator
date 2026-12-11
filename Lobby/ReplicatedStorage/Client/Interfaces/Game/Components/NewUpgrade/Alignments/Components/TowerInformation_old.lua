local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Interfaces = ReplicatedStorage.Client.Interfaces
local Shared = ReplicatedStorage.Shared
local Packages = ReplicatedStorage.Packages

local Hooks = Interfaces.Hooks

local IconButton = require(ReplicatedStorage.Client.Interfaces.Components.IconButton)
local React = require(Shared.UI.React)
local ReactFlow = require(Packages.ReactFlow)

local TowerAbilityIcons = require(ReplicatedStorage.Shared.Modules.TowerAbilityIcons)

local useReactBindings = require(Hooks.useReactBindings)

local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local Icons2 = require(ReplicatedStorage.Client.Interfaces.Icons)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local createElement = React.createElement
local memo = React.memo
local useEffect = React.useEffect

local useSpring = ReactFlow.useSpring
local useTween = ReactFlow.useTween

local function formatPercent(p: number) -- 1 equivalent call inferred from this helper
	local v = math.round(p * 10) / 10

	if v == math.floor(v) then
		return (tostring(v))
	end

	return string.format("%.1f", v)
end

local function formatSignedPercent(coordinationDamageBonus: number) -- 1 equivalent call inferred from this helper
	local v = coordinationDamageBonus > 0 and "+" or ""
	local v2 = formatPercent(coordinationDamageBonus) -- inferred equivalent call
	return `{v}{v2}%`
end

local function getCoordinationDamageBonusText(towerStats) -- 1 equivalent call inferred from this helper
	local attributes = towerStats and towerStats.Attributes
	local coordinationDamageBonus = attributes and attributes.CoordinationDamageBonus

	if type(coordinationDamageBonus) ~= "number" or math.abs(coordinationDamageBonus) < 0.05 then
		return nil
	end

	return formatSignedPercent(coordinationDamageBonus) -- inferred equivalent call
end

local function createStatHolder(text: string, text2, image: string, transparencyModifier)
	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(150, 30)
	}, {
		icon = React.createElement("ImageLabel", {
			Image = image,
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(25, 25),
			ImageTransparency = transparencyModifier(0)
		}),
		textLabel = React.createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.ExtraBold,
				Enum.FontStyle.Normal
			),
			Text = text,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 15,
			TextXAlignment = Enum.TextXAlignment.Left,
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.new(0, 28, 0.48, 0),
			Size = UDim2.new(0, 120, 1, 0),
			TextTransparency = transparencyModifier(0)
		}),
		textLabel1 = React.createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.ExtraBold,
				Enum.FontStyle.Normal
			),
			Text = text2,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 15,
			TextXAlignment = Enum.TextXAlignment.Right,
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.new(0, 28, 0.48, 0),
			Size = UDim2.new(0, 140, 1, 0),
			TextTransparency = transparencyModifier(0)
		})
	})
end

local v = memo(function(p)
	local v = {}

	if not p.towerStats then
		return nil
	end

	local transparencyModifier = p.TransparencyModifier
	local v2 = { "Range", "Damage", "Cooldown", "Limit" }

	for k, towerStat in p.towerStats do
		if table.find(v2, k) then
			v[k] = createStatHolder(k, towerStat, Icons[k] or Icons.Locked, transparencyModifier)
		end
	end

	local coordinationDamageBonusText = getCoordinationDamageBonusText(p.towerStats) -- inferred equivalent call

	if coordinationDamageBonusText then
		v.CoordinationDamageBonus = createStatHolder(
			"Coord. Damage",
			coordinationDamageBonusText,
			Icons2.Coordination,
			transparencyModifier
		)
	end

	return createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0
	}, {
		uIListLayout = React.createElement("UIListLayout", {
			Padding = UDim.new(0, -7),
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	}, v)
end)

local v2 = memo(function(props)
	local v2 = {}

	local transparencyModifier = props.TransparencyModifier

	local v3 = {
		HiddenDetection = { Name = "Hidden", Icon = "Hidden", Text = "Hidden Detection" },
		FlyingDetection = { Name = "Flying", Icon = "Flying", Text = "Flying Detection" },
		LeadDetection = { Name = "Lead", Icon = "Lead", Text = "Lead Detection" },
		FreezeImmune = { Name = "Freeze Immune", Icon = "FreezeImmune", Text = "Freeze Immunity" },
		StunImmune = { Name = "Stun Immune", Icon = "StunImmune", Text = "Stun Immunity" }
	}

	local nameSet = {}

	local function pushBadge(props2)
		if nameSet[props2.Name] then
			return
		end

		nameSet[props2.Name] = true

		v2[props2.Name] = createElement("Frame", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(150, 30)
		}, {
			icon = React.createElement("ImageLabel", {
				Image = Icons2[props2.Icon],
				ScaleType = Enum.ScaleType.Fit,
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.new(0, 1, 0.5, 0),
				Size = UDim2.fromOffset(20, 20),
				ImageTransparency = transparencyModifier(0)
			}),
			textLabel = React.createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.ExtraBold,
					Enum.FontStyle.Normal
				),
				Text = props2.Text,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 15,
				TextXAlignment = Enum.TextXAlignment.Left,
				AnchorPoint = Vector2.new(0, 0.5),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.new(0, 28, 0.48, 0),
				Size = UDim2.fromScale(0, 1),
				TextTransparency = transparencyModifier(0)
			})
		})
	end

	if props.towerStats and props.towerStats.Detections then
		for k, detection in props.towerStats.Detections do
			if not detection then
				continue
			end

			local v4 = v3[k]

			if v4 then
				pushBadge(v4)
			end
		end
	end

	if props.statusEffects then
		for k, statusEffect in props.statusEffects do
			if not statusEffect then
				continue
			end

			local v4 = v3[k]

			if v4 then
				pushBadge(v4)
			end
		end
	end

	if next(v2) == nil then
		return nil
	end

	return createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		LayoutOrder = 1,
		Position = UDim2.fromOffset(0, 120)
	}, {
		uIListLayout = React.createElement("UIListLayout", {
			Padding = UDim.new(0, -7),
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	}, v2)
end, function(p, p2): boolean
	return p.statusEffects == p2.statusEffects and p.towerStats == p2.towerStats
end)

local v3 = memo(function(props)
	local children = {}

	if not (props.plotData and props.plotData["Tower Ability"]) then
		return nil
	end

	local towerAbility = props.plotData["Tower Ability"]
	local towerStats = props.towerStats

	local function getIcon(header)
		if not towerStats.Abilities then
			return nil
		end

		for _, ability in towerStats.Abilities do
			if not (ability.Name == header or ability.DisplayName == header) then
				continue
			end

			local icon = TowerAbilityIcons.getIcon(props.towerAsset, props.towerSkin, ability)

			if icon ~= nil then
				return `rbxassetid://{icon}`
			end
		end

		return nil
	end

	if not towerAbility then
		return
	end

	local transparencyModifier = props.TransparencyModifier

	for _, v3 in towerAbility do
		local image = getIcon(v3.Header)

		if not image and typeof(v3.Icon) == "number" then
			image = `rbxassetid://{v3.Icon}`
		end

		local children2 = {}

		for k, v4 in v3.Content do
			children2[k] = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.SemiBold,
					Enum.FontStyle.Normal
				),
				RichText = true,
				Text = v4.Text,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 13,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				LayoutOrder = 1 + k,
				Size = UDim2.fromScale(1, 0),
				TextTransparency = transparencyModifier(0)
			})
		end

		children[v3.Header] = createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(290, 0)
		}, {
			icon = image and createElement("ImageLabel", {
				Image = image,
				ScaleType = Enum.ScaleType.Fit,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Size = UDim2.fromOffset(50, 50),
				ImageTransparency = transparencyModifier(0)
			}),
			frame = createElement("Frame", {
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = image and UDim2.fromOffset(50, 0) or UDim2.fromOffset(0, 0),
				Size = UDim2.fromScale(1, 0)
			}, {
				uIListLayout = createElement("UIListLayout", {
					Padding = UDim.new(0, 6),
					SortOrder = Enum.SortOrder.LayoutOrder
				}),
				uIPadding = createElement("UIPadding", { PaddingLeft = UDim.new(0, 5) }),
				Description = createElement("TextLabel", {
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.SemiBold,
						Enum.FontStyle.Normal
					),
					RichText = true,
					Text = v3.Description,
					LayoutOrder = 1,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 13,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Size = UDim2.fromScale(1, 0),
					TextTransparency = transparencyModifier(0)
				}),
				Title = createElement("TextLabel", {
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Heavy,
						Enum.FontStyle.Normal
					),
					RichText = true,
					LayoutOrder = 0,
					Text = v3.Header,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 18,
					AutomaticSize = Enum.AutomaticSize.XY,
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					TextTransparency = transparencyModifier(0)
				}, {
					uIStroke = React.createElement("UIStroke", {
						Thickness = 2,
						Transparency = transparencyModifier(0.84)
					})
				}),
				Content = createElement(React.Fragment, nil, children2)
			})
		})
	end

	local children2 = {}

	for _, child in children do
		children2[#children2 + 1] = createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			LayoutOrder = 2,
			Position = UDim2.fromOffset(0, 120),
			Size = UDim2.fromOffset(350, 0)
		}, {
			uIListLayout1 = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder
			}),
			uIPadding1 = React.createElement("UIPadding", {
				PaddingBottom = UDim.new(0, 5),
				PaddingLeft = UDim.new(0, 5),
				PaddingRight = UDim.new(0, 5),
				PaddingTop = UDim.new(0, 5)
			})
		}, child)
	end

	return createElement(React.Fragment, nil, children2)
end)

local v4 = memo(function(props)
	if not (props.plotData and props.plotData["Tower Options"]) then
		return nil
	end

	local optionsData = props.optionsData

	local towerOptions = props.plotData["Tower Options"]
	local towerStats = props.towerStats

	local transparencyModifier = props.TransparencyModifier

	local function getIcon(icon)
		if typeof(icon) == "number" then
			return `rbxassetid://{icon}`
		end

		for _, v4 in optionsData do
			for _, value in v4.Values do
				if value.Name == icon then
					return `rbxassetid://{value.Icon}`
				end
			end
		end

		return nil
	end

	local children = {}

	for k, towerOption in towerOptions do
		local icon = getIcon(towerOption.Icon)

		local children2 = {}

		for k2, v4 in towerOption.Content do
			local text = string.gsub(v4.Text, "%$%{(.-)%}", function(value)
				local v5 = string.split(value, ".")
				local v6 = towerStats.Attributes

				for _, v7 in v5 do
					if v6[v7] == nil then
						return ""
					end

					v6 = v6[v7]
				end

				if v6 == nil then
					return ""
				end

				return (tostring(v6))
			end)

			children2[k2] = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.SemiBold,
					Enum.FontStyle.Normal
				),
				RichText = true,
				Text = text,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 13,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				AutomaticSize = Enum.AutomaticSize.XY,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				LayoutOrder = k2 + 1,
				TextTransparency = transparencyModifier(0)
			})
		end

		children[k] = createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0
		}, {
			uIListLayout = createElement("UIListLayout", {
				Padding = UDim.new(0, 5),
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder
			}),
			icon = createElement("ImageLabel", {
				Image = icon,
				ScaleType = Enum.ScaleType.Fit,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				LayoutOrder = -1,
				Size = UDim2.fromOffset(30, 30),
				ImageTransparency = transparencyModifier(0)
			}),
			info = createElement("Frame", {
				AutomaticSize = Enum.AutomaticSize.XY,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0
			}, {
				uIListLayout1 = createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Bottom
				}),
				header = createElement("TextLabel", {
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.SemiBold,
						Enum.FontStyle.Normal
					),
					RichText = true,
					Text = `<font size="18" color="{towerOption.Color}">{towerOption.Header}</font>`,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 13,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					AutomaticSize = Enum.AutomaticSize.XY,
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					LayoutOrder = -10,
					TextTransparency = transparencyModifier(0)
				}),
				Content = createElement(React.Fragment, nil, children2)
			})
		})
	end

	if #children == 0 then
		return nil
	end

	return createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		LayoutOrder = 4,
		Size = UDim2.fromOffset(350, 0)
	}, {
		uIListLayout = React.createElement("UIListLayout", {
			Padding = UDim.new(0, 5),
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		title = React.createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Text = "Tower Options",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 20,
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			LayoutOrder = -55,
			BorderSizePixel = 0,
			TextTransparency = transparencyModifier(0)
		}, {
			uIStroke = React.createElement("UIStroke", {
				Thickness = 2,
				Transparency = transparencyModifier(0.84)
			})
		}),
		uIPadding = React.createElement("UIPadding", { PaddingLeft = UDim.new(0, 5) }),
		options = createElement(React.Fragment, nil, children)
	})
end)

return function(props)
	local transparency, v5 = useTween({
		start = 1,
		target = 1,
		info = TweenInfo.new(0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	})

	local v6, v7 = useSpring({ target = 1, start = 1, damper = 0.7, speed = 20 })

	local v8, v9 = useSpring({ target = 0, start = 0, damper = 0.8, speed = 10 })

	local color, v10 = useTween({
		start = Color3.fromRGB(46, 46, 46),
		target = Color3.fromRGB(46, 46, 46),
		info = TweenInfo.new(0)
	})

	local v11 = useTransparencyModifier(transparency)

	useReactBindings(function(p)
		v5({
			target = p and 0 or 1,
			info = p and TweenInfo.new(0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out) or TweenInfo.new(
				0.3,
				Enum.EasingStyle.Exponential,
				Enum.EasingDirection.Out
			)
		})

		v7({
			target = p and 0 or 1
		})
	end, { props.towerInformationEnabled }, {})

	useEffect(function()
		v10({ target = Color3.fromRGB(23, 255, 128), info = TweenInfo.new(0) })

		local thread = task.delay(0.1, function()
			v10({
				target = Color3.fromRGB(8, 8, 8),
				info = TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
			})
		end)

		v9({ force = -2 })

		return function()
			task.cancel(thread)
		end
	end, { props.level, props.path })

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundColor3 = Color3.fromRGB(8, 8, 8),
		BackgroundTransparency = v11(0.06),
		BorderSizePixel = 0,
		ZIndex = 999,
		Visible = props.towerInformationEnabled,
		Position = React.joinBindings({ v6, v8 }):map(function(list)
			return UDim2.fromScale(0.5, 0.5) + UDim2.fromScale(0, (list[1] + list[2]) * 0.5)
		end)
	}, {
		corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 2) }),
		scale = React.createElement("UIScale", { Scale = 0.999 }),
		stroke = React.createElement("UIStroke", {
			Color = color,
			Thickness = v8:map(function(p)
				return p + 3
			end),
			Transparency = v11(0)
		}),
		iSizeConstraint = createElement("UISizeConstraint", {
			MaxSize = Vector2.new(1e999, 400),
			MinSize = Vector2.new(300, 0)
		}),
		textLabel = React.createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Text = "Tower Information",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 28,
			AnchorPoint = Vector2.new(0, 0.5),
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			LayoutOrder = -1,
			Position = UDim2.fromOffset(0, -20),
			TextTransparency = v11(0)
		}, {
			uIStroke = React.createElement("UIStroke", { Thickness = 2, Transparency = v11(0.7) }),
			uIPadding = React.createElement("UIPadding", { PaddingTop = UDim.new(0, 5) })
		}),
		closeButton = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(1, 0)
		}, {
			Exit = createElement(IconButton, {
				Color = Color3.fromRGB(255, 79, 73),
				LayoutOrder = 4,
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Clicked = props.onClose,
				Transparency = transparency
			})
		}),
		frame = React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0
		}, {
			holder = React.createElement("Frame", {
				AutomaticSize = Enum.AutomaticSize.XY,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0
			}, {
				iListLayout1 = React.createElement("UIListLayout", {
					Padding = UDim.new(0, 20),
					Wraps = true,
					SortOrder = Enum.SortOrder.LayoutOrder
				}),
				iPadding1 = React.createElement("UIPadding", {
					PaddingBottom = UDim.new(0, 10),
					PaddingLeft = UDim.new(0, 10),
					PaddingRight = UDim.new(0, 10),
					PaddingTop = UDim.new(0, 10)
				}),
				Stats = createElement(v, {
					towerStats = props.towerStats,
					plotData = props.plotData,
					TransparencyModifier = function(value)
						return v11(value or 0)
					end
				}),
				Detections = createElement(v2, {
					towerStats = props.towerStats,
					plotData = props.plotData,
					statusEffects = props.statusEffects,
					TransparencyModifier = function(value)
						return v11(value or 0)
					end
				}),
				Ability = createElement(v3, {
					towerStats = props.towerStats,
					towerAsset = props.towerAsset,
					towerSkin = props.towerSkin,
					plotData = props.plotData,
					TransparencyModifier = function(value)
						return v11(value or 0)
					end
				}),
				TowerOptions = createElement(v4, {
					towerStats = props.towerStats,
					plotData = props.plotData,
					optionsData = props.upgradeOptions,
					TransparencyModifier = function(value)
						return v11(value or 0)
					end
				})
			})
		})
	})
end