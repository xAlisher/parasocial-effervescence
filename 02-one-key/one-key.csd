<CsoundSynthesizer>
; ============================================================================
;
;   O N E   K E Y
;   for one operation
;
;   In 2026 Andrzej Odrzywolek showed that a whole calculator
;   fits inside a single key:
;
;       eml(x, y)  =  exp(x) - ln(y)
;
;       1      is all you are given
;       x      is time, rising from 0 to 1 and falling back
;       (a b)  is eml of a and b, and a or b may be the same again
;
;   A sum is a small tree of it. A product is a larger one.
;   Even the circle is in there, far out on a branch.
;
;   The waves in this file are such trees. So are the intervals.
;   So is the time between two notes. I did not compose them.
;   I found them, and led them into one key.
;   I chose which numbers to use, and how far the tree may grow.
;
; ============================================================================
<CsOptions>
-d -m0 -W -3 -o one-key.wav
</CsOptions>
<CsInstruments>
sr = 48000
ksmps = 32
nchnls = 2
0dbfs = 1

giTau     = 2 * $M_PI
giSize    = 2048
giHome    = 49                    ; where time becomes a tone
giStep    = 0.17                  ; seconds, for the number 1
gkDepth   init 0
gkGate    init 1
gaL, gaR, gaWetL, gaWetR, gaMixL, gaMixR init 0

; ---- the one operation, over a whole wave of complex numbers ---------------
;  A tree is written from its leaves: "x1E" means eml(x, 1).
;  If it may not grow deeper than iDeep, a cut branch is a leaf again.

opcode Tree, i, Si
  STree, iDeep xin
  iLen     strlen STree
  iAt[]    init iLen                              ; how deep is each letter?
  iWait[]  init iLen + 2
  iW  = 1
  iC  = iLen - 1
  while iC >= 0 do
    iW -= 1
    iD = iWait[iW]
    iAt[iC] = iD
    if strchar:i(STree, iC) == 69 then
      iWait[iW] = iD + 1
      iWait[iW + 1] = iD + 1
      iW += 2
    endif
    iC -= 1
  od
  iWave  ftgen 0, 0, giSize, -2, 0
  iRe[]    init 80                                ; numbers may leave the line:
  iIm[]    init 80                                ; here, and out here
  iHas[]   init 80
  iP = 0
  while iP < giSize do
    iX = (iP + 0.5) / giSize
    iS, iC = 0, 0
    while iC < iLen do
      iLetter = strchar:i(STree, iC)
      if iLetter == 69 then
        iS -= 1                                   ; two become one
        iA  = iS - 1
        iB  = iS
        if iAt[iC] >= iDeep then
          iHas[iA] = max(iHas[iA], iHas[iB])
          iRe[iA]  = iHas[iA] == 1 ? iX : 1
          iIm[iA]  = 0
        else
          iBig  = exp(min(iRe[iA], 300))
          iFar  = iRe[iB] * iRe[iB] + iIm[iB] * iIm[iB]
          iLn   = iFar < 1e-300 ? -700 : 0.5 * log(iFar)
          iTurn = taninv2(iIm[iB], iRe[iB])
          iR    = iBig * cos(iIm[iA]) - iLn
          iIm[iA]  = iBig * sin(iIm[iA]) - iTurn
          iRe[iA]  = iR
          iHas[iA] = max(iHas[iA], iHas[iB])
        endif
      else
        iHas[iS] = iLetter == 120 ? 1 : 0
        iRe[iS]  = iHas[iS] == 1 ? iX : 1
        iIm[iS]  = 0
        iS += 1
      endif
      iC += 1
    od
    tablew iRe[0], iP, iWave
    iP += 1
  od
  iMean, iP = 0, 0                                ; stand it on the ground
  while iP < giSize do
    iMean += table(iP, iWave) / giSize
    iP += 1
  od
  iPow, iP = 0, 0
  while iP < giSize do
    iV = table(iP, iWave) - iMean
    tablew iV, iP, iWave
    iPow += iV * iV / giSize
    iP += 1
  od
  iP = 0
  while iP < giSize do
    tablew table(iP, iWave) / sqrt(iPow) * 0.5, iP, iWave
    iP += 1
  od
  xout iWave
