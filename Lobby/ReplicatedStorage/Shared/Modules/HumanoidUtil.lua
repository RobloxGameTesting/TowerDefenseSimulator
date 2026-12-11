local function createBlankHumanoid()
	local humanoid = Instance.new("Humanoid")
	humanoid.Name = "Humanoid"
	humanoid.AutoJumpEnabled = false
	humanoid.AutoRotate = false
	humanoid.AutomaticScalingEnabled = false
	humanoid.BreakJointsOnDeath = false
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.EvaluateStateMachine = false
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.NameOcclusion = Enum.NameOcclusion.NoOcclusion
	humanoid.RequiresNeck = false
	humanoid.UseJumpPower = false

	local animator = Instance.new("Animator")
	animator.Parent = humanoid

	return humanoid
end

local function ensureAnimator(animationController) -- 3 equivalent calls inferred from this helper
	local animator = animationController:FindFirstChildOfClass("Animator")

	if not animator then
		animator = Instance.new("Animator")
		animator.Name = "Animator"
		animator.Parent = animationController
	end

	return animator
end

local HumanoidUtil = {}

function HumanoidUtil.createAnimationHost(parent, flag: boolean)
	local animationController = parent:FindFirstChild("AnimationController")

	if flag then
		if animationController and animationController:IsA("Humanoid") then
			return animationController, ensureAnimator(animationController) -- inferred equivalent call
		else
			if animationController then
				animationController:Destroy()
			end

			local animationController2 = createBlankHumanoid()
			animationController2.Name = "AnimationController"
			animationController2.Parent = parent
			return animationController2, ensureAnimator(animationController2) -- inferred equivalent call
		end
	else
		if animationController and not animationController:IsA("AnimationController") then
			animationController:Destroy()
			animationController = nil
		end

		if not animationController then
			animationController = Instance.new("AnimationController")
			animationController.Name = "AnimationController"
			animationController.Parent = parent
		end

		return animationController, ensureAnimator(animationController) -- inferred equivalent call
	end
end

HumanoidUtil.createBlankHumanoid = createBlankHumanoid
HumanoidUtil.ensureAnimator = ensureAnimator

function HumanoidUtil.findFirstRigBone(folder)
	for _, bone in folder:GetDescendants() do
		if bone:IsA("Bone") and not bone:FindFirstAncestor("BoneVFX") then
			return bone
		end
	end

	return nil
end

return HumanoidUtil