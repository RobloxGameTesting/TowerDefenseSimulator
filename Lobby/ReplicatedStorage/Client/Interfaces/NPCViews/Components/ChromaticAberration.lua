local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local React = require(ReplicatedStorage.Shared.UI.React)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local createElement = React.createElement
local memo = React.memo
local useRef = React.useRef
local useEffect = React.useEffect

local v = { Color3.fromRGB(0, 0, 255), Color3.fromRGB(255, 0, 0), Color3.fromRGB(0, 255, 0) }

local function viewportComponent(props)
	local ref = useRef(nil)
	local position, v2 = React.useBinding(UDim2.fromScale(0.5, 0.5))
	local v3, v4 = React.useBinding(0)

	useEffect(function()
		local v5 = Maid.new()

		if props.data.enabled then
			local v6 = 1

			v5:Mark(RunService.Heartbeat:Connect(function(dt)
				local v7 = os.clock() * (props.data.frequency * props.data.percent:getValue())

				local v8 = math.noise((v7 + props.offset) * props.data.amplitude)
				local v9 = math.noise((v7 + props.offset + 1000) * props.data.amplitude)

				local v10 = v8 * props.data.percent:getValue()
				local v11 = v9 * props.data.percent:getValue()

				v6 = math.lerp(v6, 1 - props.data.percent:getValue(), dt * 10)

				v4(v6)

				v2(UDim2.fromScale(0.5 + v10 * props.data.mult, 0.5 + v11 * props.data.mult))
			end))
		end

		return function()
			v5:Sweep()
		end
	end, { props.data })

	useEffect(function()
		local v5 = Maid.new()

		if ref.current then
			for _, object in props.data.objects do
				local animationController = object:FindFirstChild("AnimationController")

				if not animationController then
					continue
				end

				local playingAnimationTracks = animationController.Animator:GetPlayingAnimationTracks()
				local playingAnimationTracks2 = {}

				for _, playingAnimationTrack in playingAnimationTracks do
					if playingAnimationTrack.Name == props.data.animationPlaying then
						table.insert(playingAnimationTracks2, playingAnimationTrack)
					end
				end

				if #playingAnimationTracks2 == 0 then
					return
				end

				local clone = object:Clone()
				local track = clone.AnimationController.Animator:LoadAnimation(playingAnimationTracks2[1].Animation)

				local v6 = playingAnimationTracks2[1]

				v5:Mark(task.spawn(function()
					track:Play(0)
					track:AdjustSpeed(0)

					v5:Mark(RunService.Heartbeat:Connect(function(dt)
						if not RunService:IsRunning() then
							ref.current.WorldModel:StepPhysics(dt)
						end

						track.TimePosition = v6.TimePosition
					end))
				end))

				clone.Parent = ref.current.WorldModel
			end
		end

		return function()
			warn("i cleaned up")
			v5:Sweep()
		end
	end, { ref })

	local v5 = useTransparencyModifier(v3)

	return createElement("ViewportFrame", {
		Size = UDim2.fromScale(1, 1),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = position,
		BackgroundTransparency = 1,
		CurrentCamera = props.camera,
		LightColor = Color3.new(1, 1, 1),
		Ambient = Color3.new(1, 1, 1),
		ImageColor3 = props.color,
		ref = ref,
		ZIndex = props.zindex,
		ImageTransparency = v5(0.56)
	}, {
		WorldModel = createElement("WorldModel", {}, {})
	})
end

local function ChromaticAberration(p)
	local children = {}

	for k, color in v do
		children[k] = createElement(viewportComponent, {
			camera = workspace.CurrentCamera,
			data = p,
			color = color,
			offset = math.random() * 1000,
			zindex = 3 - k
		})
	end

	return createElement(
		"Frame",
		{
			Size = UDim2.fromScale(1, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundTransparency = 1
		},
		children
	)
end

return memo(ChromaticAberration)