endop

; ---- what we already know how to say with it -------------------------------

opcode Ln, S, S
  Sa xin
  xout strcat(strcat("11", Sa), "E1EE")
endop
opcode Exp, S, S
  Sa xin
  xout strcat(Sa, "1E")
endop
opcode Less, S, SS                                ; a - b
  Sa, Sb xin
  xout strcat(strcat(Ln(Sa), Exp(Sb)), "E")
endop
opcode Not, S, S                                  ; -a
  Sa xin
  xout Less(Less("1", Sa), "1")
endop
opcode Times, S, SS                               ; a * b
  Sa, Sb xin
  xout Exp(Less(Ln(Sa), Not(Ln(Sb))))
endop

; ---- one tree, growing -----------------------------------------------------

giWave[]  init 11
giWave[0] = Tree("x", 99)                            ; time, untouched
giWave[1] = Tree("x1E", 99)
giWave[2] = Tree("x1ExE", 99)
giWave[3] = Tree("1x1ExEE", 99)
giWave[4] = Tree("xx1ExExEE", 99)
giWave[5] = Tree("xx1ExExEE1E", 99)
giWave[6] = Tree("11x1xxEExEEEE", 99)

SMinus    = Not("1")                                 ; less than nothing
STwo      = Less("1", SMinus)
SCircle   = Exp(Times(Times(STwo, Ln(SMinus)), "x")) ; 73 times the same thing
giWave[7] = Tree(SCircle, 14)
giWave[8] = Tree(SCircle, 26)
giWave[9] = Tree(SCircle, 30)
giWave[10] = Tree(SCircle, 99)                       ; a pure tone

iW, iTable = 0, 1000                              ; the same, safe at any height
while iW < 11 do
  iTable vco2init -(iW + 1), iTable, 1.06, 128, giSize, giWave[iW]
  iW += 1
od

; ---- the path that settles -------------------------------------------------
;  Take the last number, and put 1 before it. Again. Again.
;  It leaps, it falls short, it leaps less. It comes to rest beside an octave.

giPath[]  init 40
giPath[0] = exp(1)
iN = 1
while iN < 40 do
  giPath[iN] = exp(1) - log(giPath[iN - 1])
  iN += 1
od
giRest    = giPath[39]

giThird   = 1.25056                               ; 7 operations
giFifth   = 1.51470                               ; 7 operations
giDark    = 1.19769                               ; 5 operations
giRoot[]  fillarray 1, giDark / giRest, giFifth / giRest, giThird / giRest

; ---- the same numbers, heard through a door ---------------------------------
;  0  as they are.   1  each one steps to the nearest piano key.
;  2  only the seven keys of one scale.

giDoor    = 2
giScale[] fillarray 0, 2, 2, 3, 3, 5, 7, 7, 9, 9, 10, 10

opcode Key, i, i
  iRatio xin
  if giDoor > 0 then
    iKey   = round(12 * log2(iRatio))
    if giDoor == 2 then
      iOct = floor(iKey / 12)
      iKey = iOct * 12 + giScale[iKey - iOct * 12]
    endif
    iRatio = 2 ^ (iKey / 12)
  endif
  xout iRatio
endop

opcode Voice, a, kii                              ; a wave, safe at any height
  kHz, iWhich, iPh xin
  kFn    vco2ft kHz, -(iWhich + 1)
  aPh    phasor kHz, iPh
  aOut   tablekt aPh, kFn, 1, 0, 1
  xout aOut
endop

