return function()
	local every = require(script.Parent.every)

	it("should return true if all elements match the predicate", function()
		expect(every({ 1, 2, 3 }, function(p): boolean
			return p % 1 == 0
		end)).to.equal(true)
	end)

	it("should return false if any elements do not match the predicate", function()
		expect(every({ 1, 2, 3 }, function(p): boolean
			return p % 2 == 0
		end)).to.equal(false)
	end)
end