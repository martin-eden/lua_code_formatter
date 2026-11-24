-- Lua syntax

--[[
  Author: Martin Eden
  Last mod.: 2026-12-04
]]

--[[
  Grammar for expressions and statements is mutually linked.
  To this moment it was just ">expression" and ">statements" strings.
  Now we load their grammars and replace those strings with nodes.
]]

local link = request('!.mechs.processor.link')
local optimize = request('!.mechs.processor.optimize')

local expression = request('syntax.expression')
local statements = request('syntax.statements')

link(statements, { expression = expression } )
link(expression, { statements = statements } )

optimize(statements)

return statements

--[[
  2017
  2018
  2026
]]
