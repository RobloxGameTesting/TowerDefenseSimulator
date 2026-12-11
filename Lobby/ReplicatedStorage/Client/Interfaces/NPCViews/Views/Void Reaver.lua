local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ChromaticAberration = require(ReplicatedStorage.Client.Interfaces.NPCViews.Components.ChromaticAberration)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local NPCReplicator = require(ReplicatedStorage.Client.Modules.Replicators.NPCReplicator)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local TVStatic = require(ReplicatedStorage.Client.Interfaces.NPCViews.Components.TVStatic)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local useNPCReplicators = require(ReplicatedStorage.Client.Interfaces.NPCViews.Hooks.useNPCReplicators)

local createElement = React.createElement
local useEffect = React.useEffect

local function render()
	local v = useNPCReplicators("Void Reaver")
	local state, setState = React.useState(false)
	local state2, setState2 = React.useState("")
	local state3, setState3 = React.useState({})
	local ref = React.useRef(nil)
	local ref2 = React.useRef({})

	local state4, setState4 = React.useState(false)

	local percent, v2 = ReactFlow.useTween({ info = TweenInfo.new(1), start = 0, target = 0 })

	useEffect(function()
		local v3 = Maid.new()

		v3:Mark(task.spawn(function()
			for _, v4 in v do
				v3:Mark(v4:GetStateChangedSignal("ChargeEffect"):Connect(function(data)
					setState(data.enabled)
					setState2(data.animationLookFor)

					if data.tvStatic then
						setState4(true)
					else
						setState4(false)
					end

					ref2.current = data.info
				end))
				local current = nil
				local count = 0

				while not current do
					current = NPCReplicator.GetNPCFromFolder(v4.Folder)
					task.wait(1)
					count += 1

					if count >= 10 then
						warn("Failed to find NPC for Void Reaver replicator after 10 seconds.")
						return
					end
				end

				if not current then
					continue
				end

				ref.current = current

				setState3(function(p)
					local clone = table.clone(p)
					clone[current.Model] = current.Model
					return clone
				end)
			end
		end))

		return function()
			v3:Sweep()
		end
	end, { v })

	React.useEffect(function()
		local v3 = Maid.new()

		v3:Mark(task.spawn(function()
			if not (state and ref2.current) then
				return
			end

			v2({ info = ref2.current.infoIn, start = 0, target = 1 })

			TimescaleUtilities.Wait(ref2.current.waitTime)

			if not ref2.current then
				return
			end

			v2({ info = ref2.current.infoOut, target = 0 })
		end))

		return function()
			v3:Sweep()
		end
	end, { state })

	return state and createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1
	}, {
		tvStatic = React.createElement(TVStatic, {
			enabled = state4,
			duration = ref2.current and ref2.current.waitTime or 1
		}),
		chromatic = React.createElement(ChromaticAberration, {
			objects = state3,
			enabled = state,
			windUpTime = ref2.current and ref2.current.waitTime or 1,
			amplitude = 6,
			frequency = 2,
			mult = 0.02,
			percent = percent,
			animationPlaying = state2
		})
	})
end

return function(p)
	p.screenGUI.IgnoreGuiInset = true
	return createElement(render, {})
end