opcode Out, 0, akk
  aSig, kPan, kFar xin
  aL, aR pan2 aSig * gkGate, kPan
  gaL += aL
  gaR += aR
  gaWetL += aL * kFar
  gaWetR += aR * kFar
endop

; ---- time ------------------------------------------------------------------
;  A fall from 1 to 0 is a click. Enough of them are a tone.

instr Time
  iFrom, iTo, iAmp passign 4
  kHz    expseg iFrom, p3 - 3, iTo, 3, iTo
  kEnv   linseg 0, 0.02, 1, p3 - 0.5, 1, 0.48, 0
  aSlow  phasor kHz
  aSlow  = 0.5 - aSlow
  aTwin  phasor kHz * 1.0035
  aTwin  = 0.5 - aTwin
  kOpen  = 700 + 2600 * exp(-kHz / 14)
  aL     zdf_ladder aSlow, kOpen, 1.2
  aR     zdf_ladder 0.7 * aTwin + 0.3 * aSlow, kOpen, 1.2
  aL     butterhp aL, 24
  aR     butterhp aR, 24
  Out aL * kEnv * iAmp, 0.18, 0.5
  Out aR * kEnv * iAmp, 0.82, 0.5
endin

; ---- the trunk: it stumbles, and finds its walk ----------------------------

instr Trunk
  iRoot, iLevel, iWho, iTicks, iBeats passign 4
  iAt, iN = 0, 0
  while iN < iBeats * 2 && iTicks > 0 do
    schedule "Grain", iAt * giStep, 0.12, iTicks * (iN % 2 == 1 ? 1 : 0.45), giPath[iN % 9], iN
    iAt += giPath[iN]
    iN  += 1
  od
  if iLevel >= 0 then
    schedule "Branch", 0, 1, giRoot[iRoot], iLevel, iWho, 0.5, 1 / (1 + 0.05 * iLevel)
  endif
  if iLevel >= 1 then                             ; the other half answers, from a fifth
    iHalf, iN = 0, 0
    while iN < iBeats / 2 do
      iHalf += giPath[iN] * 2
      iN    += 1
    od
    schedule "Branch", iHalf * giStep, 1, giRoot[iRoot] * giFifth, iLevel - 1, iWho, 0.5, 0.85 / (1 + 0.05 * iLevel)
  endif
endin

; ---- a branch: the path again, and it may branch ---------------------------

instr Branch
  iRatio, iLevel, iWho, iPan, iAmp passign 4
  iAt, iN = 0, 0
  iLong  = 9 + 2 * iLevel
  while iN < iLong do
    iHz  = giHome * 4 * Key(iRatio * giPath[iN])
    schedule "Leaf", iAt * giStep, 1.7, iHz, iAmp * exp(-iN * 0.07), iWho, iPan
    if iLevel > 0 && (iN == 3 || iN == 6) then
      iTurn = iN == 3 ? giFifth : giThird
      iNew  = iRatio * iTurn
      iNew  = iNew > 1.9 ? iNew / giRest : iNew
      schedule "Branch", iAt * giStep, 1, iNew, iLevel - 1, iWho, \
               iN == 3 ? iPan * 0.45 : 1 - (1 - iPan) * 0.45, iAmp * 0.74
    endif
    iAt += giPath[iN]
    iN  += 1
  od
endin

; ---- three ways to sound ---------------------------------------------------

instr Leaf                                        ; it opens grown, and dies as time
  iHz, iAmp, iWho, iPan passign 4
  iAmp   = iAmp * (iHz > 300 ? (300 / iHz) ^ 0.45 : 1)     ; the high ones speak lower
  iBrush = 0.016 + 0.012 * iPan                    ; a brush, not a hammer
  aGrown Voice iHz, iWho, 0
  aPlain Voice iHz, iWho > 6 ? iWho : 0, 0
  kBack  linseg 0, 0.5, 1, 1, 1
  aSig   = aGrown * a(1 - kBack) + aPlain * a(kBack)
  kOpen  expseg iHz * 2 + 200, 0.06, min(iHz * 6 + 900, 6500), 0.45, iHz * 3 + 250, 1.2, iHz * 1.5 + 150
  aSig   zdf_ladder aSig, kOpen, 0.6
  aEnv   = linseg:a(0, iBrush, 1, 1.55, 1, 0.09, 0) * expon:a(1, p3, 0.006)
  Out aSig * aEnv * iAmp * 0.27, 0.06 + 0.88 * iPan, 0.62
