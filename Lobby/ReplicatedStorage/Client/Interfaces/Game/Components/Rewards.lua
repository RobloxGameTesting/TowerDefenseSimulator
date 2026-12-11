local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")

local Interfaces = ReplicatedStorage.Client.Interfaces
local Hooks = Interfaces.Hooks
local Components = Interfaces.Game.Components
local components = Interfaces.Components

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local React = require(ReplicatedStorage.Shared.UI.React)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local Button = require(components.Button)
local Player = require(components.Player)
local Reward = require(Components.Reward)
local TowerPreview = require(components.Previews.TowerPreview)

local useCheckAdAvailability = require(Hooks.useCheckAdAvailability)
local useNewNetworkCall = require(Hooks.useNewNetworkCall)
local usePlayerReplicatorValue = require(Hooks.usePlayerReplicatorValue)
local useSpring = require(Hooks.useSpring)

local createElement = React.createElement
local useRef = React.useRef
local useEffect = React.useEffect
local useMemo = React.useMemo

local v = { 6893281917, 6893283194, 6893283959 }

local v2 = {
	"Don't give up!",
	"Mission Failed, we'll get em' next time.",
	"The enemies got to the base!",
	"We'll get them next time!",
	"Oops! Try again!",
	"Strategy is key!",
	"We're overrun chief!",
	"We're toast!",
	"We need back up sergeant!",
	"Not enough numbers!",
	"Mistakes are just part of the journey..",
	"OOF!",
	"We have to fall back soldier!",
	"We just had our grave dug.."
}

local v3 = { 10714388352, 10714016223, 10714372526 }

local function getDurationString(duration: number)
	local v4 = math.floor(duration / 86400)
	local v5 = math.floor(duration / 3600)
	local v6 = math.floor(duration / 60)
	local v7 = math.floor(duration % 60)

	local v8 = ""

	if v4 > 0 then
		v8 ..= v4 .. " days, "
		v5 -= v4 * 24
	end

	if v5 > 0 then
		v8 ..= v5 .. " hrs, "
		v6 -= v5 * 60
	end

	if v6 > 0 then
		v8 ..= v6 .. " mins and "
	end

	return v8 .. v7 .. " sec" .. (v7 > 1 and "s" or "")
end

local function Triumph(p)
	local team = p.team
	local isPVP = p.isPVP

	local color = Color3.fromRGB(255, 48, 48)
	local text

	if isPVP then
		text = Enum2.Team.ToString(team):upper() .. " WINS!"

		if team == Enum2.Team.Blue then
			color = Color3.fromRGB(0, 170, 255)
		elseif team == Enum2.Team.Red then
			color = Color3.fromRGB(255, 0, 0)
		end
	else
		text = "TRIUMPH!"
	end

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.new(1, 32, 0, 64),
		ZIndex = 2
	}, {
		textLabel = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Text = text,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(0.6, 0, 0.7, 9),
			ZIndex = 4
		}, {
			uIGradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 0)),
					ColorSequenceKeypoint.new(0.549, Color3.fromRGB(255, 234, 1)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 85, 0))
				}),
				Rotation = 90
			}),
			uIStroke = createElement("UIStroke", { Thickness = 4, Transparency = 0.5 }),
			left = createElement("ImageLabel", {
				Image = "rbxassetid://5547588029",
				ScaleType = Enum.ScaleType.Fit,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 25, 0.5, 0),
				Size = UDim2.fromOffset(50, 50)
			}),
			right = createElement("ImageLabel", {
				Image = "rbxassetid://5547588029",
				ScaleType = Enum.ScaleType.Fit,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.new(1, -25, 0.5, 0),
				Size = UDim2.fromOffset(50, 50)
			})
		}),
		frame = createElement("Frame", {
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 2
		}),
		left1 = createElement(
			"Frame",
			{
				BackgroundColor3 = color:Lerp(Color3.new(), 0.2),
				BorderSizePixel = 0,
				Position = UDim2.new(0, -16, 0.25, 0),
				Size = UDim2.new(0, 32, 1, 0)
			},
			{
				endLabel = createElement("ImageLabel", {
					Image = "rbxassetid://12292340301",
					ImageColor3 = color:Lerp(Color3.new(), 0.2),
					BackgroundColor3 = Color3.fromRGB(198, 198, 198),
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(-32, 0),
					Size = UDim2.fromOffset(32, 64)
				})
			}
		),
		right1 = createElement(
			"Frame",
			{
				BackgroundColor3 = color:Lerp(Color3.new(), 0.2),
				BorderSizePixel = 0,
				Position = UDim2.new(1, -16, 0.25, 0),
				Size = UDim2.new(0, 32, 1, 0)
			},
			{
				end1 = createElement("ImageLabel", {
					Image = "rbxassetid://12292341131",
					ImageColor3 = color:Lerp(Color3.new(), 0.2),
					AnchorPoint = Vector2.new(1, 0),
					BackgroundColor3 = Color3.fromRGB(198, 198, 198),
					BackgroundTransparency = 1,
					Position = UDim2.new(1, 32, 0, 0),
					Size = UDim2.fromOffset(32, 64)
				})
			}
		)
	})
