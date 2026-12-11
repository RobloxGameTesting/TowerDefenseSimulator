local Effects = {}

function Effects.Grab(_, instance)
	local basket = instance:FindFirstChild("Basket")

	if basket then
		basket.Handle.Crinkle:Play()
	end
end

function Effects.Throw(_, instance, _)
	local candy = instance:FindFirstChild("Candy")

	if candy then
		candy.Handle.Throw:Play()

		for _, emitter in pairs(candy.Handle:GetChildren()) do
			if emitter:IsA("ParticleEmitter") then
				emitter:Emit((Random.new():NextInteger(4, 8)))
			end
		end
	end
end

return Effects