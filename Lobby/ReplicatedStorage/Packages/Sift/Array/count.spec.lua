return function()
	local count = require(script.Parent.count)

	it("should return the number of elements in the given array", function()
		local v = count({ 1, 2, 3 })

		expect(v).to.equal(3)
	end)

	it("should return 0 for an empty array", function()
		local v = count({})

		expect(v).to.equal(0)
	end)

	it("should return the number of elements matching the given predicate", function()
		local v = count({
			1,
			2,
			3,
			4,
			5,
			6,
			7,
			8,
			9,
			10
		}, function(p): boolean
			return p % 2 == 0
		end)

		expect(v).to.equal(5)
	end)
end