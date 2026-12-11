local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local DifficultyVote = ReplicatedStorage.Client.Interfaces.Game.Components.DifficultyVote
local Count = require(DifficultyVote.Count)
local Description = require(DifficultyVote.Description)
local Lock = require(DifficultyVote.Lock)
local Thumbnail = require(DifficultyVote.Thumbnail)
local Tooltip = require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)

local DifficultyStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.DifficultyStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)
local createElement = React.createElement
local Event = React.Event
local useEffect = React.useEffect
local useState = React.useState
local useRef = React.useRef

local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)

return function(props)
	local ref = useRef()
	local scale, v = useSpring(1, 0.6, 40, true)

	local thickness, v2 = useSpring(2, 1, 40, true)

	local locked = props.Locked
	local state, setState = useState(false)
	local state2, setState2 = useState(nil)

	local v3 = useCharmSelector(DifficultyStore.getState, function(p)
		return p.selected
	end)

	useEffect(function()
		if locked then
			v(1.1)
		else
			v(1)
		end
	end, { locked })

	useEffect(function()
		if not state then
			return
		end

		local heartbeatConnection = RunService.Heartbeat:Connect(function()
			if tick() - state2 >= 0.2 then
				setState(false)
			end
		end)

		return function()
			if heartbeatConnection.Connected then
				heartbeatConnection:Disconnect()
			end
		end
	end, { state, state2 })

	useEffect(function()
		if v3 == props.DifficultyText then
			v2(8)
		else
			v2(4)
		end
	end)

	local color = props.color

	local v4 = {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = props.Size or UDim2.fromOffset(192, 192),
		AnchorPoint = props.AnchorPoint,
		Position = props.Position,
		LayoutOrder = props.LayoutOrder,
		Visible = props.Visible,
		ref = ref
	}

	local v5 = {
		dropShadow = createElement("ImageLabel", {
			Image = "http://www.roblox.com/asset/?id=9239716855",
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
		content = 0
	}

	local v6 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.25,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		[Event.MouseEnter] = function()
			v(1.1)
		end,
		[Event.MouseLeave] = function()
			v(1)
		end
	}
	local children = {
		uICorner = createElement("UICorner"),
		uIStroke = 0,
		uiScale = 0,
		thumbnail = 0,
		lock = 0,
		count = 0,
		description = 0,
		tooltip = 0,
		detector = 0
	}

	local v7 = { Color = Color3.fromRGB(255, 255, 255), Thickness = thickness }
	local v8

	if color then
		v8 = color[1]
	else
		v8 = Color3.fromRGB(255, 255, 255)
	end

	local colorSequenceKeypoint = ColorSequenceKeypoint.new(0, v8)
	local v9

	if color then
		v9 = color[2]
	else
		v9 = Color3.fromRGB(255, 255, 255)
	end

	children.uIStroke = createElement("UIStroke", v7, {
		uIGradient = createElement("UIGradient", {
			Rotation = 45,
			Color = ColorSequence.new({ colorSequenceKeypoint, ColorSequenceKeypoint.new(1, v9) })
		})
	})

	children.uiScale = createElement("UIScale", { Scale = scale })

	children.thumbnail = createElement(Thumbnail, {
		Image = props.Image,
		Locked = props.Locked,
		DifficultyText = props.DifficultyText,
		Votes = props.Votes
	})

	children.lock = createElement(Lock, {
		Locked = props.Locked,
		LevelRequired = props.LevelRequired
	})

	children.count = createElement(Count, {
		Votes = props.Votes,
		DifficultyText = props.DifficultyText,
		GradientColor = color or { Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 255) }
	})

	children.description = createElement(Description, {
		DifficultyAlias = props.DifficultyAlias,
		DifficultyText = props.DifficultyText,
		NewMode = props.NewMode,
		Revamped = props.Revamped,
		SubTitle = props.SubTitle
	})

	children.tooltip = createElement(Tooltip, {
		Name = `{props.DifficultyText}Tooltip`,
		Header = props.tooltipData.Header,
		Subject = props.tooltipData.Subject,
		Content = props.tooltipData.Content
	})

	children.detector = createElement("TextButton", {
		FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
		Text = "",
		TextColor3 = Color3.fromRGB(0, 0, 0),
		TextSize = 14,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 100,
		[Event.Activated] = function()
			if locked or state then
				return
			end

			setState2(tick())
			setState(true)

			if props.OnClick then
				props.OnClick()
			end

			Sound("Difficulty"):Play()
		end,
		[Event.MouseEnter] = function()
			Sound("Release"):Play()
		end
	})
	v5.content = createElement("Frame", v6, children)
	return createElement("Frame", v4, v5)
end