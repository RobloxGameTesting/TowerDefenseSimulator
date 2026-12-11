return function()
	local reduce = require(script.Parent.reduce)

	it("should reduce the given array to a single value", function()
		local v = reduce({ 1, 2, 3 }, function(p, p2)
			return p + p2
		end, 0)

		expect(v).to.equal(6)
	end)

	it("should reduce the given array to a single value, using the first element as the initial value", function()
		local v = reduce({ 1, 2, 3 }, function(p, p2)
			return p - p2
		end)

		expect(v).to.equal(-4)
	end)

	it("should reduce the array, even if the array has a falsy initial value", function()
		local v = reduce({ true, false, false }, function(p, p2)
			return p or p2
		end, false)

		expect(v).to.equal(true)
	end)
end