local M = {}
local utils = require("godotdev.utils")

local state = {
  buffer = nil,
  window = nil,
  source_window = nil,
  source_path = nil,
  project_root = nil,
  scene = nil,
  lines = {},
  nodes_by_line = {},
  icon_spans = {},
  header_line_count = 1,
}

local namespace = vim.api.nvim_create_namespace("godotdev.scene_tree")
local autocmd_group = vim.api.nvim_create_augroup("godotdev.scene_tree", { clear = true })

local default_icons = {
  generic = "󰐾",
  script_suffix = "*",
  types = {
    Node = "",
    -- Viewport - Color: White
    Window = "󰖯",
    AcceptDialog = "",
    ConfirmationDialog = "󱜺",
    FileDialog = "",
    PopUp = "",
    PopUpMenu = "󰖲",
    PopUpPanel = "󱂬",
    SubViewPort = "󰒆",
    -- Node3D - Color: Red
    Node3D = "",
    SkeletonModifier3D = "",
    BoneConstraint3D = "",
    AimModifier3D = "",
    ConvertTransformModifier3D = "",
    CopyTransformModifier3D = "",
    BoneTwistDisperser3D = "",
    IKModifier3D = "",
    ChainIK3D = "",
    IterateIK3D = "",
    CCDIK3D = "",
    FABRIK3D = "",
    JacobianIK3D = "",
    SplineIK3D = "",
    TwoBoneIK3D = "",
    LimitAngularVelocityModifier3D = "",
    LookAtModifier3D = "",
    ModifierBoneTarget3D = "",
    PhysicalBoneSimulator3D = "",
    RetargetModifier3D = "",
    SkeletonIK3D = "",
    SpringBoneSimulator3D = "",
    XRBodyModifier3D = "󰋦",
    XRHandModifier3D = "󰹇",
    CollisionObject3D = "󰒆",
    PhysicsBody3D = "󱥧",
    StaticBody3D = "",
    AnimatableBody3D = "󱣙",
    CharacterBody3D = "",
    PhysicalBone3D = "",
    RigidBody3D = "",
    VehicleBody3D = "󰞩",
    Area3D = "󱀅",
    VisualInstance3D = "󱗽",
    GeometryInstance3D = "",
    SpriteBase3D = "", -- grey
    AnimatedSprite3D = "󰯉",
    Sprite3D = "󰯉",
    CPUParticles3D = "",
    CSGShape3D = "", -- grey
    CSGPrimitive3D = "", -- grey
    CSGBox3D = "",
    CSGCylinder3D = "󱥎",
    CSGMesh3D = "",
    CSGPolygon3D = "󰕠",
    CSGSphere3D = "󰕖",
    CSGTorus3D = "󰢓",
    CSGCombiner3D = "󱗽",
    GPUParticles3D = "",
    Label3D = "",
    MeshInstance3D = "",
    SoftBody3D = "󰏟",
    MultiMeshInstance3D = "",
    Decal = "󰝬",
    Light3D = "", -- grey
    DirectionalLight3D = "󰖨",
    OmniLight3D = "",
    SpotLight3D = "󰤔",
    FogVolume = "󰖑",
    GPUParticlesAttractor3D = "", -- grey
    GPUParticlesAttractorBox3D = " ",
    GPUParticlesAttractorSphere3D = "󰝨",
    GPUParticlesAttractorVectorField3D = "󰝨",
    GPUParticlesCollision3D = "", -- grey
    GPUParticlesCollisionBox3D = "󰮄 ",
    GPUParticlesCollisionHeightField3D = "󱋁 ",
    GPUParticlesCollisionSDF3D = "󰼬",
    GPUParticlesCollisionSphere3D = "󱇢",
    LightmapGI = "󰳓",
    OccluderInstance3D = "",
    OpenXRVisibilityMask = "󱗽",
    ReflectionProbe = "󰄪",
    RootMotionView = "",
    VisibleOnScreenNotifier3D = "󰡭",
    VisibleOnScreenEnabler3D = "",
    VoxelGI = "󰥾",
    AudioListener3D = "󰟅",
    AudioStreamPlayer3D = "",
    BoneAttachment3D = "",
    Camera3D = "",
    CollisionPolygon3D = " ",
    CollisionShape3D = " ",
    Joint3D = "", -- grey
    ConeTwistJoint3D = "󱥌",
    Generic6DOFJoint3D = "",
    HingeJoint3D = "󰍘",
    PinJoint3D = "",
    SliderJoint3D = "",
    GridMap = "󱗼",
    ImporterMeshInstance3D = "󰋺",
    LightmapProbe = "󰖨",
    Marker3D = "",
    NavigationLink3D = "󰴝",
    NavigationObstacle3D = "󱍼",
    NavigationRegion3D = "",
    OpenXRCompositionLayer = "", -- grey
    OpenXRCompositionLayerCylinder = "",
    OpenXRCompositionLayerEquirect = "",
    OpenXRCompositionLayerQuad = "",
    OpenXRHand = "",
    OpenXRRenderModel = "",
    OpenXRRenderModelManager = "",
    Path3D = "󰫨",
    PathFollow3D = "󰫨",
    RayCast3D = "",
    RemoteTransform3D = "󰤟",
    ShapeCast3D = "",
    Skeleton3D = "",
    SpringArm3D = "",
    SpringBoneCollision3D = "",
    SpringBoneCollisionCapsule3D = "",
    SpringBoneCollisionPlane3D = "",
    SpringBoneCollisionSphere3D = "",
    VehicleWheel3D = "󱢖",
    XRNode3D = "",
    XRAnchor3D = "",
    XRController3D = "󰮃",
    XRFaceModifier3D = "",
    XROrigin3D = "",
    -- CanvasItem
    CanvasItem = "󰃣", -- grey
    -- Node2D - Color: blue
    Node2D = "",
    CollisionObject2D = "󰒆",
    PhysicsBody2D = "󱥧", -- grey
    StaticBody2D = "",
    AnimatableBody2D = "󱣙",
    CharacterBody2D = "",
    RigidBody2D = "",
    PhysicalBone2D = "",
    Area2D = "󱀅",
    AnimatedSprite2D = "󰯉",
    AudioListener2D = "󰟅",
    AudioStreamPlayer2D = "",
    BackBufferCopy = "󰆏",
    Bone2D = "",
    CPUParticles2D = "",
    Camera2D = "",
    CanvasGroup = "",
    CanvasModulate = "󱝊",
    CollisionPolygon2D = "󱡖",
    CollisionShape2D = "󰀁",
    Joint2D = "", -- grey
    DampedSpringJoint2D = "󰞱",
    GrooveJoint2D = "",
    PinJoint2D = "",
    DirectionalLight2D = "󰖨",
    PointLight2D = "󰌶",
    GPUParticles2D = "",
    LightOccluder2D = "󰹐",
    Line2D = "󰞱",
    Marker2D = "",
    MeshInstance2D = "",
    MultiMeshInstance2D = "",
    NavigationLink2D = "󰴝",
    NavigationObstacle2D = "󱍼",
    NavigationRegion2D = "",
    Parallax2D = "󰧁",
    ParallaxLayer = "",
    Path2D = "󰫨",
    PathFollow2D = "󰫨",
    Polygon2D = "󰕠",
    RayCast2D = "",
    RemoteTransform2D = "󰤟",
    ShapeCast2D = "",
    Skeleton2D = "",
    Sprite2D = "󰯉",
    TileMap = "",
    TileMapLayer = "",
    TouchScreenButton = "󰋇",
    VisibleOnScreenNotifier2D = "󰡭",
    VisibleOnScreenEnabler2D = "",
    -- Control - Color: green
    Control = "",
    Container = "濾",
    AspectRatioContainer = "濾",
    BoxContainer = "󱓝",
    VBoxContainer = "󱪶",
    ColorPicker = "",
    HBoxContainer = "󱪷",
    OpenXRInteractionProfileEditorBase = "", -- grey
    OpenXRInteractionProfileEditor = "󱪷",
    CenterContainer = "󰼬 ",
    FlowContainer = "󰉧",
    HFlowContainer = "󰉩",
    VFlowContainer = "󰉪",
    FoldableContainer = "",
    GraphElement = "󰐾",
    GraphFrame = "󰱗",
    GraphNode = "",
    GridContainer = "",
    SplitContainer = "󰨑",
    HSplitContainer = "",
    VSplitContainer = "",
    MarginContainer = "",
    PanelContainer = "",
    OpenXRBindingModifierEditor = "",
    ScrollContainer = "󰼬 ",
    SubViewportContainer = "󱣴",
    TabContainer = "",
    BaseButton = "󱋂",
    Button = "󱋂",
    CheckBox = "",
    CheckButton = "󰔢",
    ColorPickerButton = "󰴱",
    MenuButton = "󱐀",
    OptionButton = "",
    LinkButton = "󰌷",
    TextureButton = "",
    TextEdit = "󰘎",
    CodeEdit = "󰲋",
    ColorRect = "",
    GraphEdit = "",
    Range = "󰘖",
    ScrollBar = "", -- grey
    HScrollBar = "",
    VScrollBar = "",
    Slider = "", -- grey
    HSlider = "󰡎",
    VSlider = "󰡏",
    ProgressBar = "",
    SpinBox = "",
    TextureProgressBar = "󱊢",
    Separator = "", -- grey
    HSeparator = "",
    VSeparator = "",
    ItemList = " ",
    Label = "",
    LineEdit = "󱂕",
    MenuBar = "",
    NinePatchRect = "",
    Panel = "",
    ReferenceRect = "",
    RichTextLabel = "",
    TabBar = "󰓩",
    TextureRect = "",
    Tree = "",
    VideoStreamPlayer = "",
    -- AnimationMixer - Color: purple
    AnimationMixer = "", -- grey
    AnimationPlayer = "󰈰",
    AnimationTree = "󰈰",
    -- AudioStreamPlayer - Color: white
    AudioStreamPlayer = "",
    -- CanvasLayer - Color: white
    CanvasLayer = "",
    ParallaxBackground = "󰧁",
    -- EditorPlugin - Color: warm yellow
    EditorPlugin = "󰐱",
    GridMapEditorPlugin = "󰐱",
    -- Color: white
    HTTPRequest = "󰥝",
    MultiplayerSpawner = "󱛃",
    MultiplayerSynchronizer = "󱛇",
    NavigationAgent2D = "󰌁",
    NavigationAgent3D = "󰌁",
    ResourcePreloader = "",
    ShaderGlobalsOverride = "󱩫",
    StatusIndicator = "󰱗",
    Timer = "󱦟",
    WorldEnvironment = "",
  },
}

