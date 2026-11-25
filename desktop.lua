pcall(require, "luarocks.loader")
local Pegasus = require("pegasus")
local json = require("dkjson")
local db = require("tasksdb")
local dbprj = require("projectsdb")

local server = Pegasus:new({
    host = "127.0.0.1",
    port = 3000
})

local MAX_BODY_BYTES = 8 * 1024
local MAX_NAME_LENGTH = 100

-- Helpers
local function send_json(rep, status, data)
    rep:addHeader("Content-Type", "application/json")
    rep:statusCode(status)
    rep:write(json.encode(data))
end

local function get_raw_body(req)
    if type(req.body) == "string" and #req.body > 0 then
        if #req.body > MAX_BODY_BYTES then
            return nil, "Request body too big.", 413
        end
        return req.body
    end

    local headers = req:headers() or {}
    local content_length = tonumber(headers["Content-Length"] or headers["content-length"])

    if not content_length or content_length <= 0 then
        return nil, "Request body empty or invalid.", 400
    end

    if content_length > MAX_BODY_BYTES then
        return nil, "Request body too big.", 413
    end

    local ok, data = pcall(function()
        return req:receiveBody(content_length)
    end)

    if ok and data then
        return data
    end

    if not ok or not data then
        return "Request body empty or invalid.", 400
    end
end
-- Project parser
local function parse_project(req)
    local raw, body_err, body_status = get_raw_body(req)

    if not raw then
        return nil, body_err, body_status
    end

    local payload, _, err = json.decode(raw)
    if err or type(payload) ~= "table" then
        return nil, "Invalid JSON.", 400
    end

    if type(payload.name) ~= "string" or #payload.name > MAX_NAME_LENGTH then
        return nil, "'name' is invalid or too long.", 400
    end

    if type(payload.tags) ~= "string" or #payload.tags > MAX_NAME_LENGTH then
        return nil, "Invalid or missing 'tags'", 400
    end

    if type(payload.tags) ~= "string" or #payload.tags > MAX_NAME_LENGTH then
        return nil, "Invalid or missing 'tags'", 400
    end
    return payload
end
-- Task parser
local function parse_task(req)
    local raw, body_err, body_status = get_raw_body(req)

    if not raw then
        return nil, body_err, body_status
    end

    local payload, _, err = json.decode(raw)
    if err or type(payload) ~= "table" then
        return nil, "Invalid JSON.", 400
    end

    if type(payload.name) ~= "string" or #payload.name > MAX_NAME_LENGTH then
        return nil, "Invalid 'name'", 400
    end
    -- Validating task's deadline
    local deadline = payload.deadline
    if type(deadline) ~= "string" or not deadline:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$") then
        return nil, "Deadline must be in YYYY-MM-DD format.", 400
    end

    local year, month, day = deadline:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
    local y, m, d = tonumber(year), tonumber(month), tonumber(day)
    if m < 1 or m > 12 or d < 1 or d > 31 or y < 1900 or y > 2100 then
        return nil, "Invalid date values.", 400
    end
    return payload
end

local function handle(req, rep)
    local path = req:path()
    local method = req:method()
    -- Capturing IDs from the URLs directly
    local project_id = path:match("^/projects/(%d+)$")
    local project_id_tasks = path:match("^/projects/(%d+)/tasks$")
    local task_id = path:match("^/tasks/(%d+)$")

    -- Project Routes
    -- Listing projects
    if path == "/projects" and method == "GET" then
        return send_json(rep, 200, dbprj.getAll())
    elseif project_id and method == "GET" then
        local p_id = tonumber(project_id)
        local project = dbprj.getById(p_id)
        if project then
            project.tasks = db.getAllByProjectId(p_id)
            return send_json(rep, 200, project)
        end
        return send_json(rep, 404, { error = "Project not found." })
        -- Posting new Projects
    elseif path == "/projects" and method == "POST" then
        local data, err, status = parse_project(req)
        if not data then
            return send_json(rep, status, { error = err })
        end

        local new_id = dbprj.create(data.name, data.tags)
        if new_id then
            return send_json(rep, 201, dbprj.getById(new_id))
        end
        return send_json(rep, 500, { error = "Database error." })
        -- Delete projects
    elseif project_id and method == "DELETE" then
        if dbprj.delete(tonumber(project_id)) then
            return send_json(rep, 200, { message = "Project deleted." })
        end
        return send_json(rep, 404, { error = "Project not found." })

        -- Tasks Routes
        -- Listing tasks
    elseif project_id_tasks and method == "GET" then
        local p_id = tonumber(project_id_tasks)

        if not dbprj.getById(p_id) then
            return send_json(rep, 404, { error = "Project not found." })
        end

        local tasks = db.getAllByProjectId(p_id)
        return send_json(rep, 200, tasks)

        -- Creating new Tasks
    elseif project_id_tasks and method == "POST" then
        local data, err, status = parse_task(req)
        if not data then return send_json(rep, status, { error = err }) end

        local p_id = tonumber(project_id_tasks)
        local new_id = db.create(data.name, data.tag, data.deadline, p_id)
        if new_id then return send_json(rep, 201, db.getById(new_id)) end
        return send_json(rep, 500, { error = "Database error." })

        -- Getting individual tasks
    elseif task_id and method == "GET" then
        local t_id = tonumber(task_id)
        local task = db.getById(t_id)
        if task then
            return send_json(rep, 200, task)
        end
        return send_json(rep, 404, { error = "Task not found." })

        -- Deleting tasks
    elseif task_id and method == "DELETE" then
        local del_id = tonumber(task_id)
        local deletator = db.delete(del_id)
        if deletator then
            return send_json(rep, 200, { message = "Task deleted." })
        else
            return send_json(rep, 404, { error = "Task not found." })
        end
    else
        return send_json(rep, 404, { error = "Route not found." })
    end
end

-- Starting server
server:start(function(req, rep)
    local ok, err = pcall(handle, req, rep)
    if not ok then
        print("Internal error: " .. tostring(err))
        pcall(send_json, rep, 500, { error = "Internal server error. " })
    end
end)
