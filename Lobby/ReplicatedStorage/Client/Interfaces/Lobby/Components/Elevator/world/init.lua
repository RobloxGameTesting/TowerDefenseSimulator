local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local NewMaps = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.NewMaps)
local React = require(ReplicatedStorage.Shared.UI.React)
local UsernameFromId = require(ReplicatedStorage.Shared.Modules.UsernameFromId)

local Components = ReplicatedStorage.Client.Interfaces.Components

local ImageLabel = require(Components.ImageLabel)
local ElevatorTimer = require(script.ElevatorTimer)

local useState = React.useState
local useEffect = React.useEffect
local useMemo = React.useMemo
local useRef = React.useRef
local createElement = React.createElement
local memo = React.memo

local colors = {
	[Enum2.Difficulty.VeryEasy] = Color3.fromRGB(0, 255, 127),
	[Enum2.Difficulty.Easy] = Color3.fromRGB(0, 255, 127),
	[Enum2.Difficulty.Medium] = Color3.fromRGB(0, 170, 255),
	[Enum2.Difficulty.Normal] = Color3.fromRGB(0, 170, 255),
	[Enum2.Difficulty.Hard] = Color3.fromRGB(255, 56, 56),
	[Enum2.Difficulty.Insane] = Color3.fromRGB(170, 0, 255),
	[Enum2.Difficulty.Event] = Color3.fromRGB(255, 242, 90),
	[Enum2.Difficulty.Special] = Color3.fromRGB(255, 242, 90)
}

local color = Color3.fromRGB(229, 62, 255)
local color2 = Color3.fromRGB(255, 230, 255)
local color3 = Color3.fromRGB(35, 0, 50)

local function lowercase(value) -- 3 equivalent calls inferred from this helper
	return string.lower((tostring(value or "")))
end

local function isVoidcoreTheme(settings): boolean -- 1 equivalent call inferred from this helper
	local v = lowercase(settings.Theme) -- inferred equivalent call
	local v2 = lowercase(settings.Type) -- inferred equivalent call
	local v3 = lowercase(settings.Difficulty) -- inferred equivalent call

	if v == "voidcore" then
		return true
	elseif v2 == "hardcore" then
		return v3 == "hard"
	else
		return false
	end
end

