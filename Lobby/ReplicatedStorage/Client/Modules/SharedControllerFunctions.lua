local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PathPlacementCursorController = require(ReplicatedStorage.Client.Controllers.Game.PathPlacementCursorController)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local SharedControllerFunctions = {}

function SharedControllerFunctions.getPlacement()
	return TypedPromise.new(function(callback, callback2, callback3)
		local canceledConnection = nil
		local onClickedConnection = nil

		PathPlacementCursorController:Start({
			constrainToGround = true,
			constrainToPath = false,
			uiEnabled = false,
			reposition = true
		})

		local function fn() -- 3 equivalent calls inferred from this helper
			canceledConnection:Disconnect()
			onClickedConnection:Disconnect()
		end

		canceledConnection = PathPlacementCursorController.Canceled:Connect(function()
			fn() -- inferred equivalent call
			callback2("Canceled")
		end)
		onClickedConnection = PathPlacementCursorController.OnClicked:Connect(function(p, p2)
			fn() -- inferred equivalent call
			callback(p, p2)
		end)

		callback3(function()
			fn() -- inferred equivalent call
			PathPlacementCursorController:Stop()
		end)
	end)
end

function SharedControllerFunctions.RegisterJoints(state, list)
	if state.FBXModel then
		return
	end

	local pivot = state.Model:FindFirstChild("HumanoidRootPart")
		and state.Model.HumanoidRootPart:FindFirstChild("Pivot")
	local neck = state.Model:FindFirstChild("Torso")
		and (state.Model.Torso:FindFirstChild("Neck") or state.Model.Torso:FindFirstChild("Head"))
	assert(pivot, "SharedControllerFunctions.RegisterJoints: No pivot found")
	assert(neck, "SharedControllerFunctions.RegisterJoints: No neck found")

	local v = state._jointData == nil

	state._jointData = {}

	if v then
		state._jointOffsetPivot = pivot
		state._neckJoint = neck
		state._neckC0 = neck.C0
		state._neckRot = neck.C0 - neck.C0.Position
		state._root = state.Model.HumanoidRootPart
		state._rootOffset = pivot.WorldCFrame:ToObjectSpace(state._root.CFrame)
	end

	for _, item in ipairs(list) do
		table.insert(state._jointData, {
			Joint = item,
			Offsets = { item.C0, item.C1 }
		})
	end
end

function SharedControllerFunctions.AppendJoints(p, list)
	if p.FBXModel then
		return
	end

	assert(p._jointData, "SharedControllerFunctions.AppendJoints: No joints registered")

	for _, item in ipairs(list) do
		table.insert(p._jointData, {
			Joint = item,
			Offsets = { item.C0, item.C1 }
		})
	end
end

function SharedControllerFunctions.RemoveJoints(p, list)
	if p.FBXModel then
		return
	end

	assert(p._jointData, "SharedControllerFunctions.AppendJoints: No joints registered")

	for k, v in pairs(p._jointData) do
		if not table.find(list, v.Joint) then
			continue
		end

		local joint = v.Joint
		local offsets = v.Offsets

		if offsets then
			joint.C0 = offsets[1]
		end

		p._jointData[k] = nil
	end

	for _, item in ipairs(list) do
		table.insert(p._jointData, {
			Joint = item,
			Offsets = { item.C0, item.C1 }
		})
	end
end

function SharedControllerFunctions.AimArmsAt(data, vector3: Vector3, value: number?)
	if data.FBXModel then
		return
	end

	assert(data._jointData, "SharedControllerFunctions.AimArmsAt: No joints registered")

	data._jointOffsetPivot.WorldCFrame = CFrame.new(data._jointOffsetPivot.WorldPosition, vector3)
	local v = value or 1

	for _, v2 in ipairs(data._jointData) do
		local offsets = v2.Offsets
		local joint = v2.Joint

		if not offsets then
			continue
		end

		local offset = offsets[1]
		local offset2 = offsets[2]

		local v3 = offset * offset2:Inverse()

		local inverse = joint.Part0.CFrame:ToObjectSpace(data._root.CFrame):Inverse()

		local v4 = (data._jointOffsetPivot.WorldCFrame * inverse * data._rootOffset * v3):ToObjectSpace(joint.Part0.CFrame):inverse() * offset2

		joint.C0 = joint.C0:Lerp(v4, (math.clamp(20 * v, 0, 1)))
	end
end

function SharedControllerFunctions.AimHeadAt(data, vector3: Vector3, value: number?)
	if data.FBXModel then
		return
	end

	assert(data._neckJoint, "SharedControllerFunctions.AimArmsAt: No neck joint registered")

	local part1 = data._neckJoint.Part1
	local cframe = data._neckJoint.Part0.CFrame

	local objectSpace = cframe:ToObjectSpace(CFrame.lookAt(part1.Position, vector3))
	local v = objectSpace - objectSpace.Position

	local objectSpace2 = cframe:ToObjectSpace(data._root.CFrame)
	local cframe2 = objectSpace2 - objectSpace2.Position

	data._neckJoint.C0 = data._neckJoint.C0:Lerp(
		CFrame.new(data._neckJoint.C0.Position) * v * cframe2:Inverse() * data._neckRot,
		(math.clamp(20 * (value or 1), 0, 1))
	)
end

function SharedControllerFunctions.ResetJoints(data)
	if data.FBXModel then
		return
	end

	assert(data._neckJoint, "SharedControllerFunctions.AimArmsAt: No neck joint registered")

	data._neckJoint.C0 = data._neckC0

	for _, v in ipairs(data._jointData) do
		local joint = v.Joint
		local offsets = v.Offsets

		if offsets then
			joint.C0 = offsets[1]
		end
	end
end

return SharedControllerFunctions