end

local function Lose(_)
	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.new(1, 32, 0, 64),
		ZIndex = 2
	}, {
		textLabel = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Text = "YOU LOST",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(0.6, 0, 0.7, 9),
			ZIndex = 4
		}, {
			uIStroke = createElement("UIStroke", { Thickness = 4, Transparency = 0.5 }),
			uIGradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(102, 0, 0)),
					ColorSequenceKeypoint.new(0.486, Color3.fromRGB(255, 116, 24)),
					ColorSequenceKeypoint.new(0.689, Color3.fromRGB(255, 55, 37)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(220, 0, 0))
				}),
				Rotation = -92
			}),
			right = createElement("ImageLabel", {
				Image = "rbxassetid://5547582812",
				ScaleType = Enum.ScaleType.Fit,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.new(1, -25, 0.5, 0),
				Size = UDim2.fromOffset(40, 40),
				ZIndex = 2
			}),
			left = createElement("ImageLabel", {
				Image = "rbxassetid://5547582812",
				ScaleType = Enum.ScaleType.Fit,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 25, 0.5, 0),
				Size = UDim2.fromOffset(40, 40),
				ZIndex = 2
			})
		}),
		streak = createElement("ImageLabel", {
			Image = "rbxassetid://12292564345",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0.5, 12),
			Size = UDim2.new(1.15, 0, 0, 120)
		})
	})
end

local function Stats(props)
	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.4,
		Position = UDim2.new(0.5, 0, 0, 88),
		Size = UDim2.new(1, -64, 0, 40),
		ZIndex = 2
	}, {
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
		gamemode = createElement("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Text = props.GameMode or "Survival",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 20,
			TextStrokeTransparency = 0.7,
			TextWrapped = true,
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.new(0.333, -32, 1, -16)
		}, {
			uITextSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 18 })
		}),
		map = createElement("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Text = props.Map or "Polluted Wastelands",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 20,
			TextStrokeTransparency = 0.7,
			TextWrapped = true,
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 8, 0.5, 0),
			Size = UDim2.new(0.333, -32, 1, -16)
		}, {
			uITextSizeConstraint1 = createElement("UITextSizeConstraint", { MaxTextSize = 18 })
		}),
		duration = createElement("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Text = getDurationString(props.Duration or 0),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 20,
			TextStrokeTransparency = 0.65,
			TextWrapped = true,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(0.333, -32, 1, -16)
		}, {
			uITextSizeConstraint2 = createElement("UITextSizeConstraint", { MaxTextSize = 18 })
		}),
		uIStroke = createElement("UIStroke", { Color = Color3.fromRGB(62, 62, 62) })
	})
end

