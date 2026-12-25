<CsoundSynthesizer>
; ============================================================================
;
;   W H E N   O R   W H A T
;   for two voices
;
;       dt * df  >=  1 / (4 * pi)
;
;       dt     how well a sound knows when it is
;       df     how well it knows what it is
;
;   A click knows its moment, and has no note.
;   A long tone knows its note, and has no moment.
;   Nothing may know both. This is not a fault of the ear.
;   It is true of light, of electrons, and of anything that waves.
;
;   One shape comes as close as the law permits: a bell curve.
;   Every sound here has that shape. The product never changes.
;
; ============================================================================
<CsOptions>
-d -m0 -W -3 -o when-or-what.wav
</CsOptions>
<CsInstruments>
sr = 48000
ksmps = 32
nchnls = 2
0dbfs = 1

giStep    = 0.14
giBegin   = 12                    ; the slow one needs time to arrive
giBars    = 105                   ; fifteen rounds of seven bars
giMiddle  = 0.032                 ; seconds: a little when, a little what
giFar     = 7.5                   ; doublings, to either side
gaL, gaR, gaWetL, gaWetR, gaBoneL, gaBoneR init 0
gaSkinL, gaSkinR, gaFootL init 0
gkRoom    init 1
gkHit     init 0
gkPulse   init 0

; ---- one melody. Both of them play it. -------------------------------------

giWhen[]  fillarray 0, 3, 6, 8, 11, 14
giWhat[][] init 4, 6
giWhat    fillarray 50, 65, 69, 72, 76, 69,   53, 64, 67, 72, 69, 76, \
                    45, 64, 67, 72, 79, 64,   55, 62, 69, 74, 67, 72

; ---- the form: fifteen rounds, and the eighth is in the middle -------------
;         hits ticks drums kick pulse
giForm[][] init 15, 5
giForm    fillarray 2, 0.0, 0.0, 0.0, 0.0, \
                    3, 0.0, 0.0, 0.0, 0.5, \
                    4, 0.6, 0.4, 0.0, 0.8, \
                    6, 0.8, 0.5, 0.0, 1.0, \
                    6, 0.9, 0.7, 0.0, 1.0, \
                    6, 0.9, 0.9, 0.7, 1.0, \
                    6, 1.0, 1.0, 1.0, 1.0, \
                    6, 0.0, 0.0, 0.0, 0.8, \
                    6, 1.0, 1.0, 1.0, 1.0, \
                    6, 1.0, 1.0, 1.0, 1.0, \
                    6, 1.0, 0.8, 1.0, 1.0, \
                    6, 0.9, 0.9, 0.0, 1.0, \
                    4, 0.7, 0.0, 0.0, 0.9, \
                    3, 0.0, 0.0, 0.0, 0.6, \
                    2, 0.0, 0.0, 0.0, 0.0
giOrder[] fillarray 0, 3, 2, 4, 1, 5              ; which hit joins when

; ---- the only gesture: one learns what, as the other learns when -----------

opcode Blur, i, i
  iAt xin                                         ; 0 at the start, 1 at the end
  iC   = cos($M_PI * iAt)
  xout -giFar * (iC < 0 ? -1 : 1) * abs(iC) ^ 1.5
endop

instr Score
  iN = 0
  while iN < giBars * 6 do
    iBar  = int(iN / 6)
    iHit  = iN % 6
    iAt   = (iBar * 16 + giWhen[iHit]) * giStep
    iKnow = Blur(iN / (giBars * 6))
    iKey  = giWhat[iBar % 4][iHit]
    iMany = giForm[int(iBar / 7)][0]
    if giOrder[iHit] < iMany || iKnow > 0 then
    schedule "Grain", 0, 1, giBegin + iAt, giMiddle * 2 ^ iKnow, iKey, 0.5 - iKnow / 25
    endif
    if giOrder[iHit] < iMany || iKnow < 0 then
    schedule "Grain", 0, 1, giBegin + iAt + 8 * giStep, giMiddle * 2 ^ (-iKnow), iKey + 12, 0.5 + iKnow / 25
    endif
    if iHit == 0 && iBar % 2 == 1 then            ; and one who stays between
      schedule "Grain", 0, 1, giBegin + iAt + 5 * giStep, giMiddle, iBar % 4 == 1 ? 88 : 86, 0.5
    endif
    iN += 1
  od
  schedule "Three", 0, 1
  schedule "Steps", 0, 1
  schedule "Breath", 0, giBegin + giBars * 16 * giStep + 14
  schedule "Between", 0, giBegin + giBars * 16 * giStep + 14
  schedule "Room", 0, giBegin + giBars * 16 * giStep + 14
