---@class AuraAdmin: Atomic.Package
local package = current()
package.group = package.group or {
  ---@private
  ---@type table<string, AuraAdmin.Group>
  _storage = {},
  ---@private
  ---@type table<integer, string>
  _storageMap = {}
}

local MeadowsORM = package:getDependency("team.meadows.orm")
---@cast MeadowsORM MeadowsORM

local NOT_NULL = MeadowsORM.NOT_NULL
local UNIQUE = MeadowsORM.UNIQUE

package.group.database = MeadowsORM:create("aura_group")
  :id()
  :column("name", "varchar(32)", NOT_NULL + UNIQUE)
  :column("permissions", "json", NOT_NULL)
  :column("weight", "int", NOT_NULL, "0")
  :column("inherits", "int")
  :relation("id", "inherits")
  :createdAt()
  :updatedAt()
  :build()

---@class AuraAdmin.Group: MeadowsORM.Entity
---@field private id integer
---@field private default? boolean
---@field private name string
---@field private permissions string[]
---@field private permissionsMap table<string, true>
---@field private weight integer
---@field private inherits integer?
---@field getId fun(self): integer
---@field private setId fun(self, id: integer)
---@field getName fun(self): string
---@field setName fun(self, name: string)
---@field getPermissions fun(self): string[]
---@field setPermissions fun(self, permissions: string[])
---@field getWeight fun(self): integer
---@field setWeight fun(self, weight: integer)
---@field getInherits fun(self): integer
---@field setInherits fun(self, inherits: integer)
local Group = package.group.database:entity(package, "Group")

---@param raw table
function Group:init(raw)
  self:super(raw)

  raw.default = raw.default or false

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
  return self.permissionsMap[permissionName] or self.permissionsMap["*"] or false
end

function Group:isDefault()
  return self.default or false
end

---@return AuraAdmin.Group?
function Group:getParent()
  return self.inherits and package.group:getById(self.inherits) or nil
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