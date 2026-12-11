local Effects = {}

function Effects.TakeOut(_, instance)
	local cola = instance:FindFirstChild("Cola")

	if cola then
		cola.Handle.Equip:Play()
	end
end

function Effects.Open(_, instance)
	local cola = instance:FindFirstChild("Cola")

	if cola then
		cola.Handle.Open:Play()
	end
end

function Effects.Drink(_, instance)
	local cola = instance:FindFirstChild("Cola")

	if cola then
		cola.Handle.Gulp:Play()
		cola.Handle.Drink.Emitter.Enabled = true
		wait(1.35)
		cola.Handle.Drink.Emitter.Enabled = false
	end
end

function Effects.Throw(_, instance)
	local cola = instance:FindFirstChild("Cola")

	if cola then
		local clone = cola.Handle:Clone()

		for _, specialMesh in pairs(clone:GetChildren()) do
			if not specialMesh:IsA("SpecialMesh") then
				specialMesh:Destroy()
			end
		end

		clone.CanCollide = true
		clone.CFrame = cola.Handle.CFrame
		clone.Transparency = 0
		clone.Parent = workspace.CurrentCamera

		clone.Velocity = -instance.HumanoidRootPart.CFrame.lookVector * 15

		game.Debris:AddItem(clone, 2)
	end
end

return Effects