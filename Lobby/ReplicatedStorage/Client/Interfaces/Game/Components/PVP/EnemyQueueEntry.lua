local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local React = require(ReplicatedStorage.Shared.UI.React)

require(ReplicatedStorage.Shared.Modules.PVPConstants)
local getEnemyIcon = require(ReplicatedStorage.Client.Interfaces.Hooks.getEnemyIcon)
local useReactBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBinding)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local createElement = React.createElement
local joinBindings = React.joinBindings
local useEffect = React.useEffect

local color = Color3.fromRGB(211, 77, 77)
local color2 = Color3.fromRGB(155, 157, 170)

local function now() -- 2 equivalent calls inferred from this helper
	if RunService:IsRunning() then
		return workspace:GetServerTimeNow()
	end

	return os.clock()
end

return function(props)
	local v, v2 = useSpring(props.new and 0 or 1, 1, 40, true)
	local v3, v4 = useSpring(props.main and 1 or 0, 1, 40, true)

	local v5, v6 = useReactBinding(props.count)
	local v7, _, v8 = useSpring(0, 1, 80, true)
	local v9, _, _, v10 = useSpring(1, 0.6, 20, true)

	local enemyIcon = getEnemyIcon(props.id, false)

	local timer = props.timer
	local maxTimer = props.maxTimer

	local deleting = props.deleting
	local v11, v12 = React.useBinding(0)

	useEffect(function()
		v4(props.main and 1 or 0)
	end, { props.main })

	useEffect(function()
		if props.count ~= v5:getValue() then
			v8(1)
			v10(10)
		end

		v6(props.count)
	end, { props.count })

	useEffect(function()
		if props.deleting then
			v2(0)
		else
			v2(1)
		end
	end, { props.deleting })

	useEffect(function()
		if not timer or deleting or not maxTimer then
			v12(0)
			return
		end

		if timer - now() <= 0 then -- inferred equivalent call
			v12(0)
			return
		end

		v12(0)

		local heartbeatConnection = nil
		heartbeatConnection = RunService.Heartbeat:Connect(function(_)
			local v13 = math.max(0, timer - now()) -- inferred equivalent call
			v12(v13)

			if v13 <= 0 then
				heartbeatConnection:Disconnect()
			end
		end)

		return function()
			if heartbeatConnection.Connected then
				heartbeatConnection:Disconnect()
			end
		end
	end, { maxTimer, timer, deleting })

	return createElement("Frame", {
		LayoutOrder = props.idx,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(84, 64),
		BackgroundTransparency = 1,
		Visible = v:map(function(p): boolean
			return p > 0.001
		end)
	}, {
		scale = createElement("UIScale", {
			Scale = joinBindings({ v, v9 }):map(function(list)
				return list[1] * list[2]
			end)
		}),
		content = createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = v3:map(function(p: number)
				return UDim2.fromScale(0.5, 0.5):Lerp(UDim2.fromScale(0.5, 0.4), p)
			end),
			BackgroundTransparency = 0.25,
			BackgroundColor3 = Color3.fromRGB(97, 111, 139)
		}, {
			ratio = createElement("UIAspectRatioConstraint"),
			corner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
			gradient = createElement("UIGradient", {
				Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(45, 45, 45)),
				Rotation = 90
			}),
			stroke = createElement("UIStroke", {
				Color = v3:map(function(p)
					return color2:Lerp(Color3.fromRGB(236, 239, 255), p)
				end),
				Thickness = 2,
				LineJoinMode = Enum.LineJoinMode.Round
			}),
			timer = createElement("Frame", {
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 0.3,
				Size = UDim2.fromScale(1, 1),
				Visible = v11:map(function(p): boolean
					return p > 0
				end),
				ZIndex = 2
			}, {
				uiCorner = createElement("UICorner"),
				uiGradient = createElement("UIGradient", {
					Offset = v11:map(function(p)
						local v13 = 1 - math.clamp(p <= 0 and 1 or p / maxTimer, 0, 1)
						return Vector2.new(0, (math.clamp(v13 - 0.5, -0.5, 0.5)))
					end),
					Rotation = -90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(0.5, 0),
						NumberSequenceKeypoint.new(0.505, 1),
						NumberSequenceKeypoint.new(1, 1)
					})
				})
			}),
			timeLeft = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				Text = v11:map(function(p)
					return string.format("%.1f", p)
				end),
				TextTransparency = 0,
				Visible = v11:map(function(p): boolean
					return p > 0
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
				Size = UDim2.fromScale(1, 0.4)
			}, {
				uiStroke2 = createElement("UIStroke", { Thickness = 3, Transparency = 0.5 })
			}),
			close = createElement("TextButton", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(229, 31, 31),
				Position = UDim2.new(1, -4, 0, 4),
				Size = UDim2.fromOffset(20, 20),
				Text = "",
				ZIndex = 3,
				Visible = not props.main,
				[React.Event.Activated] = props.onCancel
			}, {
				corner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
				image = createElement("ImageLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(0.7, 0.7),
					Image = "rbxassetid://12289763206",
					ScaleType = Enum.ScaleType.Fit
				})
			}),
			icon = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(80, 80),
				Image = enemyIcon or "rbxassetid://14233747136",
				ScaleType = Enum.ScaleType.Fit
			}),
			count = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.8),
				Size = v7:map(function(p: number)
					return UDim2.fromOffset(32, 32):Lerp(UDim2.fromOffset(40, 40), p)
				end),
				Font = Enum.Font.GothamBlack,
				Text = not (props.count and props.count > 0) and "" or `x{Comma(props.count)}`,
				TextSize = 22,
				TextWrapped = false,
				ZIndex = 4,
				TextColor3 = v7:map(function(p: number)
					return Color3.new(1, 1, 1):Lerp(color, p)
				end)
			}, {
				stroke = createElement("UIStroke", { Thickness = 2 })
			})
		})
	})
end