local ascii_icons = {
  generic = ">",
  script_suffix = " *",
  types = {},
}

local function to_set(items)
  local set = {}
  for _, item in ipairs(items) do
    set[item] = true
  end
  return set
end

local grey_types = to_set({
  "SpriteBase3D",
  "CSGShape3D",
  "CSGPrimitive3D",
  "Light3D",
  "GPUParticlesAttractor3D",
  "GPUParticlesCollision3D",
  "Joint3D",
  "CanvasItem",
  "PhysicsBody2D",
  "Joint2D",
  "OpenXRInteractionProfileEditorBase",
  "ScrollBar",
  "Slider",
  "Separator",
  "AnimationMixer",
})

local red_types = to_set({
  "Node3D",
  "SkeletonModifier3D",
  "BoneConstraint3D",
  "AimModifier3D",
  "ConvertTransformModifier3D",
  "CopyTransformModifier3D",
  "BoneTwistDisperser3D",
  "IKModifier3D",
  "ChainIK3D",
  "IterateIK3D",
  "CCDIK3D",
  "FABRIK3D",
  "JacobianIK3D",
  "SplineIK3D",
  "TwoBoneIK3D",
  "LimitAngularVelocityModifier3D",
  "LookAtModifier3D",
  "ModifierBoneTarget3D",
  "PhysicalBoneSimulator3D",
  "RetargetModifier3D",
  "SkeletonIK3D",
  "SpringBoneSimulator3D",
  "XRBodyModifier3D",
  "XRHandModifier3D",
  "CollisionObject3D",
  "PhysicsBody3D",
  "StaticBody3D",
  "AnimatableBody3D",
  "CharacterBody3D",
  "CharacterBody2D",
  "PhysicalBone3D",
  "RigidBody3D",
  "VehicleBody3D",
  "Area3D",
  "VisualInstance3D",
  "GeometryInstance3D",
  "AnimatedSprite3D",
  "Sprite3D",
  "CPUParticles3D",
  "CSGBox3D",
  "CSGCylinder3D",
  "CSGMesh3D",
  "CSGPolygon3D",
  "CSGSphere3D",
  "CSGTorus3D",
  "CSGCombiner3D",
  "GPUParticles3D",
  "Label3D",
  "MeshInstance3D",
  "SoftBody3D",
  "MultiMeshInstance3D",
  "Decal",
  "DirectionalLight3D",
  "OmniLight3D",
  "SpotLight3D",
  "FogVolume",
  "GPUParticlesAttractorBox3D",
  "GPUParticlesAttractorSphere3D",
  "GPUParticlesAttractorVectorField3D",
  "GPUParticlesCollisionBox3D",
  "GPUParticlesCollisionHeightField3D",
  "GPUParticlesCollisionSDF3D",
  "GPUParticlesCollisionSphere3D",
  "LightmapGI",
  "OccluderInstance3D",
  "OpenXRVisibilityMask",
  "ReflectionProbe",
  "RootMotionView",
  "VisibleOnScreenNotifier3D",
  "VisibleOnScreenEnabler3D",
  "VoxelGI",
  "BoneAttachment3D",
  "Camera3D",
  "CollisionPolygon3D",
  "CollisionShape3D",
  "ConeTwistJoint3D",
  "Generic6DOFJoint3D",
  "HingeJoint3D",
  "PinJoint3D",
  "SliderJoint3D",
  "GridMap",
  "ImporterMeshInstance3D",
  "LightmapProbe",
  "Marker3D",
  "NavigationLink3D",
  "NavigationObstacle3D",
  "NavigationRegion3D",
  "OpenXRCompositionLayerCylinder",
  "OpenXRCompositionLayerEquirect",
  "OpenXRCompositionLayerQuad",
  "OpenXRHand",
  "OpenXRRenderModel",
  "OpenXRRenderModelManager",
  "Path3D",
  "PathFollow3D",
  "RayCast3D",
  "RemoteTransform3D",
  "ShapeCast3D",
  "Skeleton3D",
  "SpringArm3D",
  "SpringBoneCollision3D",
  "SpringBoneCollisionCapsule3D",
  "SpringBoneCollisionPlane3D",
  "SpringBoneCollisionSphere3D",
  "VehicleWheel3D",
  "XRNode3D",
  "XRAnchor3D",
  "XRController3D",
  "XRFaceModifier3D",
  "XROrigin3D",
})

