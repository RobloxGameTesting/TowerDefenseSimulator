local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Dependencies = require(script.Parent.Parent.Dependencies)
local react = Dependencies.get("React")
local charm = Dependencies.get("Charm")
local promise = Dependencies.get("Promise")
local trove = Dependencies.get("Trove")

local AssetUtils = require(script.Parent.Parent.AssetUtils)
local Atoms = require(script.Parent.Parent.Atoms)
local Commands = require(script.Parent.Parent.Commands)
local Config = require(script.Parent.Parent.Config)
local Graph = require(script.Parent.Parent.Graph)
local TemplateString = require(script.Parent.Parent.TemplateString)
require(script.Parent.Parent.Types)

local DialogInteractionText = require(script.Parent.DialogInteractionText)
local DialogResponse = require(script.Parent.DialogResponse)
local DialogWindow = require(script.Parent.DialogWindow)
local useAtom = require(script.Parent.useAtom)

local createElement = react.createElement
local useEffect = react.useEffect
local useRef = react.useRef
local useState = react.useState

local Pacing = Config.Pacing

local vector2 = Vector2.new(1360, 260)
local vector2_2 = Vector2.new(560, 260)

local function estimateReadTime(list: string) -- 3 equivalent calls inferred from this helper
	return (math.clamp(
		(utf8.len(list) or #list) / Pacing.CharactersPerSecond,
		Pacing.PromptReadTimeMin,
		Pacing.PromptReadTimeMax
	))
end

local function formatText(p: string) -- 5 equivalent calls inferred from this helper
	local parentModule = require(script.Parent.Parent)
	local v = parentModule._getConfig and parentModule._getConfig()
	local templateContext = v and v.templateContext

	if templateContext then
		return TemplateString.format(p, templateContext)
	end

	return p
end

local function ActiveDialogOverlay(props)
	if #props.choices == 0 then
		return nil
	end

	local children = {
		Layout = createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 4),
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center
		})
	}

	for k, choice in props.choices do
		children[`Choice_{k}`] = createElement(DialogInteractionText, {
			layoutOrder = k,
			text = choice.text,
			isHighlighted = k == props.highlightedIndex,
			onActivated = function()
				props.onChoose(choice.index)
			end
		})
	end

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1
	}, children)
end

