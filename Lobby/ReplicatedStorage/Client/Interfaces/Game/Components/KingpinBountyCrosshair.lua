local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local createElement = React.createElement
local memo = React.memo
local useBinding = React.useBinding
local useEffect = React.useEffect
local useMemo = React.useMemo
local useRef = React.useRef
local useState = React.useState
local useSpring = ReactFlow.useSpring

local function getThumbnailUserId(userId: number) -- 1 equivalent call inferred from this helper
	return if userId < 0 then 16983447 else userId
end

local v = memo(function(p)
	local image = useMemo(function()
		return Players:GetUserThumbnailAsync(
			getThumbnailUserId(p.UserId), -- inferred equivalent call
			Enum.ThumbnailType.HeadShot,
			Enum.ThumbnailSize.Size48x48
		)
	end, { p.UserId })

	local scale, v = useSpring({ start = 0, target = 0, speed = 18, damper = 0.55 })

	useEffect(function()
		v({ start = 0, target = 1, force = 4 })
	end, {})

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(70, 70, 70),
		BackgroundTransparency = 0.5,
		LayoutOrder = p.LayoutOrder,
		Size = UDim2.fromScale(1, 1)
	}, {
		aspectRatio = createElement("UIAspectRatioConstraint", {
			AspectRatio = 1,
			DominantAxis = Enum.DominantAxis.Height
		}),
		scale = createElement("UIScale", { Scale = scale }),
		image = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = image,
			Position = UDim2.fromScale(0.5, 0.5),
			ScaleType = Enum.ScaleType.Crop,
			Size = UDim2.fromScale(1, 1)
		}, {
			corner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
		}),
		corner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
		stroke = createElement("UIStroke", {
			Color = Color3.fromRGB(185, 185, 185),
			Thickness = 2,
			Transparency = 0.35
		})
	})
end)

local function createPlayerThumbnailEntries(players)
	local playerThumbnailEntries = {}

	if not players then
		return playerThumbnailEntries
	end

	local v2 = {}

	for k, item in players do
		local v3 = (v2[item] or 0) + 1
		v2[item] = v3
		local v4

		if v3 == 1 then
			v4 = `Player_{item}`
		else
			v4 = `Player_{item}_{v3}`
		end

		table.insert(playerThumbnailEntries, { Key = v4, LayoutOrder = k, UserId = item })
	end

	return playerThumbnailEntries
end

local function createPlayerThumbnailLayout()
	return {
		uIListLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, 8),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		})
	}
end

local function createPlayerThumbnail(p) -- 1 equivalent call inferred from this helper
	return createElement(v, { LayoutOrder = p.LayoutOrder, UserId = p.UserId })
end

