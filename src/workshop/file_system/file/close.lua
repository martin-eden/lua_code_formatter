-- Close file

--[[
  Author: Martin Eden
  Last mod.: 2026-12-16
]]

local io_type = io.type

return
  function(file)
    do
      local file_type = io_type(file)
      if not is_string(file_type) then return end
      if (file_type == 'closed file') then return end
    end
    file:close()
  end

--[[
  2024 #
  2026 #
]]
