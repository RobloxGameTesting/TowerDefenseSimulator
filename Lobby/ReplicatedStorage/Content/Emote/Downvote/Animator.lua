local Animator = {}
Animator.__index = Animator

function Animator.Initialize(player)
	local humanoidRootPart = player.Character.Instance:WaitForChild("HumanoidRootPart")
	local sign_ThumbsDown = player.Character.Instance:WaitForChild("Sign"):WaitForChild("Sign_ThumbsDown")
	local sign_ThumbsDownMotor = sign_ThumbsDown:WaitForChild("Sign_ThumbsDownMotor")

	if sign_ThumbsDownMotor and sign_ThumbsDownMotor:IsA("Motor6D") and sign_ThumbsDownMotor.Part0 == nil then
		sign_ThumbsDownMotor.Part0 = humanoidRootPart
	end

	sign_ThumbsDown.Transparency = 0
end

return Animator