local function KingpinBountyCrosshair(props)
	local scale, v2 = useSpring({ target = 0.78, start = 0.78, speed = 24, damper = 0.55 })

	local rotation, v3 = useBinding(0)
	local v4, v5 = useSpring({ target = 35, start = 35, speed = 8, damper = 1 })

	local rotation2, v6 = useSpring({ target = 0, start = 0, speed = 18, damper = 0.35 })

	local v7, v8 = useSpring({ target = 0, start = 0, speed = 18, damper = 0.35 })

	local bountyReward = props.BountyReward or 0
	local v9, v10 = useSpring({ target = bountyReward, start = 0, speed = 14, damper = 0.9 })

	local text = props.BountyReward and v9:map(function(p)
		local v11 = math.clamp(math.round(p), 0, bountyReward)
		return "$" .. Comma((tostring(v11)))
	end)

	local v11 = useMemo(function()
		return createPlayerThumbnailEntries(props.Players)
	end, { props.Players })

	local state, setState = useState(createPlayerThumbnailLayout())
	local v12 = useRef(props.ResetKey)

	useEffect(function()
		local v13 = v12.current ~= props.ResetKey
		v12.current = props.ResetKey

		local set = {}

		for _, v14 in v11 do
			set[v14.Key] = true
		end

		local set2 = {}
		setState(function(items)
			local playerThumbnailLayout = createPlayerThumbnailLayout()

			if v13 then
				return playerThumbnailLayout
			end

			for k, item in items do
				if not (k ~= "uIListLayout" and set[k]) then
					continue
				end

				set2[k] = true
				playerThumbnailLayout[k] = item
			end

			return playerThumbnailLayout
		end)

		local thread = task.spawn(function()
			for _, v14 in v11 do
				if set2[v14.Key] then
					continue
				end

				set2[v14.Key] = true
				setState(function(p)
					if p[v14.Key] then
						return p
					end

					local clone = table.clone(p)
					local key = v14.Key
					clone[key] = createPlayerThumbnail(v14) -- inferred equivalent call
					return clone
				end)

				task.wait(0.1)
			end
		end)

		return function()
			if coroutine.status(thread) ~= "dead" then
				task.cancel(thread)
			end
		end
	end, { v11, props.ResetKey })

	local rbxassetfontsfamiliesGothamSSmjson = props.BountyReward
		and Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)

	useEffect(function()
		v2({ start = 1.35, target = 0.78 })

		v5({ start = 720, target = 35 })

		v8({ start = 0, target = 0, force = -4.5 })

		v6({ start = 60, target = 0 })

		v3(0)

		local v13 = 0
		local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
			v13 = (v13 + dt * v4:getValue()) % 360
			v3(v13)
		end)

		return function()
			renderSteppedConnection:Disconnect()
		end
	end, { props.ResetKey })

	useEffect(function()
		v10({
			start = 0,
			target = bountyReward,
			force = not (bountyReward > 0) and 0 or math.max(bountyReward * 3, 80)
		})
	end, { props.ResetKey, props.BountyReward })

	local v13 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = props.Size or UDim2.fromScale(1, 1)
	}
	local v14 = {
		iconContainer = createElement(
			"Frame",
			{
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromScale(1, 0.7),
				Position = UDim2.fromScale(0.5, 0.7),
				BackgroundTransparency = 1
			},
			{
				scale = createElement("UIScale", { Scale = scale }),
				target = createElement("ImageLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Image = "rbxassetid://94243200363217",
					ImageColor3 = props.Color or Color3.new(1, 1, 1),
					Position = v7:map(function(p)
						return UDim2.fromScale(0.5, 0.5 - p)
					end),
					Rotation = rotation,
					ScaleType = Enum.ScaleType.Fit,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 1
				}),
				dollar = createElement("ImageLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Image = "rbxassetid://89927635116559",
					ImageColor3 = props.Color or Color3.new(1, 1, 1),
					Position = v7:map(function(p)
						return UDim2.fromScale(0.5, 0.5 + p)
					end),
					Rotation = rotation2,
					ScaleType = Enum.ScaleType.Fit,
					Size = UDim2.fromScale(0.45, 0.45),
					ZIndex = 2
				})
			}
		),
		rewardContainer = props.BountyReward and createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 38),
			Position = v7:map(function(p)
				return UDim2.fromScale(0.5, 0.3 + p)
			end),
			BackgroundTransparency = 1,
			ZIndex = 2
		}, {
			uIListLayout = createElement("UIListLayout", {
				Padding = UDim.new(0, 4),
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center
			}),
			moneyIcon = createElement("ImageLabel", {
				BackgroundTransparency = 1,
				Image = `rbxassetid://{5547581690}`,
				LayoutOrder = 1,
				ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.fromOffset(32, 32)
			}),
			textContainer = createElement("TextLabel", {
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				FontFace = rbxassetfontsfamiliesGothamSSmjson,
				LayoutOrder = 2,
				Size = UDim2.fromOffset(0, 36),
				Text = text,
				TextScaled = false,
				TextSize = 24,
				TextTransparency = 1,
				ZIndex = 2
			}, {
				rewardText = createElement("TextLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					FontFace = rbxassetfontsfamiliesGothamSSmjson,
					Position = UDim2.fromScale(0.5, 0.5),
					Rotation = rotation2:map(function(p)
						return -p / 2
					end),
					Size = UDim2.fromScale(1, 1),
					Text = text,
					TextColor3 = props.Color or Color3.fromRGB(69, 255, 97),
					TextScaled = false,
					TextSize = 24,
					ZIndex = 2
				}, {
					textStroke = createElement("UIStroke", {
						Color = props.StrokeColor or Color3.fromRGB(0, 96, 19),
						LineJoinMode = Enum.LineJoinMode.Bevel,
						Thickness = 2
					})
				})
			})
		}),
		playersContainer = 0
	}
	local playersContainer

	if props.Players and #props.Players > 0 then
		playersContainer = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Size = UDim2.fromScale(1, 0.15),
			Position = UDim2.fromScale(0.5, 0),
			BackgroundTransparency = 1,
			ZIndex = 3
		}, state)
	end

	v14.playersContainer = playersContainer
	return createElement("Frame", v13, v14)
end

return memo(KingpinBountyCrosshair)