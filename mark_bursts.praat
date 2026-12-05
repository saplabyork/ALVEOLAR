# mark_bursts.praat
# Steps through calibration_tokens.csv. For each token it opens the sound and
# TextGrid, zooms to the stop, and waits while you mark the burst on the "vot" tier:
#   boundary at burst onset, boundary at voicing onset, label "vot" in between
#   (or "x" if there is no usable burst). Your work is saved after every token.

form Mark stop bursts
    comment Paste the path of your speaker's folder (the one with calibration_tokens.csv):
    text Folder paste the folder path here
    natural Start_at_token 1
endform

# Tidy the pasted path: Windows "Copy as path" adds quotes; drop any trailing slash.
folder$ = replace$ (folder$, """", "", 0)
while right$ (folder$, 1) = "/" or right$ (folder$, 1) = "\" or right$ (folder$, 1) = " "
    folder$ = left$ (folder$, length (folder$) - 1)
endwhile
while left$ (folder$, 1) = " "
    folder$ = right$ (folder$, length (folder$) - 1)
endwhile
if not fileReadable (folder$ + "/calibration_tokens.csv")
    exitScript: "Can't find calibration_tokens.csv in:" + newline$ + folder$ + newline$ +
    ... "Check that you pasted the path of your speaker's folder."
endif

table = Read Table from comma-separated file: folder$ + "/calibration_tokens.csv"
n = Get number of rows
i = start_at_token
stopped = 0

while i <= n
    selectObject: table
    file$ = Get value: i, "file"
    word$ = Get value: i, "word"
    place$ = Get value: i, "place"
    speaker$ = Get value: i, "speaker"
    stopStart = Get value: i, "stop_start"
    windowEnd = Get value: i, "window_end"

    sound = Read from file: folder$ + "/" + file$ + ".wav"
    textGridPath$ = folder$ + "/" + file$ + ".TextGrid"
    textGrid = Read from file: textGridPath$

    selectObject: sound, textGrid
    View & Edit
    editor: textGrid
        Spectrogram settings: 0, 8000, 0.005, 70
        Zoom: stopStart - 0.08, windowEnd + 0.08
    endeditor

    beginPause: "Token " + string$ (i) + " of " + string$ (n)
        comment: "Word: " + word$ + "     Place: " + place$ + "     Speaker: " + speaker$
        comment: "The stop is the interval labelled " + place$ + " on the place tier."
        comment: "On the vot tier: a boundary at the burst, a boundary where voicing starts,"
        comment: "then type vot in the interval between them (or x if there is no usable burst)."
    clicked = endPause: "Save and stop", "Back", "Save and next", 3

    editor: textGrid
        Close
    endeditor
    selectObject: textGrid
    Save as text file: textGridPath$
    removeObject: sound, textGrid

    if clicked = 1
        stopped = 1
        writeInfoLine: "Saved. You finished token ", i, " of ", n, "."
        appendInfoLine: "Next time, start at token ", i + 1, "."
        i = n + 1
    elsif clicked = 2
        i = max (1, i - 1)
    else
        i = i + 1
    endif
endwhile

removeObject: table
if stopped = 0
    writeInfoLine: "All ", n, " tokens done. Thank you!"
endif
