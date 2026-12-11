local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState

local function AvatarTowerTrollSpam(p)
	local state, setState = useState({})

	useEffect(function()
		local random = Random.new()
		local count = 0

		local thread = task.spawn(function()
			while true do
				count += 1
				local v = {
					id = count,
					position = UDim2.fromScale(random:NextNumber(0.1, 0.9), random:NextNumber(0.1, 0.9)),
					rotation = random:NextNumber(-25, 25),
					textSize = random:NextInteger(18, 42)
				}

				setState(function(p2)
					local clone = table.clone(p2)
					table.insert(clone, v)

					if #clone > 40 then
						table.remove(clone, 1)
					end

					return clone
				end)

				task.wait(0.25)
			end
		end)

		return function()
			task.cancel(thread)
		end
	end, {})

	local children = {}

	for _, v in state do
		children[`note{v.id}`] = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBlack,
			Position = v.position,
			Rotation = v.rotation,
			Size = UDim2.fromScale(0.45, 0),
			Text = p.message,
			TextColor3 = Color3.fromRGB(255, 40, 40),
			TextSize = v.textSize,
			TextStrokeTransparency = 0,
			TextWrapped = true
		})
	end

	return createElement("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, children)
end

return AvatarTowerTrollSpam