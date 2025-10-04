# nvim-auto-lang  ऑटो-भाषा 自動言語

<div align="center">
  <img src="https://raw.githubusercontent.com/mangeshrex/mangeshrex/master/assets/nvim-auto-lang.gif" alt="nvim-auto-lang-demo" />
</div>

<p align="center">
  <a href="https://dotfyle.com/plugins/mangeshrex/nvim-auto-lang">
    <img alt="Dotfyle" src="https://img.shields.io/badge/dotfyle-black?logo=dotfyle&logoColor=white" />
  </a>
  <a href="https://github.com/mangeshrex/nvim-auto-lang/stargazers">
    <img alt="GitHub stars" src="https://img.shields.io/github/stars/mangeshrex/nvim-auto-lang" />
  </a>
  <a href="https://github.com/mangeshrex/nvim-auto-lang/issues">
    <img alt="GitHub issues" src="https://img.shields.io/github/issues/mangeshrex/nvim-auto-lang" />
  </a>
  <a href="https://github.com/mangeshrex/nvim-auto-lang/blob/main/LICENSE">
    <img alt="GitHub license" src="https://img.shields.io/github/license/mangeshrex/nvim-auto-lang" />
  </a>
</p>

**`nvim-auto-lang`** es un plugin para Neovim que automatiza la configuración de tu entorno de desarrollo. Su objetivo es simple: abres un archivo y, si las herramientas para ese lenguaje no están instaladas, el plugin se encarga de hacerlo por ti.

## ✨ Filosofía

La idea es eliminar la fricción de configurar un nuevo lenguaje. No más buscar qué LSP instalar, qué formateador usar o qué parser de Treesitter es necesario. `nvim-auto-lang` utiliza una configuración basada en convenciones para que puedas empezar a programar de inmediato.

## 🚀 Características

- **Instalación Automática**: Instala servidores LSP, formateadores y parsers de Treesitter la primera vez que abres un tipo de archivo.
- **Cero Configuración (Casi)**: Funciona sin necesidad de configuración inicial para los lenguajes soportados.
- **Extensible**: Añadir soporte para un nuevo lenguaje es tan simple como crear un archivo de configuración.
- **Basado en `mason.nvim`**: Aprovecha `mason.nvim` para la gestión de paquetes.
- **Integración con `conform.nvim`**: Configura automáticamente los formateadores para `conform.nvim`.

## 📋 Requisitos

- [Neovim](https://github.com/neovim/neovim) >= 0.8.0
- [wbthomason/packer.nvim](https://github.com/wbthomason/packer.nvim) o [folke/lazy.nvim](https://github.com/folke/lazy.nvim)
- [williamboman/mason.nvim](https://github.com/williamboman/mason.nvim)
- [nvim-treesitter/nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter)
- [stevearc/conform.nvim](https://github.com/stevearc/conform.nvim)

## 📦 Instalación

### Con `lazy.nvim`

```lua
{
  "mangeshrex/nvim-auto-lang",
  config = function()
    require("auto-lang").setup()
  end,
}
```

### Con `packer.nvim`

```lua
use {
  "mangeshrex/nvim-auto-lang",
  config = function()
    require("auto-lang").setup()
  end,
}
```

## ⚙️ Uso

Simplemente instala el plugin y ¡listo! La próxima vez que abras un archivo de un lenguaje soportado (por ejemplo, un archivo `.py`), `nvim-auto-lang` verificará si las herramientas necesarias están instaladas. Si no lo están, te notificará y las instalará.

## 🛠️ Cómo Añadir un Nuevo Lenguaje

Esta es la parte más interesante. Para añadir soporte para un nuevo lenguaje, necesitas crear un archivo en `lua/lang/`. Por ejemplo, para añadir soporte para `python`:

1.  Crea el archivo `lua/lang/python.lua`.
2.  Añade la siguiente configuración:

```lua
-- lua/lang/python.lua
return {
  -- Lista de filetypes que activarán esta configuración
  filetypes = { "python" },

  -- Paquetes a instalar con Mason
  mason = {
    "pyright", -- Servidor LSP
    "black",   -- Formateador
  },

  -- Parsers de Treesitter a instalar
  treesitter = {
    "python",
  },

  -- Configuración para conform.nvim
  conform = {
    formatters = {
      -- Lista de formateadores a usar para el filetype
      python = { "black" },
    },
  },

  -- (Opcional) Configuración avanzada del LSP
  lsp = {
    setup = function()
      -- Aquí puedes añadir configuraciones específicas para el LSP
      -- Por ejemplo, usando lspconfig
      require("lspconfig").pyright.setup({})
    end,
  },
}
```

¡Eso es todo! La próxima vez que abras un archivo `.py`, `nvim-auto-lang` se encargará del resto.

## 📜 Licencia

Distribuido bajo la licencia MIT. Ver `LICENSE` para más información.
