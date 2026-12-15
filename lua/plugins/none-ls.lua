return {
  "nvimtools/none-ls.nvim",
  dependencies = { "nvimtools/none-ls-extras.nvim" },
  config = function()
    local null_ls = require("null-ls") -- yes, still called "null-ls" in code

    -- Fallback prettier from the axo-front project when the current project has none
    local axo_prettier = vim.fn.expand("~/projects/axo-web-project/axo-front/node_modules/.bin/prettier")

    local function prettier_command(params, done)
      local local_bin = params.root and (params.root .. "/node_modules/.bin/prettier")
      if local_bin and vim.fn.executable(local_bin) == 1 then
        return done(local_bin)
      end
      if vim.fn.executable("prettier") == 1 then
        return done("prettier")
      end
      return done(axo_prettier)
    end

    null_ls.setup({
      sources = {
        null_ls.builtins.formatting.stylua.with({
          condition = function()
            return vim.fn.executable("stylua") == 1
          end,
        }),
        null_ls.builtins.formatting.prettier.with({
          filetypes = { "typescript", "typescriptreact" },
          dynamic_command = prettier_command,
          condition = function()
            return vim.fn.executable(axo_prettier) == 1 or vim.fn.executable("prettier") == 1
          end,
        }),
      },
    })

    -- Prettier with the sort-imports/tailwind plugins takes >1s; the default timeout is 1000ms
    local function format()
      vim.lsp.buf.format({ timeout_ms = 10000, name = "null-ls" })
    end

    vim.keymap.set("n", "<leader>gf", format, {})

    vim.api.nvim_create_autocmd("BufWritePre", {
      group = vim.api.nvim_create_augroup("NoneLsFormatOnSave", { clear = true }),
      pattern = { "*.ts", "*.tsx", "*.lua" },
      callback = format,
    })
  end,
}
