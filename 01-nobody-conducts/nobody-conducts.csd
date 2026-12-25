<CsoundSynthesizer>
; ============================================================================
;
;   N O B O D Y   C O N D U C T S
;   a piece for 32 fireflies and one who will not join
;
;   In 1975 Yoshiki Kuramoto asked: if many clocks each run at their own
;   speed, and each one only leans a little toward the others, what happens?
;
;       d(theta_i)/dt  =  omega_i  +  K * R * sin(PSI - theta_i)
;
;       omega_i   the speed firefly i was born with
;       R, PSI    how united the swarm is, and where it is in its cycle
;       K         how much they listen to each other
;
;   While K is small, nothing happens. Past a critical K, order appears by
;   itself, as water becomes ice. Fireflies do this. So do heart cells.
;
;   There is no sequencer in this file. No rhythm is written down and no
;   choice is random; the only noise is the sound of wings and breath.
;   A firefly plays when its phase passes zero. That is all it knows.
;   The only thing I perform is K, the listening. See "instr Listening".
;
; ============================================================================
<CsOptions>
-d -m0 -W -3 -o nobody-conducts.wav
</CsOptions>
<CsInstruments>
sr = 48000
ksmps = 32
nchnls = 2
0dbfs = 1

; ---- constants of this small universe --------------------------------------

giTau     = 2 * $M_PI
giPhi     = (1 + sqrt(5)) / 2     ; the number hardest to approach by fractions
giBar     = 2.4                   ; seconds for one cycle of an average firefly
giGamma   = 0.03                  ; how different the fireflies are
giDawn    = 236                   ; the fireflies are asleep by now

gkK       init 0                  ; the listening
gkR       init 0                  ; unity of the low swarm
gkPsi     init 0                  ; its phase
gkGroove  init 0                  ; unity of the smallest, last to agree
gkChord   init 0
gkDuck    init 1
gaL, gaR, gaWetL, gaWetR, gaMixL, gaMixR init 0

; ---- harmony: a root, and five tones that hang above it --------------------

giRoot[]  fillarray 36, 35, 33, 40,  36, 38, 35, 40
giTone[][] init 8, 5
giTone    fillarray 59,62,64,66,67,   59,62,66,67,69, \
                    60,62,64,67,69,   59,62,64,66,67, \
                    59,62,64,67,69,   59,62,64,66,69, \
                    59,61,62,66,69,   59,61,64,66,68

opcode Tone, i, ii                ; the n-th tone of a chord, climbing forever
  iChord, iN xin
  xout giTone[iChord][iN % 5] + 12 * int(iN / 5)
endop

opcode Out, 0, akk                ; a place in the field, and a distance
  aSig, kPan, kFar xin
  aL, aR pan2 aSig, kPan
  gaL    += aL
  gaR    += aR
  gaWetL += aL * kFar
  gaWetR += aR * kFar
endop

; ---- K(t): the only gesture ------------------------------------------------
;      dusk      they find each other      doubt      again      dawn

instr Listening
  gkK expseg 0.02,  8, 0.02,  80, 9,  36, 9,  3, 0.02,  15, 0.02,  \
             14, 9,  38, 9,  8, 0.02,  40, 0.02
endin

; ---- the swarm -------------------------------------------------------------
;  Daido's extension: if fireflies listen to the m-th harmonic of the field,
;  they do not gather at one moment but at m evenly spaced moments. That is
;  a meter. WHICH moment each one falls into depends only on where it
;  happened to be. So the riff is discovered, and after the doubt in the
;  middle it is a different riff.
;  The critical K grows with m: large gestures agree first, small ones last.

instr Swarm
  iN, iM = p4, p5
  iVoice = nstrnum(strget(p6))
  iWake  = p7
  kPhase[] init iN
  kBorn[]  init iN

  if timeinstk() == 1 then
    kI = 0
    while kI < iN do
      kPhase[kI] = frac((kI + 1) * giPhi + iM / 7)          ; spread by phi
      kQ         = 0.08 + 0.84 * frac((kI + 1) * giPhi * giPhi + 0.5)
      kBorn[kI]  = (1 + giGamma * tan($M_PI * (kQ - 0.5))) / giBar  ; Lorentz
      kI += 1
    od
  endif

  kX, kY, kI = 0, 0, 0                                      ; look around
  while kI < iN do
    kX += cos(giTau * iM * kPhase[kI]) / iN
    kY += sin(giTau * iM * kPhase[kI]) / iN
    kI += 1
  od
  kR   = sqrt(kX * kX + kY * kY)
  kPsi = taninv2(kY, kX)

  if iM == 1 then
    gkR, gkPsi = kR, kPsi
  elseif iM == 16 then
    gkGroove = kR
  endif

  kNow times
  kI = 0
  while kI < iN do                                          ; lean, and glow
    kLean = kR  * sin(kPsi - giTau * iM * kPhase[kI]) + \
            gkR * sin(iM * (gkPsi - giTau * kPhase[kI]))
    kPhase[kI] = kPhase[kI] + (kBorn[kI] + gkK * kLean / (giTau * iM)) / kr
    if kPhase[kI] >= 1 then
      kPhase[kI] = kPhase[kI] - 1
      kSeat = frac((kI + 1) * giPhi)                        ; who wakes when
      if kNow > iWake + 24 * kSeat && kNow < giDawn - 34 + 22 * kSeat then
        schedulek iVoice, 0, 4, kI, gkChord, 0.55 + 0.45 * kR, kSeat
      endif
    endif
    kI += 1
  od
