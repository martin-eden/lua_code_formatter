-- Decision-making function how to represent data in Lua string syntax

--[[
  Author: Martin Eden
  Last mod.: 2026-12-17
]]

--[[
  "Fixed-quote mode" is when we're using "'" or " for quoting.
  They allow fancy \-backslash codes.

  There is "variable-quote mode" (also called "intact") when
  we're using directed fancy quotes "[===[" and "]===]" with
  amount of "="'s determined in situ.
]]

local single_quote_code
local double_quote_code
local backslash_code
local single_quote
local double_quote
local backslash
do
  local quote_chars = request('quote_chars')
  single_quote_code = quote_chars.single_quote_code
  double_quote_code = quote_chars.double_quote_code
  backslash_code = quote_chars.backslash_code
  single_quote = quote_chars.single_quote
  double_quote = quote_chars.double_quote
  backslash = quote_chars.backslash
end

local has_messy_control_chars
do
  local is_control_code = request('!.concepts.ascii.is_control_code')

  has_messy_control_chars =
    function(used_chars)
      for code in pairs(used_chars) do
        if is_control_code(code) then
          return true
        end
      end
      return false
    end
end

local determine_fixed_quote_char =
  function(used_chars)
    local num_single_quotes = used_chars[single_quote_code] or 0
    local num_double_quotes = used_chars[double_quote_code] or 0

    if (num_single_quotes <= num_double_quotes) then
      return single_quote
    else
      return double_quote
    end
  end

local get_chars_count = request('!.string.get_chars_count')
local quote_variable = request('quote_string.intact')
local quote_char_func
do
  local str_byte = string.byte
  local str_format = string.format
  quote_char_func =
    function(char)
      return str_format([[\%03d]], str_byte(char))
    end
end
local str_gsub = string.gsub
local escape_invalid_utf8 = request('quote_string.escape_invalid_utf8')

return
  function(str)
    local used_chars_map = get_chars_count(str)

    local str_has_messy_control_chars =
      has_messy_control_chars(used_chars_map)

    local str_has_messy_printable_chars =
      used_chars_map[backslash_code] or
      (
        used_chars_map[single_quote_code] and
        used_chars_map[double_quote_code]
      )

    local use_variable_quotes =
      str_has_messy_printable_chars and not str_has_messy_control_chars

    if use_variable_quotes then
      return quote_variable(str)
    else
      local quote_char = determine_fixed_quote_char(used_chars_map)

      str = str_gsub(str, backslash, backslash .. backslash)
      str = str_gsub(str, quote_char, backslash .. quote_char)

      if str_has_messy_control_chars then
        str = str_gsub(str, '[%c]', quote_char_func)
      end
      str = escape_invalid_utf8(str)

      return quote_char .. str .. quote_char
    end
  end

--[[
  2016 #
  2017 #
  2024 #
  2026 # # # #
  2026-12-17
]]
