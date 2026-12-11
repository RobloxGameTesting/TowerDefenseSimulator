local Effects = {}

function Effects.Eat(_, instance)
	local burger = instance:FindFirstChild("Burger")

	if burger then
		burger.Handle.EatSound:Play()
		burger.Handle.Crumbs:Emit(15)
	end
end

function Effects.Drink(_, instance)
	local drink = instance:FindFirstChild("Drink")

	if drink then
		drink.Handle.Slurp:Play()
	end
end

return Effects