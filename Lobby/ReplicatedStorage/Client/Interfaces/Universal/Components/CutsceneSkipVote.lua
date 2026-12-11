local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Button = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Inventory.Button)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement
local memo = React.memo
local useEffect = React.useEffect
local useState = React.useState

local function CutsceneSkipVote(props)
	local visible = props.visible ~= false
	local holdTime = math.max(props.holdDuration or 1.25, 0.1)
	local state, setState = useState(false)
	local hasVoted = props.hasVoted or state

	useEffect(function()
		if not visible then
			setState(false)
		end
	end, { visible })

	if not visible then
		return nil
	end

	local v = math.max(props.requiredVotes, 1)
	local v2 = math.clamp(props.votes, 0, v)

	local v3 = { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }

	local v4 = {
		anchorPoint = Vector2.new(0, 1),
		automaticSize = Enum.AutomaticSize.None,
		btnHoverScale = 20,
		color = 0,
		dontScale = true,
		dontUseRatio = true,
		holdTime = 0,
		position = 0,
		size = 0,
		text = 0,
		textSize = 18,
		onClick = 0
	}
	local color

	if hasVoted then
		color = Color3.fromRGB(33, 111, 42)
	else
		color = Color3.fromRGB(80, 255, 86)
	end

	v4.color = color

	if hasVoted then
		holdTime = nil
	end

	v4.holdTime = holdTime
	v4.position = UDim2.new(0, 28, 1, -28)
	v4.size = UDim2.fromOffset(280, 52)
	v4.text = `{hasVoted and "VOTED TO SKIP" or "HOLD TO SKIP"}  {v2}/{v}`

	function v4.onClick()
		if hasVoted then
			return
		end

		setState(true)
		props.onVote()
	end

	return createElement("Frame", v3, { button = createElement(Button, v4) })
end

return memo(CutsceneSkipVote)