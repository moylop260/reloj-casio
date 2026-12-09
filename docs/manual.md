---
title: Reloj Casio
subtitle: User manual · Android · version 1.0.2
lang: en
---

## What it is

An app that looks like the home screen of the phone but is really a
**counter**. You swipe to add or subtract, and the icons at the bottom show
the result discreetly.

<p align="center"><img src="img/home-numbered.jpg" width="32%" alt="The home screen with its six buttons numbered"></p>

### Gestures

| Gesture             | What it does                                     |
|---------------------|--------------------------------------------------|
| **Swipe down**      | Adds 1 to the counter                            |
| **Swipe up**        | Subtracts 1 from the counter                     |
| **Swipe sideways**  | Leaves the counter alone, but spends one swipe of the hidden budget |

You can swipe anywhere on the screen. A swipe up or down gives **one**
short buzz; a swipe sideways gives **three** quick ones, so you can tell by
touch that it did not move the counter.

> **If the phone does not buzz:** the app is counting anyway, but the buzz
> depends on a setting of the phone that has to be turned on.
>
> - **iPhone:** Settings → Sounds & Haptics → **System Haptics**, and
>   Settings → Accessibility → Touch → **Vibration**.
> - **Android:** Settings → Sound & vibration → Vibration & haptics →
>   **Touch feedback**. The name changes with the brand of the phone; on a
>   Huawei it is Settings → Sounds & vibration → More settings → **System
>   haptics**.

### Buttons

| #  | Button       | What it does                                                        |
|----|--------------|---------------------------------------------------------------------|
| 1  | **Alarm**    | Real time; its thin hand shows the counter; opens the list of alarms |
| 2  | **Clima**    | A sun or a moon that sums up how the counter is doing; opens the weather, where the counter is the temperature |
| 3  | **Phone**    | Opens the real dialer of the phone                                  |
| 4  | **Gmail**    | Resets everything (red badge: always 0)                             |
| 5  | **Messages** | Red badge: the divisor; tapping it opens a chat to change it        |
| 6  | **Photos**   | Changes the background picture                                      |

The other icons of the picture do nothing.

## The counter: Alarm and Clima

<p align="center">
<img src="img/home.jpg" width="22%" alt="Just reset">
<img src="img/up.jpg" width="22%" alt="Counter at +14">
<img src="img/down.jpg" width="22%" alt="Counter at -7">
</p>

*Left: just reset, hand on the 12 and a plain yellow sun. Middle: counter at
+14, green hand on 28 seconds and a sun with ten rays. Right: counter at −7,
red hand on 46 seconds and a moon with one crater.*

### 1 · Alarm: the counter on the thin hand

The clock shows the real time with its two black hands. The thin coloured
hand does not run: it shows the counter. It rests on the **12** at zero and
moves **two seconds for each count**: +5 is on the 2 (10 seconds), +15 on
the 6 (30 seconds), and −5 is on the 10 (50 seconds). Read it as seconds and
halve it to get the counter.

The hand is **green** when the counter is above zero, **red** when it is
below and **orange** at zero. After 30 counts it is back on the 12, so +35
looks like +5: only Clima tells them apart.

### 2 · Clima: the summary

The icon does not follow the counter itself but the **score**: the counter
divided by the divisor (button 5), rounded to the nearest whole number. With
a divisor of 6, a counter of +14 is a score of +2.

| Score       | What the icon shows                                              |
|-------------|------------------------------------------------------------------|
| 0           | A plain yellow sun, without rays                                 |
| Above zero  | The sun grows **five rays for each point** and turns from yellow to orange to red; it is fully red from +5 on |
| Below zero  | A moon at night with **one large crater for each point**, up to seven |

The score is also written small in the corner of the icon, as a
temperature: **2°** is a score of +2 and **-1°** a score of −1.

Tapping the icon opens a screen that looks like a weather app, and there the
numbers are exact: the **temperature in degrees Celsius is the counter**
(warm above zero, cold below), **"Sensación térmica"** (feels like) is the
score and **"Índice UV"** (UV index) is the divisor. Tap anywhere to close
it. Swipes keep counting while it is open, so you can watch the numbers
change.

<p align="center">
<img src="img/weather.jpg" width="22%" alt="The weather with the counter at +14">
<img src="img/weather-cold.jpg" width="22%" alt="The weather with the counter at -7">
</p>

*The weather with the counter at +14 and at −7.*

### 4 · Gmail: starting over

> **Tapping Gmail resets everything:** the counter goes back to zero and
> the divisor to 6. It buzzes to confirm. The red badge with a **0** on its
> corner never changes: it is there to tell you this is the icon that resets.

## The red badge and the other buttons

### 5 · Messages: the divisor

The number the counter is divided by to get the score of Clima. It starts at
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
of the phone, with two alarms: **10:01 a.m.**, named Wake-UP and turned off, and
**2:06 p.m.**, named Lie-DN and turned on. The switches can be flipped, but nothing is saved: the list
opens the same way every time. **Tap anywhere else** to close it. Swipes do
not count while it is open.

### 3 · Phone

Opens the real dialer of the phone.

### 6 · Photos: change the background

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
| See how I am doing overall      | Look at the sun or moon of **Clima**       |
| See the exact numbers           | Tap **Clima**; tap anywhere to close       |
| Change the divisor              | Tap **Messages** and send a number         |
| Start over                      | Tap **Gmail**                              |
| See the alarms                  | Tap **Alarm**; tap outside the switches to close |
| Change the background           | Tap **Photos**; hold it to restore         |

> **About the background:** the bundled picture is a generic Android home
> screen. If you use a screenshot of your own phone, the icons of the app
> stay where they are and may not line up with the ones in your screenshot.
