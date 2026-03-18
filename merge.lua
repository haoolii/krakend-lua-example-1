function auto_merge_userdata(ua, ub)
    local result = luaTable.new()

    if ua ~= nil and type(ua) == "userdata" and ua.get then
        local keysA = ua:keys()
        for i = 0, keysA:len() - 1 do
            local k = keysA:get(i)
            result:set(k, ua:get(k))
        end
    end

    if ub ~= nil and type(ub) == "userdata" and ub.get then
        local keysB = ub:keys()
        for i = 0, keysB:len() - 1 do
            local k = keysB:get(i)
            local valB = ub:get(k)
            if valB ~= nil then
                result:set(k, valB)
            end
        end
    end

    return result
end

function on_proxy_export(response)    
    print("aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa")
    local data = response:data()

    local ok, err = pcall(function()
        local group_a = data:get("group-a")
        local group_b = data:get("group-b")

        if not group_a then
            print("group_a errorerror")
            data:set("status", "error")
            data:set("error", "group-a timeout or unavailable")    
            return
        end

         if not group_b then
            print("group_B errorerror")
            data:set("status", "error")
            data:set("error", "group-B timeout or unavailable")    
            return
        end

        local list_a = group_a:get("collection")
        local list_b = group_b:get("collection")

        if not list_a or not list_b then return end

        -- FIX 2: b_map 改用 id 當 key，與查找時一致
        local b_map = {}
        for i = 0, list_b:len() - 1 do
            local item = list_b:get(i)
            local rowId = item:get('rowId')  -- 改成 'id'，與 group-a 查找一致

            if rowId ~= nil then
                b_map[rowId] = item
            end
        end

        print("List type: " .. type(list_a))
        print("List length: " .. list_a:len())

        for i = 0, list_a:len() - 1 do
            local item = list_a:get(i)
            local keys = item:keys()

            local bItem = b_map[item:get('id')]

            print("ID", item:get("id"))
            for j = 0, keys:len() - 1 do
                local currentKey = keys:get(j)
                local value = item:get(currentKey)

                print("bItem", type(bItem))

                if currentKey ~= "id" then
                    print("======================")
                    print("Key", currentKey)
                    print("Value", type(value))

                    -- FIX 3: 操作前確認 value 是 userdata
                    if value and type(value) == "userdata" and value.get then
                        if bItem then
                            local itemInfo = bItem:get(currentKey)
                            print("itemInfo: type: " .. tostring(itemInfo))
                            if itemInfo and type(itemInfo) == "userdata" and itemInfo.get then
                                local cellStyle = itemInfo:get('cellStyle')
                                local itemStyle = value:get('cellStyle')
                                value:set("cellStyle", auto_merge_userdata(itemStyle, cellStyle))
                                local cellValue = itemInfo:get('value')
                                local itemValue = value:get('value')
                                value:set("value", auto_merge_userdata(itemValue, cellValue))
                            end
                        else
                            print("Skip: bItem is nil for key " .. tostring(currentKey))
                        end
                    else
                        if bItem then
                            local itemInfo = bItem:get(currentKey)
                            item:set(currentKey, itemInfo)
                        end
                        print("Skip: value is not userdata for key " .. tostring(currentKey))
                    end

                    print("======================")
                end
            end

            print("======================")
            print("======================")
        end

        -- FIX 4: 設定正確的結果，而不是 data:set("data", data) 自己指向自己
        data:set("collection", list_a)
       
    end)
    
    data:del("group-a")
    data:del("group-b")
    data:del("group-baa")

    if not ok then
        data:set("status", "error")
        data:set("error", "internal script error")
        data:set("error_detail", tostring(err))
        print("on_proxy_export error: " .. tostring(err))
    end
end