local function Tower(props)
	local name = props.Name
	local lose = props.Lose

	local index = props.Index or 1
	local visible = props.Visible ~= false

	if not name then
		return
	end

	local v4, _, _, v5 = useSpring(0, 1, 2.5, true)
	local scale, v6, _, v7 = useSpring(0, 0.7, 15, true)
	local v8 = useRef()

	if lose and not v8.current then
		v8.current = {
			icon = v[math.random(1, #v)],
			dialog = v2[math.random(1, #v2)]
		}
	end

	useEffect(function()
		if not visible then
			v6(0)
			return
		end

		local v9 = true
		task.delay(0.1 * index, function()
			if not v9 then
				return
			end

			v6(1)
			v7(20)
		end)

		return function()
			v9 = false
		end
	end, { visible })

	useEffect(function()
		if not lose then
			return
		end

		local flag = true
		task.spawn(function()
			while flag do
				task.wait(1)

				if not flag then
					break
				end

				v5(10)
				task.wait(3)
			end
		end)

		return function()
			flag = false
		end
	end, { lose })

	local v9 = {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(50, 50),
		LayoutOrder = props.LayoutOrder,
		ZIndex = props.ZIndex
	}

	local v10 = {
		Size = UDim2.fromScale(1 + (lose and 0.4 or 0), 1 + (lose and 0.4 or 0)),
		Position = UDim2.fromScale(0.5 + (lose and -2 or 0), 0.5 + (lose and 1 or 0)),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1
	}

	local v11 = {
		scale = createElement("UIScale", { Scale = scale }),
		bubble = 0,
		tower = 0
	}
	local bubble

	if lose then
		bubble = createElement("ImageLabel", {
			Image = "rbxassetid://6893248975",
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(10, 10, 118, 118),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = v4:map(function(p)
				return UDim2.fromOffset(150, -120 - p * 10)
			end),
			Size = UDim2.fromOffset(180, 80)
		}, {
			tail = createElement("ImageLabel", {
				Image = "rbxassetid://6893250260",
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 0, 1, -10),
				Size = UDim2.fromOffset(26, 17),
				ZIndex = 0
			}),
			textLabel = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/SourceSansPro.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Text = v8.current.dialog,
				TextColor3 = Color3.fromRGB(45, 45, 45),
				TextScaled = true,
				TextSize = 18,
				TextStrokeTransparency = 0.9,
				TextWrapped = true,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, -10, 1, -10)
			}, {
				uITextSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 18 })
			})
		}) or nil
	end

	v11.bubble = bubble

	v11.tower = lose and createElement("ImageLabel", {
		Image = "rbxassetid://" .. (v8.current.icon or 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(320, 320),
		ZIndex = 0
	}) or createElement(TowerPreview, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(320, 320),
		pause = true,
		shadow = false,
		icon = false,
		tower = name,
		skin = props.Skin or "Default"
	})
	return createElement("Frame", v9, {
		content = createElement("Frame", v10, v11)
	})
end

local function Player2(props)
	local player = props.player
	local team = props.team

	local index = props.Index or 1
	local visible = props.Visible ~= false
	local animationId = v3[index] or v3[#v3]

	local v4 = team ~= usePlayerReplicatorValue(player, "Team", Enum2.Team.Player)

	local scale, v5, _, v6 = useSpring(0, 0.7, 15, true)

	useEffect(function()
		if visible and not v4 then
			local v7 = true
			task.delay(0.1 * index, function()
				if not v7 then
					return
				end

				v5(1)
				v6(20)
			end)

			return function()
				v7 = false
			end
		end

		v5(0)
	end, { visible, v4 })

	if v4 or not player then
		return
	end

	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(50, 50),
		LayoutOrder = props.LayoutOrder,
		ZIndex = props.ZIndex
	}, {
		content = createElement("Frame", {
			Size = UDim2.fromScale(1 + (v4 and 0.4 or 0), 1 + (v4 and 0.4 or 0)),
			Position = UDim2.fromScale(0.5 + (v4 and -2 or 0), 0.5 + (v4 and 1 or 0)),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1
		}, {
			scale = createElement("UIScale", { Scale = scale }),
			player = createElement("ViewportFrame", {
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(400, 400),
				ZIndex = 0
			}, {
				player = createElement(Player, {
					userId = player.UserId,
					animationId = animationId,
					useWorldModel = true,
					origin = CFrame.new(0, 0.5, -7) * CFrame.Angles(0, 3.141592653589793, 0)
				})
			})
		})
	})
end

