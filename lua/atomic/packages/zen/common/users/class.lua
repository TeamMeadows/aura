---@class Zen: Atomic.Package
local package = current()
---@private
package.users = {}

local MeadowsORM = package:getDependency("team.meadows.orm")
---@cast MeadowsORM MeadowsORM

package.users.database = MeadowsORM:create("zen_users")
  :id()
  :column("steamid", "tinytext", {"not null", "unique"})
  :column("nickname", "tinytext", {"not null"}) -- todo implement
  :column("avatar_url", "mediumtext", {"not null"}) -- todo implement
  :column("group", "tinytext", {"not null"}, "user")
  :column("expire_at", "datetime")
  :relation(package.group.database, "name", "group")
  :createdAt()
  :updatedAt()
  :cache()
  :build()

---@class Zen.User: MeadowsORM.Entity
---@field private id integer
---@field private steamid string
---@field private group string
---@field getId fun(self): integer
---@field private setId fun(self, id: integer)
---@field getSteamId fun(self): string
---@field setSteamId fun(self, steamid64: string)
---@field getGroup fun(self): string
---@field setGroup fun(self, group: string)
---@field getExpireAt fun(self): Atomic.Time.NaiveDateTime?
---@field setExpireAt fun(self, group: Atomic.Time.NaiveDateTime?)
local User = package.users.database:entity(package, "User")