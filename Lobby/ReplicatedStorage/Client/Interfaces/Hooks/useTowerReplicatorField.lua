local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local React = require(ReplicatedStorage.Shared.UI.React)
local TowerReplicator

if RunService:IsRunning() then
	TowerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.TowerReplicator)
else
	TowerReplicator = nil
end

local useLayoutEffect = React.useLayoutEffect
local useRef = React.useRef
local useState = React.useState

local function getTowerFromTarget(model)
	if model == nil or not TowerReplicator then
		return nil
	end

	if typeof(model) ~= "Instance" then
		return TowerReplicator.getTowerByUID(model) or TowerReplicator.getTowerByUID((tostring(model)))
	end

	if not model:IsA("Model") then
		model = model:FindFirstAncestorOfClass("Model")
	end

	if model then
		return (TowerReplicator.getTowerByModel(model))
	end

	return nil
end

local function selectTowerField(p, p2: string, p3)
	if not p then
		return p3
	end

	local v = p.Replicator:Get(p2)

	if v == nil and p.Attributes then
		v = p.Attributes:Get(p2)
	end

	return if v == nil then p3 else v
end

return function(p, current: string, current2, current3)
	local v = not (current2 == nil) and current2
	local v2 = useRef(current)
	local v3 = useRef(current2)
	local v4 = useRef(current3)
	local v5 = useRef(nil)

	v2.current = current
	v3.current = current2
	v4.current = current3

	local state, setState = useState(function()
		local towerFromTarget = getTowerFromTarget(p)
		local current4 = current
		local current5 = current2
		local current6

		if towerFromTarget then
			current6 = towerFromTarget.Replicator:Get(current4)

			if current6 == nil and towerFromTarget.Attributes then
				current6 = towerFromTarget.Attributes:Get(current4)
			end

			if current6 == nil then
				current6 = current5
			end
		else
			current6 = current5
		end

		v5.current = current6
		return current6
	end)

	useLayoutEffect(function()
		local towerFromTarget = getTowerFromTarget(p)

		local function update()
			local v6 = towerFromTarget
			local current4 = v2.current
			local current5 = v3.current
			local current8

			if v6 then
				current8 = v6.Replicator:Get(current4)

				if current8 == nil and v6.Attributes then
					current8 = v6.Attributes:Get(current4)
				end

				if current8 == nil then
					current8 = current5
				end
			else
				current8 = current5
			end

			local current6 = v5.current
			local current7 = v4.current

			if
				current7 and current6 ~= nil and current7(current6, current8)
				or not current7 and current6 == current8
			then
				return
			end

			v5.current = current8
			setState(current8)
		end

		local current4 = v2.current
		local current5 = v3.current
		local current8

		if towerFromTarget then
			current8 = towerFromTarget.Replicator:Get(current4)

			if current8 == nil and towerFromTarget.Attributes then
				current8 = towerFromTarget.Attributes:Get(current4)
			end

			if current8 == nil then
				current8 = current5
			end
		else
			current8 = current5
		end

		local current6 = v5.current
		local current7 = v4.current

		if
			(not current7 or current6 == nil or not current7(current6, current8))
			and (current7 or current6 ~= current8)
		then
			v5.current = current8
			setState(current8)
		end

		if not towerFromTarget then
			return
		end

		local connection = towerFromTarget.Replicator:GetStateChangedSignal(v2.current):Connect(update)
		local connection2

		if v2.current == "Attributes" or not towerFromTarget.Attributes then
			connection2 = nil
		else
			connection2 = towerFromTarget.Attributes:GetStateChangedSignal(v2.current):Connect(update)
		end

		return function()
			connection:Disconnect()

			if connection2 then
				connection2:Disconnect()
			end
		end
	end, { p or false, current, v })

	return state
end