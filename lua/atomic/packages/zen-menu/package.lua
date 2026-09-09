---@type PackageMeta
return {
  id = "team.meadows.zen.menu",
  title = "Zen Menu",
  description = "Menu for Zen Admin Mod",
  icon = "https://github.com/TeamMeadows/zen/raw/develop/assets/logo.png",
  version = "1.0.0-alpha.1+development",
  kind = "system",
  files = {
    dir = "common",
     client = {
     },
		shared = {
			--"network/"
		}
  },
  dependencies = {
    client = {
      ["team.meadows.ui"] = "^1.0.0-alpha.1"
    },
    shared = {
      atomic = "^1.0.0-alpha.1",
    },
    server = {
    	["team.meadows.zen"] = "^1.0.0-alpha.1"
    }
  },
  language = {},
}