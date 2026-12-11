local Animator = {}
Animator.__index = Animator

function Animator.Initialize(player)
	local humanoidRootPart = player.Character.Instance:WaitForChild("HumanoidRootPart")
	local sign_ThumbsUp = player.Character.Instance:WaitForChild("Sign"):WaitForChild("Sign_ThumbsUp")
	local sign_ThumbsUpMotor = sign_ThumbsUp:WaitForChild("Sign_ThumbsUpMotor")

	if sign_ThumbsUpMotor and sign_ThumbsUpMotor:IsA("Motor6D") and sign_ThumbsUpMotor.Part0 == nil then
		sign_ThumbsUpMotor.Part0 = humanoidRootPart
	end

	sign_ThumbsUp.Transparency = 0
end

return Animator