local function Rewards(p)
	local count = 0
	local elements = {}

	for k, v4 in p.Rewards or {} do
		count += 1
		local element = createElement(Reward, tbl.merge({
			LayoutOrder = k,
			Index = k,
			Visible = p.Visible
		}, v4))

		elements[tostring(k)] = element
	end

	local v4 = {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.4,
		Position = UDim2.new(0.5, 0, 0, 152),
		Size = UDim2.new(1, -64, 0, 144),
		CanvasSize = UDim2.new(0, 0, 0, 0),
		ClipsDescendants = true,
		AutomaticCanvasSize = Enum.AutomaticSize.X,
		BorderSizePixel = 0,
		TopImage = "",
		BottomImage = "",
		ScrollBarThickness = 4,
		ZIndex = 2
	}

	local children = {
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
		uIStroke = createElement("UIStroke", { Color = Color3.fromRGB(62, 62, 62) }),
		uIListLayout = 0,
		uiPadding = 0,
		content = 0
	}

	local v5 = {
		Padding = UDim.new(0, 16),
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = 0,
		SortOrder = 0,
		VerticalAlignment = 0
	}
	local horizontalAlignment

	if count > 4 then
		horizontalAlignment = Enum.HorizontalAlignment.Left
	else
		horizontalAlignment = Enum.HorizontalAlignment.Center
	end

	v5.HorizontalAlignment = horizontalAlignment

	v5.SortOrder = Enum.SortOrder.LayoutOrder
	v5.VerticalAlignment = Enum.VerticalAlignment.Center
	children.uIListLayout = createElement("UIListLayout", v5)
	local uiPadding

	if count > 4 then
		uiPadding = createElement("UIPadding", {
			PaddingTop = UDim.new(0, 0),
			PaddingBottom = UDim.new(0, 0),
			PaddingLeft = UDim.new(0, 16),
			PaddingRight = UDim.new(0, 16)
		})
	end

	children.uiPadding = uiPadding

	children.content = React.createElement(React.Fragment, {}, elements)
	return createElement("ScrollingFrame", v4, children)
end

