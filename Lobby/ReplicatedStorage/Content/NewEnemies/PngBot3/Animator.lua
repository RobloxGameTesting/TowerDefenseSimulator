local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Name = "Png Bot"

	local v = {
		"11914981726",
		"5009915795",
		"7979312702",
		"14221072660",
		"13575694232",
		"13704910295",
		"16028163473",
		"16911190427",
		"16911190087",
		"16973483692",
		"16911356389",
		"16973983836"
	}

	local head = self.Model:WaitForChild("Head")
	local face1 = head:WaitForChild("face1")
	local face2 = head:WaitForChild("face2")

	local integer = Random.new():NextInteger(1, #v)
	face1.Texture = "rbxassetid://" .. v[integer]
	face2.Texture = "rbxassetid://" .. v[integer]
end

return Animator