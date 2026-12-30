local firstCallbackRan, secondCallbackRan = false, false
Window._requestImage("https://example.invalid/test.png", function()
    firstCallbackRan = true
    assert(false, "expected callback test error!")
end)
Window._requestImage("https://example.invalid/test.png", function(data)
    secondCallbackRan = data == "test-png"
end)
assert(#pendingImageTasks == 1)
local firstTaskOk = pcall(pendingImageTasks[1])
assert(not firstTaskOk and firstCallbackRan and secondCallbackRan, "One callback failure must not block other subscribers!")
assert(Onyx.ImageCache["https://example.invalid/test.png"] == "test-png")

local cachedCallbackRan = false
Window._requestImage("https://example.invalid/test.png", function(data)
    cachedCallbackRan = data == "test-png"
end)
assert(#pendingImageTasks == 2, "A callback failure must clear the in-flight request state!")
pendingImageTasks[2]()
assert(cachedCallbackRan)
print("PASS image callback cleanup and fan-out")
