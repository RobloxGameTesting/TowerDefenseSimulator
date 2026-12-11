local JointTransform = {
	isSupported = function(instance)
		return instance ~= nil and (instance:IsA("Motor6D") or instance:IsA("AnimationConstraint"))
	end,
	new = function(joint)
		return { joint = joint, animationTransform = joint.Transform }
	end,
	restore = function(state)
		if state.appliedTransform and state.joint.Transform == state.appliedTransform then
			state.joint.Transform = state.animationTransform
		end

		state.appliedTransform = nil
	end
}

function JointTransform:apply(cframe: CFrame)
	JointTransform.restore(self)
	self.animationTransform = self.joint.Transform
	self.joint.Transform = cframe * self.animationTransform
	self.appliedTransform = self.joint.Transform
end

return JointTransform