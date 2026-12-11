local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Icons = require(ReplicatedStorage.Client.Interfaces.Icons)
local Icons2 = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState

local tweenInfo = TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.12, Enum.EasingStyle.Sine, Enum.EasingDirection.In)

local rbxassetfontsfamiliesGothamSSmjson = Font.new(
	"rbxasset://fonts/families/GothamSSm.json",
	Enum.FontWeight.ExtraBold,
	Enum.FontStyle.Normal
)

local color = Color3.fromRGB(170, 85, 255)
local color2 = Color3.fromRGB(48, 48, 48)

local v = { Coins = Icons2.Coins, Experience = Icons.Experience, Gems = Icons2.Gems }

local function getNumber(value, p: number)
	return if typeof(value) == "number" then value else p
end

local function normalizeRewardType(value: string?) -- 2 equivalent calls inferred from this helper
	if typeof(value) ~= "string" then
		return nil
	end

	local lower = value:lower()

	if lower == "coin" or lower == "coins" then
		return "Coins"
	end

	if lower == "gem" or lower == "gems" then
		return "Gems"
	end

	if lower == "exp" or lower == "xp" or lower == "experience" then
		return "Experience"
	end

	return value
end

local function getRewardIcon(rewardCurrencyType: string?, rewardLabel: string?) -- 1 equivalent call inferred from this helper
	local v2 = normalizeRewardType(rewardCurrencyType) or normalizeRewardType(rewardLabel) -- inferred equivalent call

	if v2 then
		return v[v2] or Icons[v2] or Icons2.Gems
	end

	return Icons2.Gems
end

local function formatRewardAmount(p: number) -- 1 equivalent call inferred from this helper
	return `+ {math.max(math.floor(p), 0)}`
end

local function textStroke(value: number?)
	return createElement("UIStroke", {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
		Color = color2,
		Enabled = true,
		LineJoinMode = Enum.LineJoinMode.Round,
		StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
		Thickness = value or 0.1,
		Transparency = 0
	})
end

local function RewardView(props)
	local rewardAmount = props.RewardAmount
	local v2 = typeof(rewardAmount) ~= "number" and 0 or rewardAmount

	local rewardCurrencyType = props.RewardCurrencyType
	local rewardLabel = props.RewardLabel

	return createElement("Frame", {
		Name = "Reward",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1)
	}, {
		title = createElement("TextLabel", {
			Name = "TextLabel",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = rbxassetfontsfamiliesGothamSSmjson,
			Position = UDim2.fromScale(0.5, 0.45),
			Size = UDim2.fromScale(0.5, 0.125),
			Text = "Reward",
			TextColor3 = Color3.fromRGB(212, 212, 212),
			TextScaled = true,
			TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
			TextStrokeTransparency = 1,
			TextWrapped = true
		}, { stroke = textStroke() }),
		reward = createElement("Frame", {
			Name = "Reward",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.6),
			Size = UDim2.fromScale(0.7, 0.125)
		}, {
			layout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 0),
				SortOrder = Enum.SortOrder.Name,
				VerticalAlignment = Enum.VerticalAlignment.Center
			}),
			image = createElement("ImageLabel", {
				Name = "ImageLabel",
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Image = getRewardIcon(rewardCurrencyType, rewardLabel), -- inferred equivalent call
				ImageColor3 = Color3.fromRGB(255, 255, 255),
				ScaleType = Enum.ScaleType.Stretch,
				Size = UDim2.fromScale(0.2, 1)
			}, {
				aspectRatio = createElement("UIAspectRatioConstraint", {
					AspectRatio = 1,
					AspectType = Enum.AspectType.FitWithinMaxSize,
					DominantAxis = Enum.DominantAxis.Width
				})
			}),
			amount = createElement("TextLabel", {
				Name = "TextLabel",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				FontFace = rbxassetfontsfamiliesGothamSSmjson,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.5, 1),
				Text = formatRewardAmount(v2), -- inferred equivalent call
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
				TextStrokeTransparency = 1,
				TextWrapped = true
			}, { stroke = textStroke() })
		})
	})
end

local function ProgressView(p)
	local durationWaves = p.DurationWaves
	local v2 = math.max(math.floor(typeof(durationWaves) ~= "number" and 1 or durationWaves), 1)

	local completedWaves = p.CompletedWaves
	local v3 = math.clamp(math.floor(typeof(completedWaves) ~= "number" and 0 or completedWaves), 0, v2)
	local v4 = v3 / v2

	return createElement("Frame", {
		Name = "Progress",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1)
	}, {
		label = createElement("TextLabel", {
			Name = "TextLabel",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = rbxassetfontsfamiliesGothamSSmjson,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.5, 0.15),
			Text = `{v3}/{v2} Waves`,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
			TextStrokeTransparency = 1,
			TextWrapped = true
		}, { stroke = textStroke() }),
		progressBar = createElement("Frame", {
			Name = "ProgressBar",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.35,
			BorderSizePixel = 0,
			ClipsDescendants = false,
			Position = UDim2.fromScale(0.5, 0.65),
			Size = UDim2.fromScale(0.8, 0.05)
		}, {
			stroke = createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				BorderOffset = UDim.new(0.15, 0),
				BorderStrokePosition = Enum.BorderStrokePosition.Outer,
				Color = color,
				Enabled = true,
				LineJoinMode = Enum.LineJoinMode.Bevel,
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
				Thickness = 0.2,
				Transparency = 0
			}),
			fill = createElement("Frame", {
				Name = "Fill",
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0, 0),
				Size = UDim2.fromScale(v4, 1)
			})
		})
	})
end

return React.memo(function(props)
	local visible = props.Visible == true
	local state, setState = useState(visible)
	local scale, v2 = useBinding(visible and 1 or 0)
	local v3 = useRef(visible and 1 or 0)

	useEffect(function()
		local numberValue = Instance.new("NumberValue")
		numberValue.Value = visible and 0 or v3.current
		v3.current = numberValue.Value
		v2(numberValue.Value)

		local changedConnection = numberValue.Changed:Connect(function(current)
			v3.current = current
			v2(current)
		end)

		local completedConnection = nil
		local v4

		if visible then
			setState(true)
			v4 = TweenService:Create(numberValue, tweenInfo, { Value = 1 })
		else
			v4 = TweenService:Create(numberValue, tweenInfo2, { Value = 0 })

			completedConnection = v4.Completed:Connect(function(p)
				if p == Enum.PlaybackState.Completed then
					setState(false)
				end
			end)
		end

		v4:Play()

		return function()
			if completedConnection then
				completedConnection:Disconnect()
			end

			changedConnection:Disconnect()
			v4:Cancel()
			numberValue:Destroy()
		end
	end, { visible, props.AnimationKey })

	local v4 = {
		Name = "Content",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		Visible = state
	}

	local v5 = {
		scale = createElement("UIScale", { Scale = scale }),
		view = 0
	}
	local view

	if props.Mode == "Progress" then
		view = createElement(ProgressView, {
			CompletedWaves = props.CompletedWaves,
			DurationWaves = props.DurationWaves
		})
	else
		view = createElement(RewardView, {
			RewardAmount = props.RewardAmount,
			RewardCurrencyType = props.RewardCurrencyType,
			RewardLabel = props.RewardLabel
		})
	end

	v5.view = view
	return createElement("Frame", v4, v5)
end)