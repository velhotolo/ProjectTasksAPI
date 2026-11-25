local sqlite3 = require("lsqlite3")
local db = sqlite3.open("app.db")


-- Activating Foreign Keys
db:exec("PRAGMA foreign_keys = ON;")

db:exec([[CREATE TABLE IF NOT EXISTS projects (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    tags TEXT NOT NULL
);]])

local P = {}

function P.getAll()
    local projects = {}
    local stmt = db:prepare("SELECT id, name, tags FROM projects ORDER BY id ASC")

    if not stmt then
        return projects
    end

    while stmt:step() == sqlite3.ROW do
          table.insert(projects, stmt:get_named_values())
    end

    stmt:finalize()
    return projects
end

function P.getById(id)
    local stmt = db:prepare("SELECT id, name, tags FROM projects WHERE id = ?")

    if not stmt then
        return nil
    end

    stmt:bind_values(id)

    local project = nil
    if stmt:step() == sqlite3.ROW then
        project = stmt:get_named_values()
    end
    stmt:finalize()
    return project
end

function P.create(name, tags)
    local stmt = db:prepare("INSERT INTO projects (name, tags) VALUES (?, ?)")
    if not stmt then
        return nil
    end

    stmt:bind_values(name, tags)

    local res = stmt:step()
    stmt:finalize()

   return res == sqlite3.DONE and db:last_insert_rowid() or nil
end

function P.update(name, tags, id)
    local stmt = db:prepare("UPDATE projects SET name = ?, tags = ? WHERE id = ?")

    if not stmt then
        return false
    end

    stmt:bind_values(name, tags, id)

    local res = stmt:step()

    stmt:finalize()

    return res == sqlite3.DONE and db:changes() > 0
end

function P.delete(id)
    local stmt = db:prepare("DELETE FROM projects WHERE id = ?")
    if not stmt then
        return false
    end

    stmt:bind_values(id)
    local res = stmt:step()
    stmt:finalize()

    return res == sqlite3.DONE and db:changes() > 0
end

return P
