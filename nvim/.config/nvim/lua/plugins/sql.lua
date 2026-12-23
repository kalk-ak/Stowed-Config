-- The SQL Lazy Extra supplies Dadbod, completion, Treesitter and Mason SQLFluff.
-- Keep formatting and linting on the same dialect, including DBUI scratch buffers.
local function sqlfluff_args(bufnr, filename)
    local dialect = vim.b[bufnr].sql_dialect or vim.g.sql_dialect
    if not dialect then
        -- Let SQLFluff read native project/user configuration when present.
        local dirs = { vim.fn.expand("~"), (vim.env.XDG_CONFIG_HOME or vim.fn.expand("~/.config")) .. "/sqlfluff" }
        for _, start in ipairs({ vim.fs.dirname(filename), vim.fn.getcwd() }) do
            dirs[#dirs + 1] = start
            for dir in vim.fs.parents(start) do
                dirs[#dirs + 1] = dir
            end
        end
        for _, dir in ipairs(dirs) do
            for _, name in ipairs({ ".sqlfluff", "pyproject.toml", "setup.cfg", "tox.ini", "pep8.ini" }) do
                local path = dir .. "/" .. name
                if vim.fn.filereadable(path) == 1 then
                    local content = table.concat(vim.fn.readfile(path), "\n")
                    if content:find("%[sqlfluff[%]:]") or content:find("%[tool%.sqlfluff[%.%]]") then
                        return { "--stdin-filename", filename }
                    end
                end
            end
        end

        local db = vim.b[bufnr].db or vim.w.db or vim.t.db or vim.g.db or vim.env.DATABASE_URL or ""
        local scheme = type(db) == "string" and db:match("^([%w]+):") or nil
        dialect = ({
            sqlite = "sqlite",
            sqlite3 = "sqlite",
            postgres = "postgres",
            postgresql = "postgres",
            mysql = "mysql",
        })[scheme] or "ansi"
    end
    return { "--stdin-filename", filename, "--dialect", dialect }
end

return {
    {
        "stevearc/conform.nvim",
        opts = function(_, opts)
            opts.formatters.sqlfluff = {
                require_cwd = false,
                args = function(_, ctx)
                    return vim.list_extend({ "format" }, vim.list_extend(sqlfluff_args(ctx.buf, ctx.filename), { "-" }))
                end,
            }
        end,
    },
    {
        "mfussenegger/nvim-lint",
        opts = function(_, opts)
            opts.linters.sqlfluff = function()
                local linter = vim.deepcopy(require("lint.linters.sqlfluff"))
                local filename = vim.api.nvim_buf_get_name(0)
                if filename == "" then
                    filename = vim.fn.getcwd() .. "/query.sql"
                end
                linter.args =
                    vim.list_extend({ "lint", "--format=json" }, vim.list_extend(sqlfluff_args(0, filename), { "-" }))
                return linter
            end
        end,
    },
}
