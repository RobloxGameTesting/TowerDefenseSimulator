local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local CurrentCamera = workspace.CurrentCamera

local CameraPan = require(ReplicatedStorage.Client.Controllers.Lobby.SkillTreeController.CameraPan)
local Charm = require(ReplicatedStorage.Packages.Charm)
local CharmUtil = require(ReplicatedStorage.Shared.Modules.CharmUtil)
local Comma = require(ReplicatedStorage.Shared.UI.Comma)
local GlowButton = require(ReplicatedStorage.Client.Interfaces.Components.GlowButton)
local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local ParticleEmitter = require(ReplicatedStorage.Client.Interfaces.Components.ParticleEmitter)
local ProductInfoCache = require(ReplicatedStorage.Shared.Modules.ProductInfoCache)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local SkillInfo = require(ReplicatedStorage.Client.Interfaces.Game.Components.SkillInfo)
local SkillReset = require(ReplicatedStorage.Client.Interfaces.Game.Components.SkillReset)
local SkillTree = require(ReplicatedStorage.Client.Controllers.Lobby.SkillTreeController.SkillTree)
local Skills = require(ReplicatedStorage.Shared.Data.Skills)
local Tooltip = require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)

local useAtomBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useAtomBinding)
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)

local useSpring = ReactFlow.useSpring
local memo = React.memo
local createElement = React.createElement
local useState = React.useState
local joinBindings = React.joinBindings
local useBinding = React.useBinding
local useEffect = React.useEffect
local useMemo = React.useMemo

local untracked = Charm.untracked
local v = utf8.char(57346)

local function len(skillData) -- 1 equivalent call inferred from this helper
	local count = 0

	for _, _ in skillData do
		count += 1
	end

	return count
end