local blue_types = to_set({
  "Node2D",
  "CollisionObject2D",
  "StaticBody2D",
  "AnimatableBody2D",
  "RigidBody2D",
  "PhysicalBone2D",
  "Area2D",
  "AnimatedSprite2D",
  "AudioListener2D",
  "AudioStreamPlayer2D",
  "BackBufferCopy",
  "Bone2D",
  "CPUParticles2D",
  "Camera2D",
  "CanvasGroup",
  "CanvasModulate",
  "CollisionPolygon2D",
  "CollisionShape2D",
  "DampedSpringJoint2D",
  "GrooveJoint2D",
  "PinJoint2D",
  "DirectionalLight2D",
  "PointLight2D",
  "GPUParticles2D",
  "LightOccluder2D",
  "Line2D",
  "Marker2D",
  "MeshInstance2D",
  "MultiMeshInstance2D",
  "NavigationLink2D",
  "NavigationObstacle2D",
  "NavigationRegion2D",
  "Parallax2D",
  "ParallaxLayer",
  "Path2D",
  "PathFollow2D",
  "Polygon2D",
  "RayCast2D",
  "RemoteTransform2D",
  "ShapeCast2D",
  "Skeleton2D",
  "Sprite2D",
  "TileMap",
  "TileMapLayer",
  "TouchScreenButton",
  "VisibleOnScreenNotifier2D",
  "VisibleOnScreenEnabler2D",
})