return function(props)
	local visible = props.Visible ~= false

	local currentTeam = props.CurrentTeam or Enum2.Team.Player
	local winningTeam = props.WinningTeam or Enum2.Team.Player

	local towers = props.Towers or { "Pyromancer", "Scout", "Commander", "Sniper", "Minigunner" }
	local skins = props.Skins or {}
	local win = props.Win
	local gameMode = props.GameMode
	local isPVP = gameMode == "PVP"
	local v4 = useMemo(function()
		return Players:GetPlayers()
	end, { win })

	local v5 = gameMode == "PVP" or win

	local v6 = not v5 and { "Commander" } or towers

	local v7, v8 = useSpring(0, 1, 10, true)
	useEffect(function()
		v8(visible and 1 or 0)
	end, { visible })

	local localPlayerTeleportData = TeleportService:GetLocalPlayerTeleportData() or {}
	local v9 = localPlayerTeleportData.SourceGameId
		and ({ [3317679266] = 8737602449 })[localPlayerTeleportData.SourceGameId]

	local v10 = useCheckAdAvailability(Enum.AdFormat.RewardedVideo, visible)
	local v11 = useNewNetworkCall("RobloxAds")
	local visible2, v12 = React.useBinding(true)

	local v13 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = UDim2.new(0.5, 0, 0.5, 64),
		Size = UDim2.fromOffset(600, 324),
		Visible = visible
	}

	local v14 = {
		banner = createElement(v5 and Triumph or Lose, {
			team = winningTeam,
			currentTeam = currentTeam,
			isPVP = isPVP
		}),
		content = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(24, 24, 24),
			Position = UDim2.fromScale(0.5, 0),
			Size = v7:map(function(p)
				return UDim2.fromScale(1, p)
			end),
			ZIndex = 1
		}, {
			uICorner = createElement("UICorner"),
			uIGradient = createElement("UIGradient", {
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.2, 0),
					NumberSequenceKeypoint.new(1, 0.2)
				})
			}),
			info = createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				ClipsDescendants = true
			}, { stats = createElement(Stats, props), rewards = createElement(Rewards, props) }),
			dropShadow = createElement("ImageLabel", {
				Image = "rbxassetid://9239716855",
				ImageTransparency = 0.2,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(14, 14, 64, 24),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = v7:map(function(p)
					return UDim2.new(1, 14 * p, 1, 14 * p)
				end),
				ZIndex = 1
			}),
			buttons = createElement(
				"Frame",
				{
					Size = UDim2.fromOffset(0, 53),
					AnchorPoint = Vector2.new(0.5, 0),
					Position = UDim2.new(0.5, 0, 1, 20),
					BackgroundTransparency = 1
				},
				{
					uIListLayout = createElement("UIListLayout", {
						Padding = UDim.new(0, 40),
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center
					}),
					restart = createElement(Button, {
						Text = `Restart Wave {props.Wave}?`,
						Size = UDim2.fromOffset(250, 53),
						Color = Color3.fromRGB(255, 189, 83),
						LayoutOrder = 1,
						Clicked = props.PromptRevive,
						Visible = props.ReviveAllowed
					}),
					watchAd = v5 and v10 and createElement(Button, {
						Text = "Watch an ad for 50 coins!",
						Size = UDim2.fromOffset(250, 53),
						Color = Color3.fromRGB(180, 255, 83),
						TextFontSize = 16,
						LayoutOrder = 3,
						Visible = visible2,
						Clicked = function()
							v12(false)
							v11("RequestShowAd")
						end
					}),
					lobby = createElement(Button, {
						Text = "Return to Lobby",
						Size = UDim2.fromOffset(250, 53),
						Color = Color3.fromRGB(255, 47, 47),
						LayoutOrder = 2,
						Clicked = props.ReturnToLobby
					}),
					nextChallenge = props.Continue and createElement(Button, {
						Text = "Continue...",
						Size = UDim2.fromOffset(250, 53),
						Color = props.ContinueDisabled and Color3.fromRGB(150, 150, 150) or Color3.fromRGB(10, 220, 80),
						LayoutOrder = 3,
						Clicked = not props.ContinueDisabled and props.Continue
					}),
					backToPlace = v5 and v9 and createElement(Button, {
						Text = "Back to Pls Donate",
						Size = UDim2.fromOffset(250, 53),
						Color = props.ContinueDisabled and Color3.fromRGB(150, 150, 150) or Color3.fromRGB(10, 220, 80),
						LayoutOrder = 3,
						Clicked = function()
							Players.LocalPlayer:SetAttribute("Teleporting", true)
							TeleportService:Teleport(v9, Players.LocalPlayer)
						end
					})
				}
			)
		}),
		players = 0,
		towers = 0
	}
	local players

	if isPVP then
		players = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0, -100),
			Size = UDim2.new(1, 0, 0, 100),
			ZIndex = -1
		}, {
			list = createElement("UIListLayout", {
				Padding = UDim.new(0, 80),
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center
			})
		}, tbl.reduce(v4, function(p, player, p2)
			p[p2] = createElement(Player2, {
				team = winningTeam,
				player = player,
				LayoutOrder = p2,
				ZIndex = p2
			})

			return p
		end, {}))
	end

	v14.players = players
	local towers2

	if not isPVP then
		towers2 = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0, -100),
			Size = UDim2.new(1, 0, 0, 100),
			ZIndex = -1
		}, {
			uIListLayout = createElement("UIListLayout", {
				Padding = UDim.new(0, 80),
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center
			}),
			tower1 = createElement(Tower, {
				Visible = visible,
				ZIndex = 1,
				Index = 3,
				LayoutOrder = 1,
				Lose = not v5,
				Name = v6[1],
				Skin = skins[1]
			}),
			tower2 = createElement(Tower, {
				Visible = visible,
				ZIndex = 2,
				Index = 2,
				LayoutOrder = 2,
				Name = v6[2],
				Skin = skins[2]
			}),
			tower3 = createElement(Tower, {
				Visible = visible,
				Index = 1,
				ZIndex = 3,
				LayoutOrder = 3,
				Name = v6[3],
				Skin = skins[3]
			}),
			tower4 = createElement(Tower, {
				Visible = visible,
				ZIndex = 2,
				Index = 2,
				LayoutOrder = 4,
				Name = v6[4],
				Skin = skins[4]
			}),
			tower5 = createElement(Tower, {
				Visible = visible,
				ZIndex = 1,
				Index = 3,
				LayoutOrder = 5,
				Name = v6[5],
				Skin = skins[5]
			})
		})
	end

	v14.towers = towers2
	return createElement("Frame", v13, v14)
end