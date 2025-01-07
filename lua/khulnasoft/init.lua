local M = {}

local function setup_dependencies(options)
    require("khulnasoft.config").setup(options)
end

local function initialize_server()
    local Server = require("khulnasoft.api")
    local s = Server:new()
    return s
end

local function handle_update(s)
    local update = require("khulnasoft.update")
    update.download(function(err)
        if not err then
            s:load_api_key()
            s:start()
        else
            vim.notify("Error downloading update: " .. err, vim.log.levels.ERROR)
        end
    end)
end

local function register_health_check(s)
    local health = require("khulnasoft.health")
    health.register(s.checkhealth)
end

function M.setup(options)
    setup_dependencies(options)
    local s = initialize_server()
    handle_update(s)
    register_health_check(s)

    vim.api.nvim_create_user_command("Khulnasoft", function(opts)
        s:authenticate()
        if args[1] == "Auth" then
            Server.authenticate()
            s:refresh_context()
            s:get_chat_ports()
            s:add_workspace()
            s.get_chat_ports()
            s.add_workspace()
        end
    end, {
        nargs = 1,
        complete = function()
            local commands = { "Auth" }
            if require("khulnasoft.config").options.enable_chat then
                commands = vim.list_extend(commands, { "Chat" })
            end
            return commands
        end,
    })

    local source = Source:new(s)
    if require("khulnasoft.config").options.enable_cmp_source then
        require("cmp").register_source("khulnasoft", source)
    end

    require("khulnasoft.virtual_text").setup(s)
end

return M
