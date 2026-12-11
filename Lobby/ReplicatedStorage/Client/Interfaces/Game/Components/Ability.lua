local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local AbilitiesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AbilitiesStore)

local AbilityIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AbilityIndicatorStore)
local Container = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewUpgrade.Alignments.BaseComponents.Container)

local LockedAbilitiesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.LockedAbilitiesStore)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
local Tooltip = require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)

local React = require(ReplicatedStorage.Shared.UI.React)
local useState = React.useState
local useEffect = React.useEffect
local useMemo = React.useMemo
local useRef = React.useRef
local useBinding = React.useBinding
local createElement = React.createElement
local Event = React.Event

require(ReplicatedStorage.Shared.Modules.GameState)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)
local Comma = require(ReplicatedStorage.Shared.UI.Comma)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)
local useOneShot = require(ReplicatedStorage.Client.Interfaces.Hooks.useOneShot)
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local fn = not RunService:IsRunning() and function(_) end
	or require(ReplicatedStorage.Client.Interfaces.Hooks.useAbilityKeybind)

local Binding = require(script.Parent.Binding)

local function useAbility(p, model, callback, callback2, onReady)
	local state, setState = useState(0)
	local v = useCharmSelector(AbilitiesStore.getState, function(p2)
		local v = p and model and p2[model]

		if v then
			return v[p]
		end
	end, { p, model })

	useEffect(function()
		local maxDeltaTime = v and v.maxDeltaTime or 0

		if maxDeltaTime ~= state then
			setState(maxDeltaTime)
		end
	end, { v, state })

	useEffect(function()
		local deltaTime = v and v.deltaTime or 0
		local maxDeltaTime = v and v.maxDeltaTime or 0

		if not (v and maxDeltaTime > 0) then
			callback(0)
			return
		end

		local steppedConnection = nil
		steppedConnection = RunService.Stepped:Connect(function()
			local v2 = math.max(0, deltaTime - ServerTicks.getTime())
			local v3 = math.clamp(v2 / maxDeltaTime, 0, 1)

			callback2((math.ceil(v2)))
			callback(1 - v3)

			if v2 <= 0 then
				steppedConnection:Disconnect()

				if onReady then
					onReady()
				end
			end
		end)

		callback2((math.ceil((math.max(0, deltaTime - ServerTicks.getTime())))))

		return function()
			if steppedConnection.Connected then
				steppedConnection:Disconnect()
			end
		end
	end, { v, model, state })
end