return memo(function(props)
	local onMap = props.onMap
	local settings = props.settings or {}

	local capacity = settings.Capacity or 4
	local intermission = settings.Intermission or 20

	local map = props.map or "Grass Isle"
	local timer = props.timer or intermission
	local players = props.players or 0
	local voidcoreTheme = isVoidcoreTheme(settings) -- inferred equivalent call
	local state, setState = useState(false)
	local state2, setState2 = useState()

	local v = useMemo(function()
		return NewMaps(map)
	end, { map })

	local difficulty = useMemo(function()
		return if v then v.Difficulty else Enum2.Difficulty.Easy
	end, { v })

	local v2 = useMemo(function()
		if props.forcedColor then
			return colors[tostring(props.forcedColor)] or Color3.new(1, 1, 1)
		end

		if v then
			return colors[difficulty]
		end

		return colors[Enum2.Difficulty.Easy]
	end, { difficulty, props.forcedColor })
	local v3

	if voidcoreTheme then
		v3 = color
	else
		v3 = v2
	end

	local v4 = useMemo(function()
		if props.forcedDifficulty then
			return props.forcedDifficulty
		end

		if settings.MapDifficulty then
			return settings.MapDifficulty
		end

		return Enum2.Difficulty.ToString(difficulty)
	end, { difficulty, props.forcedDifficulty, settings.MapDifficulty })

	useEffect(function()
		setState2("")

		if not v then
			return
		end

		local thread = task.spawn(function()
			local v5 = {}

			for _, v6 in ipairs(v.Creator) do
				local usernameFromId = UsernameFromId(v6)

				if usernameFromId ~= "" then
					table.insert(v5, usernameFromId)
				end
			end

			setState2(table.concat(v5, ", "))
		end)

		return function()
			if thread then
				task.cancel(thread)
			end
		end
	end, { v })

	useEffect(function()
		if onMap then
			onMap({
				name = map,
				data = v,
				difficulty = difficulty,
				difficultyColor = v2,
				themeColor = v3,
				players = players,
				timer = timer
			})
		end
	end, { v, onMap, v3 })

	local current = useMemo(function()
		return v and v.ImageID or 13690741683
	end, { v })

	local v5 = useRef(current)
	useEffect(function()
		local v6 = v5.current ~= current
		v5.current = current

		if not v6 then
			return
		end

		setState(true)

		local thread = task.spawn(function()
			task.wait(0.4)
			setState(false)
		end)

		return function()
			if thread then
				task.cancel(thread)
			end
		end
	end, { current })

	local v6 = {
		Size = props.Size or UDim2.fromScale(1, 1),
		Position = props.Position or UDim2.fromScale(0.5, 0.5),
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5)
	}
	local children = {
		timer = createElement(ElevatorTimer, {
			timeLeft = timer,
			intermission = intermission,
			capacity = capacity,
			players = players,
			barColor = v3,
			dontShowPlayers = not props.has3DPlayerCount
		}),
		icon = createElement(ImageLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(58, 58, 58),
			BackgroundTransparency = 0,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			BorderSizePixel = 1,
			Image = props.forcedIcon and `rbxassetid://{props.forcedIcon}` or state and "" or `rbxassetid://{v and v.ImageID or 13602640868}`,
			Position = UDim2.fromScale(0.5, 0.5),
			ScaleType = Enum.ScaleType.Crop,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 0,
			disableSpinner = true
		}),
		mode = 0,
		title = 0,
		mapDifficulty = 0,
		creator = 0,
		innerGlow = 0
	}
	local anchorPoint

	if voidcoreTheme then
		anchorPoint = Vector2.new(0.5, 0)
	else
		anchorPoint = Vector2.new(1, 1)
	end

	local v7 = {
		AnchorPoint = anchorPoint,
		BackgroundColor3 = Color3.fromRGB(139, 139, 139),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		BorderSizePixel = 0,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
		Position = 0,
		Size = 0,
		Text = 0,
		TextColor3 = 0,
		TextScaled = true,
		TextSize = 0,
		TextStrokeColor3 = 0,
		TextStrokeTransparency = 0,
		TextWrapped = true,
		TextXAlignment = 0,
		TextYAlignment = 0,
		ZIndex = 4
	}
	local position

	if voidcoreTheme then
		position = UDim2.new(0.5, 0, 0, 3)
	else
		position = UDim2.new(1, -16, 1, -40)
	end

	v7.Position = position
	local size

	if voidcoreTheme then
		size = UDim2.new(1, 0, 0, 22)
	else
		size = UDim2.new(0.5, -16, 0, 24)
	end

	v7.Size = size
	v7.Text = voidcoreTheme and "Voidcore" or string.upper(v4)
	local textColor = if voidcoreTheme then color2 else v2
	v7.TextColor3 = textColor

	v7.TextSize = voidcoreTheme and 18 or 20
	local textStrokeColor

	if voidcoreTheme then
		textStrokeColor = color3
	else
		textStrokeColor = Color3.fromRGB(0, 0, 0)
	end

	v7.TextStrokeColor3 = textStrokeColor

	v7.TextStrokeTransparency = voidcoreTheme and 0.35 or 0.7
	local textXAlignment

	if voidcoreTheme then
		textXAlignment = Enum.TextXAlignment.Center
	else
		textXAlignment = Enum.TextXAlignment.Right
	end

	v7.TextXAlignment = textXAlignment

	v7.TextYAlignment = Enum.TextYAlignment.Bottom

	local v8 = {
		uITextSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 20 }),
		uIStroke = 0,
		uIGradient = 0
	}
	local color4

	if voidcoreTheme then
		color4 = color3
	else
		color4 = Color3.fromRGB(0, 0, 0)
	end

	v8.uIStroke = createElement("UIStroke", {
		Color = color4,
		Thickness = voidcoreTheme and 2 or 3,
		Transparency = voidcoreTheme and 0.35 or 0.25
	})

	v8.uIGradient = voidcoreTheme
		and createElement("UIGradient", {
			Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(190, 45, 255)),
			Rotation = 90
		})
	children.mode = createElement("TextLabel", v7, v8)

	local v9 = {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = Color3.fromRGB(139, 139, 139),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		BorderSizePixel = 0,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		Position = 0,
		Size = 0,
		Text = 0,
		TextColor3 = 0,
		TextScaled = true,
		TextSize = 16,
		TextStrokeTransparency = 0.7,
		TextWrapped = true,
		ZIndex = 4
	}
	local position2

	if voidcoreTheme then
		position2 = UDim2.new(0.5, 0, 0, 25)
	else
		position2 = UDim2.new(0.5, 0, 0, 4)
	end

	v9.Position = position2
	local size2

	if voidcoreTheme then
		size2 = UDim2.new(0.9, 0, 0, 34)
	else
		size2 = UDim2.new(1, 0, 0, 40)
	end

	v9.Size = size2
	local text

	if v then
		text = v.DisplayName or map
	else
		text = map
	end

	v9.Text = text
	v9.TextColor3 = Color3.fromRGB(255, 255, 255)
	children.title = createElement("TextLabel", v9, {
		uIStroke1 = createElement("UIStroke", { Thickness = 3, Transparency = 0.25 }),
		uIGradient = createElement("UIGradient", {
			Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(132, 132, 132)),
			Rotation = 90
		})
	})

	children.mapDifficulty = voidcoreTheme and createElement("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = Color3.fromRGB(139, 139, 139),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		BorderSizePixel = 0,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		Position = UDim2.new(0.5, 0, 0, 60),
		Size = UDim2.new(1, 0, 0, 20),
		Text = string.upper(v4),
		TextColor3 = v2,
		TextScaled = true,
		TextSize = 18,
		TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
		TextStrokeTransparency = 0.55,
		TextWrapped = true,
		ZIndex = 4
	}, {
		uITextSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 18 }),
		uIStroke = createElement("UIStroke", {
			Color = Color3.fromRGB(0, 0, 0),
			Thickness = 2,
			Transparency = 0.4
		})
	})

	children.creator = createElement("TextLabel", {
		AnchorPoint = Vector2.new(0, 1),
		AutoLocalize = false,
		BackgroundColor3 = Color3.fromRGB(139, 139, 139),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		BorderSizePixel = 0,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
		Position = UDim2.new(0, 16, 1, -40),
		Size = UDim2.new(0.5, -16, 0, 24),
		Text = `Creator: {state2}`,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextScaled = true,
		TextSize = 16,
		TextTransparency = 0.5,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Bottom,
		Visible = state2 ~= "",
		ZIndex = 4
	}, {
		uITextSizeConstraint1 = createElement("UITextSizeConstraint", { MaxTextSize = 16 })
	})

	children.innerGlow = createElement("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Image = "rbxassetid://85104292402513",
		ImageColor3 = v3,
		ImageTransparency = 0.5,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 1
	})
	return createElement("Frame", v6, children)
end)