local function DialogApp()
	local v = useAtom(Atoms.currentNpcId)
	local v2 = useRef(nil)

	local get, set = react.useBinding("")
	local current = useRef(charm.atom(false)).current
	local current2 = useRef(charm.atom(false)).current

	local get2, set2 = react.useBinding("")
	local current3 = useRef(charm.atom(false)).current

	local state, setState = useState({})
	local state2, setState2 = useState(1)
	local v3 = useRef(nil)
	local v4 = useRef({})
	local v5 = useRef(1)

	local state3, setState3 = useState(nil)
	local state4, setState4 = useState(nil)
	local state5, setState5 = useState("")
	local state6, setState6 = useState(nil)

	local v6 = useRef(nil)

	local function waitForAdvance(p): boolean
		if p.isCancelled() then
			return false
		end

		local v7 = false
		promise.new(function(callback)
			function v6.current()
				if not v7 then
					v7 = true
					callback()
				end
			end
		end):await()

		v6.current = nil
		return not p.isCancelled()
	end

	local function waitForAdvanceOrTimeout(p, duration: number): boolean
		if p.isCancelled() then
			return false
		end

		local v7 = false
		promise.new(function(callback)
			local function finish()
				if not v7 then
					v7 = true
					callback()
				end
			end

			v6.current = finish
			task.delay(duration, finish)
		end):await()

		v6.current = nil
		return not p.isCancelled()
	end

	local function waitForChoice(p, current4)
		if p.isCancelled() then
			return nil
		end

		setState(current4)
		v4.current = current4
		setState2(1)
		v5.current = 1

		local v7 = nil
		promise.new(function(callback)
			function v3.current(p2: number)
				v7 = p2
				callback()
			end
		end):await()

		v3.current = nil
		setState({})
		v4.current = {}
		return if not (p.isCancelled() or v7 == -1) then v7 else nil
	end

	local fn

	local function showChosenResponseAndContinue(data, p: number, p2)
		local node = data.nodes[p]

		if not node then
			return
		end

		local nodeTextValues = AssetUtils.getNodeTextValues(data, node)

		if #nodeTextValues > 0 then
			local v7 = formatText(nodeTextValues[1]) -- inferred equivalent call
			set2(v7)
			current3(true)
			task.wait(Pacing.ResponseChoiceLinger)
			current3(false)
		end

		if p2.isCancelled() then
			return
		end

		local graphNextNodeId = AssetUtils.getGraphNextNodeId(data, p)

		if graphNextNodeId then
			fn(data, graphNextNodeId, p2)
		end
	end

	fn = function(data, p: number, p2)
		if p2.isCancelled() then
			return
		end

		local node = data.nodes[p]

		if not node then
			return
		end

		if node.t == "root" then
			if node.out and #node.out > 0 then
				fn(data, node.out[1], p2)
			end
		elseif node.t == "prompt" then
			local nodeTextValues = AssetUtils.getNodeTextValues(data, node)
			current2(true)

			local v7 = {}

			for _, v8 in node.out or {} do
				local node2 = data.nodes[v8]

				if node2 and node2.t == "response" then
					table.insert(v7, v8)
				end
			end

			local graphNextNodeId = AssetUtils.getGraphNextNodeId(data, p)
			local v8

			if #v7 == 0 then
				v8 = graphNextNodeId == nil
			else
				v8 = false
			end

			for k, nodeTextValue in nodeTextValues do
				if p2.isCancelled() then
					return
				end

				nodeTextValue = formatText(nodeTextValue) -- inferred equivalent call
				set(nodeTextValue)
				current(true)

				local v9 = k == #nodeTextValues

				if v8 and v9 then
					waitForAdvanceOrTimeout(p2, math.max(estimateReadTime(nodeTextValue), Pacing.EndReadHold)) -- inferred equivalent call

					if p2.isCancelled() then
						return
					end
				else
					task.wait(estimateReadTime(nodeTextValue)) -- inferred equivalent call

					if p2.isCancelled() or node.skip ~= true and v9 and not waitForAdvance(p2) then
						return
					end

					if k < #nodeTextValues then
						task.wait(Pacing.PromptInterLineGap)
					end
				end
			end

			task.wait(Pacing.PromptPostLineHold)

			if p2.isCancelled() then
				return
			end

			if #v7 > 1 then
				current2(false)
				local current4 = {}

				for _, v9 in v7 do
					local node2 = data.nodes[v9]

					if not node2 then
						continue
					end

					local nodeTextValues2 = AssetUtils.getNodeTextValues(data, node2)
					local text

					if #nodeTextValues2 > 0 then
						text = nodeTextValues2[1]
						text = formatText(text) -- inferred equivalent call
					else
						text = "..."
					end

					table.insert(current4, { index = v9, text = text })
				end

				local v9 = waitForChoice(p2, current4)

				if v9 then
					showChosenResponseAndContinue(data, v9, p2)
				end
			elseif #v7 == 1 then
				current2(false)
				showChosenResponseAndContinue(data, v7[1], p2)
			elseif graphNextNodeId then
				fn(data, graphNextNodeId, p2)
			else
				current2(false)
			end
		elseif node.t == "response" then
			showChosenResponseAndContinue(data, p, p2)
		elseif node.t == "command" then
			local v7 = node.action and data.actions[node.action]

			if v7 then
				Commands.execute(v7)
			end

			if node.out and #node.out > 0 then
				fn(data, node.out[1], p2)
			end
		elseif node.t == "predicate" then
			local v7 = node.predicate and data.predicates[node.predicate]
			local v8

			if v7 then
				v8 = Commands.evaluate(v7)
			else
				v8 = false
			end

			local v9 = if v8 then node.yes else node.no

			if not v9 and node.out and #node.out > 0 then
				v9 = node.out[1]
			end

			if v9 then
				fn(data, v9, p2)
			end
		end
	end

	local function executeLegacyDialog(result, p)
		local dialogBlockChain = result.dialogBlockChain

		if not dialogBlockChain then
			return
		end

		current2(true)

		for _, v7 in dialogBlockChain do
			if p.isCancelled() then
				return
			end

			if v7.DialogType == "Dialog" then
				for k, linearOption in v7.LinearOptions do
					if p.isCancelled() then
						return
					end

					linearOption = formatText(linearOption) -- inferred equivalent call
					set(linearOption)
					current(true)
					task.wait(estimateReadTime(linearOption)) -- inferred equivalent call

					if k == #v7.LinearOptions then
						if not waitForAdvance(p) then
							return
						end
					elseif k < #v7.LinearOptions then
						task.wait(Pacing.PromptInterLineGap)
					end
				end
			elseif v7.DialogType == "Response" and #v7.LinearOptions > 0 then
				local v8 = formatText(v7.LinearOptions[1]) -- inferred equivalent call
				set2(v8)
				current3(true)
				task.wait(Pacing.ResponseAdvanceLinger)
				current3(false)
			end
		end

		current2(false)
	end

	local function runDialogSequence(p: string)
		local parentModule = require(script.Parent.Parent)
		local npc = parentModule.getNPC(p)

		if not npc then
			return
		end

		local config = npc.config
		local result

		if typeof(config.dialog) == "function" then
			local success
			success, result = pcall(config.dialog)

			if not success then
				warn(`[Quill] Failed to resolve dialog for NPC "{p}": {result}`)
				Atoms.currentNpcId(nil)
				return
			end
		else
			result = config.dialog
		end

		if result then
			local model = config.model
			setState3(model:FindFirstChild("Head") or model.PrimaryPart or model:FindFirstChild("HumanoidRootPart"))

			local localPlayer = Players.LocalPlayer
			local v7

			if localPlayer and localPlayer.Character then
				v7 = localPlayer.Character:FindFirstChild("Head")
			end

			setState4(v7)

			setState5(config.id)
			setState6(config.blipSpeaker)
			Atoms.inDialogMode(true)

			local v8 = false
			local current4 = {
				cancel = function()
					v8 = true
				end,
				isCancelled = function()
					return v8
				end
			}

			v2.current = current4

			if AssetUtils.isGraphDialog(result) then
				local rootId = Graph.getRootId(result)

				if rootId then
					fn(result, rootId, current4)
				end
			else
				executeLegacyDialog(result, current4)
			end

			if not current4.isCancelled() then
				task.wait(Pacing.PromptPostLineHold)
				current(false)
				current2(false)
				current3(false)
				set("")
				set2("")
				setState({})
				Atoms.currentNpcId(nil)
				Atoms.inDialogMode(false)
			end

			if v2.current == current4 then
				v2.current = nil
			end
		else
			warn(`[Quill] No dialog available for NPC "{p}"`)
			Atoms.currentNpcId(nil)
		end
	end

	local function cancelSequence()
		if v2.current then
			v2.current.cancel()
			v2.current = nil
		end

		if v6.current then
			v6.current()
		end

		if v3.current then
			v3.current(-1)
		end

		current(false)
		current2(false)
		current3(false)
		set("")
		set2("")
		setState({})
		v4.current = {}
		setState2(1)
		v5.current = 1
		setState3(nil)
		setState4(nil)
		Atoms.inDialogMode(false)
	end

	useEffect(function()
		local maid = trove.new()

		maid:Add(charm.subscribe(Atoms.currentNpcId, function(p: string?)
			cancelSequence()

			if p then
				task.spawn(runDialogSequence, p)
			end
		end))

		maid:Connect(UserInputService.InputBegan, function(p, flag: boolean)
			if flag then
				return
			end

			local keyCode = p.KeyCode

			if keyCode == Enum.KeyCode.Space or keyCode == Enum.KeyCode.E or keyCode == Enum.KeyCode.ButtonA then
				if v6.current then
					v6.current()
					return
				end

				local v7 = v3.current and #v4.current > 0 and v4.current[v5.current]

				if v7 then
					v3.current(v7.index)
				end
			elseif keyCode == Enum.KeyCode.W or keyCode == Enum.KeyCode.Up or keyCode == Enum.KeyCode.DPadUp then
				if #v4.current > 0 then
					setState2(function(p2)
						local current4

						if p2 <= 1 then
							current4 = #v4.current
						else
							current4 = p2 - 1
						end

						v5.current = current4
						return current4
					end)
				end
			elseif
				(keyCode == Enum.KeyCode.S or keyCode == Enum.KeyCode.Down or keyCode == Enum.KeyCode.DPadDown)
				and #v4.current > 0
			then
				setState2(function(p2)
					local current4 = #v4.current <= p2 and 1 or p2 + 1
					v5.current = current4
					return current4
				end)
			end
		end)

		maid:Connect(UserInputService.InputBegan, function(p, flag: boolean)
			if flag then
				return
			end

			if p.UserInputType == Enum.UserInputType.MouseButton1 and v6.current then
				v6.current()
			end
		end)

		return function()
			cancelSequence()
			maid:Destroy()
		end
	end, {})

	if not v then
		return nil
	end

	local fragment = react.Fragment
	local v7 = {
		NPCDialogBillboard = state3 and createElement("BillboardGui", {
			Adornee = state3,
			Size = UDim2.fromOffset(vector2.X, vector2.Y),
			StudsOffset = Vector3.new(0, 5.1, 0),
			Active = false,
			AlwaysOnTop = true,
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			LightInfluence = 0
		}, {
			DialogWindow = createElement(DialogWindow, {
				dialogText = { get = get, set = set },
				npcName = state5,
				dialogBlipSpeaker = state6,
				visible = current,
				interacting = current2
			})
		}),
		PlayerResponseBillboard = state4 and createElement("BillboardGui", {
			Adornee = state4,
			Size = UDim2.fromOffset(vector2_2.X, vector2_2.Y),
			StudsOffset = Vector3.new(0, 3.5, 0),
			Active = false,
			AlwaysOnTop = true,
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			LightInfluence = 0
		}, {
			DialogResponse = createElement(DialogResponse, {
				dialogText = { get = get2, set = set2 },
				visible = current3
			})
		}),
		ChoicesOverlay = 0
	}
	local choicesOverlay

	if #state > 0 then
		choicesOverlay = createElement(
			"ScreenGui",
			{
				ResetOnSpawn = false,
				IgnoreGuiInset = true,
				DisplayOrder = 100,
				ZIndexBehavior = Enum.ZIndexBehavior.Sibling
			},
			{
				Container = createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.new(0.5, 0, 1, -80),
					Size = UDim2.new(0.3, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1
				}, {
					Overlay = createElement(ActiveDialogOverlay, {
						choices = state,
						highlightedIndex = state2,
						onChoose = function(p: number)
							if v3.current then
								v3.current(p)
							end
						end
					})
				})
			}
		)
	else
		choicesOverlay = false
	end

	v7.ChoicesOverlay = choicesOverlay
	return createElement(fragment, nil, v7)
end

return react.memo(DialogApp)