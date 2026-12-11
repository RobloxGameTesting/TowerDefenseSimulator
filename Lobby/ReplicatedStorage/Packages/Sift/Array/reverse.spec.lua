return function()
	local reverse = require(script.Parent.reverse)

	it("should reverse the given array", function()
		local v = reverse({ 1, 2, 3 })

		expect(v[1]).to.equal(3)
		expect(v[2]).to.equal(2)
		expect(v[3]).to.equal(1)
	end)

	it("should not modify the original array", function()
		local v = { 1, 2, 3 }

		reverse(v)

		expect(v[1]).to.equal(1)
		expect(v[2]).to.equal(2)
		expect(v[3]).to.equal(3)
	end)
end