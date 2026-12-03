-- Previsualizador en navegador para HTML (y markdown, asciidoc, svg).
-- Equivalente a markdown-preview.nvim pero para archivos web.

-- Reconstruye la URL del preview igual que lo hace el comando :LivePreview start,
-- pero usando "localhost" como host (0.0.0.0 no es navegable) y la copia al
-- portapapeles, porque en el terminal una URL larga se parte en varias lineas
-- y deja de ser clickeable.
local function preview_url(filepath)
  local utils = require("livepreview.utils")
  local cfg = require("livepreview.config").config
  local fs = vim.fs

  filepath = fs.normalize(filepath or vim.api.nvim_buf_get_name(0))
  local urlpath = cfg.dynamic_root and fs.basename(filepath)
    or utils.get_relative_path(filepath, fs.normalize(vim.uv.cwd() or ""))
  if not urlpath then
    return nil
  end
  return ("http://localhost:%d/%s"):format(cfg.port, vim.uri_encode(urlpath))
end

local function yank_url()
  local url = preview_url()
  if not url then
    vim.notify("live-preview: el archivo actual no esta bajo el cwd", vim.log.levels.WARN)
    return
  end
  vim.fn.setreg("+", url)
  vim.fn.setreg('"', url)
  vim.notify("Copiado: " .. url)
end

return {
  {
    "brianhuster/live-preview.nvim",
    dependencies = { "folke/snacks.nvim" },
    cmd = { "LivePreview" },
    ft = { "html", "css", "javascript", "markdown", "asciidoc", "svg" },
    opts = {
      port = 9190,
      browser = "default",
      -- Sirve desde el directorio del archivo en vez de la raíz del cwd
      dynamic_root = false,
      sync_scroll = true,
      picker = "snacks",
      -- En sesiones SSH escucha en todas las interfaces para poder abrirlo
      -- desde la máquina local (igual que mkdp_open_to_the_world).
      address = (vim.env.SSH_TTY or vim.env.SSH_CONNECTION) and "0.0.0.0" or "127.0.0.1",
    },
    config = function(_, opts)
      require("livepreview.config").set(opts)
      vim.api.nvim_create_user_command("LivePreviewUrl", yank_url, {
        desc = "Copia al portapapeles la URL del preview del buffer actual",
      })
    end,
    keys = {
      {
        "<leader>cw",
        function()
          vim.cmd("LivePreview start")
          vim.schedule(yank_url)
        end,
        desc = "Live Preview (web) iniciar + copiar URL",
      },
      { "<leader>cW", "<cmd>LivePreview close<cr>", desc = "Live Preview (web) cerrar" },
      { "<leader>cu", "<cmd>LivePreviewUrl<cr>", desc = "Live Preview (web) copiar URL" },
      { "<leader>cf", "<cmd>LivePreview pick<cr>", desc = "Live Preview (web) elegir archivo" },
    },
  },
}
