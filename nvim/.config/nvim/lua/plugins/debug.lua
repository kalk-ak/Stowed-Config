return {
    {
        "mfussenegger/nvim-dap",
        -- dap.core supplies the <leader>d bindings, signs, and launch.json support.
        -- Language extras configure Python, C/C++, and Java adapters.
        keys = {
            {
                "<F9>",
                function()
                    require("dap").toggle_breakpoint()
                end,
                desc = "Toggle Breakpoint",
            },
            {
                "<F5>",
                function()
                    require("dap").continue()
                end,
                desc = "Run/Continue",
            },
            {
                "<F10>",
                function()
                    require("dap").step_over()
                end,
                desc = "Step Over",
            },
            {
                "<F11>",
                function()
                    require("dap").step_into()
                end,
                desc = "Step Into",
            },
            {
                "<S-F11>",
                function()
                    require("dap").step_out()
                end,
                desc = "Step Out",
            },
            {
                "<F1>",
                function()
                    require("dap").step_into()
                end,
                desc = "Step Into",
            },
            {
                "<F2>",
                function()
                    require("dap").step_over()
                end,
                desc = "Step Over",
            },
            {
                "<F3>",
                function()
                    require("dap").step_out()
                end,
                desc = "Step Out",
            },
            {
                "<F4>",
                function()
                    require("dap").step_back()
                end,
                desc = "Step Back",
            },
        },
    },
    -- dap.core supplies nvim-dap-ui and nvim-dap-virtual-text.
    -- Language extras configure the installed adapters directly.
    { "jay-babu/mason-nvim-dap.nvim", enabled = false },
    {
        "mfussenegger/nvim-dap-python",
        config = function()
            -- A system Python upgrade can leave Mason's virtualenv unusable.
            -- Check imports and fall back to the configured Python host.
            local candidates = {
                vim.fn.stdpath("data") .. "/mason/packages/debugpy/venv/bin/python",
                vim.g.python3_host_prog or "python3",
                "python3",
            }
            for _, python in ipairs(candidates) do
                if vim.fn.executable(python) == 1 then
                    local result = vim.system({ python, "-B", "-c", "import debugpy" }):wait(3000)
                    if result.code == 0 then
                        require("dap-python").setup(python)
                        return
                    end
                end
            end
            vim.notify("No working debugpy found. Reinstall debugpy with :Mason.", vim.log.levels.ERROR)
        end,
    },
    {
        "mason-org/mason.nvim",
        opts = { ensure_installed = { "debugpy" } },
    },
}
