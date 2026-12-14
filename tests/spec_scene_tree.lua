local h = require("tests.helpers")

local function with_temp_project(fn)
  local root = vim.fn.tempname()
  vim.fn.mkdir(root, "p")
  vim.fn.writefile({ "; Engine configuration file." }, root .. "/project.godot")

  local ok, err = pcall(fn, root)

  pcall(vim.fn.delete, root, "rf")

  if not ok then
    error(err)
  end
end

return {
  {
    name = "scene tree parser extracts hierarchy and attached scripts",
    run = function()
      h.clear_module("godotdev.scene_tree")
      local scene_tree = require("godotdev.scene_tree")

      local parsed = scene_tree._parse_scene({
        "[gd_scene format=3]",
        '[ext_resource type="Script" path="res://scripts/player.gd" id="1"]',
        '[node name="Main" type="Node2D"]',
        '[node name="Player" type="CharacterBody2D" parent="."]',
        'script = ExtResource("1")',
        '[node name="Weapon" type="Node" parent="Player"]',
      })

      h.assert_equal(#parsed.nodes, 3)
      h.assert_equal(parsed.nodes[1].path, ".")
      h.assert_equal(parsed.nodes[2].path, "Player")
      h.assert_equal(parsed.nodes[2].script, "res://scripts/player.gd")
      h.assert_equal(parsed.nodes[3].path, "Player/Weapon")
      h.assert_equal(parsed.nodes[3].depth, 2)
    end,
  },
  {
    name = "scene tree opens with nerdfont icons for current scene and copies node path",
    run = function()
      h.clear_module("godotdev.scene_tree")
      h.clear_module("godotdev")
      local scene_tree = require("godotdev.scene_tree")
      require("godotdev").opts.scene_tree = {
        icons = "nerdfont",
      }

      with_temp_project(function(root)
        local scene = root .. "/scenes/Main.tscn"
        vim.fn.mkdir(vim.fs.dirname(scene), "p")
        vim.fn.writefile({
          "[gd_scene format=3]",
          '[node name="Main" type="Node2D"]',
          '[node name="Player" type="CharacterBody2D" parent="."]',
        }, scene)

        local buf = vim.api.nvim_create_buf(false, true)
        vim.api.nvim_buf_set_name(buf, scene)
        vim.api.nvim_set_current_buf(buf)

        local ok = scene_tree.open()
        h.assert_truthy(ok)
        h.assert_equal(
          scene_tree._state.lines[1],
          "Scene: res://scenes/Main.tscn    y yank | <CR> jump | g script | r refresh | q close"
        )
        h.assert_equal(scene_tree._state.lines[2], " Main [Node2D]")
        h.assert_equal(scene_tree._state.lines[3], "   Player [CharacterBody2D]")

        local tree_buf = scene_tree._state.buffer
        local tree_win = scene_tree._state.window
        vim.api.nvim_set_current_win(tree_win)
        vim.api.nvim_win_set_cursor(tree_win, { 3, 0 })

        local copied
        h.with_field(vim.fn, "setreg", function(_register, value)
          copied = value
        end, function()
          local copied_ok = scene_tree.copy_node_path()
          h.assert_truthy(copied_ok)
        end)

        h.assert_equal(copied, "Player")

        pcall(vim.api.nvim_buf_delete, tree_buf, { force = true })
        pcall(vim.api.nvim_buf_delete, buf, { force = true })
      end)
    end,
  },
  {
    name = "scene tree resolves the only attached scene for a script",
    run = function()
      h.clear_module("godotdev.scene_tree")
      local scene_tree = require("godotdev.scene_tree")

      with_temp_project(function(root)
        local script = root .. "/scripts/player.gd"
        local scene = root .. "/scenes/Main.tscn"
        vim.fn.mkdir(vim.fs.dirname(script), "p")
        vim.fn.mkdir(vim.fs.dirname(scene), "p")
        vim.fn.writefile({ "extends Node" }, script)
        vim.fn.writefile({
          "[gd_scene format=3]",
          '[ext_resource type="Script" path="res://scripts/player.gd" id="1"]',
          '[node name="Main" type="Node2D"]',
          '[node name="Player" type="CharacterBody2D" parent="."]',
          'script = ExtResource("1")',
        }, scene)

        local buf = vim.api.nvim_create_buf(false, true)
        vim.api.nvim_buf_set_name(buf, script)
        vim.api.nvim_set_current_buf(buf)

        h.assert_equal(scene_tree._resolve_scene(), "res://scenes/Main.tscn")

        pcall(vim.api.nvim_buf_delete, buf, { force = true })
      end)
    end,
  },
  {
    name = "scene tree falls back to vim.ui.select when telescope is unavailable",
    run = function()
      local prompt
      local choices

      h.clear_module("godotdev.scene_tree")
      local scene_tree = require("godotdev.scene_tree")

      with_temp_project(function(root)
        local script = root .. "/scripts/player.gd"
        local scene_a = root .. "/scenes/A.tscn"
        local scene_b = root .. "/scenes/B.tscn"
        vim.fn.mkdir(vim.fs.dirname(script), "p")
        vim.fn.mkdir(vim.fs.dirname(scene_a), "p")
        vim.fn.writefile({ "extends Node" }, script)
        for _, scene in ipairs({ scene_a, scene_b }) do
          vim.fn.writefile({
            "[gd_scene format=3]",
            '[ext_resource type="Script" path="res://scripts/player.gd" id="1"]',
            '[node name="Main" type="Node2D"]',
            'script = ExtResource("1")',
          }, scene)
        end

        local buf = vim.api.nvim_create_buf(false, true)
        vim.api.nvim_buf_set_name(buf, script)
        vim.api.nvim_set_current_buf(buf)

        h.with_field(vim.ui, "select", function(items, opts, on_choice)
          choices = items
          prompt = opts.prompt
          on_choice("res://scenes/B.tscn")
        end, function()
          local ok = scene_tree.open()
          h.assert_truthy(ok)
        end)

        h.assert_equal(prompt, "Scenes using current script")
        h.assert_equal(#choices, 2)
        h.assert_equal(scene_tree._state.scene, "res://scenes/B.tscn")

        pcall(vim.api.nvim_buf_delete, scene_tree._state.buffer, { force = true })
        pcall(vim.api.nvim_buf_delete, buf, { force = true })
      end)
    end,
  },
  {
    name = "scene tree supports ascii icons and disabling icons",
    run = function()
      h.clear_module("godotdev.scene_tree")
      h.clear_module("godotdev")
      local scene_tree = require("godotdev.scene_tree")

      local parsed = scene_tree._parse_scene({
        "[gd_scene format=3]",
        '[node name="Main" type="Node2D"]',
        '[node name="Panel" type="Panel" parent="."]',
      })

      require("godotdev").opts.scene_tree = {
        icons = "ascii",
      }
      local ascii_lines = scene_tree._format_tree(parsed)
      h.assert_equal(ascii_lines[1], "> Main [Node2D]")
      h.assert_equal(ascii_lines[2], "  > Panel [Panel]")

      require("godotdev").opts.scene_tree = {
        icons = false,
      }
      local plain_lines = scene_tree._format_tree(parsed)
      h.assert_equal(plain_lines[1], "Main [Node2D]")
      h.assert_equal(plain_lines[2], "  Panel [Panel]")
    end,
  },
  {
    name = "scene tree supports custom icon overrides",
    run = function()
      h.clear_module("godotdev.scene_tree")
      h.clear_module("godotdev")
      local scene_tree = require("godotdev.scene_tree")

      local parsed = scene_tree._parse_scene({
        "[gd_scene format=3]",
        '[ext_resource type="Script" path="res://scripts/player.gd" id="1"]',
        '[node name="Main" type="Node"]',
        '[node name="Camera" type="Camera2D" parent="."]',
        'script = ExtResource("1")',
      })

      require("godotdev").opts.scene_tree = {
        icons = {
          generic = "#",
          script_suffix = " [script]",
          types = {
            Node = "#",
            Camera2D = "@",
          },
        },
      }

      local lines = scene_tree._format_tree(parsed)
      h.assert_equal(lines[1], "# Main [Node]")
      h.assert_equal(lines[2], "  @ Camera [Camera2D] [script]")
    end,
  },
  {
    name = "scene tree assigns highlight groups to icon spans",
    run = function()
      h.clear_module("godotdev.scene_tree")
      h.clear_module("godotdev")
      local scene_tree = require("godotdev.scene_tree")

      local parsed = scene_tree._parse_scene({
        "[gd_scene format=3]",
        '[node name="Main" type="Node2D"]',
        '[node name="Camera" type="Camera2D" parent="."]',
        '[node name="Sprite" type="Sprite2D" parent="."]',
      })

      require("godotdev").opts.scene_tree = {
        icons = "nerdfont",
      }

      local lines, spans = scene_tree._format_tree(parsed)
      h.assert_equal(lines[1], " Main [Node2D]")
      h.assert_equal(spans[1].group, "GodotSceneTreeIconBlue")
      h.assert_equal(spans[2].group, "GodotSceneTreeIconBlue")
      h.assert_equal(spans[3].group, "GodotSceneTreeIconBlue")
    end,
  },
  {
    name = "scene tree defines plugin icon highlight links",
    run = function()
      h.clear_module("godotdev.scene_tree")
      h.clear_module("godotdev")
      local scene_tree = require("godotdev.scene_tree")

      require("godotdev").opts.scene_tree = {
        icons = "nerdfont",
        icon_colors = {
          generic = { fg = "white" },
          groups = {
            Yellow = { fg = "yellow" },
          },
        },
      }

      local calls = {}
      h.with_field(vim.api, "nvim_set_hl", function(_ns, name, opts)
        calls[name] = opts
      end, function()
        scene_tree._define_highlights()
      end)

      h.assert_equal(calls.GodotSceneTreeIcon.fg, "white")
      h.assert_equal(calls.GodotSceneTreeIconYellow.fg, "yellow")
      h.assert_equal(calls.GodotSceneTreeIconBlue.fg, "blue")
    end,
  },
  {
    name = "scene tree classifies control 3d and editor plugin families",
    run = function()
      h.clear_module("godotdev.scene_tree")
      h.clear_module("godotdev")
      local scene_tree = require("godotdev.scene_tree")

      local parsed = scene_tree._parse_scene({
        "[gd_scene format=3]",
        '[node name="Ui" type="PanelContainer"]',
        '[node name="World" type="Marker3D"]',
        '[node name="Hero" type="CharacterBody2D"]',
        '[node name="Grid" type="TileMap"]',
        '[node name="Plugin" type="GridMapEditorPlugin"]',
        '[node name="Plain" type="Node"]',
      })

      require("godotdev").opts.scene_tree = {
        icons = "nerdfont",
      }

      local _, spans = scene_tree._format_tree(parsed)
      h.assert_equal(spans[1].group, "GodotSceneTreeIconGreen")
      h.assert_equal(spans[2].group, "GodotSceneTreeIconRed")
      h.assert_equal(spans[3].group, "GodotSceneTreeIconRed")
      h.assert_equal(spans[4].group, "GodotSceneTreeIconBlue")
      h.assert_equal(spans[5].group, "GodotSceneTreeIconYellow")
      h.assert_equal(spans[6].group, "GodotSceneTreeIconWhite")
    end,
  },
  {
    name = "scene tree jumps to attached script for the selected node",
    run = function()
      h.clear_module("godotdev.scene_tree")
      h.clear_module("godotdev")
      local scene_tree = require("godotdev.scene_tree")
      require("godotdev").opts.scene_tree = {
        icons = false,
      }

      with_temp_project(function(root)
        local script = root .. "/scripts/player.gd"
        local scene = root .. "/scenes/Main.tscn"
        vim.fn.mkdir(vim.fs.dirname(script), "p")
        vim.fn.mkdir(vim.fs.dirname(scene), "p")
        vim.fn.writefile({ "extends Node" }, script)
        vim.fn.writefile({
          "[gd_scene format=3]",
          '[ext_resource type="Script" path="res://scripts/player.gd" id="1"]',
          '[node name="Main" type="Node2D"]',
          '[node name="Player" type="CharacterBody2D" parent="."]',
          'script = ExtResource("1")',
        }, scene)

        local buf = vim.api.nvim_create_buf(false, true)
        vim.api.nvim_buf_set_name(buf, scene)
        vim.api.nvim_set_current_buf(buf)
        local source_win = vim.api.nvim_get_current_win()
        scene_tree.open()

        local tree_win = scene_tree._state.window
        local tree_buf = scene_tree._state.buffer
        scene_tree._state.source_window = source_win
        vim.api.nvim_set_current_win(tree_win)
        vim.api.nvim_win_set_cursor(tree_win, { 3, 0 })

        local ok = scene_tree.jump_to_script()
        h.assert_truthy(ok)
        h.assert_equal(vim.api.nvim_win_get_buf(tree_win), tree_buf)
        h.assert_truthy(vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(source_win)):match("player%.gd") ~= nil)
        h.assert_equal(vim.api.nvim_get_current_win(), source_win)

        local script_buf = vim.api.nvim_win_get_buf(source_win)
        pcall(vim.api.nvim_buf_delete, scene_tree._state.buffer, { force = true })
        pcall(vim.api.nvim_buf_delete, script_buf, { force = true })
        pcall(vim.api.nvim_buf_delete, buf, { force = true })
        if #vim.api.nvim_tabpage_list_wins(0) > 1 then
          vim.cmd("only")
        end
      end)
    end,
  },
  {
    name = "scene tree opens a new pane when tracked tree window is stale",
    run = function()
      h.clear_module("godotdev.scene_tree")
      h.clear_module("godotdev")
      local scene_tree = require("godotdev.scene_tree")
      require("godotdev").opts.scene_tree = {
        icons = false,
      }

      with_temp_project(function(root)
        local scene = root .. "/scenes/Main.tscn"
        vim.fn.mkdir(vim.fs.dirname(scene), "p")
        vim.fn.writefile({
          "[gd_scene format=3]",
          '[node name="Main" type="Node2D"]',
        }, scene)

        local source_buf = vim.api.nvim_create_buf(false, true)
        vim.api.nvim_buf_set_name(source_buf, scene)
        vim.api.nvim_set_current_buf(source_buf)
        local source_win = vim.api.nvim_get_current_win()

        h.assert_truthy(scene_tree.open())
        local tree_win = scene_tree._state.window
        local tree_buf = scene_tree._state.buffer

        vim.api.nvim_win_set_buf(tree_win, source_buf)
        vim.api.nvim_set_current_win(source_win)

        h.assert_truthy(scene_tree.open())
        h.assert_equal(vim.api.nvim_win_get_buf(source_win), source_buf)
        h.assert_equal(vim.api.nvim_win_get_buf(scene_tree._state.window), tree_buf)
        h.assert_truthy(scene_tree._state.window ~= source_win)
        h.assert_truthy(scene_tree._state.window ~= tree_win)

        pcall(vim.api.nvim_buf_delete, scene_tree._state.buffer, { force = true })
        pcall(vim.api.nvim_buf_delete, source_buf, { force = true })
        if #vim.api.nvim_tabpage_list_wins(0) > 1 then
          vim.cmd("only")
        end
      end)
    end,
  },
  {
    name = "scene tree clears tracked window when tree pane closes",
    run = function()
      h.clear_module("godotdev.scene_tree")
      h.clear_module("godotdev")
      local scene_tree = require("godotdev.scene_tree")
      require("godotdev").opts.scene_tree = {
        icons = false,
      }

      with_temp_project(function(root)
        local scene = root .. "/scenes/Main.tscn"
        vim.fn.mkdir(vim.fs.dirname(scene), "p")
        vim.fn.writefile({
          "[gd_scene format=3]",
          '[node name="Main" type="Node2D"]',
        }, scene)

        local source_buf = vim.api.nvim_create_buf(false, true)
        vim.api.nvim_buf_set_name(source_buf, scene)
        vim.api.nvim_set_current_buf(source_buf)

        h.assert_truthy(scene_tree.open())
        local tree_win = scene_tree._state.window
        h.assert_truthy(tree_win and vim.api.nvim_win_is_valid(tree_win))

        vim.api.nvim_win_close(tree_win, true)
        h.assert_equal(scene_tree._state.window, nil)
        h.assert_truthy(scene_tree._state.buffer and vim.api.nvim_buf_is_valid(scene_tree._state.buffer))

        pcall(vim.api.nvim_buf_delete, scene_tree._state.buffer, { force = true })
        pcall(vim.api.nvim_buf_delete, source_buf, { force = true })
        if #vim.api.nvim_tabpage_list_wins(0) > 1 then
          vim.cmd("only")
        end
      end)
    end,
  },
  {
    name = "scene tree clears buffer-backed state when tree buffer is deleted",
    run = function()
      h.clear_module("godotdev.scene_tree")
      h.clear_module("godotdev")
      local scene_tree = require("godotdev.scene_tree")
      require("godotdev").opts.scene_tree = {
        icons = false,
      }

      with_temp_project(function(root)
        local scene = root .. "/scenes/Main.tscn"
        vim.fn.mkdir(vim.fs.dirname(scene), "p")
        vim.fn.writefile({
          "[gd_scene format=3]",
          '[node name="Main" type="Node2D"]',
        }, scene)

        local source_buf = vim.api.nvim_create_buf(false, true)
        vim.api.nvim_buf_set_name(source_buf, scene)
        vim.api.nvim_set_current_buf(source_buf)

        h.assert_truthy(scene_tree.open())
        local tree_buf = scene_tree._state.buffer
        h.assert_truthy(tree_buf and vim.api.nvim_buf_is_valid(tree_buf))

        vim.api.nvim_buf_delete(tree_buf, { force = true })
        h.assert_equal(scene_tree._state.buffer, nil)
        h.assert_equal(scene_tree._state.window, nil)
        h.assert_equal(scene_tree._state.scene, nil)
        h.assert_equal(#scene_tree._state.lines, 0)

        pcall(vim.api.nvim_buf_delete, source_buf, { force = true })
        if #vim.api.nvim_tabpage_list_wins(0) > 1 then
          vim.cmd("only")
        end
      end)
    end,
  },
}