local green_types = to_set({
  "Control",
  "Container",
  "AspectRatioContainer",
  "BoxContainer",
  "VBoxContainer",
  "ColorPicker",
  "HBoxContainer",
  "OpenXRInteractionProfileEditor",
  "CenterContainer",
  "FlowContainer",
  "HFlowContainer",
  "VFlowContainer",
  "FoldableContainer",
  "GraphElement",
  "GraphFrame",
  "GraphNode",
  "GridContainer",
  "SplitContainer",
  "HSplitContainer",
  "VSplitContainer",
  "MarginContainer",
  "PanelContainer",
  "OpenXRBindingModifierEditor",
  "ScrollContainer",
  "SubViewportContainer",
  "TabContainer",
  "BaseButton",
  "Button",
  "CheckBox",
  "CheckButton",
  "ColorPickerButton",
  "MenuButton",
  "OptionButton",
  "LinkButton",
  "TextureButton",
  "TextEdit",
  "CodeEdit",
  "ColorRect",
  "GraphEdit",
  "Range",
  "HScrollBar",
  "VScrollBar",
  "HSlider",
  "VSlider",
  "ProgressBar",
  "SpinBox",
  "TextureProgressBar",
  "HSeparator",
  "VSeparator",
  "ItemList",
  "Label",
  "LineEdit",
  "MenuBar",
  "NinePatchRect",
  "Panel",
  "ReferenceRect",
  "RichTextLabel",
  "TabBar",
  "TextureRect",
  "Tree",
  "VideoStreamPlayer",
})

local purple_types = to_set({
  "AnimationPlayer",
  "AnimationTree",
})

local yellow_types = to_set({
  "EditorPlugin",
  "GridMapEditorPlugin",
})

local default_highlights = {
  generic = { fg = "white" },
  groups = {
    White = { fg = "white" },
    Grey = { fg = "grey" },
    Blue = { fg = "blue" },
    Red = { fg = "red" },
    Green = { fg = "green" },
    Purple = { fg = "magenta" },
    Yellow = { fg = "gold" },
  },
}

local plugin_highlight_groups = {
  generic = "GodotSceneTreeIcon",
  header = "GodotSceneTreeHeader",
  groups = {
    White = "GodotSceneTreeIconWhite",
    Grey = "GodotSceneTreeIconGrey",
    Blue = "GodotSceneTreeIconBlue",
    Red = "GodotSceneTreeIconRed",
    Green = "GodotSceneTreeIconGreen",
    Purple = "GodotSceneTreeIconPurple",
    Yellow = "GodotSceneTreeIconYellow",
  },
}

local function sanitize_size(size)
  if type(size) ~= "number" or size <= 0 then
    return 0.35
  end

  return math.min(size, 0.9)
end

local function normalize_res_path(path)
  local root = utils.find_project_root()
  if not root or type(path) ~= "string" or path == "" then
    return nil
  end

  return utils.to_res_path(root, path)
end

local function res_to_absolute(path)
  local root = state.project_root or utils.find_project_root()
  if not root or type(path) ~= "string" or not path:match("^res://") then
    return nil
  end

  return vim.fs.normalize(root .. "/" .. path:sub(7))
