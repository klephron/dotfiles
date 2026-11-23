return {
  "hrsh7th/nvim-cmp",
  dependencies = {
    "saadparwaiz1/cmp_luasnip",
    "L3MON4D3/LuaSnip",
    "hrsh7th/cmp-buffer",
    "hrsh7th/cmp-path",
    "onsails/lspkind.nvim",
  },
  event = "InsertEnter",
  config = function()
    local utils = require("utils")
    local cmp = require("cmp")
    local luasnip = require("luasnip")
    local lspkind = require('lspkind')
    local protocol = require("vim.lsp.protocol")

    -- has non-whitespace characters before the cursor on the same line
    local function has_nonspace_before()
      local _, col = utils.unpack(vim.api.nvim_win_get_cursor(0))
      return col > 0
          and vim.api.nvim_get_current_line():sub(col, col):match("%s") == nil
    end

    local function cmp_menu_toggle()
      if not cmp.visible() then
        cmp.complete()
      else
        cmp.abort()
      end
    end

    local function cmp_menu_select_next()
      cmp.select_next_item({ behavior = cmp.SelectBehavior.Select })
    end

    local function cmp_menu_select_prev()
      cmp.select_prev_item({ behavior = cmp.SelectBehavior.Select })
    end

    local function cmp_complete_intellij(fallback)
      local visible = cmp.visible()
      local expandable_or_jumpable = luasnip.expand_or_locally_jumpable()

      if not visible and not has_nonspace_before() then
        return fallback()
      end

      if visible then
        local entry = cmp.get_selected_entry() or cmp.get_entries()[1]

        if entry then
          local exact = entry.exact

          local confirmed = cmp.confirm({ select = true }, function()
            -- after completion is done both confirm an exact,
            -- non-snippet completion and advance to the next snippet placeholder
            local item = entry:get_completion_item()
            local is_snippet =
                item.kind == protocol.CompletionItemKind.Snippet
                or item.insertTextFormat == protocol.InsertTextFormat.Snippet

            if exact and not is_snippet
                and luasnip.expand_or_locally_jumpable()
            then
              luasnip.expand_or_jump()
            end
          end)

          if confirmed then return end
        end
      end

      if expandable_or_jumpable then
        return luasnip.expand_or_jump()
      end

      return fallback()
    end

    cmp.config.disable = true -- disable default mappings
    cmp.setup({
      enabled = function()
        return not vim.tbl_contains({ "TelescopePrompt" }, vim.bo.filetype)
      end,
      preselect = cmp.PreselectMode.None,
      completion = {
        completeopt = "menu,menuone,noinsert",
      },
      snippet = {
        expand = function(args) luasnip.lsp_expand(args.body) end,
      },
      mapping = {
        ["<Tab>"] = cmp.mapping(cmp_complete_intellij, { "i", "s" }),
        ['<CR>'] = cmp.mapping(cmp.mapping.confirm({ select = false }), { "i", "s" }),
        ["<A-Space>"] = cmp.mapping(cmp.mapping.confirm({ select = true }), { "i", "s" }),

        ["<C-n>"] = cmp.mapping(cmp_menu_select_next, { "i", "s" }),
        ["<C-p>"] = cmp.mapping(cmp_menu_select_prev, { "i", "s" }),

        ["<C-f>"] = cmp.mapping(cmp.mapping.scroll_docs(-1), { "i", "s" }),
        ["<C-d>"] = cmp.mapping(cmp.mapping.scroll_docs(1), { "i", "s" }),

        ["<C-l>"] = cmp.mapping(cmp_menu_toggle, { "i" }),
        ["<A-l>"] = cmp.mapping(cmp_menu_toggle, { "i" }),

        ["<C-q>"] = cmp.mapping { i = cmp.mapping.abort() },
        ["<A-q>"] = cmp.mapping { i = cmp.mapping.abort() },
        ["<A-k>"] = cmp.mapping { i = cmp.mapping.abort() },
      },
      window = {
        completion = cmp.config.window.bordered({ border = 'rounded' }),
        documentation = cmp.config.window.bordered({ border = 'rounded' }),
      },
      formatting = {
        fields = { "icon", "abbr", "menu" },
        format = lspkind.cmp_format({
          maxwidth = {
            abbr = function() return math.floor(0.25 * vim.o.columns) end,
            menu = function() return math.floor(0.30 * vim.o.columns) end,
          },
          ellipsis_char = '…',
          show_labelDetails = true,
          before = function(entry, vim_item)
            return vim_item
          end
        })
      },
      duplicates = {
        nvim_lsp = 1,
        luasnip = 1,
        cmp_tabnine = 1,
        buffer = 1,
        path = 1,
      },
      sources = {
        { name = "copilot",  priority = 1250, group_index = 2 },
        { name = "nvim_lsp", priority = 1000 },
        { name = "luasnip",  priority = 750 },
        { name = "buffer",   priority = 500 },
        { name = "path",     priority = 250 },
      },
      experimental = {
        ghost_text = false
      }
    })
  end
}
