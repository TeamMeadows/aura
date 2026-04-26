---@class Zen: Atomic.Package
local package = current()
package.group.permissions = {
  ---@private
  _storage = {}
}

-- todo
function package.group.permissions:register(permissionName)
end