endin

instr Air                                         ; a chord that grows while it lasts
  iRoot, iFrom, iTo, iAmp passign 4
  iTone[] fillarray 1, giFifth, giThird * giRest, giRest * giFifth
  kEnv   linseg 0, p3 * 0.35, 1, p3 * 0.4, 1, p3 * 0.25, 0
  kGrow  linseg 0, p3 * 0.7, 1, p3 * 0.3, 1
  aL, aR init 0
  iHz1   = giHome * 2
  iR     = giRoot[iRoot]
  a1     Voice iHz1 * Key(iR * iTone[0]), iFrom, 0
  a2     Voice iHz1 * Key(iR * iTone[1]) * 1.0012, iFrom, 0.3
  a3     Voice iHz1 * Key(iR * iTone[2]), iFrom, 0.6
  a4     Voice iHz1 * Key(iR * iTone[3]) * 0.9988, iFrom, 0.1
  aNew1     Voice iHz1 * Key(iR * iTone[0]), iTo, 0
  aNew2     Voice iHz1 * Key(iR * iTone[1]) * 1.0012, iTo, 0.3
  aNew3     Voice iHz1 * Key(iR * iTone[2]), iTo, 0.6
  aNew4     Voice iHz1 * Key(iR * iTone[3]) * 0.9988, iTo, 0.1
  aIn    = a(1 - kGrow)
  aOut   = a(kGrow)
  aL     = (a1 * 0.7 + a3) * aIn + (aNew1 * 0.7 + aNew3) * aOut
  aR     = (a1 * 0.7 + a2 * 0.8 + a4 * 0.5) * aIn + (aNew1 * 0.7 + aNew2 * 0.8 + aNew4 * 0.5) * aOut
  kOpen  = 420 + 2600 * kEnv * kEnv
  aL     zdf_ladder aL, kOpen, 0.7
  aR     zdf_ladder aR, kOpen * 1.1, 0.7
  Out aL * a(kEnv) * iAmp * 0.085, 0.1, 0.65
  Out aR * a(kEnv) * iAmp * 0.085, 0.9, 0.65
endin

instr Grain                                       ; time, very short
  iVel, iRatio, iN passign 4
  aSig   phasor 1700 * iRatio
  aSig   butterhp 0.5 - aSig, 3200
  Out aSig * expon:a(1, 0.03 + 0.05 * (iN % 4 == 3 ? 1 : 0), 0.001) * linseg:a(0, 0.001, 1, 0.1, 1, 0.01, 0) * iVel * 1.15, \
      0.25 + 0.5 * (iN % 2), 0.2
endin

; ---- how far may it grow? This is the only thing I decide. -----------------

