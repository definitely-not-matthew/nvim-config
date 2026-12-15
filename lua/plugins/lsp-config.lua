return {
  {
    "williamboman/mason.nvim",
    config = function()
      require("mason").setup()
    end,
  },
  {
    "b0o/schemastore.nvim",
    lazy = true,
  },
  {
    "williamboman/mason-lspconfig.nvim",
    config = function()
      require("mason-lspconfig").setup({
        ensure_installed = { "lua_ls", "ts_ls", "omnisharp", "powershell_es", "jedi_language_server", "eslint" },
      })
    end,
  },
  {
    "jay-babu/mason-nvim-dap.nvim",
    dependencies = { "mfussenegger/nvim-dap" },
    config = function()
      require("mason-nvim-dap").setup({
        ensure_installed = { "netcoredbg" }, -- Automatically install netcoredbg
        automatic_setup = true,          -- Automatically configure DAP for installed debuggers
      })
      -- Optional: Manually configure dap if needed
      local dap = require("dap")
      dap.adapters.coreclr = {
        type = "executable",
        command = vim.fn.stdpath("data") .. "/mason/bin/netcoredbg",
        args = { "--interpreter=vscode" },
      }
      dap.configurations.cs = {
        {
          type = "coreclr",
          name = "Launch",
          request = "launch",
          program = function()
            return vim.fn.input("Path to dll: ", vim.fn.getcwd() .. "/bin/Debug/", "file")
          end,
        },
      }
    end,
  },
  -- DAP UI Setup (Optional for Better Experience)
  {
    "rcarriga/nvim-dap-ui",
    dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" },
    config = function()
      local dap, dapui = require("dap"), require("dapui")
      dapui.setup()
      dap.listeners.after.event_initialized["dapui_config"] = function()
        dapui.open()
      end
      dap.listeners.before.event_terminated["dapui_config"] = function()
        dapui.close()
      end
      dap.listeners.before.event_exited["dapui_config"] = function()
        dapui.close()
      end
    end,
  },
  {
    "neovim/nvim-lspconfig",
    config = function()
      local capabilities = require("cmp_nvim_lsp").default_capabilities()

      vim.lsp.config("*", { capabilities = capabilities })

      vim.lsp.config("jsonls", {
        settings = {
          json = {
            schemas = require("schemastore").json.schemas(),
            validate = { enable = true },
            extra = {
              {
                description = "UI Config Schema",
                fileMatch = { "**/ui-config.json" }, -- or your actual JSON file name
                url = "file:///home/your-user/dev/myproject/app/json-schemas/ui-config.schema.json",
              },
            }
          }
        }
      })
      vim.diagnostic.config({
        underline = true,
        virtual_text = {
          spacing = 5,
          severity = { min = vim.diagnostic.severity.WARN },
        },
        update_in_insert = true,
      })
      vim.lsp.config("eslint", {
        on_attach = function(client, bufnr)
          -- Automatically format files on save if eslint is attached
          if client.server_capabilities.documentFormattingProvider then
            vim.api.nvim_create_autocmd("BufWritePre", {
              buffer = bufnr,
              command = "EslintFixAll", -- Runs the eslint auto-fix command
            })
          end
        end,
        settings = {
          -- Optional: adjust eslint behavior
          eslint = {
            packageManager = "yarn", -- Or "npm" or "pnpm"
          },
        },
      })
      vim.lsp.enable({
        "lua_ls", "html", "ts_ls", "omnisharp", "powershell_es",
        "jedi_language_server", "jsonls", "eslint",
      })
      vim.keymap.set("n", "K", vim.lsp.buf.hover, {})
      vim.keymap.set("n", "gd", vim.lsp.buf.definition, {})
      vim.keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, {})
    end,
  },
}
