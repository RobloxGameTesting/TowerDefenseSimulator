local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Client.Interfaces.Hooks.useDispatchTracker)

RunService:IsRunning()

local v = { 19004289, 49601674, 16983447, 11643 }
local _ = v[math.random(1, #v)]

local createElement = React.createElement
local useRef = React.useRef
local useEffect = React.useEffect
local useMemo = React.useMemo
local useState = React.useState

local v2 = {}

local function getCacheKey(userId: number, p) -- 3 equivalent calls inferred from this helper
	if p then
		return `{userId}:{p.Name}`
	end

	return userId
end

Players.PlayerRemoving:Connect(function(player)
	v2[player.UserId] = nil
	local cacheKey = getCacheKey(player.UserId, Enum.HumanoidRigType.R15) -- inferred equivalent call
	v2[cacheKey] = nil
	local cacheKey2 = getCacheKey(player.UserId, Enum.HumanoidRigType.R6) -- inferred equivalent call
	v2[cacheKey2] = nil
end)

local function Player(props)
	local ref = useRef(nil)

	local userId = props.userId or Players.LocalPlayer.UserId
	local rigType = props.rigType
	local cacheKey = getCacheKey(userId, rigType) -- inferred equivalent call
	local onPlayerCharacter = props.onPlayerCharacter
	local origin = props.origin

	local animationId = props.animationId
	local useWorldModel = props.useWorldModel ~= false

	local state, setState = useState(nil)

	local v3 = userId and math.max(1, userId)

	useEffect(function()
		local v4 = nil
		local v5 = true

		task.spawn(function()
			if not v2[cacheKey] then
				local parent

				if rigType then
					parent = Players:CreateHumanoidModelFromDescription(
						Players:GetHumanoidDescriptionFromUserId(v3),
						rigType
					)
				else
					parent = Players:CreateHumanoidModelFromUserId(v3)
				end

				parent.HumanoidRootPart.Anchored = true

				Create("ObjectValue", { Name = "PlayingTrack", Value = nil, Parent = parent })

				if parent:FindFirstChild("Animate") then
					parent.Animate:Destroy()
				end

				if parent:FindFirstChild("Health") then
					parent.Health:Destroy()
				end

				v2[cacheKey] = parent
			end

			if not v5 then
				return
			end

			local clone = v2[cacheKey]:Clone()
			v4 = clone

			setState(clone)

			if onPlayerCharacter then
				onPlayerCharacter(clone)
			end
		end)

		return function()
			v5 = false

			if v4 then
				v4:Destroy()
			end
		end
	end, { cacheKey })

	useEffect(function()
		if RunService:IsRunning() then
			return
		end

		local formatted = `UPDATE_CHARACTERS_{HttpService:GenerateGUID(false)}`

		RunService:BindToRenderStep(formatted, Enum.RenderPriority.First.Value, function(p: number)
			if state and state:FindFirstChild("Humanoid") then
				state.Humanoid.Animator:StepAnimations(p)
			end
		end)

		return function()
			RunService:UnbindFromRenderStep(formatted)
		end
	end, { state })

	useEffect(function()
		if state and origin then
			if useWorldModel then
				state.HumanoidRootPart.CFrame = origin
			else
				state:PivotTo(origin)
			end
		end
	end, { state, useWorldModel, origin })

	useEffect(function()
		if ref.current and state then
			state.Parent = ref.current
		end
	end, { state, useWorldModel, ref })

	useEffect(function()
		if not (animationId and state) then
			return
		end

		local track = nil
		local create = Create("Animation", { AnimationId = `rbxassetid://{animationId}` })

		local function updateAnimation() -- 1 equivalent call inferred from this helper
			if not state:IsDescendantOf(game) or track then
				return
			end

			track = state.Humanoid:LoadAnimation(create)
			track:Play()

			state.PlayingTrack.Value = track
		end

		local ancestryChangedConnection = state.AncestryChanged:Connect(function()
			if state:IsDescendantOf(game) then
				if track then
					return
				end

				track = state.Humanoid:LoadAnimation(create)
				track:Play()

				state.PlayingTrack.Value = track
			end
		end)
		updateAnimation() -- inferred equivalent call
		return function()
			if ancestryChangedConnection.Connected then
				ancestryChangedConnection:Disconnect()
			end

			create:Destroy()

			if track then
				track:Stop()
			end
		end
	end, { state, animationId })

	return createElement(useWorldModel and "WorldModel" or "Model", { ref = ref }, {
		children = createElement(React.Fragment, {}, props.children or {})
	})
end

return Player