local function SkillTreeWindow(props)
	local skillData = props.SkillData
	local v2, _ = useBinding(false)
	local state, _ = useState(false)
	local currentLevel, v3 = useBinding(-1)
	local state2, setState = useState(false)
	local state3, setState2 = useState(false)
	local state4, setState3 = useState(nil)
	local v4, v5 = useBinding("NO DESCRIPTION")
	local skillComparison, v6 = useBinding("UNSET COMPARISON")
	local skillPriceNumber, v7 = useBinding(0)
	local skillPointCost2, v8 = useBinding(0)
	local v9, v10 = useBinding(Vector2.zero)
	local v11, _ = useBinding(Vector2.new(1, 0))
	local cameraZoomOffset = useAtomBinding(CameraPan.Atoms.CameraZoomOffset)
	local v12 = useAtomBinding(props.SelectedTile)
	local state5, setState4 = useState(false)
	local state6, setState5 = useState(nil)

	local v13 = useMemo(function(): boolean
		return len(skillData) > 0 -- inferred equivalent call
	end, { skillData })

	useEffect(function()
		local buyAllTowerLevelsProductId = props.BuyAllTowerLevelsProductId

		if type(buyAllTowerLevelsProductId) == "number" and not (buyAllTowerLevelsProductId <= 0) then
			local v14 = ProductInfoCache.getProductInfo(buyAllTowerLevelsProductId, Enum.InfoType.Product):andThen(function(p)
				setState5(p.PriceInRobux)
			end):catch(function()
				setState5(nil)
			end)

			return function()
				v14:cancel()
			end
		end

		setState5(nil)
	end, { props.BuyAllTowerLevelsProductId })

	local scale, v14 = useSpring({ start = 1, speed = 25, damper = 0.5 })

	local function getPriceNumber(hexTileFromMesh) -- 2 equivalent calls inferred from this helper
		local skillData2 = hexTileFromMesh.SkillData or Skills.nodes[hexTileFromMesh.SkillEnum]

		if props.Mode == "Research" or skillData2.mode == "Research" then
			return skillData2.requiredTowerLevel or 0
		end

		return (math.floor(skillData2.costPerLevel(currentLevel:getValue() + 1).amount))
	end

	local function getSkillPointCost(hexTileFromMesh) -- 2 equivalent calls inferred from this helper
		local skillData2 = hexTileFromMesh.SkillData or Skills.nodes[hexTileFromMesh.SkillEnum]

		if props.Mode == "Research" or skillData2.mode == "Research" then
			return 0
		end

		return (math.floor(skillData2.costPerLevel(currentLevel:getValue() + 1).amount))
	end

	local function getComparison(hexTileFromMesh)
		local skillData2 = hexTileFromMesh.SkillData or Skills.nodes[hexTileFromMesh.SkillEnum]
		local value = currentLevel:getValue()

		if props.Mode == "Research" or skillData2.mode == "Research" then
			if (skillData2.skillLevelCap or 1) <= value then
				return "UNLOCKED"
			end

			local requiredTowerLevel = skillData2.requiredTowerLevel or 1

			return `Tower Level {math.floor((math.clamp(untracked(hexTileFromMesh.Atoms.LevelsNeeded), 0, requiredTowerLevel)))}/{requiredTowerLevel}`
		end

		if skillData2.skillLevelCap <= value then
			return "MAXED OUT"
		end

		if value > 0 then
			return skillData2.displayText(skillData2.valuePerLevel(value)) .. "  →  <b><font color=\"#fff344\">" .. skillData2.displayText(skillData2.valuePerLevel(value + 1)) .. "</font></b>"
		end

		return "UNLOCK"
	end

	local function getDescription(hexTileFromMesh)
		local skillData2 = hexTileFromMesh.SkillData or Skills.nodes[hexTileFromMesh.SkillEnum]
		local value = currentLevel:getValue()

		if typeof(skillData2.description) == "function" then
			return skillData2:description(value)
		end

		return skillData2.description or "NO DESCRIPTION"
	end

	local renderSteppedConnection = nil
	useReactBindings(function(instance)
		local hexTileFromMesh = SkillTree:GetHexTileFromMesh(instance)

		if not hexTileFromMesh then
			setState2(true)
			return
		end

		setState2(untracked(hexTileFromMesh.Atoms.IsSelected) == nil)
		setState3(hexTileFromMesh.SkillEnum)
		v3(untracked(hexTileFromMesh.Atoms.Level))
		setState(untracked(hexTileFromMesh.Atoms.IsMaxedOut))
		v5(getDescription(hexTileFromMesh))
		v6(getComparison(hexTileFromMesh))
		local priceNumber = getPriceNumber(hexTileFromMesh) -- inferred equivalent call
		local skillPointCost = getSkillPointCost(hexTileFromMesh) -- inferred equivalent call
		v7(priceNumber)
		v8(skillPointCost)

		hexTileFromMesh:SetSkillPriceNumber(priceNumber)
		hexTileFromMesh:SetSkillPointCost(skillPointCost)

		if renderSteppedConnection then
			renderSteppedConnection:Disconnect()
			renderSteppedConnection = nil
		end

		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			if instance and CurrentCamera then
				local v15 = instance.Position + Vector3.new(0, 2, 0)
				local v16 = CFrame.new(v15) * CFrame.Angles(0, 0, 0)
				local objectSpace = instance.CFrame:ToObjectSpace(v16)

				instance.CenterAttachment.CFrame = objectSpace

				local worldToScreenPoint, v17 = CurrentCamera:WorldToScreenPoint(instance.CenterAttachment.PromptAttachment.WorldPosition)

				if v17 then
					v10((Vector2.new(worldToScreenPoint.X, worldToScreenPoint.Y)))
				end

				setState4(v17)
			end
		end)

		return CharmUtil.watch(hexTileFromMesh.Atoms.Level, function(p)
			v3(p)
		end), CharmUtil.watch(hexTileFromMesh.Atoms.IsMaxedOut, function(p)
			setState(p)
		end), CharmUtil.watch(hexTileFromMesh.Atoms.LevelsNeeded, function()
			v6(getComparison(hexTileFromMesh))
		end), function()
			renderSteppedConnection:Disconnect()
			renderSteppedConnection = nil
		end
	end, { v12 })

	useReactBindings(function(_)
		if not v12:getValue() then
			return
		end

		local hexTileFromMesh = SkillTree:GetHexTileFromMesh(v12:getValue())

		if not hexTileFromMesh then
			return
		end

		setState(untracked(hexTileFromMesh.Atoms.IsMaxedOut))
		v5(getDescription(hexTileFromMesh))
		v6(getComparison(hexTileFromMesh))
		local priceNumber = getPriceNumber(hexTileFromMesh) -- inferred equivalent call
		local skillPointCost = getSkillPointCost(hexTileFromMesh) -- inferred equivalent call
		v7(priceNumber)
		v8(skillPointCost)

		hexTileFromMesh:SetSkillPriceNumber(priceNumber)
		hexTileFromMesh:SetSkillPointCost(skillPointCost)
	end, { currentLevel })

	useReactBindings(function(p)
		local function mapZoomToScale(p2) -- 1 equivalent call inferred from this helper
			local MIN_ZOOM = CameraPan.Constants.MIN_ZOOM
			local MAX_ZOOM = CameraPan.Constants.MAX_ZOOM

			return math.clamp((p2 - MIN_ZOOM) / (MAX_ZOOM - MIN_ZOOM), 0, 1) * -0.75 + 1.5
		end

		v14({ target = mapZoomToScale(p) }) -- inferred equivalent call
	end, { cameraZoomOffset })

	local touchEnabled = UserInputService.TouchEnabled

	local v15 = {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Visible = props.Visible
	}
	local children = {
		Emitter = React.createElement(ParticleEmitter, {
			enabled = false,
			Size = UDim2.fromScale(0.1, 0.1),
			particleSize = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) }),
			lifeTime = NumberRange.new(0.5, 0.8),
			acceleration = Vector2.new(0, 0),
			drag = 5,
			rate = 50,
			speed = NumberRange.new(10, 20),
			spreadAngle = NumberRange.new(0, 360),
			rotation = NumberRange.new(-180, 180),
			rotSpeed = NumberRange.new(-45, 45),
			transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }),
			point = true,
			texture = typeof(Icons.SkillPoints) == "number" and `rbxassetid://{Icons.SkillPoints}` or Icons.SkillPoints
		}),
		Tooltip = 0,
		SkillInfo = 0,
		SkillReset = 0,
		GlowButton = 0,
		ResetButton = 0,
		BuyAllTowerLevelsButton = 0,
		BackgroundGradient = 0
	}
	local tooltip

	if not (v2 or touchEnabled and not state) then
		tooltip = createElement(Tooltip, {
			Name = "SkillTreeTooltip",
			Subject = v4,
			Header = "NO NAME",
			Icon = "rbxassetid://0"
		})
	end

	children.Tooltip = tooltip
	local skillInfo

	if not (state3 or not state5) then
		skillInfo = createElement(SkillInfo, {
			SkillEnum = state4,
			SkillData = state4 and SkillTree:GetSkillDataForNode(state4),
			Mode = props.Mode,
			CurrentLevel = currentLevel,
			MaxedOut = state2,
			Clicked = props.onPurchaseSkill,
			SkillDescription = v4,
			SkillComparison = skillComparison,
			SkillPriceNumber = skillPriceNumber,
			SkillPointCost = skillPointCost2,
			SkillPoints = props.userSkillPoints or 0,
			CameraZoomOffset = cameraZoomOffset,
			Scale = scale,
			Position = joinBindings({ v11, v9 }):map(function(list)
				local _, v16 = unpack(list)

				return UDim2.fromOffset(v16.X, v16.Y)
			end)
		})
	end

	children.SkillInfo = skillInfo
	local skillReset

	if v13 and props.ShowResetButton ~= false then
		skillReset = createElement(SkillReset, {
			Visible = props.ResetWindowVisible,
			ExitCallback = props.setResetWindowClosed,
			PurchaseCallback = props.onRefundSkills,
			refundCost = props.refundCost,
			refundSkillPoints = props.refundSkillPoints,
			userSkillPoints = props.userSkillPoints,
			setHideSkillInfo = setState2
		})
	end

	children.SkillReset = skillReset

	children.GlowButton = createElement(GlowButton, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 0.925),
		Size = UDim2.new(0.05, 74, 0.025, 30),
		text = "EXIT",
		clicked = props.exitClicked,
		color = Color3.fromRGB(255, 60, 60)
	}, {})
	local resetButton

	if v13 and props.ShowResetButton ~= false then
		resetButton = createElement(GlowButton, {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 40, 1, -40),
			Size = UDim2.new(0.05, 120, 0.025, 30),
			text = "RESET SKILLS",
			clicked = props.resetClicked,
			color = Color3.fromRGB(141, 141, 141)
		}, {
			title = createElement("TextLabel", {
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 0.999,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.ExtraBold,
					Enum.FontStyle.Normal
				),
				Position = UDim2.new(0.5, 0, 0, -20),
				AnchorPoint = Vector2.new(0.5, 1),
				Size = UDim2.fromScale(1, 0.5),
				Text = "Skills Reset",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				Visible = false,
				LayoutOrder = 2
			})
		})
	end

	children.ResetButton = resetButton
	local buyAllTowerLevelsButton

	if props.Mode == "Research" and props.ShowBuyAllTowerLevelsButton ~= false then
		buyAllTowerLevelsButton = createElement(GlowButton, {
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -40, 1, -40),
			Size = UDim2.new(0.05, 220, 0.025, 30),
			text = not state6 and "BUY ALL LEVELS" or `BUY ALL LEVELS {v} {Comma(state6)}`,
			clicked = props.onBuyAllTowerLevels,
			color = Color3.fromRGB(80, 255, 83)
		}, {})
	end

	children.BuyAllTowerLevelsButton = buyAllTowerLevelsButton

	children.BackgroundGradient = createElement("Frame", {
		Size = UDim2.fromScale(1, 0.25),
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0,
		ZIndex = -1,
		Visible = props.Visible
	}, {
		UIGradient = createElement("UIGradient", {
			Rotation = -90,
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
		})
	})
	return createElement("Frame", v15, children)
end

return memo(SkillTreeWindow)