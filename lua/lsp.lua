-- advertise blink.cmp's completion capabilities to every server
vim.lsp.config("*", {
    capabilities = require("blink.cmp").get_lsp_capabilities(),
})

-- "standard" keeps real type errors, drops basedpyright's untyped-code noise
vim.lsp.config("basedpyright", {
    settings = { basedpyright = { analysis = { typeCheckingMode = "standard" } } },
})

-- clippy instead of plain `cargo check`: same errors plus lints
vim.lsp.config("rust_analyzer", {
    settings = { ["rust-analyzer"] = { check = { command = "clippy" } } },
})

vim.lsp.enable({ "gopls", "basedpyright", "rust_analyzer", "vtsls", "svelte" })

-- gd → LSP definition in buffers with a language server attached
-- list results go to Telescope (fuzzy + preview) instead of quickfix
vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(args)
        local builtin = require("telescope.builtin")
        local function map(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = args.buf, desc = desc })
        end

        map("gd", vim.lsp.buf.definition, "Go to definition")
        map("grr", builtin.lsp_references, "References")
        map("gri", builtin.lsp_implementations, "Implementations")
        map("gO", builtin.lsp_document_symbols, "Document symbols")
        map("<leader>s", builtin.lsp_dynamic_workspace_symbols, "Workspace symbols")
    end,
})

-- goimports + gofmt on save
vim.api.nvim_create_autocmd("BufWritePre", {
    pattern = "*.go",
    callback = function()
        local params = vim.lsp.util.make_range_params(0, "utf-16")
        params.context = { only = { "source.organizeImports" } }
        local result = vim.lsp.buf_request_sync(0, "textDocument/codeAction", params, 1000)
        for _, res in pairs(result or {}) do
            for _, action in pairs(res.result or {}) do
                if action.edit then
                    vim.lsp.util.apply_workspace_edit(action.edit, "utf-16")
                end
            end
        end
        vim.lsp.buf.format({ timeout_ms = 1000 })
    end,
})

-- rustfmt on save, via rust-analyzer
vim.api.nvim_create_autocmd("BufWritePre", {
    pattern = "*.rs",
    callback = function()
        vim.lsp.buf.format({ timeout_ms = 1000 })
    end,
})
