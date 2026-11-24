-- Quote invalit utf8 sequences

--[[
  Author: Martin Eden
  Last mod.: 2026-12-17
]]

local str_byte = string.byte
local str_sub = string.sub
local add_to_list = request('!.concepts.list.add_item')
local str_format = string.format
local list_to_str = request('!.concepts.list.to_string')

local replace_invalid_utf8 =
  function(capture)
    local result = { }
    local i = 1
    local n = #capture

    while (i <= n) do
      local b1 = str_byte(capture, i)

      local len
      if (b1 >= 194) and (b1 <= 223) then
        len = 2
      elseif (b1 >= 224) and (b1 <= 239) then
        len = 3
      elseif (b1 >= 240) and (b1 <= 244) then
        len = 4
      end

      local is_valid = len and (i + len - 1 <= n)

      if is_valid then
        local b2 = str_byte(capture, i + 1)
        is_valid =
          (b2 >= 128) and (b2 <= 191) and
          not ((b1 == 224) and (b2 < 160)) and
          not ((b1 == 237) and (b2 > 159)) and
          not ((b1 == 240) and (b2 < 144)) and
          not ((b1 == 244) and (b2 > 143))
        if is_valid then
          for j = 2, len - 1 do
            local bi = str_byte(capture, i + j)
            if (bi < 128) or (bi > 191) then
              is_valid = false
              break
            end
          end
        end
      end

      if is_valid then
        add_to_list(result, str_sub(capture, i, i + len - 1))
        i = i + len
      else
        add_to_list(result, str_format([[\%03d]], b1))
        i = i + 1
      end
    end

    return list_to_str(result)
  end

local str_gsub = string.gsub

return
  function(s)
    return (str_gsub(s, '[\128-\255]+', replace_invalid_utf8))
  end

--[[
  2026-12-17
]]