endin

instr Grain                                       ; it waits outside, then plays
  iAt, iBlur, iKey, iPan passign 4
  iHalf  = 3.6 * iBlur
  schedule "Bell", max(0, iAt - iHalf), iHalf + min(iHalf, iAt), iBlur, iKey, iPan, min(iHalf, iAt)
  turnoff
endin

instr Bell                                        ; as small as nature allows
  iBlur, iKey, iPan, iPeak passign 4
  iHz    = cpsmidinn(iKey)
  aT     line -iPeak, p3, p3 - iPeak
  aBell  = exp(-aT * aT / (4 * iBlur * iBlur))
  aSig   = aBell * cos(2 * $M_PI * iHz * aT)
  iAmp   = 0.11 * min(6, (giMiddle / iBlur) ^ 0.45)       ; the same energy, thin or wide
  iPlace = limit:i(iPan + (iKey - 69) / 60, 0.04, 0.96)
  aL, aR pan2 aSig * iAmp * (iKey < 60 ? 1.5 : 1), iKey < 60 ? 0.5 : iPlace
  iFar   = iKey < 60 ? 0.15 : 0.5
  gaL    += aL
  gaR    += aR
  gaWetL += aL * iFar
  gaWetR += aR * iFar
endin

; ---- three in the time of four --------------------------------------------
;  The melody cuts a beat in four. They cut the same beat in three.
;  They start over in bar 1, 4, 9, 16, 25: three bars, then five, then seven.
;  Each time they begin with little, and need longer to say everything.
;  They know only when. Each is a bell so short that its note is only a color.

giSkin[][] init 12, 4                             ; color, blur, weight, who speaks first
giSkin    fillarray   98, 0.0130, 1.00,  0,   5200, 0.00025, 0.28,  8,   4100, 0.00030, 0.42,  3, \
                     620, 0.0022, 0.50, 11,    147, 0.0080, 0.75,  1,   5200, 0.00025, 0.38,  4, \
                     620, 0.0022, 0.45, 10,   4100, 0.00030, 0.28,  7,    98, 0.0130, 0.60,  6, \
                    1900, 0.0007, 0.62,  2,   5200, 0.00025, 0.28,  9,   6300, 0.00020, 0.45,  5

instr Three
  iFirst = 14                                     ; the bar where they arrive
  iBar   = iFirst
  while iBar < giBars do
    iCount = iBar - iFirst + 1                    ; counted from one, as people do
    iRoot  = int(sqrt(iCount) + 0.0001)
    iLong  = 2 * iRoot + 1                        ; from one square to the next
    iIn    = iCount - iRoot * iRoot               ; how far into this one
    iMany  = 3 + 9 * iIn / (iLong - 1)            ; from three strokes to all twelve
    iS = 0
    while iS < 12 do
      iHue  = giSkin[iS][0]
      iWide = giSkin[iS][1]
      iHit  = giSkin[iS][2] * (iIn == 0 && iS == 0 ? 1.25 : 1)
      iTurn = giSkin[iS][3]
      iKind = iHue < 200 ? 2 : 1
      iNear = giForm[int(iBar / 7)][iKind]
      iAt   = giBegin + (iBar * 12 + iS) * 4 * giStep / 3
      if iNear > 0 && iTurn < iMany then
        schedule "Skin", iAt - 3.6 * iWide, 0.1, iHue, iWide, iHit * iNear, 0.5 + 0.34 * sin(2 * $M_PI * iS / 9)
        if iHue < 200 then                        ; the low ones ask the bass for room
          schedule "Yield", iAt - 0.012, 0.01, 0.5 * iHit * iNear
        endif
      endif
      iS += 1
    od
    iBar += 1
  od
endin

instr Yield                                       ; step back,
  gkHit  = max(gkHit, p4)
  turnoff
endin

