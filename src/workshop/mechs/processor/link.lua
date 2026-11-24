-- Generate final structure for parser

--[[
  Author: Martin Eden
  Last mod.: 2026-11-12
]]

--[[
  It solves circlular links: when table "a" references table "b"
  and table "b" references "a".
]]

--[[
  Long description

  You can write around this in Lua like:

    local a = { }
    local b = { }
    a[1] = b
    b[1] = a

  But it's not readable and not manageable.

  Better with helper wrappers:

    local a = { }
    local b = { }
    replace(a, { b })
    replace(b, { a })

  Real problem will be when you want table "a" and "b" definitions
  in separate files.

  Our solution is this custom helper for grammar nodes.

  It requires custom field and custom reference format.
  In return you can write:

    -- file [a]
    return { inner_name = 'a', '>b' }
    -- file [b]
    return { inner_name = 'b', '>a' }
    -- assemly file
    local a = request('a')
    local b = request('b')
    link(a, { b = b })
    link(b, { a = a })
]]

local get_ref_name
do
  -- Match pattern. Example: >dig_base_10
  local ref_pattern = '^%>(%a[%a%d_]*)$'
  local str_match = string.match
  get_ref_name =
    function(val)
      if not is_string(val) then return end
      return str_match(val, ref_pattern)
    end
end

local is_consumer =
  function(node)
    for _, val in ipairs(node) do
      if get_ref_name(val) then
        return true
      end
    end
  end

local resolve_links =
  function(node, producers)
    for idx, val in ipairs(node) do
      local ref_name = get_ref_name(val)
      if not ref_name then goto next end
      local producer = producers[ref_name]
      if not producer then
        error('No producer for name [' .. ref_name .. '].')
      end
      node[idx] = producer
      :: next ::
    end
  end

local pass_graph = request('!.mechs.graph.dfs')

return
  function(tree, producers)
    local producers = producers or { }
    local consumers = { }
    local handle_discovery =
      function(node)
        if is_string(node.inner_name) then
          producers[node.inner_name] = node
        end
        if is_consumer(node) then
          consumers[node] = true
        end
      end
    pass_graph(tree, { handle_discovery = handle_discovery })
    for consumer in pairs(consumers) do
      resolve_links(consumer, producers)
    end
  end

--[[
  2016
  2017
  2018
  2026
]]