return function(props)
	local model = props.Model
	local icon = props.Icon or 0
	local scale = props.Scale or 1
	local disabled = props.Disabled == true
	local useBorder = props.UseBorder == true
	local v = props.Name and props.Name:gsub("[^%w]", "") or ""
	local visible = props.Visible == nil or props.Visible
	local name = useMemo(function()
		return `AbilityTooltip_{HttpService:GenerateGUID(false)}`
	end, {})
	local displayName = props.DisplayName or props.Name
	local towerDisplayName = props.TowerDisplayName or props.TowerName or model and model.Name
	local content = props.Description and props.Description ~= "" and {
		{ Text = props.Description }
	} or nil

	local onReady = props.OnReady
	local onHover = props.OnHover or function() end

	local state, setState = useState(false)
	local state2, setState2 = useState(false)
	local state3, setState3 = useState(false)

	local v2, v3 = useBinding(0)
	local v4, v5 = useBinding(0)
	local binding = fn(props.Name)
	local v6

	if typeof(props.Ammo) == "table" then
		v6 = props.Ammo.map ~= nil
	else
		v6 = false
	end

	local v7

	if typeof(props.MaxAmmo) == "table" then
		v7 = props.MaxAmmo.map ~= nil
	else
		v7 = false
	end

	local inflation = useGameStateValue("GlobalModifiersEnabled", {}).Inflation == true

	local v8 = useCharmSelector(LockedAbilitiesStore.getState, function(p)
		return props.Name and p[props.Name] == true
	end, { props.Name })
	local v9, v10 = useBinding(false)

	local v11 = useSound("New Hover")
	local v12 = useSound("New Click")

	local v13, v14 = ReactFlow.useSpring({ target = 1, start = -90, speed = 16.5, damper = 0.4 })

	local backgroundTransparency, v15 = ReactFlow.useSpring({
		target = 1,
		start = 1,
		speed = 10,
		damper = 0.6
	})

	useReactBindings(function(p)
		v15({
			start = 1,
			target = p and 0.3 or 1
		})

		v14({ start = -90, target = 0 })
	end, { v9 }, {})

	useEffect(function()
		local _name = props.Name

		if props.ForcedLocked and not v9:getValue() then
			v10(true)
		elseif v8 and not v9:getValue() then
			v10(true)
		else
			v10(false)
		end
	end, { v8, props.ForcedLocked, props.Name })

	useEffect(function()
		return function()
			if AbilityIndicatorStore.getState().source == name then
				AbilityIndicatorStore.update({})
			end
		end
	end, { name })

	useAbility(v, model, v5, v3, onReady)
	useReactBindings(function(p, p2)
		local v16

		if v6 then
			v16 = p
		else
			v16 = props.Ammo
			p2 = p
		end

		local state4 = AbilityIndicatorStore.getState()
		local v17 = typeof(v16) ~= "number" or v16 > 0
		local source = name
		local v18

		if model == nil then
			v18 = false
		else
			v18 = visible and (state3 or state or state2) and not disabled and not p2 and v17
		end

		local icon2 = "rbxassetid://" .. icon

		if v18 then
			if state4.target ~= model or state4.icon ~= icon2 or state4.source ~= source then
				AbilityIndicatorStore.update({ target = model, icon = icon2, source = source })
			end
		elseif state4.source == source then
			AbilityIndicatorStore.update({})
		end
	end, v6 and { props.Ammo, v9 } or { v9 }, {
		state3,
		state,
		state2,
		visible,
		disabled,
		model,
		props.Ammo,
		icon,
		name
	})

	local v16, v17, _, v18 = useSpring(1, 0.6, 40, true)

	local v19, v20 = useOneShot(0, 1, TweenInfo.new(0.4, Enum.EasingStyle.Sine), nil, true)
	local v21 = useRef(props.ActivationSignal)

	useEffect(function()
		if not (props.ActivationSignal ~= nil and v21.current ~= props.ActivationSignal) then
			return
		end

		v21.current = props.ActivationSignal
		v20()
		v18(4)
	end, { props.ActivationSignal })

	local callback = props.Callback
	local imageColor = Color3.new(1, 1, 1)

	if props.Ammo ~= nil then
		if typeof(props.Ammo) == "table" and props.Ammo.map then
			imageColor = props.Ammo:map(function(p)
				if p <= 0 then
					return (Color3.fromRGB(35, 35, 35))
				end

				return (Color3.new(1, 1, 1))
			end)
		elseif typeof(props.Ammo) == "number" and props.Ammo <= 0 then
			imageColor = Color3.fromRGB(35, 35, 35)
		end
	end

	local visible2 = true

	local function fn2(p): boolean -- 2 equivalent calls inferred from this helper
		return p ~= 0 and (not props.HideSingleAmmoCount or p ~= 1)
	end

	if v6 then
		visible2 = props.Ammo:map(function(p)
			return fn2(p) -- inferred equivalent call
		end)
	elseif typeof(props.Ammo) == "number" then
		visible2 = fn2(props.Ammo) -- inferred equivalent call
	end

	local visible3

	local function fn3(ammo, maxAmmo): boolean -- 1 equivalent call inferred from this helper
		if props.HideTimeLeftAboveAmmo ~= nil and (ammo or 0) > props.HideTimeLeftAboveAmmo then
			return false
		end

		if not props.ShowTimeLeftAtZero then
			return ammo ~= maxAmmo
		end

		return props.TimeLeft ~= nil and (ammo or 0) <= 0
	end

	if props.Ammo == nil then
		visible3 = false
	elseif v6 and v7 then
		visible3 = React.joinBindings({ props.Ammo, props.MaxAmmo }):map(function(list): boolean
			local item = list[1]
			local item2 = list[2]

			if props.HideTimeLeftAboveAmmo ~= nil and (item or 0) > props.HideTimeLeftAboveAmmo then
				return false
			end

			local v22

			if not props.ShowTimeLeftAtZero then
				return item ~= item2
			end

			if props.TimeLeft ~= nil then
				return (item or 0) <= 0
			end

			v22 = false
			return false
		end)
	elseif v6 then
		visible3 = props.Ammo:map(function(value): boolean
			local maxAmmo = props.MaxAmmo

			if props.HideTimeLeftAboveAmmo ~= nil and (value or 0) > props.HideTimeLeftAboveAmmo then
				return false
			end

			local v22

			if not props.ShowTimeLeftAtZero then
				return value ~= maxAmmo
			end

			if props.TimeLeft ~= nil then
				return (value or 0) <= 0
			end

			v22 = false
			return false
		end)
	elseif v7 then
		visible3 = props.MaxAmmo:map(function(p): boolean
			local ammo = props.Ammo

			if props.HideTimeLeftAboveAmmo ~= nil and (ammo or 0) > props.HideTimeLeftAboveAmmo then
				return false
			end

			local v22

			if not props.ShowTimeLeftAtZero then
				return ammo ~= p
			end

			if props.TimeLeft ~= nil then
				return (ammo or 0) <= 0
			end

			v22 = false
			return false
		end)
	else
		visible3 = fn3(props.Ammo, props.MaxAmmo) -- inferred equivalent call
	end

	local v22

	if props.Price == nil or not (props.Price > 0) then
		v22 = false
	else
		v22 = not props.Disabled
	end

	local text

	if v22 then
		local v23

		if inflation then
			v23 = math.round(props.Price * 1.5)
		else
			v23 = props.Price
		end

		text = `${Comma(v23)}` or ""
	else
		text = ""
	end

	local mapped = v4:map(function(p)
		if p > 0 and p < 1 then
			return (Color3.fromRGB(255, 0, 0))
		end

		return (Color3.fromRGB(71, 255, 114))
	end)
	local visible4

	if v6 then
		visible4 = props.Ammo:map(function(p)
			return v22 and p > 0
		end)
	elseif typeof(props.Ammo) == "number" then
		visible4 = v22 and props.Ammo > 0
	else
		visible4 = v22
	end

	local function fn4()
		if disabled then
			return
		end

		local value = v4:getValue()

		if value > 0 and value < 1 then
			local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)

			Notification.Create({
				Text = string.format("%q ability is on cooldown", props.Name or ""),
				Color = Color3.fromRGB(255, 0, 0)
			})
		else
			if not visible then
				return
			end

			v12()

			if callback then
				callback()
			end
		end
	end

	local function onBindingPressed(flag: boolean)
		setState2(flag)
		v17(flag and 0.9 or state3 and 1.1 or 1)
	end

	local binding2

	if binding then
		binding2 = createElement(Binding, {
			Visible = not disabled and visible,
			Disabled = disabled,
			Locked = v9,
			Binding = binding,
			Callback = fn4,
			Pressed = onBindingPressed,
			Dark = props.HotkeyDark ~= false,
			FitText = true,
			ZIndex = 3,
			Position = UDim2.fromScale(0.5, 1.25),
			Size = UDim2.fromScale(0.3, 0.3),
			AnchorPoint = Vector2.new(0.5, 0.5)
		})
	end

	local v23 = useTransparencyModifier(props.TransparencyModifier)

	local v24 = {
		Size = props.Size or UDim2.fromOffset(80, 80),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder,
		ZIndex = state3 and 1000 or props.ZIndex,
		BackgroundTransparency = 1,
		Visible = visible,
		ref = props.Ref
	}
	local v25 = {
		particle = createElement("ImageLabel", {
			Image = "rbxassetid://1057939773",
			ImageColor3 = Color3.new(1, 1, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			ImageTransparency = v23(v19),
			Size = v19:map(function(p)
				return UDim2.fromScale(p * 4, p * 4)
			end)
		}),
		content = 0
	}

	local v26 = {
		FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
		Text = "",
		TextColor3 = Color3.fromRGB(),
		TextSize = 14,
		BackgroundColor3 = Color3.fromRGB(),
		BackgroundTransparency = v23(props.Transparency or 0.3),
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Active = not disabled
	}
	local scale2

	if typeof(scale) == "table" then
		scale2 = React.joinBindings({ v16, scale }):map(function(list)
			return disabled and list[2] or list[1] * list[2]
		end)
	else
		scale2 = v16:map(function(p)
			return disabled and scale or p * scale
		end)
	end

	local children = {
		scale = createElement("UIScale", { Scale = scale2 }),
		uIStroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Thickness = 2,
			Color = Color3.fromRGB(255, 255, 255),
			Transparency = v23(0.7)
		}),
		uICorner = createElement("UICorner"),
		timerOutlineGradientFrame = useBorder and createElement(Container, {
			Size = UDim2.new(1, -2, 1, -2),
			CornerRadius = 8,
			StrokeColor = Color3.fromRGB(85, 255, 127),
			StrokeThickness = 4,
			StrokeTransparency = 0,
			StrokeGradientOffset = v4:map(function(p)
				return Vector2.new(0, p - 0.5)
			end),
			StrokeGradientRotation = -90,
			StrokeGradientColor = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(0.505, Color3.fromRGB(0, 0, 0)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
			}),
			StrokeGradientTransparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(0.505, 0.4),
				NumberSequenceKeypoint.new(1, 0.4)
			}),
			Transparency = props.Transparency,
			Visible = v4:map(function(p): boolean
				return p > 0 and p < 1
			end)
		}),
		progressGradientFrame = props.Ammo and createElement(Container, {
			Size = UDim2.new(1, -2, 1, -2),
			CornerRadius = 8,
			StrokeColor = props.bounceSpring:map(function(p)
				return Color3.fromRGB(85, 255, 127):Lerp(Color3.fromRGB(255, 255, 255), p * 10)
			end),
			StrokeThickness = 4,
			StrokeTransparency = 0,
			StrokeGradientOffset = props.percentageProgress:map(function(p)
				return Vector2.new(0, p - 0.5)
			end),
			StrokeGradientRotation = -90,
			StrokeGradientColor = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(0.505, Color3.fromRGB(0, 0, 0)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
			}),
			StrokeGradientTransparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(0.505, 0.4),
				NumberSequenceKeypoint.new(1, 0.4)
			}),
			Transparency = props.Transparency,
			Visible = props.Ammo ~= props.MaxAmmo
		}),
		Locked = createElement("Frame", {
			ZIndex = 999,
			BackgroundTransparency = backgroundTransparency,
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			Visible = v9
		}, {
			Image = createElement("ImageLabel", {
				Image = "rbxassetid://91688211474848",
				ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 999,
				BackgroundTransparency = 1,
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Rotation = v13:map(function(p)
					return p
				end)
			}, {
				uIScale = createElement("UIScale", {
					Scale = v13:map(function(p)
						return 1 + p / 90
					end)
				})
			}),
			uICorner = createElement("UICorner")
		}),
		AmmoLabel = props.Ammo and createElement(TextLabel, {
			Text = props.Ammo,
			TextColor3 = Color3.fromRGB(225, 225, 225),
			FontWeight = "Black",
			StrokeThickness = 2,
			StrokeTransparency = 0.2,
			Transparency = props.Transparency,
			Size = UDim2.fromScale(0.35, 0.35),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.85, 0.15),
			Visible = visible2,
			BackgroundColor3 = props.bounceSpring:map(function(p)
				return Color3.fromRGB(0, 0, 0):Lerp(Color3.fromRGB(255, 255, 255), p * 4)
			end),
			ZIndex = 6,
			Rotation = props.bounceSpring:map(function(p)
				return p * 45
			end)
		}, {
			uIScale = createElement("UIScale", {
				Scale = props.bounceSpring:map(function(p)
					return 1 + p * 2
				end)
			}),
			uIPadding = createElement("UIPadding", {
				PaddingBottom = UDim.new(0.1, 0),
				PaddingTop = UDim.new(0.1, 0),
				PaddingLeft = UDim.new(0.1, 0),
				PaddingRight = UDim.new(0.1, 0)
			}),
			uICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
		}),
		timeLeftAbility = props.Ammo and createElement(TextLabel, {
			Size = UDim2.fromScale(0.7, 0.45),
			Position = UDim2.fromScale(0.5, 0.5),
			ZIndex = 7,
			Text = props.TimeLeft,
			FontWeight = "Black",
			StrokeThickness = 3,
			StrokeTransparency = 0.2,
			Transparency = props.Transparency,
			Visible = visible3
		}, {
			uIScale = createElement("UIScale", {
				Scale = React.joinBindings({ props.bounceSpring, props.durationBounceSpring }):map(function(list)
					return 1 + list[1] * 4 + list[2]
				end)
			})
		}),
		imageButton = createElement("ImageButton", {
			Image = "rbxassetid://" .. icon,
			ImageColor3 = imageColor,
			ImageTransparency = v23(),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(13, 2, 2),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.95, 0.95),
			[Event.MouseButton1Down] = function()
				v17(0.9)
				setState(true)
			end,
			[Event.MouseButton1Up] = function()
				v17(state3 and 1.1 or 1)
				setState(false)
				fn4()
			end,
			[Event.MouseEnter] = function()
				v11()
				v17(1.1)
				setState3(true)
				onHover(true)
			end,
			[Event.MouseLeave] = function()
				v17(1)
				setState3(false)
				onHover(false)
			end
		}, {
			uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.12, 0) })
		}),
		cooldown = 0,
		timeLeft = 0,
		priceLabel = 0,
		binding = 0,
		tooltip = 0
	}
	local cooldown

	if not useBorder then
		cooldown = createElement("Frame", {
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = v23(0.3),
			Size = UDim2.fromScale(1, 1),
			Visible = v4:map(function(p): boolean
				return p > 0 and p < 1
			end),
			ZIndex = 2
		}, {
			uiCorner = createElement("UICorner"),
			uiGradient = createElement("UIGradient", {
				Offset = v4:map(function(p)
					return Vector2.new(0, (math.clamp(p - 0.5, -0.5, 0.5)))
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
	end

	children.cooldown = cooldown

	children.timeLeft = not useBorder and createElement("TextLabel", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal),
		Text = v2:map(function(p)
			return (math.ceil(p))
		end),
		TextTransparency = v23(),
		Visible = v4:map(function(p): boolean
			return p > 0 and p < 1
		end),
		ZIndex = 3,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextScaled = true,
		TextSize = 10,
		TextWrapped = true,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.8, 0.5)
	}, {
		uiStroke2 = createElement("UIStroke", { Thickness = 3, Transparency = v23(0.5) })
	})

	children.priceLabel = createElement("TextLabel", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal),
		TextColor3 = mapped,
		TextScaled = true,
		TextTransparency = v23(),
		TextSize = 14,
		TextWrapped = true,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Text = text,
		Position = UDim2.fromScale(0.5, 0.95),
		Size = UDim2.fromScale(0.85, 0.225),
		AnchorPoint = Vector2.new(0.5, 1),
		Visible = visible4,
		ZIndex = 4
	}, {
		uIStroke = createElement("UIStroke", { Thickness = 2.5, Transparency = v23(0.36) })
	})

	children.binding = binding2

	children.tooltip = displayName and towerDisplayName and createElement(Tooltip, {
		Name = name,
		Header = displayName,
		Subject = towerDisplayName,
		Content = content,
		Bullets = false
	})
	v25.content = createElement("TextButton", v26, children)
	return createElement("Frame", v24, v25)
end