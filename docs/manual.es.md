---
title: Reloj Casio
subtitle: Manual de usuario · Android · versión 1.0.2
lang: es
---

## Qué es

Una app que parece la pantalla de inicio del teléfono, pero en realidad es un
**contador**. Deslizas el dedo para sumar o restar, y los iconos de abajo te
muestran el resultado de forma discreta.

<p align="center"><img src="img/home-numbered.jpg" width="32%" alt="La pantalla de inicio con sus seis botones numerados"></p>

### Gestos

| Gesto                      | Qué hace                                          |
|----------------------------|---------------------------------------------------|
| **Deslizar hacia abajo**   | Suma 1 al contador                                |
| **Deslizar hacia arriba**  | Resta 1 al contador                               |
| **Deslizar a los lados**   | No mueve el contador, pero gasta un deslizamiento del presupuesto oculto |

Puedes deslizar en cualquier parte de la pantalla. Deslizar hacia arriba o
hacia abajo da **una** pequeña vibración; deslizar a los lados da **tres**
seguidas, para que sepas al tacto que no movió el contador.

> **Si el teléfono no vibra:** la app sí está contando, pero la vibración
> depende de un ajuste del teléfono que debe estar activado.
>
> - **iPhone:** Configuración → Sonidos y vibración → **Vibración del
>   sistema**, y Configuración → Accesibilidad → Tocar → **Vibración**.
> - **Android:** Ajustes → Sonido y vibración → Vibración y respuesta
>   táctil → **Respuesta táctil**. El nombre cambia según la marca; en un
>   Huawei es Ajustes → Sonidos y vibración → Más ajustes → **Respuesta
>   táctil del sistema**.

### Botones

| #  | Botón        | Qué hace                                                              |
|----|--------------|-----------------------------------------------------------------------|
| 1  | **Alarm**    | Hora real; su aguja delgada marca el contador; abre la lista de alarmas |
| 2  | **Clima**    | Un sol o una luna que resume cómo va el contador; abre el clima, donde el contador es la temperatura |
| 3  | **Teléfono** | Abre el marcador real del teléfono                                    |
| 4  | **Gmail**    | Reinicia todo (globo rojo: siempre 0)                                 |
| 5  | **Mensajes** | Globo rojo: el divisor; al tocarlo, abre un chat para cambiarlo       |
| 6  | **Fotos**    | Cambia la imagen de fondo                                             |

Los demás iconos de la imagen no hacen nada.

## El contador: Alarm y Clima

<p align="center">
<img src="img/home.jpg" width="22%" alt="Recién reiniciado">
<img src="img/up.jpg" width="22%" alt="Contador en +14">
<img src="img/down.jpg" width="22%" alt="Contador en -7">
</p>

*Izquierda: recién reiniciado, aguja en el 12 y sol amarillo liso. Centro:
contador en +14, aguja verde en el segundo 28 y sol con diez rayos. Derecha:
contador en −7, aguja roja en el segundo 46 y luna con un cráter.*

### 1 · Alarm: el contador en la aguja delgada

El reloj marca la hora real con sus dos agujas negras. La aguja delgada de
color no avanza sola: marca el contador. Descansa en el **12** cuando está en
cero y se mueve **2 segundos por cada cuenta**: +5 queda en el 2 (10
segundos), +15 en el 6 (30 segundos), y −5 queda en el 10 (50 segundos).
Léela como segundos y divide entre dos para saber el contador.

La aguja es **verde** cuando el contador es positivo, **roja** cuando es
negativo y **naranja** en cero. Después de 30 cuentas vuelve al 12, así que
+35 se ve igual que +5: solo Clima los distingue.

### 2 · Clima: el resumen

El icono no sigue al contador directamente, sino al **puntaje**: el contador
dividido entre el divisor (botón 5), redondeado al entero más cercano. Con
divisor 6, un contador de +14 da un puntaje de +2.

| Puntaje     | Qué muestra el icono                                             |
|-------------|------------------------------------------------------------------|
| 0           | Un sol amarillo liso, sin rayos                                  |
| Positivo    | Al sol le salen **cinco rayos por cada punto** y pasa de amarillo a naranja y a rojo; es rojo pleno desde +5 |
| Negativo    | Una luna de noche con **un cráter grande por cada punto**, hasta siete |

El puntaje también va escrito en chiquito en la esquina del icono, como
temperatura: **2°** es un puntaje de +2 y **-1°** un puntaje de −1.

Al tocar el icono se abre una pantalla que parece una app del clima, y ahí
los números son exactos: la **temperatura en grados centígrados es el
contador** (calor si es positivo, frío si es negativo), la **"Sensación
térmica"** es el puntaje y el **"Índice UV"** es el divisor. Toca cualquier
parte para cerrarla. Mientras está abierta, los deslizamientos siguen
contando, así puedes ver cómo cambian los números.

<p align="center">
<img src="img/weather.jpg" width="22%" alt="El clima con el contador en +14">
<img src="img/weather-cold.jpg" width="22%" alt="El clima con el contador en -7">
</p>

*El clima con el contador en +14 y en −7.*

### 4 · Gmail: empezar de nuevo

> **Tocar Gmail reinicia todo:** el contador vuelve a cero y el divisor a
> 6. Vibra para confirmar. El globo rojo con un **0** en su esquina nunca
> cambia: está ahí para recordarte que este es el icono que reinicia.

## El globo rojo y los demás botones

### 5 · Mensajes: el divisor

Es el número entre el que se divide el contador para obtener el puntaje de
Clima. Empieza en **6** y baja solo conforme deslizas, hasta llegar a 1.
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
con dos alarmas: **10:01 a.m.**, llamada Wake-UP y desactivada, y
**2:06 p.m.**, llamada Lie-DN y activada. Los
interruptores se pueden mover, pero no se guarda nada: la lista abre igual
cada vez. **Toca cualquier otra parte** para cerrarla. Mientras está abierta,
los deslizamientos no cuentan.

### 3 · Teléfono

Abre el marcador de llamadas real del teléfono.

### 6 · Fotos: cambiar el fondo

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
| Ver cómo voy en general                | Mirar el sol o la luna de **Clima**                 |
| Ver los números exactos                | Tocar **Clima**; tocar cualquier parte para cerrar  |
| Cambiar el divisor                     | Tocar **Mensajes** y enviar un número               |
| Empezar de nuevo                       | Tocar **Gmail**                                     |
| Ver las alarmas                        | Tocar **Alarm**; tocar fuera de los interruptores para cerrar |
| Cambiar el fondo                       | Tocar **Fotos**; mantener presionado para restaurar |

> **Nota sobre el fondo:** la imagen incluida es una pantalla de inicio
> genérica de Android. Si pones una captura de tu propio teléfono, los iconos
> de la app se quedan en su lugar y pueden no coincidir con los de tu
> captura.
