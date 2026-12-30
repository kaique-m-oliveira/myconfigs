local marginFraction = 0.30

local function widenPage(page)
    local width = page.pageWidth
    local height = page.pageHeight
    local expandedWidth = width + math.ceil(width * marginFraction)
    app.setPageSize(expandedWidth, height)

    if page.pdfBackgroundPageNo > 0 then
        -- The PDF renderer leaves the expanded area transparent.
        -- Keep the white backing below the user's editable layers.
        app.setCurrentLayer(1)
        app.uiAction({action = "ACTION_NEW_LAYER_BELOW_CURRENT"})
        app.setCurrentLayer(1)
        app.setCurrentLayerName("Right margin backing")
        app.addStrokes({
            strokes = {{
                x = {width, expandedWidth, expandedWidth, width, width},
                y = {0, 0, height, height, 0},
                tool = "pen",
                color = 0xffffff,
                fill = 255,
                width = 0.5,
                lineStyle = "plain"
            }},
            allowUndoRedoAction = "grouped"
        })
        app.setCurrentLayer(math.max(1, page.currentLayer) + 1)
        app.refreshPage()
    end
end

function addRightMargin()
    local document = app.getDocumentStructure()
    local page = document.pages[document.currentPage]
    if page then
        widenPage(page)
    end
end

function initUi()
    app.registerUi({
        menu = "Add Right Margin",
        callback = "addRightMargin",
        toolbarId = "ADD_RIGHT_MARGIN",
        iconName = "go-next"
    })
end
