local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Client.Modules.StateManager)

local HuntressAnimatorStates = {}

HuntressAnimatorStates.Walking = {
	name = "Walking",
	onEnter = function(object)
		object:_disableHeldSpearVfx()
		object._spearTemplate.Transparency = 0
		object:_clearTargetHighlight()
		object:_stopAttackAnimations(0.08)
		object:_resumeWalk()
	end
}

HuntressAnimatorStates.ThrowStart = {
	name = "ThrowStart",
	onEnter = function(object, vector3: Vector3, p)
		object:_suppressWalk()
		object:_disableHeldSpearVfx()
		object._spearTemplate.Transparency = 0
		object:_highlightTarget(p)
		object:Face(vector3, TweenInfo.new(0.2, Enum.EasingStyle.Sine))
		object:_playThrowIntro(0.08, 1)
	end
}

HuntressAnimatorStates.Throw = {
	name = "Throw",
	onEnter = function(object, vector3: Vector3, p: number)
		object:_disableHeldSpearVfx()
		object:_suppressWalk(0)
		object._animations.ThrowIntro:Stop(0.08)
		object._animations.ThrowIdle:Stop(0.08)
		object._animations.Throw:Play(0.08, 1)
		object:_fireSpear(vector3, p)
	end
}

HuntressAnimatorStates.Death = {
	name = "Death",
	onEnter = function(object)
		object:_disableHeldSpearVfx()
		object:_suppressWalk(0)
		object:_clearTargetHighlight()
		object:_stopAttackAnimations(0.08)
		object._animations.Death:Play(0.08, 1)
	end
}

return HuntressAnimatorStates