local bridge = require("lib.luafat.src.utils.bridge")

local privateMeta = require("lib.luafat.src.Flavor.init")
local publicMeta = require("lib.luafat.src.Flavor.public")

local function newPrivate()
    return setmetatable({}, privateMeta)
end

return function ()
    local private = newPrivate()
    local public = bridge.createPublic(private, publicMeta)
    private.public = public
    return private, public
end