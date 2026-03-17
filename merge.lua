
function auto_merge_userdata(ua, ub)
    local result = luaTable.new()

    if ua ~= nil and ua:get and  then
        local keysA = ua:keys()
        for i = 0, keysA:len() - 1 do
            local k = keysA:get(i)
            result:set(k, ua:get(k))
        end
    end

    if ub ~= nil then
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
    local data = response:data()
    local group_a = data:get("group-a")
    local group_b = data:get("group-b")

    if not group_a or not group_b then return end

    local list_a = group_a:get("collection")
    local list_b = group_b:get("collection")

    if not list_a or not list_b then return end
    
    local b_map = {}
    for i = 0, list_b:len() - 1 do
        local item = list_b:get(i)
        local rowId = item:get('rowId')
        b_map[rowId] = item
    end

    print("List type: " .. type(list_a))
    print("List length: " .. list_a:len())

    for i = 0, list_a:len() - 1 do
        local item = list_a:get(i)
        local keys = item:keys()

        print("======================")
        print("======================")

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
                
                -- -- 尋找是否 bItem table 有 currentKey
                if bItem then
                    local itemInfo = bItem:get(currentKey)
                    print("itemInfo: type: " .. tostring(itemInfo))
                    if itemInfo and type(itemInfo) == "userdata" and itemInfo.get then
                        local cellStyle = itemInfo:get('cellStyle')
                        local itemStyle = value:get('cellStyle')
                        value:set("cellStyle", auto_merge_userdata(itemStyle, cellStyle))
                    end
                else
                    -- 如果 bItem 是 nil，這裡可以給預設值或跳過
                    print("Skip: bItem is nil for key " .. tostring(currentKey))
                end

                print("======================")
            end
            
        end

        print("======================")
        print("======================")
    end

    -- data:del("group-a")
    -- data:del("group-b")
end
