local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local parent = script.Parent.Parent.Parent
local controllers = parent.Controllers
local stores = parent.Stores
local Shared = ReplicatedStorage.Client.Interfaces.Stores.Shared
local Lobby = ReplicatedStorage.Client.Interfaces.Stores.Lobby
local Matchmaking = ReplicatedStorage.Client.Interfaces.Universal.Components.Matchmaking

local MatchmakingController = require(controllers.MatchmakingController)
local MatchmakingResultCard = require(Matchmaking.MatchmakingResultCard)
local MatchmakingResults = require(Matchmaking.MatchmakingResults)
local MatchmakingStatus = require(Matchmaking.MatchmakingStatus)
local MatchmakingStore = require(Lobby.MatchmakingStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local ScreenStore = require(Shared.ScreenStore)
local MatchmakingStates = require(Lobby.MatchmakingStates)
local ViewController = require(controllers.ViewController)
local Viewport = require(parent.Components.Viewport)
local useConfetti = require(ReplicatedStorage.Client.Interfaces.Hooks.useConfetti)

local createElement = React.createElement
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState

local v = {
	{ Amount = 40, Direction = Vector2.new(0.9, 0), Lifetime = 1, Force = 20 },
	{ Amount = 40, Direction = Vector2.new(-0.9, 0), Lifetime = 1, Force = 20 }
}

local v2 = {}

local function runRequest(fn)
	for i = 1, 5 do
		local success, result = pcall(fn)

		if success then
			return result
		end

		task.wait(i ^ 2 * 0.15)
	end

	return nil
end

local function getCharacter(userId: number)
	if v2[userId] then
		return v2[userId]
	end

	local v3 = runRequest(function()
		return Players:CreateHumanoidModelFromDescription(
			Players:GetHumanoidDescriptionFromUserId(userId),
			Enum.HumanoidRigType.R15
		)
	end)

	if not v3 then
		return nil
	end

	v3:WaitForChild("HumanoidRootPart", 5)
	v3:PivotTo(CFrame.new())
	v2[userId] = v3

	return v3
end

local function getCharacterSize(clone) -- 1 equivalent call inferred from this helper
	local humanoid = clone:FindFirstChildOfClass("Humanoid")

	if humanoid then
		return humanoid.HipHeight * 2
	end

	return clone:GetExtentsSize().Magnitude
end

local function PlayerAvatarViewport(p)
	local ref = useRef(nil)

	useEffect(function()
		local current = ref.current

		if not current then
			return
		end

		local v3 = true
		local clone = nil
		local v4 = Viewport.new(current)

		v4:Include("viewport_update", function(p2)
			if not clone then
				return
			end

			local absoluteSize = current.AbsoluteSize
			local v5 = math.max(absoluteSize.X, 1)
			local v6 = math.min(1, math.max(absoluteSize.Y, 1) / v5)

			p2.FieldOfView = 45

			local v7 = math.atan(math.tan((math.rad(p2.FieldOfView / 2))) * v6)
			local characterSize = getCharacterSize(clone) -- inferred equivalent call
			local v8

			if v7 > 0 then
				v8 = characterSize / math.sin(v7)
			else
				v8 = characterSize * 2
			end

			p2.CFrame = CFrame.Angles(0, 2.9670597283903604, 0) * CFrame.new(0, 0, v8)
		end)

		v4:Run()

		local thread = task.spawn(function()
			local character = getCharacter(p.userId)

			if not (v3 and character) then
				return
			end

			clone = character:Clone()
			clone:PivotTo(CFrame.new())
			v4:SetModel(clone)
		end)

		return function()
			v3 = false
			pcall(task.cancel, thread)

			if v4 then
				v4:Destroy()
			end

			if clone then
				clone:Destroy()
			end
		end
	end, { p.userId })

	return createElement("ViewportFrame", {
		Name = "PlayerPreview",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		ref = ref
	})
end

local function formatElapsed(p: number) -- 1 equivalent call inferred from this helper
	return string.format("%01d:%02d", math.floor(p / 60), (math.floor(p % 60)))
end

local function getResults(p) -- 1 equivalent call inferred from this helper
	return p and p.result or {}
end

local function Results(p)
	local children = {}

	for i, result in ipairs(p.results) do
		local session = result.Session or {}
		local userId = result.UserId or 1

		children[`{userId}:{i}`] = createElement(MatchmakingResultCard, {
			index = i,
			layoutOrder = i,
			title = `@{result.Name or "Player"}`,
			levelText = `Lv. {session.Level or 0}`,
			lossesText = tostring(session.Losses or 0),
			triumphsText = tostring(session.Triumphs or 0),
			playerPreview = createElement(PlayerAvatarViewport, { userId = userId }),
			towers = session.Towers
		})
	end

	return createElement(MatchmakingResults, {
		visible = #p.results > 0,
		screenSize = p.screenSize
	}, children)
end

local function MatchContainer()
	local v3 = ReactCharm.useSignalState(MatchmakingStore.getMatchState)
	local v4 = ReactCharm.useSignalState(MatchmakingStore.getSearch)
	local v5 = ReactCharm.useSignalState(ScreenStore.getState)
	local canClose = ReactCharm.useSignalState(MatchmakingStore.getCanCancel)
	local state, setState = useState(os.time)
	local v6, v7 = useConfetti(v)
	local ref = useRef(nil)
	local v8 = useRef(false)

	useEffect(function()
		local flag = true

		local thread = task.spawn(function()
			while flag do
				setState(os.time())
				task.wait(0.1)
			end
		end)

		return function()
			flag = false
			pcall(task.cancel, thread)
		end
	end, {})

	useEffect(function()
		if v6.current and ref.current then
			v6.current.Parent = ref.current
		end
	end, { v6, ref })

	useEffect(function()
		if v3 == MatchmakingStates.MATCHED and v8.current then
			v7()
		end

		v8.current = v3 == MatchmakingStates.SEARCHING
	end, { v3 })
	local results = getResults(v4) -- inferred equivalent call
	local v9 = math.max(0, state - (v4.started or state))
	local v10 = v3 == MatchmakingStates.MATCHED

	local visible = not (v10 and v5.isMobile and #results > 0) and v10

	return createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Visible = v10
	}, {
		Status = createElement(MatchmakingStatus, {
			visible = visible,
			title = "GAME FOUND!",
			text = formatElapsed(v9), -- inferred equivalent call
			completed = v10,
			canClose = canClose,
			onClose = function()
				MatchmakingController:cancelMatchmaking()
			end
		}, {
			Confetti = createElement("Frame", {
				Name = "Confetti",
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				ref = ref
			})
		}),
		Results = createElement(Results, {
			results = not v10 and {} or results,
			screenSize = v5.screenSize
		})
	})
end

return function(_)
	ViewController:init()
	MatchmakingController:init()

	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromScale(1, 1)

	local root = ReactRoblox.createRoot(frame)
	root:render(createElement(MatchContainer))

	frame.Destroying:Once(function()
		root:unmount()
	end)

	return frame
end