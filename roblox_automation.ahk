; AutoHotkey v2 Script for Roblox Game Automation
; F1 to toggle script and save cursor position
; Detects green rectangles (0x00FF00) and red rectangles (0xFF0000) inside them
; Clicks saved position when red is detected inside green

#SingleInstance Force
#NoEnv
SendMode("Input")
SetWorkingDir(A_ScriptDir)

; Global variables
isEnabled := false
savedX := 0
savedY := 0
greenColor := 0x00FF00
redColor := 0xFF0000
minRectSize := 20

; F1 hotkey - Toggle script and save cursor position, perform single scan
F1::
{
    global isEnabled, savedX, savedY
    
    ; Toggle enabled state
    isEnabled := !isEnabled
    
    if (isEnabled) {
        ; Save current cursor position
        MouseGetPos(&savedX, &savedY)
        ToolTip("Script ENABLED - Position saved: " . savedX . "," . savedY . " - Scanning...", 0, 0)
        
        ; Perform single scan instead of continuous loop
        PerformSingleScan()
    } else {
        ToolTip("Script DISABLED", 0, 0)
    }
    
    ; Clear tooltip after 3 seconds
    SetTimer(ClearTooltip, 3000)
}

; Clear tooltip function
ClearTooltip()
{
    ToolTip()
    SetTimer(ClearTooltip, 0)
}

; Perform single scan when F1 is pressed
PerformSingleScan()
{
    global isEnabled, savedX, savedY, greenColor, redColor, minRectSize
    
    if (!isEnabled)
        return
    
    ; Get screen dimensions
    screenWidth := A_ScreenWidth
    screenHeight := A_ScreenHeight
    
    ; Search for green rectangles
    greenRects := FindGreenRectangles(screenWidth, screenHeight)
    
    ; Count detections for feedback
    clickCount := 0
    
    ; For each green rectangle, check if it contains a red rectangle
    for rect in greenRects {
        if (ContainsRedRectangle(rect)) {
            ; Click at saved position
            Click(savedX, savedY)
            clickCount++
            ; Add small delay between clicks if multiple detections
            Sleep(200)
        }
    }
    
    ; Update tooltip with scan results
    if (clickCount > 0) {
        ToolTip("Scan complete - Clicked " . clickCount . " time(s)", 0, 0)
    } else {
        ToolTip("Scan complete - No red rectangles found in green areas", 0, 0)
    }
}

; Function to find green rectangles on screen
FindGreenRectangles(screenWidth, screenHeight)
{
    global greenColor, minRectSize
    greenRects := []
    
    ; Scan the screen for green pixels
    Loop screenWidth - minRectSize {
        x := A_Index
        Loop screenHeight - minRectSize {
            y := A_Index
            
            ; Check if current pixel is green
            pixelColor := PixelGetColor(x, y)
            if (pixelColor = greenColor) {
                ; Found a green pixel, now check if it's part of a rectangle
                rect := ValidateGreenRectangle(x, y)
                if (rect.width >= minRectSize && rect.height >= minRectSize) {
                    greenRects.Push(rect)
                    ; Skip ahead to avoid detecting overlapping rectangles
                    y += rect.height
                }
            }
        }
    }
    
    return greenRects
}

; Function to validate and measure a green rectangle starting at given coordinates
ValidateGreenRectangle(startX, startY)
{
    global greenColor
    
    ; Find the width of the rectangle
    width := 0
    Loop {
        x := startX + width
        pixelColor := PixelGetColor(x, startY)
        if (pixelColor != greenColor)
            break
        width++
        if (x >= A_ScreenWidth)
            break
    }
    
    ; Find the height of the rectangle
    height := 0
    Loop {
        y := startY + height
        pixelColor := PixelGetColor(startX, y)
        if (pixelColor != greenColor)
            break
        height++
        if (y >= A_ScreenHeight)
            break
    }
    
    return {x: startX, y: startY, width: width, height: height}
}

; Function to check if a green rectangle contains a red rectangle
ContainsRedRectangle(greenRect)
{
    global redColor
    
    ; Search within the green rectangle boundaries for red pixels
    Loop greenRect.width {
        x := greenRect.x + A_Index - 1
        Loop greenRect.height {
            y := greenRect.y + A_Index - 1
            
            pixelColor := PixelGetColor(x, y)
            if (pixelColor = redColor) {
                ; Found red pixel, validate it's part of a rectangle
                redRect := ValidateRedRectangle(x, y, greenRect)
                if (redRect.width > 0 && redRect.height > 0) {
                    return true
                }
            }
        }
    }
    
    return false
}

; Function to validate a red rectangle within green boundaries
ValidateRedRectangle(startX, startY, greenRect)
{
    global redColor
    
    ; Find width of red rectangle (within green bounds)
    width := 0
    maxX := greenRect.x + greenRect.width
    Loop {
        x := startX + width
        if (x >= maxX)
            break
        pixelColor := PixelGetColor(x, startY)
        if (pixelColor != redColor)
            break
        width++
    }
    
    ; Find height of red rectangle (within green bounds)
    height := 0
    maxY := greenRect.y + greenRect.height
    Loop {
        y := startY + height
        if (y >= maxY)
            break
        pixelColor := PixelGetColor(startX, y)
        if (pixelColor != redColor)
            break
        height++
    }
    
    return {x: startX, y: startY, width: width, height: height}
}

; Esc key to exit script
Esc::ExitApp