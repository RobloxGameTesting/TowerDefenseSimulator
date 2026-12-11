local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CutsceneSkipVote = require(script.Parent.CutsceneSkipVote)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState

local function CutsceneSkipVoteStory(p)
	local state, setState = useState(false)

	useEffect(function()
		setState(false)
	end, { p.controls.hasVoted, p.controls.requiredVotes, p.controls.votes })

	local hasVoted = p.controls.hasVoted or state
	local votes = math.min(p.controls.votes + (state and not p.controls.hasVoted and 1 or 0), p.controls.requiredVotes)

	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(12, 16, 24),
		Size = UDim2.fromScale(1, 1)
	}, {
		skipVote = createElement(CutsceneSkipVote, {
			hasVoted = hasVoted,
			onVote = function()
				setState(true)
			end,
			requiredVotes = p.controls.requiredVotes,
			visible = true,
			votes = votes
		})
	})
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = { hasVoted = false, requiredVotes = 3, votes = 1 },
	story = CutsceneSkipVoteStory
}