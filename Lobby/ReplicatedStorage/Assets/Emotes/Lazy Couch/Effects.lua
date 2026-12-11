local Effects = {}

function Effects.Eat(_, instance)
	local cookie = instance:FindFirstChild("Cookie")

	if cookie then
		cookie.Handle.EatSound:Play()
		cookie.Handle.Crumbs:Emit(15)
	end
end

function Effects.Slurp(_, instance)
	local mug = instance:FindFirstChild("Mug")

	if mug then
		mug.Handle.Slurp:Play()
	end
end

return Effects