return function()
	local withKeys = require(script.Parent.withKeys)

	it("should return a new dictionary with the given keys kept", function()
		local v = withKeys({ hello = "world", cat = "meow", dog = "woof", unicorn = "rainbow" }, "cat", "dog")

		expect(v).to.be.a("table")

		expect(v.hello).to.equal(nil)
		expect(v.cat).to.equal("meow")
		expect(v.dog).to.equal("woof")
		expect(v.unicorn).to.equal(nil)
	end)

	it("should not modify the original dictionary", function()
		local v = { hello = "world", cat = "meow", dog = "woof", unicorn = "rainbow" }

		withKeys(v, "cat", "dog")

		expect(v).to.be.a("table")

		expect(v.hello).to.equal("world")
		expect(v.cat).to.equal("meow")
		expect(v.dog).to.equal("woof")
		expect(v.unicorn).to.equal("rainbow")
	end)
end