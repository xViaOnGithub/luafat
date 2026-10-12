local bridge = require("lib.luafat.src.utils.bridge")

local privateMeta = require("lib.luafat.src.KickTable.init")
local publicMeta = require("lib.luafat.src.KickTable.public")

local function newPrivate(kicks)
    return setmetatable({kicks = kicks}, privateMeta)
end

return function(kicks)
    local private = newPrivate(kicks)
    local public = bridge.createPublic(private, publicMeta)
    private.public = public
    return private, public
end