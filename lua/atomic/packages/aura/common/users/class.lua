---@class AuraAdmin: Atomic.Package
local package = current()
package.users = package.users or {}

local MeadowsORM = package:getDependency("team.meadows.orm")
---@cast MeadowsORM MeadowsORM

local NOT_NULL = MeadowsORM.NOT_NULL
local UNIQUE = MeadowsORM.UNIQUE

---@type MeadowsORM.TableInterface<AuraAdmin.User>
package.users.database = MeadowsORM:create("aura_users")
  :id()
  :column("steam_id", "varchar(32)", NOT_NULL + UNIQUE)
  :column("nickname", "tinytext", NOT_NULL) -- todo implementation
  :column("group_id", "int", NOT_NULL, "0")
  :column("expires_at", "datetime")
  :createdAt()
  :updatedAt()
  :index("steam_id", false, true)
  :cache()
  :build()

---@class AuraAdmin.User: MeadowsORM.Entity
---@field private id integer
---@field private steamid string
---@field private group string
---@field getId fun(self): integer
---@field private setId fun(self, id: integer)
---@field getSteamId fun(self): string
---@field private setSteamId fun(self, steamid: string)
---@field getNickname fun(self): string
---@field private setNickname fun(self, nickname: string)
---@field getGroupId fun(self): integer
---@field setGroupId fun(self, group: integer)
---@field getExpiresAt fun(self): Atomic.Time.NaiveDateTime?
---@field setExpiresAt fun(self, group: Atomic.Time.NaiveDateTime?)
local User = package.users.database:entity(package, "User")

function User:setNicknameInternal(newNick)
  self.nickname = newNick
end