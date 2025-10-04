-- lua/lang_manager.lua
local M = {}

local state_file = vim.fn.stdpath('data') .. '/language_setup_state.json'

local managed_formatters_by_ft = {}

local function read_state()
  local file = io.open(state_file, 'r')
  if not file then return {} end
  local content = file:read('*a')
  file:close()
  local success, state = pcall(vim.fn.json_decode, content)
  return success and type(state) == 'table' and state or {}
end

local function write_state(state)
  local file = io.open(state_file, 'w')
  if not file then
    vim.notify('Failed to open state file for writing: ' .. state_file, vim.log.levels.ERROR)
    return
  end
  file:write(vim.fn.json_encode(state))
  file:close()
end

local function setup_conform(filetype, config)
  if not (config.conform and config.conform.formatters) then
    return
  end
  managed_formatters_by_ft[filetype] = config.conform.formatters
  local success, conform = pcall(require, "conform")
  if success then
    conform.setup({ formatters_by_ft = managed_formatters_by_ft })
  end
end

function M.setup_language(lang_module_name, filetype)
  local success, lang_config = pcall(require, 'lang.' .. lang_module_name)
  if not success or not lang_config then
    return
  end

  local lang_name = lang_module_name

  if lang_config.lsp and lang_config.lsp.setup then
    pcall(lang_config.lsp.setup)
  end
  setup_conform(filetype, lang_config)

  local state = read_state()
  if state[lang_name] then
    return
  end

  vim.notify('First time setup for ' .. lang_name .. '. Installing dependencies...', vim.log.levels.INFO, { title = 'Lang Manager' })

  -- Install Mason packages one-by-one for robustness
  if lang_config.mason and #lang_config.mason > 0 then
    vim.notify("Installing Mason packages: " .. vim.inspect(lang_config.mason), { title = "Lang Manager" })
    for _, package_name in ipairs(lang_config.mason) do
      if type(package_name) == "string" then
        pcall(vim.cmd, "MasonInstall " .. package_name)
      end
    end
  end

  -- Install Treesitter parsers using the Lua API with added safety
  if lang_config.treesitter and type(lang_config.treesitter) == 'table' then
    local parsers_to_install = {}
    -- Filter the list to ensure it only contains strings
    for _, parser_name in ipairs(lang_config.treesitter) do
      if type(parser_name) == "string" then
        table.insert(parsers_to_install, parser_name)
      end
    end

    if #parsers_to_install > 0 then
      vim.notify("Ensuring Treesitter parsers are installed: " .. vim.inspect(parsers_to_install), { title = "Lang Manager" })
      local success_ts, ts_installer = pcall(require, "nvim-treesitter.install")
      if success_ts then
        -- Pass the sanitized list to the installer
        pcall(ts_installer.ensure_installed, parsers_to_install)
      end
    end
  end

  state[lang_name] = true
  write_state(state)

  vim.notify(lang_name .. ' setup complete!', vim.log.levels.INFO, { title = 'Lang Manager' })
end

return M
