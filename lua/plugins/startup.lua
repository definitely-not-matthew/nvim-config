return {
  "startup-nvim/startup.nvim",
  dependencies = {
    "nvim-telescope/telescope.nvim",
    "nvim-lua/plenary.nvim",
    "nvim-telescope/telescope-file-browser.nvim",
  },
  config = function()
    require("startup").setup(require("startup.themes.my_theme"))

    -- Per-line gradient across the header (cyan -> purple -> pink)
    local stops = { "#00f5ff", "#33c1ff", "#5a8bff", "#8a63ff", "#b44bff", "#e03cff", "#ff3cac", "#ff6b81" }
    for i, c in ipairs(stops) do
      vim.api.nvim_set_hl(0, "StartupGrad" .. i, { fg = c, bold = true })
    end
    vim.api.nvim_set_hl(0, "StartupHeader", { fg = "#8a63ff", bold = true })

    local ns = vim.api.nvim_create_namespace("startup_gradient")
    local function paint(buf)
      vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
      local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      local hdr = {}
      for i, l in ipairs(lines) do
        if l:find("[█╗╔╝╚═║▄▀]") then
          table.insert(hdr, i)
        elseif #hdr > 0 then
          break
        end
      end
      for idx, lnum in ipairs(hdr) do
        local g = math.max(1, math.ceil(idx / #hdr * #stops))
        vim.api.nvim_buf_add_highlight(buf, ns, "StartupGrad" .. g, lnum - 1, 0, -1)
      end
      -- tagline, menu keys and footer accents
      for i, l in ipairs(lines) do
        if l:find("⚡") then
          vim.api.nvim_buf_add_highlight(buf, ns, "StartupGrad2", i - 1, 0, -1)
        elseif l:find("^%s*v%d+%.%d+") then
          vim.api.nvim_buf_add_highlight(buf, ns, "StartupGrad7", i - 1, 0, -1)
        end
      end
    end

    vim.api.nvim_create_autocmd("FileType", {
      pattern = "startup",
      callback = function(ev)
        vim.schedule(function() if vim.api.nvim_buf_is_valid(ev.buf) then paint(ev.buf) end end)
      end,
    })
  end,
}
