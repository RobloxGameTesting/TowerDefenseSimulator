local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")

local Comma = require(ReplicatedStorage.Client.Modules.Comma)
require(ReplicatedStorage.Shared.Modules.Enum)

require(ReplicatedStorage.Client.Interfaces.Universal.Components.Hotbar.HotbarStars)
local Icons = require(ReplicatedStorage.Client.Interfaces.Icons)
local Icons2 = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)

local React = require(ReplicatedStorage.Shared.UI.React)
local Tooltip = require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)
local TutorialStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.TutorialStore)
require(ReplicatedStorage.Client.Interfaces.Game.Components.UltimateEffect)

require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Battlepass.BattlepassStars)

local CustomSkinRarityComponent = require(ReplicatedStorage.Client.Interfaces.Universal.Components.CustomSkinRarityComponent)
local RarityColors = require(ReplicatedStorage.Shared.Modules.RarityColors)
local useKeyBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useKeyBinding)
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local createElement = React.createElement
local useBinding = React.useBinding
local joinBindings = React.joinBindings
local useState = React.useState
local Event = React.Event
local memo = React.memo
local useRef = React.useRef

local color = Color3.new(1, 1, 1)
local color2 = Color3.fromRGB(85, 255, 127)

local function HotbarButton(props)
	local ref = useRef(nil)
	local layoutOrder = props.LayoutOrder or 1

	local _, _ = useBinding(0)

	local v = props.Color or color2

	v = props.Rarity ~= nil and RarityColors[tostring(props.Rarity)] or v

	local v2, v3 = useSpring(0, 1, 40, true)
	local v4 = useSound("Click")
	local v5 = props.Enabled and not props.Disabled

	local maxCooldown = props.MaxCooldown or 1
	local cooldown = props.Cooldown or useBinding(0)
	local queued = props.Queued or useBinding(false)

	local name = useState(function()
		return HttpService:GenerateGUID(false)
	end, {})

	local children = {}
	local visible

	if props.LevelLock then
		visible = props.Level < props.LevelLock
	else
		visible = false
	end

	local v6 = React.useCallback(function()
		if not v5 then
			return
		end

		if props.OnPressChanged then
			props.OnPressChanged(false)
		end

		v4()

		props.OnActivate()
	end, { v5, props.OnActivate })

	local v7, text = useKeyBinding(props.Binding or "", v6, nil, true, not v5)
	local state, setState = useState(false)

	local v8, v9 = useSpring(0, 1, 40, true)
	local v10, v11 = useSpring(0, 1, 40, true)

	local scale, v12 = useSpring(props.Enabled and 1 or 0, 1, 40 - 5 * layoutOrder, true)

	local selected = props.Selected
	local v13

	if visible then
		v13 = Color3.fromRGB(37, 48, 68)
	elseif props.Icon == "" then
		v13 = Color3.fromRGB(49, 49, 49)
	else
		v13 = v10:map(function(p)
			return v:Lerp(color, p)
		end)
	end

	local joinBindings2 = React.joinBindings({ v2, v8 })

	useReactBindings(function(p)
		if props.picked ~= nil then
			v11((p or props.picked) and 1 or 0)
		end
	end, { selected }, { selected, props.picked })

	React.useEffect(function()
		v11(0)
	end, {})

	React.useEffect(function()
		v12(props.Enabled and 1 or 0)
	end, { props.Enabled })

	useReactBindings(function(p)
		v9((p or state) and 1 or 0)
	end, { v7 }, { state })

	React.useEffect(function()
		if not (ref and ref.current) or props.dontSpotlight then
			return
		end

		TutorialStore.addValidInstanceOrRef(`slot_{layoutOrder}`, ref)
	end, { ref, layoutOrder })

	if props.Stats and next(props.Stats) then
		for k, stat in props.Stats do
			if stat ~= 0 then
				children[k] = createElement(
					"Frame",
					{
						AnchorPoint = Vector2.new(0.5, 0),
						Size = UDim2.new(1, 0, 0, 15),
						BackgroundTransparency = 1
					},
					{
						Icon = createElement("ImageLabel", {
							AnchorPoint = Vector2.new(0, 0.5),
							Size = UDim2.fromOffset(15, 15),
							Position = UDim2.new(0, 0, 0.5, 0),
							BackgroundTransparency = 1,
							ImageTransparency = 0.3,
							ScaleType = Enum.ScaleType.Fit,
							Image = Icons[k]
						}),
						Value = createElement("TextLabel", {
							AnchorPoint = Vector2.new(0, 0.5),
							Position = UDim2.fromScale(0, 0.5),
							Size = UDim2.new(1, 0, 1, 0),
							TextXAlignment = Enum.TextXAlignment.Right,
							Font = Enum.Font.SourceSansBold,
							TextColor3 = Color3.fromRGB(156, 156, 156),
							BackgroundTransparency = 1,
							TextScaled = true,
							Text = string.format("%.2g", stat)
						})
					}
				)
			end
		end
	end

	local v14 = {
		BackgroundTransparency = 1,
		Size = props.Size or UDim2.fromOffset(64, 64),
		SizeConstraint = props.SizeConstraint,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = layoutOrder,
		ZIndex = layoutOrder,
		ref = ref
	}

	local v15 = {
		Scale = createElement("UIScale", {
			Scale = joinBindings2:map(function(list)
				return 1 + list[1] * (1 - list[2]) * 0.1 - list[2] * 0.1
			end)
		}),
		content = 0
	}

	local v16 = {
		BackgroundTransparency = 0.2,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = joinBindings({
			v10,
			scale:map(function(p)
				return UDim2.fromScale(0.5, 2):Lerp(UDim2.fromScale(0.5, 0.5), p)
			end)
		}):map(function(list)
			local item = list[1]
			local item2 = list[2]

			return UDim2.new(item2.X.Scale, item2.X.Offset, item2.Y.Scale, item2.Y.Offset - item * 8)
		end),
		BackgroundColor3 = v2:map(function(p)
			return Color3.fromRGB(45, 45, 45):Lerp(Color3.fromRGB(73, 73, 73), p)
		end),
		Visible = scale:map(function(p): boolean
			return p > 0.01
		end),
		Size = UDim2.fromScale(1, 1)
	}
	local children2 = {
		customEffects = createElement(CustomSkinRarityComponent, { Rarity = props.Rarity }),
		goldenIcon = props.isGolden and createElement("ImageLabel", {
			Image = Icons2.GoldenPerks,
			Size = UDim2.fromScale(0.4, 0.4),
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(1, 0)
		}, {
			AspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 1 })
		}),
		Scale = createElement("UIScale", { Scale = scale }),
		Gradient = createElement("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(45, 45, 45))
		}),
		Corner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
		Aspect = createElement("UIAspectRatioConstraint"),
		Stroke = 0,
		Icon = 0,
		Tooltip = 0,
		Button = 0,
		Hotkey = 0,
		Cost = 0,
		Stock = 0,
		Lock = 0,
		Level = 0,
		Cooldown = 0,
		Timeleft = 0
	}

	local v17 = {
		Thickness = 0.04,
		Transparency = 0,
		Color = v13,
		StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
	}

	local v18 = {
		Rotation = visible and 45 or v10:map(function(p: number)
			return p * 45 + 45
		end),
		Transparency = 0
	}
	local transparency

	if visible then
		transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.2, 0.75),
			NumberSequenceKeypoint.new(0.5, 1),
			NumberSequenceKeypoint.new(0.8, 0.75),
			NumberSequenceKeypoint.new(1, 0)
		})
	else
		transparency = v10:map(function(p)
			return NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.5, 1 - p),
				NumberSequenceKeypoint.new(1, 0)
			})
		end)
	end

	v18.Transparency = transparency
	children2.Stroke = createElement("UIStroke", v17, {
		Gradient = createElement("UIGradient", v18)
	})

	local v19 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromScale(1.1, 1.1),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		BackgroundTransparency = 1
	}

	local v20 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = props.IconSize or UDim2.new(1.1, 0, 1.1, 0),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Fit,
		ImageColor3 = 0,
		Image = 0,
		ImageTransparency = 0,
		ZIndex = 2
	}
	local color3

	if props.Disabled then
		color3 = Color3.fromRGB(100, 100, 100)
	elseif visible then
		color3 = Color3.fromRGB(34, 34, 34)
	elseif props.Stock then
		color3 = props.Stock > 0 and Color3.fromRGB(255, 255, 255) or Color3.new()
	else
		color3 = Color3.fromRGB(255, 255, 255)
	end

	v20.ImageColor3 = color3

	v20.Image = props.Icon
	v20.ImageTransparency = props.Disabled and 0.55 or visible and 0.5 or 0
	children2.Icon = createElement("Frame", v19, {
		ImageIcon = createElement("ImageLabel", v20),
		Shadow = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = props.IconSize or UDim2.new(1.1, 0, 1.1, 0),
			Position = joinBindings2:map(function(list)
				local v21 = list[1] - list[2] * 2
				return UDim2.new(0.5, v21 * 2 + 4, 0.5, v21 * 2 + 4)
			end),
			BackgroundTransparency = 1,
			ImageTransparency = 0.25,
			ImageColor3 = Color3.new(0, 0, 0),
			ScaleType = Enum.ScaleType.Fit,
			Image = props.Icon,
			Visible = not (visible or props.Disabled),
			ZIndex = 1
		})
	})
	local tooltip

	if props.Name == nil then
		tooltip = false
	else
		tooltip = props.Stats or props.TooltipContent

		if tooltip then
			local v21 = {
				Name = name,
				Header = props.Name,
				Subject = props.Description,
				Disabled = not v5,
				Content = 0
			}
			local content

			if props.Stats then
				content = {}

				for k, stat in props.Stats do
					if stat ~= 0 then
						table.insert(content, {
							Bullet = false,
							Icon = Icons[k],
							Text = tostring(stat)
						})
					end
				end

				if not next(content) then
					content = nil
				end
			elseif props.TooltipContent then
				content = {}

				for _, text2 in pairs(props.TooltipContent) do
					table.insert(content, { Text = text2 })
				end

				if not next(content) then
					content = nil
				end
			else
				content = {}
			end

			v21.Content = content
			tooltip = createElement(Tooltip, v21)
		end
	end

	children2.Tooltip = tooltip

	children2.Button = createElement("TextButton", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 1000,
		Active = v5,
		Selectable = v5,
		AutoButtonColor = v5 and not props.dontAnimate,
		[Event.MouseEnter] = function()
			if props.dontAnimate then
				return
			end

			v3(1)
		end,
		[Event.MouseLeave] = function()
			if props.OnPressChanged then
				props.OnPressChanged(false)
			end

			if props.dontAnimate then
				return
			end

			v3(0)
		end,
		[Event.MouseButton1Down] = function()
			if props.OnPressChanged then
				props.OnPressChanged(true)
			end

			if props.dontAnimate then
				return
			end

			setState(true)
		end,
		[Event.MouseButton1Up] = function()
			if props.OnPressChanged then
				props.OnPressChanged(false)
			end

			if props.dontAnimate then
				return
			end

			setState(false)
		end,
		[Event.MouseButton1Click] = v6
	})

	children2.Hotkey = createElement("TextLabel", {
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(18, 18),
		Font = Enum.Font.GothamBlack,
		BackgroundColor3 = v13,
		TextColor3 = v10:map(function(p)
			return Color3.new(1, 1, 1):Lerp(Color3.new(0, 0, 0), p)
		end),
		BackgroundTransparency = 0,
		TextSize = 16,
		ZIndex = 2,
		Visible = props.Binding ~= nil,
		Text = text
	}, {
		Stroke = createElement("UIStroke", {
			Thickness = 2,
			LineJoinMode = Enum.LineJoinMode.Round,
			Transparency = 0,
			Color = v10:map(function(p)
				return Color3.new(1, 1, 1):Lerp(Color3.new(0, 0, 0), 1 - p)
			end)
		}),
		Corner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) })
	})
	local cost

	if props.Price ~= nil then
		local v21 = {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(0.5, 1),
			Size = UDim2.fromScale(1, 0.3),
			Font = Enum.Font.GothamBlack,
			TextColor3 = Color3.fromRGB(53, 213, 67),
			BackgroundTransparency = 1,
			TextScaled = true,
			ZIndex = 4,
			Text = 0
		}
		local text2

		if typeof(props.Price) == "number" then
			text2 = `${Comma(props.Price)}`
		else
			text2 = typeof(props.Price) ~= "table" and "" or props.Price:map(function(p)
				return `${Comma(p)}`
			end)
		end

		v21.Text = text2
		cost = createElement("TextLabel", v21, {
			TextSize = createElement("UITextSizeConstraint", { MaxTextSize = 30, MinTextSize = 1 }),
			Stroke = createElement("UIStroke", {
				Thickness = 4,
				LineJoinMode = Enum.LineJoinMode.Round,
				Transparency = 0.5,
				Color = Color3.new(0, 0, 0)
			})
		})
	end

	children2.Cost = cost
	local stock

	if props.Stock ~= nil then
		local v21 = {
			AnchorPoint = props.Price and Vector2.new(1, 0) or Vector2.new(0.5, 1),
			Position = props.Price and UDim2.fromScale(1, 0) or UDim2.fromScale(0.5, 1),
			TextXAlignment = props.Price and Enum.TextXAlignment.Right or Enum.TextXAlignment.Center,
			Size = UDim2.fromScale(1, 0.3),
			Font = Enum.Font.GothamBlack,
			TextColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			TextScaled = true,
			ZIndex = 4,
			Text = 0
		}
		local text2

		if typeof(props.Stock) == "number" then
			if props.Amount then
				text2 = `{Comma(props.Stock)}/{Comma(props.Amount)}`
			else
				text2 = Comma(props.Stock)
			end
		else
			text2 = ""
		end

		v21.Text = text2
		stock = createElement("TextLabel", v21, {
			TextSize = createElement("UITextSizeConstraint", { MaxTextSize = 30, MinTextSize = 1 }),
			Stroke = createElement("UIStroke", {
				Thickness = 4,
				LineJoinMode = Enum.LineJoinMode.Round,
				Transparency = 0.5,
				Color = Color3.new(0, 0, 0)
			})
		})
	end

	children2.Stock = stock

	children2.Lock = createElement("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.new(0.55, 0, 0.55, 0),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		BackgroundTransparency = 1,
		ImageTransparency = 0,
		ScaleType = Enum.ScaleType.Fit,
		Image = "rbxassetid://1197061307",
		Visible = visible,
		ZIndex = 3
	})

	children2.Level = createElement("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.98),
		Size = UDim2.fromScale(0.75, 0.25),
		Font = Enum.Font.GothamBold,
		TextColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		TextScaled = true,
		ZIndex = 4,
		Visible = visible,
		Text = `Lv. {props.LevelLock or ""}`
	}, {
		TextSize = createElement("UITextSizeConstraint", { MaxTextSize = 30, MinTextSize = 1 }),
		Stroke = createElement("UIStroke", {
			Thickness = 2,
			LineJoinMode = Enum.LineJoinMode.Miter,
			Transparency = 0.5,
			Color = Color3.new(0, 0, 0)
		})
	})

	children2.Cooldown = createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.2,
		Size = UDim2.fromScale(1, 1),
		Visible = React.joinBindings({ cooldown, queued }):map(function(list)
			return list[1] > 0.01 or list[2]
		end),
		ZIndex = 5
	}, {
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
		uIGradient = createElement("UIGradient", {
			Offset = cooldown:map(function(p)
				if p > 0.01 then
					return (Vector2.new(0, 1 - math.clamp(p / maxCooldown, 0, 1) - 0.5))
				end

				return (Vector2.new(0, -0.5))
			end),
			Rotation = -90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(0.505, 1),
				NumberSequenceKeypoint.new(1, 1)
			})
		})
	})

	children2.Timeleft = createElement("TextLabel", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal),
		Text = cooldown:map(function(p)
			return `{math.ceil(p)}`
		end),
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextScaled = true,
		TextSize = 10,
		TextWrapped = true,
		Visible = cooldown:map(function(p): boolean
			return p > 0.01
		end),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.4, 0.4),
		ZIndex = 6
	}, {
		uIStroke = createElement("UIStroke", { Thickness = 3, Transparency = 0.5 })
	})
	v15.content = createElement("Frame", v16, children2)
	return createElement("Frame", v14, v15)
end

return memo(HotbarButton)