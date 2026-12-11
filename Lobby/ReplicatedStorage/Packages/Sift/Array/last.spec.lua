return function()
	local last = require(script.Parent.last)

	it("should return the last element of the given array", function()
		local v = last({ 1, 2, 3 })

		expect(v).to.equal(3)
	end)
end