local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local VoteGame = require(script.Parent.VoteGame)

local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState

local function fn()
	local state, setState = useState({})
	local players = { 11643, 49601674, 19004289, 16983447 }

	useEffect(function()
		local random = Random.new()
		local flag = true
		local thread = task.spawn(function()
			while flag do
				task.wait(random:NextInteger(1, 2))

				setState(function()
					local result = {}

					for _ = 1, random:NextInteger(1, 4) do
						local v = players[random:NextInteger(1, #players)]

						if not table.find(result, v) then
							table.insert(result, v)
						end
					end

					print(result)

					return result
				end)
			end
		end)

		return function()
			flag = false
			task.cancel(thread)
		end
	end, {})

	return createElement(VoteGame, {
		maxVotes = 4,
		hasVoted = true,
		title = "Wave Vote",
		text = "NOT READY",
		players = players,
		votedPlayers = state
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(fn))

	return function()
		root:unmount()
	end
end