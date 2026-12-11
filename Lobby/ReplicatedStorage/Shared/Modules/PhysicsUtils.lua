local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local function createLinearVelocity(data)
	return (Create("LinearVelocity", {
		ForceLimitMode = data.forceLimitMode or Enum.ForceLimitMode.PerAxis,
		VelocityConstraintMode = data.velocityConstraintMode or Enum.VelocityConstraintMode.Vector,
		MaxAxesForce = data.maxAxesForce or Vector3.new(1e999, 1e999, 1e999),
		MaxForce = data.maxForce or 1e999,
		Attachment0 = data.attachment0,
		Attachment1 = data.attachment1,
		RelativeTo = data.relativeTo,
		VectorVelocity = data.vectorVelocity,
		PrimaryTangentAxis = data.primaryTangentAxis,
		SecondaryTangentAxis = data.secondaryTangentAxis,
		PlaneVelocity = data.planeVelocity
	}))
end

local PhysicsUtils = {}
PhysicsUtils.createLinearVelocity = createLinearVelocity

function PhysicsUtils.createAlignOrientation(data)
	return (Create("AlignOrientation", {
		AlignType = data.alignType or Enum.AlignType.AllAxes,
		Mode = data.mode or Enum.OrientationAlignmentMode.OneAttachment,
		MaxTorque = data.maxTorque or 1e999,
		MaxAngularVelocity = data.maxAngularVelocity or 1e999,
		Responsiveness = data.responsiveness or 200,
		RigidityEnabled = data.rigidityEnabled or false,
		ReactionTorqueEnabled = data.reactionTorqueEnabled,
		PrimaryAxis = data.primaryAxis,
		SecondaryAxis = data.secondaryAxis,
		Attachment0 = data.attachment0,
		Attachment1 = data.attachment1
	}))
end

function PhysicsUtils.createBodyGyro(data)
	return (Create("BodyGyro", {
		MaxTorque = data.maxTorque or Vector3.new(0, 0, 0),
		CFrame = data.cframe or CFrame.identity,
		P = data.p or 10000,
		D = data.d or 100
	}))
end

function PhysicsUtils.antiGravity(parent, value: number?)
	local linearVelocity = createLinearVelocity({
		attachment0 = Create("Attachment", { Parent = parent }),
		maxAxesForce = Vector3.new(0, 1e999, 0),
		relativeTo = Enum.ActuatorRelativeTo.World,
		vectorVelocity = Vector3.new(0, workspace.Gravity * parent.AssemblyMass * (value or 1), 0)
	})

	linearVelocity.Parent = parent
	return linearVelocity
end

return PhysicsUtils