instr Breath                                      ; and come again
  gkHit  = gkHit * exp(-1 / (kr * 0.24))
  gkRoom portk (1 - gkHit) ^ 1.6, 0.006, 1
endin

; ---- one foot after the other ----------------------------------------------

instr Steps
  iN = 0
  while iN < giBars * 4 do
    iLoud = giForm[int(iN / 28)][3]
    if iLoud > 0 then
      schedule "Kick", giBegin + iN * 4 * giStep - 0.077, 0.3, iLoud * (iN % 2 == 0 ? 1 : 0.9)
    endif
    iN += 1
  od
endin

instr Kick                                        ; the widest of the short bells
  iBlur  = 0.024
  aT     line -3.2 * iBlur, p3, p3 - 3.2 * iBlur
  aSig   = exp(-aT * aT / (4 * iBlur * iBlur)) * cos(2 * $M_PI * 54 * aT) * 0.165
  aSig   += exp(-aT * aT / (4 * 0.0008 ^ 2)) * cos(2 * $M_PI * 1400 * aT) * 0.035
  gaFootL += aSig * p4
  schedule "Yield", 2.4 * iBlur, 0.01, 0.95 * p4
endin

instr Skin
  iHz, iBlur, iAmp, iPan passign 4
  iPeak  = 3.6 * iBlur
  aT     line -iPeak, p3, p3 - iPeak
  aSig   = exp(-aT * aT / (4 * iBlur * iBlur)) * cos(2 * $M_PI * iHz * aT) * iAmp * 0.46
  aL, aR pan2 aSig, iHz < 200 ? 0.5 : iPan
  gaSkinL += aL
  gaSkinR += aR
  gaWetL += aL * (iHz < 200 ? 0.08 : 0.3)
  gaWetR += aR * (iHz < 200 ? 0.08 : 0.3)
endin

; ---- the pulse that is in neither ear --------------------------------------
;  Left holds one low note. Right holds almost the same one.
;  Neither has a rhythm of its own. The difference between them does.
;  Each overtone drifts at a speed of its own, the second twice as fast,
;  the third three times. They all meet again at one moment: the beat.

giRound   ftgen 0, 0, 65536, 11, 1

instr Between
  iBeat  = 1 / (4 * giStep)
  iLow   = cpsmidinn(38)
  iL     = iLow - iBeat / 2
  iR     = iLow + iBeat / 2
  aT     line -p3 / 2, p3, p3 / 2
  kNow   timeinsts
  kRound = limit:k(int((kNow - giBegin) / (112 * giStep)), 0, 14)
  kThere portk (kNow < giBegin ? 0 : giForm[kRound][4]), 2.5
  aBell  = 0.17 * interp(kThere * gkRoom)
  gaBoneL = aBell * gbuzz:a(1, iL, 12, 1, 0.7, giRound, frac(1000 - iL * giBegin % 1))
  gaBoneR = aBell * gbuzz:a(1, iR, 12, 1, 0.7, giRound, frac(1000 - iR * giBegin % 1))
endin

instr Room
  aL, aR reverbsc gaWetL, gaWetR, 0.88, 8000, sr, 0.6
  aL     = gaL + aL * 0.5
  aR     = gaR + aR * 0.5
  aL     pareq aL, 620, 0.5, 0.55, 0              ; a clearing in the middle
  aR     pareq aR, 620, 0.5, 0.55, 0
  aL     pareq aL, 3000, 1.5, 0.707, 2            ; and light above it
  aR     pareq aR, 3000, 1.5, 0.707, 2
  kEnd   linseg 0, 6, 1, p3 - 12, 1, 6, 0
  kWide  = 0.3 + 0.7 * gkRoom                    ; the long tones breathe too
  aL     = aL * interp(kWide)
  aR     = aR * interp(kWide)
  outs   (tanh(aL * 1.65 + gaSkinL + gaFootL) + gaBoneL) * kEnd, (tanh(aR * 1.65 + gaSkinR + gaFootL) + gaBoneR) * kEnd
  clear  gaL, gaR, gaWetL, gaWetR, gaSkinL, gaSkinR, gaFootL
endin

</CsInstruments>
<CsScore>
i "Score" 0 0.1
e 262
</CsScore>
</CsoundSynthesizer>
