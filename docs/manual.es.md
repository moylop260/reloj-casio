---
title: Reloj Casio
subtitle: Manual de usuario · Android · versión 1.0.1
lang: es
---

## Qué es

Una app que parece la pantalla de inicio del teléfono, pero en realidad es un
**contador**. Deslizas el dedo para sumar o restar, y los iconos de abajo te
muestran el resultado de forma discreta.

<p align="center"><img src="img/home-numbered.jpg" width="32%" alt="La pantalla de inicio con sus cinco botones numerados"></p>

### Gestos

| Gesto                      | Qué hace                                          |
|----------------------------|---------------------------------------------------|
| **Deslizar hacia abajo**   | Suma 1 al contador                                |
| **Deslizar hacia arriba**  | Resta 1 al contador                               |
| **Deslizar a los lados**   | No mueve el contador, pero gasta un deslizamiento del presupuesto oculto |

Puedes deslizar en cualquier parte de la pantalla. Cada deslizamiento da una
pequeña vibración.

### Botones

| #  | Botón        | Qué hace                                                              |
|----|--------------|-----------------------------------------------------------------------|
| 1  | **Alarm**    | Hora real; su aguja delgada marca el contador; abre la lista de alarmas |
| 2  | **Emojis**   | Carita que resume cómo va el contador; al tocarla, reinicia todo (globo rojo: siempre 0) |
| 3  | **Teléfono** | Abre el marcador real del teléfono                                    |
| 4  | **Mensajes** | Globo rojo: el divisor; al tocarlo, abre un chat para cambiarlo       |
| 5  | **Fotos**    | Cambia la imagen de fondo                                             |

Los demás iconos de la imagen, Gmail entre ellos, no hacen nada.

## El contador: Alarm y Emojis

<p align="center">
<img src="img/home.jpg" width="22%" alt="Recién reiniciado">
<img src="img/up.jpg" width="22%" alt="Después de 5 hacia abajo">
<img src="img/down.jpg" width="22%" alt="Después de 5 hacia arriba">
</p>

*Izquierda: recién reiniciado, aguja en el 12 y carita neutra. Centro: después de 5 hacia abajo, aguja verde en el 2.
Derecha: después de 5 hacia arriba, aguja roja en el 10 y carita con
cubrebocas sobre rojo.*

### 1 · Alarm: el contador en la aguja delgada

El reloj marca la hora real con sus dos agujas negras. La aguja delgada de
color no avanza sola: marca el contador. Descansa en el **12** cuando está en
cero y se mueve **2 segundos por cada cuenta**: +5 queda en el 2 (10
segundos), +15 en el 6 (30 segundos), y −5 queda en el 10 (50 segundos).
Léela como segundos y divide entre dos para saber el contador.

La aguja es **verde** cuando el contador es positivo, **roja** cuando es
negativo y **naranja** en cero. Después de 30 cuentas vuelve al 12, así que
+35 se ve igual que +5: solo la carita de Emojis los distingue. Con el
divisor en 6, la carita 🤬 aparece por primera vez en +28, con la aguja en el
segundo 56.

### 2 · Emojis: el resumen, y empezar de nuevo

> **Tocar Emojis reinicia todo:** el contador vuelve a cero y el divisor a
> 6. Vibra para confirmar. El globo rojo con un **0** en su esquina nunca
> cambia: está ahí para recordarte que este es el icono que reinicia.

La carita no sigue al contador directamente, sino al **puntaje**: el contador
dividido entre el divisor (botón 4), redondeado al entero más cercano. Con
divisor 6, un contador de +14 da un puntaje de +2.

| Puntaje | −4 o menos | −3 | −2 | −1 | 0 y +1 | +2 | +3 y +4 | +5 o más |
|---------|:----------:|:--:|:--:|:--:|:------:|:--:|:-------:|:--------:|
| Carita  | 🥶         | 😨 | 🤧 | 😷 | 🙂     | ☺️ | 🥵      | 🤬       |

El fondo del icono es **verde** si el puntaje es positivo, **rojo** si es
negativo y **blanco** en cero. Las estrellitas doradas bajo la carita indican
cuánto ha avanzado el puntaje dentro de esa misma carita.

## El globo rojo y los demás botones

### 4 · Mensajes: el divisor

Es el número entre el que se divide el contador para obtener el puntaje de
Emojis. Empieza en **6** y baja solo conforme deslizas, hasta llegar a 1.
Detrás hay un presupuesto oculto de 312 deslizamientos: cada deslizamiento,
en cualquier dirección, gasta 1, cada cinco deslizamientos se gasta 1 extra,
y el divisor pierde un punto por cada 52 gastados.

Al tocar el icono se abre una conversación que parece una encuesta por
mensaje de texto, que pide un nivel de satisfacción del 1 al 12: envía un
número y te responde "Recibido, gracias". Ese número es el nuevo divisor. El
rango de la pregunta es solo texto: se acepta cualquier número. Regresa con
la flecha de arriba.

Cambiar el divisor no mueve el contador; el presupuesto oculto pasa a ser 52
por el número que enviaste.

<p align="center">
<img src="img/chat.jpg" width="22%" alt="El chat que cambia el divisor">
<img src="img/alarms.jpg" width="22%" alt="La lista de alarmas">
</p>

*Izquierda: el chat que cambia el divisor. Derecha: la lista de alarmas.*

### 1 · Alarm: la lista de alarmas

Al tocarlo abre una lista de alarmas igual a la de la app Reloj del teléfono,
con dos alarmas: **10:01 a.m.**, activada, y **2:06 p.m.**, desactivada. Los
interruptores se pueden mover, pero no se guarda nada: la lista abre igual
cada vez. **Toca cualquier otra parte** para cerrarla. Mientras está abierta,
los deslizamientos no cuentan.

### 3 · Teléfono

Abre el marcador de llamadas real del teléfono.

### 5 · Fotos: cambiar el fondo

Tócalo para elegir otra imagen de fondo, por ejemplo una captura de tu propia
pantalla de inicio. Mantenlo presionado un segundo para volver al fondo
original.

## Instalación

**Requisito:** un teléfono con Android 10 o más nuevo.

1. Descarga el archivo `.apk` en el teléfono.
2. Ábrelo desde la notificación de descarga o desde **Archivos → Descargas**.
3. Si Android avisa que no se pueden instalar apps de esa fuente, toca
   **Ajustes**, activa **Permitir desde esta fuente** y regresa.
4. Toca **Instalar**.
5. Si aparece un aviso de Play Protect sobre una app no reconocida, toca
   **Más detalles → Instalar de todas formas**. Sale porque la app no viene
   de la tienda.
6. Abre **Reloj Casio**.

## Resumen rápido

| Quiero…                                | Hago…                                               |
|----------------------------------------|-----------------------------------------------------|
| Sumar o restar                         | Deslizar hacia abajo suma; hacia arriba resta       |
| Ver cuánto llevo                       | Mirar la aguja delgada de **Alarm**                 |
| Ver cómo voy en general                | Mirar la carita de **Emojis**                       |
| Cambiar el divisor                     | Tocar **Mensajes** y enviar un número               |
| Empezar de nuevo                       | Tocar **Emojis**                                    |
| Ver las alarmas                        | Tocar **Alarm**; tocar fuera de los interruptores para cerrar |
| Cambiar el fondo                       | Tocar **Fotos**; mantener presionado para restaurar |

> **Nota sobre el fondo:** la imagen incluida es una pantalla de inicio
> genérica de Android. Si pones una captura de tu propio teléfono, los iconos
> de la app se quedan en su lugar y pueden no coincidir con los de tu
> captura.