end

local function current_scene_from_buffer()
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" or not file:match("%.tscn$") then
    return nil
  end

  return normalize_res_path(file)
end

local function scenes_for_script()
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" or not (file:match("%.gd$") or file:match("%.cs$")) then
    return nil
  end

  local script = normalize_res_path(file)
  local root = utils.find_project_root()
  if not script or not root then
    return nil
  end

  local matches = vim.fn.globpath(root, "**/*.tscn", false, true)
  local scenes = {}

  for _, path in ipairs(matches) do
    local lines = vim.fn.readfile(path)
    if table.concat(lines, "\n"):find(script, 1, true) then
      local normalized = normalize_res_path(path)
      if normalized then
        table.insert(scenes, normalized)
      end
    end
  end

  table.sort(scenes)
  return scenes
end

local function telescope_modules()
  local ok, pickers = pcall(require, "telescope.pickers")
  local ok_finders, finders = pcall(require, "telescope.finders")
  local ok_config, telescope_config = pcall(require, "telescope.config")
  local ok_actions, actions = pcall(require, "telescope.actions")
  local ok_state, action_state = pcall(require, "telescope.actions.state")
  if not (ok and ok_finders and ok_config and ok_actions and ok_state) then
    return nil
  end

  return {
    pickers = pickers,
    finders = finders,
    config = telescope_config,
    actions = actions,
    action_state = action_state,
  }
end

local function pick_scene_list(scenes, title, on_select)
  local telescope = telescope_modules()
  if not telescope then
    vim.ui.select(scenes, { prompt = title }, function(choice)
      if choice then
        on_select(choice)
      end
    end)
    return true
  end

  telescope.pickers
    .new({}, {
      prompt_title = title,
      finder = telescope.finders.new_table({
        results = scenes,
      }),
      sorter = telescope.config.values.generic_sorter({}),
      attach_mappings = function(prompt_bufnr)
        telescope.actions.select_default:replace(function()
          local selection = telescope.action_state.get_selected_entry()
          telescope.actions.close(prompt_bufnr)
          if selection and selection[1] then
            on_select(selection[1])
          end
        end)
        return true
      end,
    })
    :find()

  return true
end

local function resolve_scene(scene)
  if scene and scene ~= "" then
    return normalize_res_path(scene)
  end

  local current_scene = current_scene_from_buffer()
  if current_scene then
    return current_scene
  end

  local scenes = scenes_for_script()
  if scenes and #scenes == 1 then
    return scenes[1]
  end

  if scenes and #scenes > 1 then
    return scenes
  end

  return nil
end

local function parse_attributes(header)
  local attrs = {}

  for key, value in header:gmatch('([%w_]+)%s*=%s*"([^"]*)"') do
    attrs[key] = value
  end

  for key, value in header:gmatch('([%w_]+)%s*=%s*([^%s"%]]+)') do
    if attrs[key] == nil then
      attrs[key] = value
    end
  end

  return attrs
end

local function parse_scene(lines)
  local ext_resources = {}
  local nodes = {}
  local current_node = nil
  local root_name = nil

  local function finish_node()
    if not current_node then
      return
    end

    table.insert(nodes, current_node)
    current_node = nil
  end

  for index, line in ipairs(lines) do
    local ext_header = line:match("^%[ext_resource%s+(.+)%]$")
    if ext_header then
      local attrs = parse_attributes(ext_header)
      if attrs.id and attrs.path then
        ext_resources[attrs.id] = attrs.path
      end
    end

    local node_header = line:match("^%[node%s+(.+)%]$")
    if node_header then
      finish_node()

      local attrs = parse_attributes(node_header)
      if not root_name then
        root_name = attrs.name
      end

      local parent_rel = attrs.parent
      local node_path = "."
      local depth = 0

      if parent_rel and parent_rel ~= "" then
        if parent_rel == "." then
          depth = 1
          node_path = attrs.name or "."
        else
          depth = select(2, parent_rel:gsub("/", "/")) + 2
          node_path = parent_rel .. "/" .. (attrs.name or "")
        end
      elseif attrs.name and attrs.name ~= "" then
        node_path = "."
      end

      current_node = {
        name = attrs.name or "",
        type = attrs.type or attrs.instance or "Node",
        parent = parent_rel,
        path = node_path,
        depth = depth,
        line = index,
        script = nil,
      }
    elseif current_node then
      local ext_id = line:match('^script%s*=%s*ExtResource%("([^"]+)"%)')
      if ext_id and ext_resources[ext_id] then
        current_node.script = ext_resources[ext_id]
      end
    end
  end

  finish_node()

  return {
    root_name = root_name,
    nodes = nodes,
  }
end

local function get_config()
  return require("godotdev").opts.scene_tree or {}
end

