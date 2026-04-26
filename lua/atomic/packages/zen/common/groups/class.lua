---@class Zen: Atomic.Package
local package = current()
package.group = package.group or {}

local MeadowsORM = package:getDependency("team.meadows.orm")
---@cast MeadowsORM MeadowsORM

package.group.database = MeadowsORM:create("zen_group")
  :id()
  :column("default", "bool", {"not null"}, "false")
  :column("name", "tinytext", {"unique", "not null"})
  :column("permissions", "json", {"not null"}, "[]")
  :column("weight", "int", {"not null"}, "0")
  :column("inherits", "tinytext", {"not null"}, "user")
  :createdAt()
  :updatedAt()
  :build()

---@class Zen.Group: MeadowsORM.Entity
---@field private id integer
---@field private default? boolean
---@field private name string
---@field private permissions string[]
---@field private permissionsMap table<string, true>
---@field private weight integer
---@field private inherits string
---@field getId fun(self): integer
---@field private setId fun(self, id: integer)
---@field getName fun(self): string
---@field setName fun(self, name: string)
---@field getPermissions fun(self): string[]
---@field setPermissions fun(self, permissions: string[])
---@field getWeight fun(self): integer
---@field setWeight fun(self, weight: integer)
---@field getInherits fun(self): string @Name
---@field setInherits fun(self, inherits: string)
local Group = package.group.database:entity(package, "Group")

---@param raw table
function Group:init(raw)
  super(self, raw)

  local inheritedPermissions = self:getParentPermissions()

  if (inheritedPermissions and #inheritedPermissions > 0) then
    for _, permission in ipairs(inheritedPermissions) do
      self.permissions[#self.permissions+1] = permission
    end
  end

  self.permissionsMap = {}

  for _, permission in ipairs(self.permissions) do
    self.permissionsMap[permission] = true
  end
end

---@param permissionName string
---@return boolean
function Group:hasPermission(permissionName)
  return self.permissionsMap[permissionName] or false
end

function Group:isDefault()
  return self.default or false
end

---@return Zen.Group?
function Group:getParent()
  return self.inherits and package.group:get(self.inherits) or nil
end

---@private
---@return string[]?
function Group:getParentPermissions()
  local parent = self:getParent()

  if (not parent) then
    return
  end

  return parent:getPermissions()
end