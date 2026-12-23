-- This file adds vim-like/Unix-like motions to swayimg

-- ======================================
-- Viewer configuration
-- ======================================
local step = 80

local function move(dx, dy)
    local pos = swayimg.viewer.get_position()
    swayimg.viewer.set_abs_position(pos.x - dx, pos.y - dy)
end

-- Panning image
swayimg.viewer.on_key("h", function()
    move(-step, 0)
end)
swayimg.viewer.on_key("l", function()
    move(step, 0)
end)
swayimg.viewer.on_key("j", function()
    move(0, step)
end)
swayimg.viewer.on_key("k", function()
    move(0, -step)
end)

-- Jumping images
swayimg.viewer.on_key("Shift-j", function()
    swayimg.viewer.open("next")
end)

swayimg.viewer.on_key("Shift-k", function()
    swayimg.viewer.open("prev")
end)

swayimg.viewer.on_key("Ctrl-p", function()
    swayimg.viewer.open("prev")
end)

swayimg.viewer.on_key("Ctrl-n", function()
    swayimg.viewer.open("next")
end)

-- Panning images (Slideshow)
swayimg.slideshow.on_key("h", function()
    move(-step, 0)
end)
swayimg.slideshow.on_key("l", function()
    move(step, 0)
end)
swayimg.slideshow.on_key("j", function()
    move(0, step)
end)
swayimg.slideshow.on_key("k", function()
    move(0, -step)
end)

-- Jumping images (Slideshow)
swayimg.slideshow.on_key("Shift-j", function()
    swayimg.slideshow.open("next")
end)

swayimg.slideshow.on_key("Shift-k", function()
    swayimg.slideshow.open("prev")
end)

swayimg.slideshow.on_key("Ctrl-p", function()
    swayimg.slideshow.open("prev")
end)

swayimg.slideshow.on_key("Ctrl-n", function()
    swayimg.slideshow.open("next")
end)

-- Quits the program
swayimg.viewer.on_key("q", function()
    swayimg.exit()
end)

swayimg.slideshow.on_key("q", function()
    swayimg.exit()
end)

-- =============================================
-- Gallery mode - vim-like motions
-- =============================================

swayimg.gallery.on_key("h", function()
    swayimg.gallery.select("left")
end)

swayimg.gallery.on_key("l", function()
    swayimg.gallery.select("right")
end)

swayimg.gallery.on_key("j", function()
    swayimg.gallery.select("down")
end)

swayimg.gallery.on_key("k", function()
    swayimg.gallery.select("up")
end)

-- Quits the program
swayimg.gallery.on_key("q", function()
    swayimg.exit()
end)


-- swayimg.gallery.thumb_size = 320  -- Increase this number to reduce columns/rows
