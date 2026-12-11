local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CircularProgressBar = require(ReplicatedStorage.Client.Interfaces.Universal.Components.CircularProgressBar)
local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local Icons = require(ReplicatedStorage.Client.Interfaces.Icons)
local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
require(ReplicatedStorage.Shared.Types.PVPConstantTypes)
local PVPConstants = require(ReplicatedStorage.Shared.Modules.PVPConstants)
local PVPUtilities = require(ReplicatedStorage.Shared.Modules.PVPUtilities)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local Tooltip = require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)
local getEnemyIcon = require(ReplicatedStorage.Client.Interfaces.Hooks.getEnemyIcon)
local useEnemyStats = require(ReplicatedStorage.Client.Interfaces.Hooks.useEnemyStats)
local useServerTick = require(ReplicatedStorage.Client.Interfaces.Hooks.useServerTick)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local createElement = React.createElement
local useMemo = React.useMemo
local useEffect = React.useEffect

local channel = NewNetwork.Channel("PVP")

return function(props)
	local name = props.name
	local wave = props.wave
	local idx = props.idx
	local enabled = props.enabled
	local entry = props.entry
	local difficulty = props.difficulty or "PVP"

	local v, v2 = useSpring(0, 1, 40, true)
	local v3, v4 = useSpring(0, 1, 40, true)

	local v5, v6 = useSpring(0, 1, 40, true)
	local state, setState = React.useState(false)

	local ref = React.useRef(not state)

	local zombieSpawnData = props.zombieSpawnData or {}
	local totalWaves = props.totalWaves or 0

	local v7 = useMemo(function()
		return PVPConstants.getSpawnableEnemies(difficulty)[name] or {}
	end, { name, difficulty })
	local v8 = useEnemyStats(name)
	local image = useMemo(function()
		return getEnemyIcon(name)
	end, { name })
	local v9

	if v8 then
		if v8.SpawnHealth then
			v9 = v8.SpawnHealth
		elseif v8.HealthPerDifficulty and v8.HealthPerDifficulty[difficulty] then
			v9 = v8.HealthPerDifficulty[difficulty]
		else
			v9 = v8.MaxHealth or v8.Health
		end
	else
		v9 = 0
	end

	local v10 = not v8 and 0 or v8.Speed

	local v11 = React.useMemo(function()
		return PVPUtilities.getSpawnAmount(wave, entry, totalWaves or 40)
	end, { wave, entry, totalWaves })

	local v12 = useServerTick()
	local v13 = zombieSpawnData[name] or 0
	local v14, v15 = useSpring(0, 1, 30, true)

	local mapped = v12:map(function(p)
		return (p - v13) / (v7.PurchaseDebounceTime or 0)
	end)

	local mapped2 = mapped:map(function(p)
		return Comma((math.ceil((1 - p) * (v7.PurchaseDebounceTime or 0))))
	end)

	local mapped3 = mapped:map(function(p)
		local v16

		if p >= 0 then
			v16 = p <= 1
		else
			v16 = false
		end

		v15(v16 and 1 or 0)
		return v16
	end)

	local mapped4 = mapped3:map(function(p): boolean
		return not p
	end)

	useEffect(function()
		local v16 = wave < (entry.StartWave or 1) or wave > (entry.EndWave or 1e999)
		setState(v16)
		v6(v16 and 1 or 0)
	end, { wave })

	local v16, v17 = useSpring(enabled and 1 or 0, 1, 30 - idx * 1.5, true)

	local joinBindings = React.joinBindings({ v, v3, v16, v5 })

	local v18 = useSound("HoverHotbar")
	local v19 = useSound("Click")

	React.useEffect(function()
		v17(enabled and 1 or 0)
	end, { enabled })

	local mapped5 = v16:map(function(p)
		return 1 - p
	end)

	local mapped6 = React.joinBindings({ mapped5, v5 }):map(function(list)
		return list[1] * list[2]
	end)

	local mapped7 = React.joinBindings({ v16, v5 }):map(function(list)
		return list[1] * (1 - list[2])
	end)

	local mapped8 = React.joinBindings({ v16, v5 }):map(function(list)
		return list[1] * list[2]
	end)

	local joinBindings2 = React.joinBindings({ v5, v14 })

	local mapped9 = mapped8:map(function(p)
		return 1 - p
	end)

	local mapped10 = mapped7:map(function(p)
		return 1 - p
	end)

	useEffect(function()
		local current = ref.current
		ref.current = not state

		if current == ref.current or not ref.current then
			return
		end

		local icon = getEnemyIcon(name)

		if icon and typeof(icon) == "string" then
			local v20 = string.match(icon, "(%d+)")

			icon = v20 and tonumber(v20)
		end

		Notification.Create({
			Icon = icon,
			Text = `Enemy "{name}" is now available!`
		})
	end, { enabled, state })

	return createElement("ImageButton", {
		Size = UDim2.fromOffset(76, 92),
		BackgroundTransparency = 1,
		AutoButtonColor = mapped3:map(function(p): boolean
			return not (state or p)
		end),
		Active = mapped4,
		LayoutOrder = entry.StartWave or 0,
		ImageTransparency = 1,
		[React.Event.MouseEnter] = function()
			if state or mapped3:getValue() then
				return
			end

			v18()
			v2(1)
		end,
		[React.Event.MouseLeave] = function()
			if state or mapped3:getValue() then
				return
			end

			v18()
			v2(0)
		end,
		[React.Event.MouseButton1Down] = function()
			if state or mapped3:getValue() then
				return
			end

			v4(1)
		end,
		[React.Event.MouseButton1Up] = function()
			if state or mapped3:getValue() then
				return
			end

			v4(0)
		end,
		[React.Event.Activated] = function()
			if state or mapped3:getValue() then
				return
			end

			v19()
			channel:fireServer("SpawnEnemy", name)
		end
	}, {
		scale = createElement("UIScale", {
			Scale = joinBindings:map(function(list)
				return 1 + list[1] * (1 - list[2]) * 0.1 - list[2] * 0.1
			end)
		}),
		content = createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.fromRGB(43, 43, 43),
			BackgroundTransparency = v16:map(function(p)
				return math.map(p, 0, 1, 1, 0.25)
			end)
		}, {
			corner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
			gradient = createElement("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(45, 45, 45))
			}),
			stroke = createElement("UIStroke", {
				Color = Color3.fromRGB(115, 116, 128),
				LineJoinMode = Enum.LineJoinMode.Round,
				Transparency = mapped5
			}),
			Tooltip = createElement(Tooltip, {
				Name = name,
				Subject = "Enemy Stats",
				Header = name,
				Disabled = not enabled,
				Content = {
					{ Icon = Icons.EnemyHealth, Text = Comma(v9) },
					{ Icon = Icons.EnemySpeed, Text = Comma(v10) }
				}
			}),
			cooldown = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(64, 64),
				BackgroundTransparency = 1,
				Visible = mapped3,
				ZIndex = 20
			}, {
				counter = createElement("TextLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(32, 32),
					ZIndex = 4,
					Visible = mapped3,
					Text = mapped2,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					TextSize = 24,
					Font = Enum.Font.GothamBlack
				}, {
					stroke = createElement("UIStroke", {
						Transparency = 0,
						Thickness = 2,
						LineJoinMode = Enum.LineJoinMode.Round
					})
				}),
				timer = CircularProgressBar({ Alpha = mapped })
			}),
			income = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.new(0.5, 0, 1, -20),
				Size = UDim2.new(1.2, 0, 0, 20),
				Visible = mapped4,
				ZIndex = 4
			}, {
				list = createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Top
				}),
				icon = createElement("ImageLabel", {
					Size = UDim2.fromOffset(16, 16),
					Image = "rbxassetid://16913572623",
					BackgroundTransparency = 1,
					ImageColor3 = Color3.fromRGB(255, 170, 0),
					LayoutOrder = 0,
					ImageTransparency = mapped10
				}),
				value = createElement("TextLabel", {
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundTransparency = 1,
					LayoutOrder = 2,
					Size = UDim2.fromOffset(25, 20),
					Font = Enum.Font.GothamBold,
					TextColor3 = Color3.fromRGB(255, 170, 0),
					TextSize = 14,
					TextTransparency = mapped10,
					Text = `${Comma(entry.Eco or 0)}`
				}, {
					stroke = createElement("UIStroke", {
						Transparency = mapped7:map(function(p)
							return math.map(p, 0, 1, 1, 0.5)
						end),
						Thickness = 4,
						LineJoinMode = Enum.LineJoinMode.Round
					})
				})
			}),
			icon = createElement(ImageLabel, {
				Image = image,
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, -8),
				Size = UDim2.fromOffset(72, 72),
				ZIndex = 2,
				ScaleType = Enum.ScaleType.Fit,
				ImageColor3 = joinBindings2:map(function(list)
					return Color3.new(1, 1, 1):Lerp(Color3.fromRGB(53, 53, 53), (math.max(list[1], list[2])))
				end),
				ImageTransparency = mapped5
			}),
			lock = createElement("ImageLabel", {
				Image = "rbxassetid://1197061307",
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, -8),
				Size = mapped6:map(function(p)
					return UDim2.fromOffset(38, 38):Lerp(UDim2.new(), p)
				end),
				ZIndex = 10,
				ImageTransparency = mapped9
			}),
			price = createElement("TextLabel", {
				AutomaticSize = Enum.AutomaticSize.X,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				ZIndex = 4,
				Visible = mapped4,
				Position = UDim2.fromScale(0.5, 1),
				Size = UDim2.new(1.2, 0, 0, 20),
				Font = Enum.Font.GothamBlack,
				TextColor3 = Color3.fromRGB(53, 213, 67),
				TextSize = 16,
				TextWrapped = true,
				TextTransparency = mapped10,
				Text = `${Comma(entry.Cost)}`
			}, {
				stroke = createElement("UIStroke", {
					Transparency = mapped7:map(function(p)
						return math.map(p, 0, 1, 1, 0.5)
					end),
					Thickness = 4,
					LineJoinMode = Enum.LineJoinMode.Round
				})
			}),
			wave = createElement("TextLabel", {
				AutomaticSize = Enum.AutomaticSize.X,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				ZIndex = 4,
				Position = UDim2.new(0.5, 0, 1, -16),
				Size = UDim2.new(1.2, 0, 0, 20),
				Font = Enum.Font.GothamBlack,
				TextColor3 = Color3.fromRGB(200, 200, 200),
				TextSize = 16,
				TextWrapped = true,
				TextTransparency = mapped9,
				Text = `Wave: {Comma(entry.StartWave or 1)}`
			}, {
				stroke = createElement("UIStroke", {
					Transparency = mapped8:map(function(p)
						return math.map(p, 0, 1, 1, 0.5)
					end),
					Thickness = 4,
					LineJoinMode = Enum.LineJoinMode.Round
				})
			}),
			count = createElement("TextLabel", {
				AutomaticSize = Enum.AutomaticSize.X,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Rotation = -8,
				BackgroundTransparency = 1,
				ZIndex = 4,
				Position = UDim2.fromOffset(8, 8),
				Size = UDim2.fromOffset(24, 24),
				Font = Enum.Font.GothamBlack,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 16,
				TextWrapped = true,
				TextTransparency = mapped10,
				Visible = entry.PurchaseAmount ~= nil,
				Text = not entry.PurchaseAmount and "" or `x{Comma(v11)}`
			}, {
				stroke = createElement("UIStroke", {
					Transparency = mapped7:map(function(p)
						return math.map(p, 0, 1, 1, 0.5)
					end),
					Thickness = 4,
					LineJoinMode = Enum.LineJoinMode.Round
				})
			})
		})
	})
end