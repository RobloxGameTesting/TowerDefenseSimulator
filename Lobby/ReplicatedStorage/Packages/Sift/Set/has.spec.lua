return function()
	local has = require(script.Parent.has)

	it("should check if a value is in a set", function()
		local v = { hello = true }

		expect(has(v, "hello")).to.equal(true)
		expect(has(v, "world")).to.equal(false)
	end)
end