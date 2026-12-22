-- VimTeX reads these when the first TeX buffer opens.
if vim.fn.has("win32") == 1 then
    vim.g.vimtex_view_method = "general"
    vim.g.vimtex_view_general_viewer = "SumatraPDF.exe"
    vim.g.vimtex_view_general_options = "-reuse-instance -forward-search @tex @line @pdf"

    -- Tectonic requires its output directory to exist even for a single-file project.
    vim.api.nvim_create_autocmd("User", {
        pattern = "VimtexEventInitPost",
        group = vim.api.nvim_create_augroup("WindowsSetupVimtex", { clear = true }),
        callback = function()
            local project = vim.b.vimtex
            if project and project.compiler and project.compiler.name == "tectonic"
                and project.compiler.out_dir == "build" then
                vim.fn.mkdir(vim.fs.joinpath(project.root, "build"), "p")
            end
        end,
    })
end
