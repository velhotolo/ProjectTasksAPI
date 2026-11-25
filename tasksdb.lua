local sqlite3 = require("lsqlite3")
local db = sqlite3.open("app.db")



db:exec("PRAGMA foreign_keys = ON;")

db:exec([[CREATE TABLE IF NOT EXISTS tasks (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    tag TEXT NOT NULL,
    deadline TEXT NOT NULL,
    project_id INTEGER NOT NULL,
    FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE
);]])

local T = {}

function T.getAllByProjectId(project_id)
    local stmt = db:prepare("SELECT id, name, tag, deadline, project_id FROM tasks WHERE project_id = ?")
    if not stmt then
        return {}
    end

    stmt:bind_values(project_id)

    local tasks = {}
    while stmt:step() == sqlite3.ROW do
        table.insert(tasks, stmt:get_named_values())
    end
    stmt:finalize()
    return tasks
end

function T.getById(id)
    local stmt = db:prepare("SELECT name, tag, deadline, project_id, id FROM tasks WHERE id = ?")
    if not stmt then
        return nil
    end

    stmt:bind_values(id)

    local task = nil
    if stmt:step() == sqlite3.ROW then
        task = stmt:get_named_values()
    end

    stmt:finalize()
    return task
end

function T.create(name, tag, deadline, project_id)
    local stmt = db:prepare("INSERT INTO tasks (name, tag, deadline, project_id) VALUES (?, ?, ?, ?)")
    if not stmt then
        return nil
    end

    stmt:bind_values(name, tag, deadline, project_id)

    local res = stmt:step()
    stmt:finalize()

    return res == sqlite3.DONE and db:last_insert_rowid() or nil
end

function T.update(name, tag, deadline, project_id, id)
    local stmt = db:prepare("UPDATE tasks SET name = ?, tag = ?, deadline = ?, project_id = ? WHERE id = ?")

    if not stmt then
        return false
    end

    stmt:bind_values(name, tag, deadline, project_id, id)

    local res = stmt:step()
    stmt:finalize()

    return res == sqlite3.DONE and db:changes() > 0
end

function T.delete(id)
    local stmt = db:prepare("DELETE FROM tasks WHERE id = ?")
    if not stmt then
        return false
    end

    stmt:bind_values(id)

    local res = stmt:step()
    stmt:finalize()

    return res == sqlite3.DONE and db:changes() > 0
end

return T
