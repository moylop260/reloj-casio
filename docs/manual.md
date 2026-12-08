---
title: Reloj Casio
subtitle: User manual · Android · version 1.0.1
lang: en
---

## What it is

An app that looks like the home screen of the phone but is really a
**counter**. You swipe to add or subtract, and the icons at the bottom show
the result discreetly.

<p align="center"><img src="img/home-numbered.jpg" width="32%" alt="The home screen with its five buttons numbered"></p>

### Gestures

| Gesture             | What it does                                     |
|---------------------|--------------------------------------------------|
| **Swipe down**      | Adds 1 to the counter                            |
| **Swipe up**        | Subtracts 1 from the counter                     |
| **Swipe sideways**  | Leaves the counter alone, but spends one swipe of the hidden budget |

You can swipe anywhere on the screen. Every swipe gives a short buzz.

### Buttons

| #  | Button       | What it does                                                        |
|----|--------------|---------------------------------------------------------------------|
| 1  | **Alarm**    | Real time; its thin hand shows the counter; opens the list of alarms |
| 2  | **Emojis**   | A face that sums up how the counter is doing; tapping it resets everything (red badge: always 0) |
| 3  | **Phone**    | Opens the real dialer of the phone                                  |
| 4  | **Messages** | Red badge: the divisor; tapping it opens a chat to change it        |
| 5  | **Photos**   | Changes the background picture                                      |

The other icons of the picture, Gmail among them, do nothing.

## The counter: Alarm and Emojis

<p align="center">
<img src="img/home.jpg" width="22%" alt="Just reset">
<img src="img/up.jpg" width="22%" alt="After 5 swipes down">
<img src="img/down.jpg" width="22%" alt="After 5 swipes up">
</p>

*Left: just reset, hand on the 12 and a plain face. Middle: after 5
swipes down, green hand on the 2. Right: after 5 swipes up, red hand on the
10 and a masked face on red.*

### 1 · Alarm: the counter on the thin hand

The clock shows the real time with its two black hands. The thin coloured
hand does not run: it shows the counter. It rests on the **12** at zero and
moves **two seconds for each count**: +5 is on the 2 (10 seconds), +15 on
the 6 (30 seconds), and −5 is on the 10 (50 seconds). Read it as seconds and
halve it to get the counter.

The hand is **green** when the counter is above zero, **red** when it is
below and **orange** at zero. After 30 counts it is back on the 12, so +35
looks like +5: only the face of Emojis tells them apart. With the divisor at
6, the 🤬 face first shows at +28, with the hand on 56 seconds.

### 2 · Emojis: the summary, and starting over

> **Tapping Emojis resets everything:** the counter goes back to zero and
> the divisor to 6. It buzzes to confirm. The red badge with a **0** on its
> corner never changes: it is there to tell you this is the icon that resets.

The face does not follow the counter itself but the **score**: the counter
divided by the divisor (button 4), rounded to the nearest whole number. With
a divisor of 6, a counter of +14 is a score of +2.

| Score | −4 or less | −3 | −2 | −1 | 0 and +1 | +2 | +3 and +4 | +5 or more |
|-------|:----------:|:--:|:--:|:--:|:--------:|:--:|:---------:|:----------:|
| Face  | 🥶         | 😨 | 🤧 | 😷 | 🙂       | ☺️ | 🥵        | 🤬         |

The icon is **green** when the score is positive, **red** when it is negative
and **white** at zero. The gold stars under the face show how far the score
has moved within that same face.

## The red badge and the other buttons

### 4 · Messages: the divisor

The number the counter is divided by to get the score of Emojis. It starts at
**6** and goes down by itself as you swipe, down to 1. Behind it there is a
hidden budget of 312 swipes: every swipe, in any direction, spends 1, every
five swipes spend 1 more, and the divisor loses one for every 52 spent.

Tapping the icon opens a conversation that looks like a survey by text
message, asking for a level of satisfaction from 1 to 12: send a number and
it answers "Recibido, gracias". That number is the new divisor. The range in
the question is only wording: any number is taken. Go back with the arrow at
the top.

Changing the divisor does not move the counter; the hidden budget becomes 52
times the number you sent.

<p align="center">
<img src="img/chat.jpg" width="22%" alt="The chat that changes the divisor">
<img src="img/alarms.jpg" width="22%" alt="The list of alarms">
</p>

*Left: the chat that changes the divisor. Right: the list of alarms.*

### 1 · Alarm: the list of alarms

Tapping it opens a list of alarms that looks like the one of the Clock app
of the phone, with two alarms: **10:01 a.m.**, turned on, and **2:06 p.m.**,
turned off. The switches can be flipped, but nothing is saved: the list
opens the same way every time. **Tap anywhere else** to close it. Swipes do
not count while it is open.

### 3 · Phone

Opens the real dialer of the phone.

### 5 · Photos: change the background

Tap it to pick another background picture, for instance a screenshot of your
own home screen. Hold it for one second to go back to the original one.

## Installing

**Requires** a phone with Android 10 or later.

1. Download the `.apk` file to the phone.
2. Open it from the download notification or from **Files → Downloads**.
3. If Android says apps from that source cannot be installed, tap
   **Settings**, turn on **Allow from this source** and go back.
4. Tap **Install**.
5. If Play Protect warns about an unrecognised app, tap **More details →
   Install anyway**. It shows up because the app does not come from the
   store.
6. Open **Reloj Casio**.

## Quick reference

| I want to…                      | I…                                         |
|---------------------------------|--------------------------------------------|
| Add or subtract                 | Swipe down to add, up to subtract          |
| See how much I have             | Read the thin hand of **Alarm**            |
| See how I am doing overall      | Look at the face on **Emojis**             |
| Change the divisor              | Tap **Messages** and send a number         |
| Start over                      | Tap **Emojis**                             |
| See the alarms                  | Tap **Alarm**; tap outside the switches to close |
| Change the background           | Tap **Photos**; hold it to restore         |

> **About the background:** the bundled picture is a generic Android home
> screen. If you use a screenshot of your own phone, the icons of the app
> stay where they are and may not line up with the ones in your screenshot.