local function merged_icons()
  local config = get_config()
  local icons = config.icons

  if icons == false then
    return nil
  end

  local base = default_icons
  if icons == "ascii" then
    base = ascii_icons
  elseif type(icons) == "table" and icons.style == "ascii" then
    base = ascii_icons
  end

  if type(icons) == "table" then
    local merged = vim.tbl_deep_extend("force", vim.deepcopy(base), icons)
    if icons.generic ~= nil then
      merged.generic = icons.generic
    end
    if icons.script_suffix ~= nil then
      merged.script_suffix = icons.script_suffix
    end
    return merged
  end

  return vim.deepcopy(base)
end

local function merged_highlights()
  local config = get_config()
  local colors = config.icon_colors

  if colors == false then
    return nil
  end

  local merged = vim.deepcopy(default_highlights)

  if type(colors) == "table" then
    merged = vim.tbl_deep_extend("force", merged, colors)
    if colors.generic ~= nil then
      merged.generic = colors.generic
    end
  end

  return merged
end

local function define_highlights()
  local specs = merged_highlights()
  if not specs then
    return
  end

  local function to_hl_spec(value)
    if type(value) == "string" then
      return { default = true, link = value }
    end

    if type(value) == "table" then
      local spec = vim.deepcopy(value)
      spec.default = true
      return spec
    end

    return { default = true }
  end

  vim.api.nvim_set_hl(0, plugin_highlight_groups.generic, to_hl_spec(specs.generic))
  vim.api.nvim_set_hl(0, plugin_highlight_groups.header, {
    default = true,
    bold = true,
    fg = "white",
    bg = "black",
  })

  for key, group_name in pairs(plugin_highlight_groups.groups) do
    vim.api.nvim_set_hl(0, group_name, to_hl_spec((specs.groups and specs.groups[key]) or specs.generic))
  end
end

local function icon_for_node(node, icons)
  if not icons then
    return nil
  end

  local icon = icons.types and icons.types[node.type] or nil
  if icon then
    return icon
  end

  if node.type:match("2D$") and icons.types and icons.types.Node2D then
    return icons.types.Node2D
  end

  if node.type:match("3D$") and icons.types and icons.types.Node3D then
    return icons.types.Node3D
  end

  if node.type:match("Container$") and icons.types and icons.types.Control then
    return icons.types.Control
  end

  if node.type:match("Label$") and icons.types and icons.types.Label then
    return icons.types.Label
  end

  if node.type:match("Button$") and icons.types and icons.types.Button then
    return icons.types.Button
  end

  return icons.generic
end

local function highlight_for_node(node, highlights)
  if not highlights then
    return nil
  end

  local groups = plugin_highlight_groups.groups

  if grey_types[node.type] then
    return groups.Grey or plugin_highlight_groups.generic
  end

  if yellow_types[node.type] then
    return groups.Yellow or plugin_highlight_groups.generic
  end

  if purple_types[node.type] then
    return groups.Purple or plugin_highlight_groups.generic
  end

  if green_types[node.type] then
    return groups.Green or plugin_highlight_groups.generic
  end

  if red_types[node.type] then
    return groups.Red or plugin_highlight_groups.generic
  end

  if blue_types[node.type] then
    return groups.Blue or plugin_highlight_groups.generic
  end

  return groups.White or plugin_highlight_groups.generic
end

