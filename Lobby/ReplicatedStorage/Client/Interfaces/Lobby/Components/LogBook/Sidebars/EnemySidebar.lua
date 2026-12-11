local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
require(ReplicatedStorage.Shared.Modules.SharedUniversalFunctions)
local useContentEnemy = require(ReplicatedStorage.Client.Interfaces.Hooks.useContentEnemy)
local useEnemyModel = require(ReplicatedStorage.Client.Interfaces.Hooks.useEnemyModel)

local memo = React.memo
local createElement = React.createElement
local useEffect = React.useEffect
local useRef = React.useRef

local function getWalkAnimation(animations)
	local logbookCustomWalk = animations:FindFirstChild("LogbookCustomWalk") or animations:FindFirstChild("Walk")

	if not logbookCustomWalk then
		return nil
	end

	if logbookCustomWalk:IsA("Folder") then
		local animations2 = {}

		for _, animation in logbookCustomWalk:GetChildren() do
			if animation:IsA("Animation") then
				table.insert(animations2, animation)
			end
		end

		if #animations2 == 0 then
			return nil
		end

		return animations2[math.random(1, #animations2)]
	elseif logbookCustomWalk:IsA("Animation") then
		return logbookCustomWalk
	else
		return nil
	end
end

local function EnemySideBar(props)
	local ref = useRef(nil)
	local v = useRef(nil)
	local v2 = useRef(nil)

	local transparency = props.transparency
	local setIsLoading = props.setIsLoading

	local selectedEnemy = props.selectedEnemy
	local name = selectedEnemy.name
	local legacy = selectedEnemy.legacy == true

	local v3 = useEnemyModel(name, legacy)
	local v4 = useContentEnemy(selectedEnemy)

	useEffect(function()
		local track = nil
		local heartbeatConnection = nil
		local clone = nil

		local thread = task.spawn(function()
			setIsLoading(true)

			if not (v3 and ref.current and v.current) then
				setIsLoading(false)
				return
			end

			if not v2.current then
				local clone2 = ReplicatedStorage.Assets.Models.EnemyPreview:Clone()
				clone2.Parent = ref.current

				v2.current = clone2
			end

			setIsLoading(false)

			clone = v3:Clone()
			clone:RemoveTag("ENEMY_STREAM")
			clone:RemoveTag("LEGACYENEMY_STREAM")
			clone.Parent = ref.current

			local extentsSize = clone:GetExtentsSize()
			local primaryPart = clone.PrimaryPart or clone:FindFirstChildWhichIsA("BasePart", true)

			local v5 = extentsSize.Magnitude / 1.2 / 0.5773502691896257

			v.current.FieldOfView = 50
			clone:PivotTo(CFrame.new(0, 0, -v5) * CFrame.Angles(0, 3.141592653589793, 0))

			local vector3 = Vector3.new(-2, extentsSize.Y / 2, 0)
			v.current.CFrame = CFrame.new(vector3, not primaryPart and Vector3.new(0, 0, 0) or primaryPart.Position)

			local ground = v2.current:FindFirstChild("Ground")
			local node = primaryPart and primaryPart:FindFirstChild("Node")

			if ground and ground:IsA("BasePart") and node and node:IsA("Attachment") then
				ground.Position = node.WorldPosition
			end

			local animationController = clone:FindFirstChild("AnimationController")
			local animations = clone:FindFirstChild("Animations")
			local speed = tonumber(v4 and v4.Speed) or 0

			if animations and animationController then
				local v6 = animationController:FindFirstChild("Animator")

				if not v6 then
					v6 = Instance.new("Animator")
					v6.Parent = animationController
				end

				local walkAnimation = getWalkAnimation(animations)

				if walkAnimation then
					track = v6:LoadAnimation(walkAnimation)

					local lastTime = os.clock()

					while track.Length == 0 and os.clock() - lastTime < 2 do
						task.wait()
					end

					local speed2 = walkAnimation:GetAttribute("Speed") or 1

					track:Play(0)

					if track.Length > 0 and speed > 0 then
						local v7 = speed / (track.Length * 2.7) * speed2
						track:AdjustSpeed(v7)
					end
				end

				local total = 0
				heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
					if not (v2.current and v2.current.Parent) then
						return
					end

					total += dt * 20

					local ground2 = v2.current:FindFirstChild("Ground")
					local texture = ground2 and ground2:FindFirstChild("Texture")

					if texture and texture:IsA("Texture") and speed > 0 then
						texture.OffsetStudsV -= speed * dt
					end

					if not RunService:IsRunning() then
						v6:StepAnimations(dt)
					end
				end)
			end
		end)

		return function()
			setIsLoading(true)

			if thread then
				task.cancel(thread)
			end

			if heartbeatConnection then
				heartbeatConnection:Disconnect()
				heartbeatConnection = nil
			end

			if track then
				track:Destroy()
			end

			if clone then
				clone:Destroy()
			end
		end
	end, { v3, v4 })

	useEffect(function()
		if not ref.current or v2.current then
			return
		end

		local clone = ReplicatedStorage.Assets.Models.EnemyPreview:Clone()
		clone.Parent = ref.current

		v2.current = clone
	end, { ref })

	return createElement("ViewportFrame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(16, 21, 30),
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -16, 1, -16),
		CurrentCamera = v,
		ImageTransparency = transparency
	}, {
		uICorner1 = createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
		worldModel = props.selectedEnemy and createElement("WorldModel", { ref = ref }),
		camera = createElement("Camera", { ref = v, CFrame = CFrame.new(0, 1, 0) })
	})
end

return memo(EnemySideBar)