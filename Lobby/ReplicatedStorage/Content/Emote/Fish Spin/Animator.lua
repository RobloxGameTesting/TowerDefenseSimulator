local Animator = {}
Animator.__index = Animator

function Animator.Initialize(player)
	local instance = player.Character.Instance
	local leftHand = instance:WaitForChild("LeftHand")
	local rightHand = instance:WaitForChild("RightHand")

	local fishSpin = instance:WaitForChild("FishSpin")
	local fish_2 = fishSpin:WaitForChild("Fish_2")
	local fish_1 = fishSpin:WaitForChild("Fish_1")
	local left_Fish_Fin = fishSpin:WaitForChild("Left_Fish_Fin")
	local right_Fish_Fin = fishSpin:WaitForChild("Right_Fish_Fin")
	local left_Fish_Fin2 = fish_2:WaitForChild("Left_Fish_Fin")
	local right_Fish_Fin2 = fish_1:WaitForChild("Right_Fish_Fin")
	left_Fish_Fin.Part0 = leftHand
	left_Fish_Fin.Part1 = left_Fish_Fin2
	right_Fish_Fin.Part0 = rightHand
	right_Fish_Fin.Part1 = right_Fish_Fin2
end

function Animator.update(_, _: number) end

function Animator.Destroy(_) end

return Animator