local function format_tree(parsed)
  local lines = {}
  local nodes_by_line = {}
  local icon_spans = {}
  local icons = merged_icons()
  local highlights = merged_highlights()

  for _, node in ipairs(parsed.nodes) do
    local indent = string.rep("  ", node.depth)
    local icon = icon_for_node(node, icons)
    local prefix = icon and (icon .. " ") or ""
    local label = ("%s%s%s [%s]"):format(indent, prefix, node.name ~= "" and node.name or "<unnamed>", node.type)
    if node.script then
      label = label .. ((icons and icons.script_suffix) or " *")
    end
    table.insert(lines, label)
    nodes_by_line[#lines] = node

    if icon then
      table.insert(icon_spans, {
        line = #lines - 1,
        col_start = #indent,
        col_end = #indent + #icon,
        group = highlight_for_node(node, highlights),
      })
    end
  end

  if #lines == 0 then
    lines = { "No [node ...] sections found in this scene." }
  end

  return lines, nodes_by_line, icon_spans
end

local function apply_icon_highlights(buf, icon_spans)
  vim.api.nvim_buf_clear_namespace(buf, namespace, 0, -1)

  if state.header_line_count > 0 then
    vim.api.nvim_buf_add_highlight(buf, namespace, plugin_highlight_groups.header, 0, 0, -1)
  end

  for _, span in ipairs(icon_spans or {}) do
    if span.group then
      vim.api.nvim_buf_add_highlight(buf, namespace, span.group, span.line, span.col_start, span.col_end)
    end
  end
end

local function render_header_line(scene)
  return ("Scene: %s    y yank | <CR> jump | g script | r refresh | q close"):format(scene)
end

local function set_scene_tree_buffer_name(buf, scene)
  local target = ("godotdev://scene-tree/%s"):format(scene:gsub("^res://", ""))

  for _, existing in ipairs(vim.api.nvim_list_bufs()) do
    if existing ~= buf and vim.api.nvim_buf_is_valid(existing) and vim.api.nvim_buf_get_name(existing) == target then
      pcall(vim.api.nvim_buf_delete, existing, { force = true })
    end
  end

  vim.api.nvim_buf_set_name(buf, target)
end

local function clear_scene_tree_state(buf)
  if state.buffer ~= buf then
    return
  end

  state.buffer = nil
  state.window = nil
  state.source_path = nil
  state.project_root = nil
  state.scene = nil
  state.lines = {}
  state.nodes_by_line = {}
  state.icon_spans = {}
  state.header_line_count = 1
end

local function clear_closed_window(win)
  if state.window == win then
    state.window = nil
  end

  if state.source_window == win then
    state.source_window = nil
  end
end

local function ensure_buffer()
  local buf = state.buffer
  if buf and vim.api.nvim_buf_is_valid(buf) then
    return buf
  end

  buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "hide"
  vim.bo[buf].swapfile = false
  vim.bo[buf].buflisted = false
  vim.bo[buf].modifiable = false
  vim.bo[buf].filetype = "godotscene"

  vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = buf, silent = true })
  vim.keymap.set("n", "<CR>", function()
    M.jump_to_node()
  end, { buffer = buf, silent = true, desc = "Jump to scene node" })
  vim.keymap.set("n", "y", function()
    M.copy_node_path()
  end, { buffer = buf, silent = true, desc = "Yank node path" })
  vim.keymap.set("n", "g", function()
    M.jump_to_script()
  end, { buffer = buf, silent = true, desc = "Jump to attached script" })
  vim.keymap.set("n", "r", function()
    M.refresh()
  end, { buffer = buf, silent = true, desc = "Refresh scene tree" })

  vim.api.nvim_create_autocmd({ "BufDelete", "BufWipeout" }, {
    group = autocmd_group,
    buffer = buf,
    callback = function(args)
      clear_scene_tree_state(args.buf)
    end,
  })

  state.buffer = buf
  return buf
end

vim.api.nvim_create_autocmd("WinClosed", {
  group = autocmd_group,
  callback = function(args)
    clear_closed_window(tonumber(args.match))
  end,
})

local function open_window(buf)
  local config = require("godotdev").opts.scene_tree or {}
  local buffer_config = config.buffer or {}
  local position = buffer_config.position or "left"
  local size = sanitize_size(buffer_config.size)

  local width = math.max(math.floor(vim.o.columns * size), 30)

  if position == "right" then
    vim.cmd(("botright %dvsplit"):format(width))
  else
    vim.cmd(("topleft %dvsplit"):format(width))
  end

  local win = vim.api.nvim_get_current_win()
  vim.api.nvim_win_set_buf(win, buf)
  state.window = win
  return win
end

local function is_scene_tree_window(win, buf)
  return win and vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) == buf
end

local function find_source_window()
  local tree_buf = state.buffer
  local source_win = state.source_window

  if
    source_win
    and vim.api.nvim_win_is_valid(source_win)
    and (not tree_buf or vim.api.nvim_win_get_buf(source_win) ~= tree_buf)
  then
    return source_win
  end

  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if not tree_buf or vim.api.nvim_win_get_buf(win) ~= tree_buf then
      return win
    end
  end

  return nil
end

local function remember_source_window()
  local current_win = vim.api.nvim_get_current_win()
  local tree_buf = state.buffer

  if tree_buf and vim.api.nvim_get_current_buf() == tree_buf then
    return
  end

  state.source_window = current_win
end

local function focus_or_open_buffer()
  local buf = ensure_buffer()
  local win = state.window

  if is_scene_tree_window(win, buf) then
    vim.api.nvim_set_current_win(win)
    return buf, win
  end

  state.window = nil
  return buf, open_window(buf)
end

local function set_window_options(win)
  if not win or not vim.api.nvim_win_is_valid(win) then
    return
  end

  vim.wo[win].wrap = false
  vim.wo[win].number = false
  vim.wo[win].relativenumber = false
  vim.wo[win].signcolumn = "no"
  vim.wo[win].cursorline = true
  vim.wo[win].winfixwidth = false
  vim.wo[win].winfixheight = false
end

