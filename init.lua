-- lua/auto-lang/init.lua

local M = {}

-- This function will be called from our lazy.nvim spec
function M.setup()
  -- This function scans the lua/lang directory and builds a map
  -- from a filetype (e.g., "javascript") to its language config name (e.g., "typescript")
  local function build_filetype_map()
    local map = {}
    local lang_files = vim.api.nvim_get_runtime_file("lua/lang/*.lua", true)

    for _, lang_file_path in ipairs(lang_files) do
      local module_name = vim.fn.fnamemodify(lang_file_path, ":t"):gsub("%.lua$", "")
      local success, lang_config = pcall(require, "lang." .. module_name)
      if success and lang_config and lang_config.filetypes and type(lang_config.filetypes) == "table" then
        for _, ft in ipairs(lang_config.filetypes) do
          map[ft] = module_name
        end
      end
    end
    return map
  end

  local filetype_map = build_filetype_map()
  local manager_group = vim.api.nvim_create_augroup('AutoLangManagerGroup', { clear = true })

  vim.api.nvim_create_autocmd('FileType', {
    pattern = '*',
    group = manager_group,
    callback = function()
      local current_ft = vim.bo.filetype
      local lang_module_name = filetype_map[current_ft]

      if lang_module_name then
        vim.defer_fn(function()
          -- Require the manager from within our own plugin
          local success, manager = pcall(require, 'auto-lang.manager')
          if success then
            manager.setup_language(lang_module_name, current_ft)
          end
        end, 100)
      end
    end,
    desc = 'Auto-lang: Setup language environment based on filetype.',
  })
end

return M
