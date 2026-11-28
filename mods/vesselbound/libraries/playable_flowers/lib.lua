local lib = {}
function lib:init()

    -- Register a custom Tiled event.
    Game:registerEvent("squeak", function(data)
        return Squeak(data.x, data.y, {data.width, data.height, data.polygon})
    end)

end


function lib:onTextColor(name, text)
    if name == "orange" then
        return {255/255, 155/255, 75/255}
    elseif name == "purple" then
        return  {230/255, 170/255, 255/255}
    elseif name == "aqua" then
        return  {150/255, 255/255, 255/255}
    elseif name == "black" then
        return {0,0,0}
    end
    
end
return lib