local function update_buffer(scene, absolute_path, parsed)
  local buf, win = focus_or_open_buffer()
  local lines, nodes_by_line, icon_spans = format_tree(parsed)
  local header_lines = { render_header_line(scene) }
  local display_lines = vim.list_extend(vim.deepcopy(header_lines), lines)
  local display_nodes_by_line = {}
  local display_icon_spans = {}

  for line, node in pairs(nodes_by_line) do
    display_nodes_by_line[line + #header_lines] = node
  end

  for _, span in ipairs(icon_spans) do
    table.insert(display_icon_spans, {
      line = span.line + #header_lines,
      col_start = span.col_start,
      col_end = span.col_end,
      group = span.group,
    })
  end

  state.scene = scene
  state.source_path = absolute_path
  state.project_root = vim.fs.dirname(vim.fs.find("project.godot", {
    upward = true,
    path = vim.fs.dirname(absolute_path),
  })[1] or "")
  state.lines = display_lines
  state.nodes_by_line = display_nodes_by_line
  state.icon_spans = display_icon_spans
  state.header_line_count = #header_lines

  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, display_lines)
  vim.bo[buf].modifiable = false
  vim.bo[buf].modified = false
  set_scene_tree_buffer_name(buf, scene)
  apply_icon_highlights(buf, display_icon_spans)

  vim.b[buf].godotdev_scene_tree_source = absolute_path
  vim.b[buf].godotdev_scene_tree_scene = scene
  vim.b[buf].godotdev_scene_tree_nodes = display_nodes_by_line

  if win and vim.api.nvim_win_is_valid(win) then
    vim.api.nvim_win_set_cursor(win, { #header_lines + 1, 0 })
    set_window_options(win)
  end
end

local function current_node()
  local buf = state.buffer
  if not buf or vim.api.nvim_get_current_buf() ~= buf then
    return nil
  end

  local line = vim.api.nvim_win_get_cursor(0)[1]
  return state.nodes_by_line[line]
end

function M.open(scene)
  define_highlights()
  local resolved = resolve_scene(scene)
  if type(resolved) == "table" then
    return pick_scene_list(resolved, "Scenes using current script", function(choice)
      M.open(choice)
    end)
  end

  if not resolved then
    vim.notify(
      "Current buffer is not a .tscn scene or a .gd/.cs script attached to a scene in this Godot project",
      vim.log.levels.ERROR
    )
    return false
  end

  local absolute = res_to_absolute(resolved)
  if not absolute or vim.fn.filereadable(absolute) ~= 1 then
    vim.notify(("Scene not found: %s"):format(resolved), vim.log.levels.ERROR)
    return false
  end

  local parsed = parse_scene(vim.fn.readfile(absolute))
  update_buffer(resolved, absolute, parsed)
  return true
end

function M.refresh()
  if not state.scene then
    return M.open(nil)
  end

  return M.open(state.scene)
end

function M.jump_to_node()
  local node = current_node()
  if not node or not state.source_path then
    return false
  end

  local source_win = find_source_window()
  if source_win then
    vim.api.nvim_set_current_win(source_win)
    vim.cmd(("edit %s"):format(vim.fn.fnameescape(state.source_path)))
  else
    vim.cmd(("vsplit %s"):format(vim.fn.fnameescape(state.source_path)))
  end

  state.source_window = vim.api.nvim_get_current_win()
  vim.api.nvim_win_set_cursor(0, { node.line, 0 })
  return true
end

function M.copy_node_path()
  local node = current_node()
  if not node then
    return false
  end

  vim.fn.setreg('"', node.path)
  pcall(vim.fn.setreg, "+", node.path)
  vim.notify(("Copied node path: %s"):format(node.path), vim.log.levels.INFO)
  return true
end

function M.jump_to_script()
  local node = current_node()
  if not node then
    return false
  end

  if not node.script then
    vim.notify("Selected node has no attached script", vim.log.levels.WARN)
    return false
  end

  local absolute = res_to_absolute(node.script)
  if not absolute then
    vim.notify(("Script not found: %s"):format(node.script), vim.log.levels.ERROR)
    return false
  end

  local source_win = find_source_window()
  if source_win then
    vim.api.nvim_set_current_win(source_win)
    vim.cmd(("edit %s"):format(vim.fn.fnameescape(absolute)))
  else
    vim.cmd(("vsplit %s"):format(vim.fn.fnameescape(absolute)))
  end

  state.source_window = vim.api.nvim_get_current_win()
  return true
end

function M.setup()
  if vim.fn.exists(":GodotSceneTree") ~= 2 then
    vim.api.nvim_create_user_command("GodotSceneTree", function(opts)
      remember_source_window()
      M.open(opts.args ~= "" and opts.args or nil)
    end, {
      nargs = "?",
      complete = "file",
      desc = "Open a static scene tree for a Godot .tscn scene",
    })
  end

  if vim.fn.exists(":GodotSceneTreeRefresh") ~= 2 then
    vim.api.nvim_create_user_command("GodotSceneTreeRefresh", function()
      M.refresh()
    end, {
      desc = "Refresh the Godot scene tree pane",
    })
  end
end

M._parse_scene = parse_scene
M._format_tree = function(parsed)
  local lines, _, icon_spans = format_tree(parsed)
  return lines, icon_spans
end
M._define_highlights = define_highlights
M._plugin_highlight_groups = plugin_highlight_groups
M._resolve_scene = resolve_scene
M._state = state

return M