endin

; ---- what the swarm knows only together ------------------------------------
;  Nobody plays the drum. It is the phase of the mean field, and it is as loud
;  as they are united. Harmony moves only while there is a "we" to move it.

instr Together
  kCycle = frac(gkPsi / giTau + 1)
  kEarly = frac(kCycle + 0.04)                  ; breathe in before the bar
  kSince  init 0
  kRest   init 0
  kSince += 1 / kr
  kBars   init 0
  if kEarly < 0.2 && kSince > giBar / 2 then
    kSince = 0
    if gkR > 0.6 then
      kBars  += 1
      gkChord = int(kBars / 2) % 8
    endif
  endif

  kBeat = int(kCycle * 4)
  kRest += 1 / kr
  if changed(kBeat) == 1 && kRest > giBar / 8 && gkGroove > 0.6 then
    kRest = 0
    schedulek "Heart", 0, 0.5, (gkGroove - 0.6) / 0.4 * (kBeat % 2 == 0 ? 1 : 0.72)
  endif
endin

; ---- four voices, one per swarm --------------------------------------------

instr Ground                                    ; m = 1   the bar itself
  iWho, iChord, iVel, iPan passign 4
  iRoot  = giRoot[iChord]
  iUpper = Tone(iChord, iWho % 2)                ; two hold the ground, two the sky
  iNote  = iWho == 0 ? iRoot : (iWho == 1 ? iRoot + 12 : (iWho == 2 ? iUpper - 12 : iUpper))
  iHz    = cpsmidinn(iNote)
  aEnv   linsegr 0, 0.05 + 0.12 * iWho, 1, 1.9, 0.5, 1.6, 0, 0.3, 0
  iWide  = iWho < 2 ? 0 : 0.42                    ; the ground is one, the sky is wide
  aOne   vco2 0.5, iHz * 1.0025
  aTwo   vco2 0.5, iHz * 0.9975
  kOpen  expseg 260 + iHz, 0.5, 520 + iHz * 3, 3.5, 200 + iHz
  aOne   zdf_ladder aOne, kOpen, 0.8
  aTwo   zdf_ladder aTwo, kOpen, 0.8
  aSub   oscili iWho == 0 ? 0.55 : 0, iHz
  aAmp   = aEnv * iVel * a(gkDuck)
  iFar   = iWho == 0 ? 0 : (iWho == 1 ? 0.12 : 0.5)
  Out (aOne * 0.17 + aSub * 0.035) * aAmp, 0.5 - iWide, iFar
  Out (aTwo * 0.17 + aSub * 0.035) * aAmp, 0.5 + iWide, iFar
endin

instr Glass                                     ; m = 6   three against two
  iWho, iChord, iVel, iPan passign 4
  iHz    = cpsmidinn(Tone(iChord, iWho + 5) + 12)
  a1     oscili expon:a(1, 1.6, 0.001), iHz
  a2     oscili expon:a(0.35, 0.7, 0.001), iHz * 2.756  ; modes of a free bar
  a3     oscili expon:a(0.12, 0.2, 0.001), iHz * 5.404
  Out (a1 + a2 + a3) * linseg:a(0, 0.004, 1, 3, 1, 0.9, 0) * 0.055 * iVel, iPan, 0.8
endin

instr Wood                                      ; m = 8   the riff they find
  iWho, iChord, iVel, iPan passign 4
  iHz    = cpsmidinn(Tone(iChord, iWho))
  iBright = 0.6 + 2.2 * i(gkK) / 9               ; listening opens the tone
  kIndex expon iBright, 0.35, 0.05
  aSig   foscili expon:a(1, 1.5, 0.001), iHz, 1, 3, kIndex
  aBody  oscili expon:a(0.5, 0.5, 0.001), iHz / 2
  Out (aSig + aBody) * linseg:a(0, 0.003, 1, 3, 1, 0.9, 0) * 0.095 * iVel * a(gkDuck), \
      0.06 + 0.88 * iPan, 0.42
endin

instr Wings                                     ; m = 16  the last to agree
  iWho, iChord, iVel, iPan passign 4
  aAir   = pinker() * expon:a(1, 0.035 + 0.09 * iPan, 0.001)
  aSig   butterbp aAir, 3500 + 6500 * iPan, 2200
  Out aSig * 1.9 * iVel * (0.35 + 0.65 * i(gkGroove)), 0.03 + 0.94 * iPan, 0.15