instr Growth
  ;         root level who grain air
  iPlan[][] init 19, 6
  iPlan   fillarray 0, -1, 0, 0.0, 0, 1, \
                    0, 0, 0, 0.0, 0, 1, \
                    1, 0, 0, 0.0, 0, 1, \
                    2, 1, 0, 0.3, 1, 1, \
                    0, 1, 1, 0.5, 2, 1, \
                    3, 1, 2, 0.6, 3, 1, \
                    1, 2, 3, 0.7, 3, 1, \
                    2, 2, 4, 0.7, 4, 1, \
                    0, 2, 5, 0.8, 5, 1, \
                    3, 3, 5, 0.9, 5, 1, \
                    1, 3, 6, 1.0, 6, 1, \
                    2, 4, 6, 1.0, 6, 0, \
                    0, 0, 10, 0.0, 10, 2, \
                    1, 1, 10, 0.0, 10, 2, \
                    2, 2, 10, 0.2, 10, 1, \
                    0, 3, 0, 0.8, 10, 1, \
                    3, 2, 0, 0.8, 0, 1, \
                    1, 1, 10, 0.5, 0, 1, \
                    0, 0, 0, 0.0, 10, 1
  iBeats  = 16
  iTurn, iN = 0, 0                                ; how long is one walk?
  while iN < iBeats do
    iTurn += giPath[iN] * 2 * giStep
    iN += 1
  od
  iAt, iN = 22, 0
  while iN < 19 do
    if iPlan[iN][5] == 0 then
      schedule "Gone", iAt + iTurn * 0.995, 1.9
    endif
    schedule "Trunk", iAt, 1, iPlan[iN][0], iPlan[iN][1], iPlan[iN][2], iPlan[iN][3], iBeats
    iWas = iN > 0 ? iPlan[iN - 1][4] : 0
    iWas = iPlan[iN][4] == 10 && iWas < 7 ? 9 : iWas
    iWas = iPlan[iN][4] < 7 && iWas > 6 ? 0 : iWas
    schedule "Air", iAt, iTurn * 1.25, iPlan[iN][0], iWas, iPlan[iN][4], iN == 0 ? 0.5 : 0.9
    iAt += iTurn + (iPlan[iN][5] == 0 ? 1.6 : 0)
    iN += 1
  od
  schedule "Time", 0, 26, 0.6, giHome, 0.36       ; it begins as separate moments
  schedule "Time", iAt - 1, 24, giHome, 0.5, 0.36 ; and becomes them again
  schedule "Field", 0, iAt + 26
  schedule "Master", 0, iAt + 26
  prints "one walk %.2f s, the end at %.1f s, rest %.4f\n", iTurn, iAt + 26, giRest
endin

instr Gone                                        ; exp is faster than anyone
  gkGate linseg 1, 0.01, 0, p3 - 0.02, 0, 0.01, 1
endin

; ---- the air ---------------------------------------------------------------

instr Field
  aEchoL, aEchoR init 0
  aEchoL delay gaWetL * 0.5 + aEchoR * 0.4, giStep * giRest * 1.5
  aEchoR delay gaWetR * 0.5 + aEchoL * 0.4, giStep * giRest * 2
  aInL   butterhp gaWetL + aEchoL * 0.6, 200
  aInR   butterhp gaWetR + aEchoR * 0.6, 200
  aRevL, aRevR reverbsc aInL, aInR, 0.9, 7000, sr, 0.6
  gaMixL = gaL + (aEchoL * 0.35 + aRevL * 0.45)
  gaMixR = gaR + (aEchoR * 0.35 + aRevR * 0.45)
  clear  gaL, gaR, gaWetL, gaWetR
endin

instr Master
  aMid   = (gaMixL + gaMixR) * 0.5
  aSide  = (gaMixL - gaMixR) * 0.5
  aSide  butterhp aSide, 140
  aMid   butterhp aMid, 26
  aMid   pareq aMid, 130, 1.35, 0.707, 1           ; the chords carry the ground now
  aMid   pareq aMid, 240, 0.8, 0.7, 0             ; less fog
  aMid   pareq aMid, 4500, 1.3, 0.707, 2          ; more light
  aSide  pareq aSide, 4500, 1.4, 0.707, 2
  aL     = tanh((aMid + aSide * 1.15) * 1.1)
  aR     = tanh((aMid - aSide * 1.15) * 1.1)
  kEnd   linseg 1, p3 - 4, 1, 4, 0
  outs   aL * kEnd, aR * kEnd
endin

</CsInstruments>
<CsScore>
i "Growth" 0 1
e 264
</CsScore>
</CsoundSynthesizer>
