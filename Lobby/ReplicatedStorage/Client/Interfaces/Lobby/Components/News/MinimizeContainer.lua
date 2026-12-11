local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NewsButton = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.NewsButton)
local React = require(ReplicatedStorage.Shared.UI.React)

local Change = React.Change
local createElement = React.createElement
local memo = React.memo
local useState = React.useState

local udim = UDim2.new(0.5, 0, 0, 64)
local udim2 = UDim2.new(0.5, 0, 1, -32)
local vector2 = Vector2.new(0.5, 0.5)

local function clampMinimize(minimize: number) -- 1 equivalent call inferred from this helper
	return (math.clamp(minimize, 0, 1))
end

local function MinimizeContainer(props)
	local state, setState = useState(false)
	local state2, setState2 = useState(0)

	if state then
		return createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			LayoutOrder = props.LayoutOrder,
			Size = UDim2.fromScale(1, 0)
		}, props.children)
	end

	local v = math.max(80, state2 * clampMinimize(props.Minimize)) -- inferred equivalent call

	return createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.None,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.new(1, 0, 0, v)
	}, {
		button = createElement(NewsButton, {
			AnchorPoint = vector2,
			Position = udim2,
			Size = udim,
			Color = Color3.fromRGB(0, 170, 255),
			Text = "View More",
			ZIndex = 3,
			Clicked = function()
				setState(true)
			end
		}),
		canvasGroup = createElement("CanvasGroup", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Size = UDim2.new(1, 0, 1, -80),
			ZIndex = 1
		}, {
			gradient = createElement("UIGradient", {
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.85, 0),
					NumberSequenceKeypoint.new(1, 1)
				})
			}),
			content = createElement("Frame", {
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 0),
				[Change.AbsoluteSize] = function(p)
					local y = p.AbsoluteSize.Y

					if y ~= state2 then
						setState2(y)
					end
				end
			}, props.children)
		})
	})
end

return memo(MinimizeContainer)