endin

instr Heart                                     ; the mean field, audible
  aSig   oscili expseg:a(1, 0.45, 0.001, 1, 0.001), expseg:k(150, 0.045, 56, 1, 47)
  gkDuck = 1 - 0.38 * p4 * expseg:k(1, 0.28, 0.01, 1, 0.01)
  Out aSig * linseg:a(0, 0.002, 1, 1, 1) * 0.26 * p4, 0.5, 0.02
endin

; ---- the one who will not join ---------------------------------------------
;  Its cycle is phi bars long. Phi is the worst number for keeping time with
;  anyone, so it never lands twice in the same place. It hears their harmony,
;  not their beat. When everyone has gone, it is still there.

instr Stranger
  kPhase phasor 1 / (giBar * giPhi)
  kStep  init 0
  if trigger(kPhase, 0.5, 1) == 1 then
    kStep += 1
  endif
  kDeg   = 1 + int(8 * frac(kStep * giPhi))     ; a melody that never repeats
  kNote  = giTone[gkChord][kDeg % 5] + 12 * int(kDeg / 5)
  kNote  portk kNote, 0.07, 66
  kBreath = sin($M_PI * frac(kPhase + 0.5)) ^ 0.8
  kVib   = 0.18 * kBreath * oscili:k(1, 5.1)
  kHz    = cpsmidinn(kNote + kVib)
  aTone  = oscili(1, kHz) + oscili(0.28 * kBreath, kHz * 2) + oscili(0.1 * kBreath, kHz * 3)
  aAir   butterbp pinker(), kHz * 2, kHz * 0.4
  kWalk  = 0.5 + 0.3 * sin(giTau * times:k() / (giBar * giPhi ^ 5))   ; it wanders
  kLife  linseg 0, 12, 1, p3 - 20, 1, 8, 0
  Out (aTone + aAir * 0.5) * a(kBreath * kLife) * 0.056, kWalk, 0.9
endin

; ---- the night air ---------------------------------------------------------
;  The space breathes with them. United, it inhales once per bar and steps
;  back when the heart beats. Divided, it stops breathing and grows vast.

instr Field
  kUs     portk gkR * gkR, 0.8
  kLung   = 0.55 + 0.95 * sin($M_PI * frac(gkPsi / giTau + 1)) ^ 2
  kBreath portk (kUs * kLung + (1 - kUs) * 1.25) * gkDuck, 0.06
  kVast   = 0.93 - 0.06 * kUs

  aEchoL, aEchoR init 0
  aEchoL delay gaWetL * 0.5 + aEchoR * 0.42, giBar * 3 / 16
  aEchoR delay gaWetR * 0.5 + aEchoL * 0.42, giBar * 4 / 16
  aInL   butterhp gaWetL + aEchoL * 0.6, 220
  aInR   butterhp gaWetR + aEchoR * 0.6, 220
  aRevL, aRevR reverbsc aInL, aInR, kVast, 8500, sr, 0.7
  gaMixL = gaL + aEchoL * 0.35 + aRevL * 0.42 * a(kBreath)
  gaMixR = gaR + aEchoR * 0.35 + aRevR * 0.42 * a(kBreath)
  clear  gaL, gaR, gaWetL, gaWetR
endin

; ---- mastering: what is shared, and what is different ----------------------

instr Master
  aMid   = (gaMixL + gaMixR) * 0.5
  aSide  = (gaMixL - gaMixR) * 0.5
  aSide  butterhp aSide, 140                      ; below this, all are one
  aSide  pareq aSide, 2500, 1.35, 0.707, 2        ; above, a little more sky
  aMid   butterhp aMid, 26
  aMid   pareq aMid, 95, 1.4, 0.707, 1            ; +3 dB of earth
  aMid   pareq aMid, 290, 0.84, 0.8, 0            ; less fog
  aLow   butterlp aMid, 120
  aMid   += (tanh(aLow * 3) / 3 - aLow) * 0.5     ; warmth small speakers can hear
  aL     = aMid + aSide * 1.2
  aR     = aMid - aSide * 1.2
  kEnd   linseg 1, p3 - 5, 1, 5, 0
  outs   tanh(aL) * kEnd, tanh(aR) * kEnd
endin

</CsInstruments>
; ---- the score: it says who is here. It does not say when to play. ---------
<CsScore>
;                 start  length  how many   m   voice      first wakes
i "Listening"     0      242
i "Swarm"         0      242     4          1   "Ground"   6
i "Swarm"         0      242     6          6   "Glass"    0
i "Swarm"         0      242     12         8   "Wood"     2
i "Swarm"         0      242     10         16  "Wings"    26
i "Together"      0      242
i "Stranger"      52     188
i "Field"         0      242
i "Master"        0      242
e
</CsScore>
</CsoundSynthesizer>
