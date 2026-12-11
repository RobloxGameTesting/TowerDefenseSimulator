return function()
	local mergeDeep = require(script.Parent.mergeDeep)
	local None = require(script.Parent.Parent.None)

	it("should combine two or more dictionaries, where the last value overrides previous, recursively", function()
		local v = mergeDeep({
			hello = "roblox",
			goodbye = { world = "world" }
		}, {
			goodbye = { world = "hello" }
		})

		expect(v).to.be.a("table")

		expect(v.hello).to.equal("roblox")
		expect(v.goodbye.world).to.equal("hello")
	end)

	it("should not modify the original dictionaries", function()
		local v = {
			hello = "roblox",
			goodbye = { world = "world" }
		}
		local v2 = {
			goodbye = { world = "hello" }
		}

		mergeDeep(v, v2)

		expect(v).to.be.a("table")
		expect(v2).to.be.a("table")

		expect(v.hello).to.equal("roblox")
		expect(v.goodbye.world).to.equal("world")
	end)

	it("should accept nil values", function()
		local v = {
			hello = "roblox",
			goodbye = { world = "world" }
		}

		local v2 = mergeDeep(v, nil)
		local v3 = mergeDeep(nil, v)

		expect(v2).to.be.a("table")

		expect(v2.hello).to.equal("roblox")
		expect(v2.goodbye.world).to.equal("world")

		expect(v3).to.be.a("table")

		expect(v3.hello).to.equal("roblox")
		expect(v3.goodbye.world).to.equal("world")
	end)

	it("should remove values set to None", function()
		local v = mergeDeep({
			hello = "roblox",
			goodbye = { world = "world" }
		}, { goodbye = None })

		expect(v).to.be.a("table")

		expect(v.hello).to.equal("roblox")
		expect(v.goodbye).to.equal(nil)
	end)
end