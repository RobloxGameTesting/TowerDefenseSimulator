local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ClientAtoms = require(ReplicatedStorage.Shared.Modules.ClientAtoms)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local React = require(ReplicatedStorage.Shared.UI.React)
local Tooltip = require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)
local TowerDisplayName = require(ReplicatedStorage.Shared.Modules.TowerDisplayName)
local TowerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.TowerReplicator)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local useAtomSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useAtomSelector)
local useInGameTowers = require(ReplicatedStorage.Client.Interfaces.Hooks.useInGameTowers)

local useTagReplicatorInstance = require(ReplicatedStorage.Client.Interfaces.Hooks.useTagReplicatorInstance)

local createElement = React.createElement
local memo = React.memo
local useEffect = React.useEffect
local useState = React.useState

local function getModelRootFromInstance(model)
	if model:IsA("Model") then
		return model
	end

	while true do
		model = model.Parent

		if
			model
			and model:IsA("Model")
			and (model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("RootPart"))
			and not model:GetAttribute("Ignore")
		then
			return model
		end

		if not model then
			return nil
		end
	end
end

local lastTime = tick()
local flag = false

local v = memo(function()
	local v = useAtomSelector(ClientAtoms.towerSelectorAtom, function(p)
		return p.enabled
	end)

	local v2 = useAtomSelector(ClientAtoms.towerSelectorAtom, function(p)
		return p.tower
	end)

	local v3 = useInGameTowers()

	local v4 = useTagReplicatorInstance(v2 and v2.Model, "TowerReplicator", "Tower")

	local state, setState = useState({})
	local state2, setState2 = useState(nil)
	local state3, setState3 = useState({})
	local state4, setState4 = useState(nil)

	useEffect(function()
		if not state2 then
			setState4(nil)

			return
		end

		local towerByModel = TowerReplicator.getTowerByModel(state2)

		if towerByModel then
			setState4({
				Title = TowerDisplayName.resolve(towerByModel.Name, towerByModel, towerByModel.Model)
			})
		else
			setState4(nil)
		end
	end, { state2 })

	useEffect(function()
		if not v then
			return
		end

		local inputBeganConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if gameProcessed then
				return
			end

			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
				or input.KeyCode == Enum.KeyCode.ButtonX
				or input.KeyCode == Enum.KeyCode.ButtonR2
			then
				local v5 = true

				if flag then
					return
				end

				if UserInputService:GetLastInputType() == Enum.UserInputType.Touch then
					v5 = tick() - lastTime < 0.4

					if not v5 then
						lastTime = tick()
					end
				end

				if state2 and v5 and TowerReplicator.getTowerByModel(state2) then
					flag = true
					v2:ToggleSelectedTower(state2)

					task.delay(0.15, function()
						flag = false
					end)
				end
			end
		end)

		return function()
			if inputBeganConnection then
				inputBeganConnection:Disconnect()
			end
		end
	end, { state2, v })

	useEffect(function()
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Include
		raycastParams.FilterDescendantsInstances = { workspace:WaitForChild("Towers") }

		local heartbeatConnection = v and v2 and RunService.Heartbeat:Connect(function()
			local mouseLocation = UserInputService:GetMouseLocation()

			local viewportPointToRay = workspace.CurrentCamera:ViewportPointToRay(mouseLocation.X, mouseLocation.Y)
			local raycastResult = workspace:Raycast(
				viewportPointToRay.Origin,
				viewportPointToRay.Direction * 1000,
				raycastParams
			)

			if raycastResult then
				local modelRootFromInstance = getModelRootFromInstance(raycastResult.Instance)
				local towerByModel = TowerReplicator.getTowerByModel(modelRootFromInstance)

				if towerByModel and towerByModel.Model == v2.Model then
					return
				end

				if towerByModel then
					UserInputService.MouseIcon = "rbxasset://textures/Cursors/KeyboardMouse/ArrowCursor.png"

					setState2(modelRootFromInstance)
				end
			else
				UserInputService.MouseIcon = ""
				setState2(nil)
			end
		end)

		return function()
			if heartbeatConnection then
				heartbeatConnection:Disconnect()
			end

			setState2(nil)
			setState({})
		end
	end, { v, v3, v2 })

	useEffect(function()
		local v5 = Maid.new()

		local function updateSelected()
			local towersCanSelect = v4:Get("TowersCanSelect")
			local towersSelected = v4:Get("TowersSelected")

			if tbl.count(towersSelected) == towersCanSelect then
				local children = {}

				for _, v6 in v3 do
					if not (v6.Model ~= v2.Model and v6.Name ~= "Medic" and v6 and v6.Model) then
						continue
					end

					if not (v6.Model.Parent and v2 and v2.Model and v2.Model.Parent) then
						continue
					end

					if v2:GetRange() < (v6.Model.PrimaryPart.Position * Vector3.new(1, 0, 1) - v2.Model.PrimaryPart.Position * Vector3.new(1, 0, 1)).Magnitude then
						continue
					end

					local v7 = towersSelected[v6.UID]

					children[v6.UID] = createElement("Highlight", {
						FillColor = v7 and Color3.fromRGB(43, 241, 255) or Color3.fromRGB(213, 0, 0),
						FillTransparency = 0.23,
						OutlineTransparency = 0.55,
						Adornee = v6.Model
					})
				end

				setState({})
				setState3(children)
			else
				if not (towersCanSelect and towersCanSelect > 0) then
					setState({})

					return
				end

				local children = {}

				for _, v6 in v3 do
					if not (v6.Model ~= v2.Model and v6.Name ~= "Medic" and v6 and v6.Model) then
						continue
					end

					if not (v6.Model.Parent and v2 and v2.Model and v2.Model.Parent) then
						continue
					end

					if v2:GetRange() < (v6.Model.PrimaryPart.Position * Vector3.new(1, 0, 1) - v2.Model.PrimaryPart.Position * Vector3.new(1, 0, 1)).Magnitude then
						continue
					end

					local color = towersSelected[v6.UID] and Color3.fromRGB(43, 241, 255) or Color3.fromRGB(0, 0, 0)
					local fillTransparency

					if state2 == v6.Model then
						color = Color3.fromRGB(255, 255, 255)
						fillTransparency = 0.3
					else
						fillTransparency = 0.23
					end

					if v6.Model:GetAttribute("MedicUID") and v6.Model:GetAttribute("MedicUID") ~= v2.UID then
						color = Color3.fromRGB(255, 0, 0)
					end

					children[v6.UID] = createElement("Highlight", {
						FillColor = color,
						FillTransparency = fillTransparency,
						OutlineTransparency = 0.4,
						Adornee = v6.Model
					})
				end

				setState({})
				setState3(children)
			end
		end

		if v and v4 then
			updateSelected()

			v5:Mark(v4:GetStateChangedSignal("TowersSelected"):Connect(updateSelected))

			v5:Mark(v4:GetStateChangedSignal("TowersCanSelect"):Connect(updateSelected))

			v5:Mark(v4:GetStateChangedSignal("Range"):Connect(updateSelected))
		end

		return function()
			v5:Sweep()
		end
	end, { v4, v, v3, v2, state2 })

	return v and createElement(React.Fragment, nil, state, state3, {
		toolTip = state4 and createElement(Tooltip, {
			Header = `Toggle {state4.Title}`,
			Subject = "Click to toggle this tower",
			Name = "MedicTowerSelectionTooltip"
		})
	})
end)

return function(_)
	if workspace.Type.Value == "Game" then
		return createElement(v)
	end

	return nil
end