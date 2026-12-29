![Resident Evil 4 (2005) en un Celeron con Linux: de 17 a 30 fps](img/banner.png)

# Resident Evil 4 (2005) a 30 fps en un Celeron con Linux

Cómo pasé *Resident Evil 4 (2005)* de Steam de **17 a unos 30 fps** en una notebook con Celeron N4120, y le puse **voces en español latino**. Están los pasos, las mediciones, los scripts y los errores que aparecieron.

![Antes: 17 fps con la gráfica al 100 %. Después: 30 fps con la gráfica al 79 %](img/antes-despues.jpg)

*Izquierda, antes: 17 fps, gráfica al 100 % y bordes negros. Derecha, después: 30 fps, gráfica al 79 % y pantalla completa.*

## El equipo

| | |
|---|---|
| Procesador | Intel Celeron N4120, 4 núcleos, hasta 2,6 GHz |
| Gráfica | Intel UHD 600 integrada, hasta 700 MHz |
| Memoria | 4 GB |
| Pantalla | 1366x768 |
| Sistema | Debian 13, XFCE (X11), Mesa 25.0.7 |
| Juego | versión 1.1.0 de Steam (AppID 254700), Proton Experimental 11.0, DXVK 3.2.1 |

Todo se midió con la notebook a batería.

## El problema: 6 W para todo

En el menú el juego marcaba 30 fps y parecía ir bien. En una partida nueva bajaba a 17.

La gráfica estaba al 100 %, pero a **250 MHz de los 700** que pedía. El chip completo no pasaba de unos 6 W, y ese presupuesto lo comparten el procesador y la gráfica. Todo lo que gastan la CPU, Steam y los efectos del escritorio se lo quitan al juego.

Por eso la mejora más grande no vino de bajar gráficos, sino de **limitar el procesador**.

### Cuánto aportó cada cambio

Misma escena, con los gráficos originales. Cada fila suma un cambio a la anterior:

| Cambio | fps | Gráfica | Consumo |
|---|---:|---:|---:|
| Sin tocar nada | 18,3 | 250 MHz | 6,1 W |
| Interfaz de Steam pausada | 19,0 | 283 MHz | 6,0 W |
| Efectos del escritorio apagados | 20,7 | 283 MHz | 6,1 W |
| CPU limitada a 1,6 GHz | 23,5 | 300 MHz | 6,1 W |
| CPU limitada a 1,3 GHz | 25,0 | 333 MHz | 6,2 W |
| CPU limitada a 1,1 GHz | **27,5** | 400 MHz | 6,2 W |

El consumo no cambia; cambia quién lo usa. Cada valor es una lectura puntual, así que sirve para ver la tendencia, no el decimal.

En el uso diario la ventana de Steam se minimiza en lugar de pausarse, para no arriesgar que el cliente se cuelgue.

### Resultado en partida

Leon corriendo por el primer bosque, después de más de 30 segundos de juego:

| Configuración | fps |
|---|---:|
| Original: 800x600, anisotropía 16x | 17 a 18 |
| Modo juego, 960x540 | 23 a 26 |
| Modo juego, **800x450** | **30** (lecturas de 29,8 a 32,3) |

El chip permite un pico de energía durante unos 28 segundos. A 960x540 también daba 30 fps, pero solo ese rato. **Medir menos de medio minuto engaña.**

## Pasos

### 1. Ajustes del juego

Copia [`config/config.ini`](config/config.ini) en la carpeta del juego dentro de Proton:

```
~/.steam/debian-installation/steamapps/compatdata/254700/pfx/drive_c/users/steamuser/Documents/My Games/Capcom/RE4/
```

- **`resolution 800 450`**: al ser 16:9 llena la pantalla. A 800x600 el juego dibujaba bordes negros.
- **`anisotropy 1`**: venía en 16.
- **`variableframerate 30`**: si el equipo no llega a 60, el juego se ve en cámara lenta. La comunidad también recomienda 30 en equipos lentos.
- Texturas HD, sombras, suavizado y posprocesado quedan apagados.

### 2. Modo juego

```bash
sudo apt install xdotool gamemode
sudo usermod -aG gamemode "$USER"      # cierra sesión y vuelve a entrar
sudo cp config/modo-juego.conf /etc/tmpfiles.d/
sudo systemd-tmpfiles --create /etc/tmpfiles.d/modo-juego.conf
mkdir -p ~/.local/bin
cp scripts/modo-juego scripts/modo-juego-restaurar ~/.local/bin/
chmod +x ~/.local/bin/modo-juego*
```

El archivo de `tmpfiles.d` permite que el grupo `gamemode` cambie el límite de frecuencia de la CPU, y nada más. Así no hace falta `sudo` para jugar.

En Steam, abre *Propiedades > Opciones de lanzamiento* del juego y escribe, con tu usuario:

```
/home/TU_USUARIO/.local/bin/modo-juego %command%
```

Al abrir el juego, minimiza Steam, apaga los efectos de XFCE y limita la CPU a 1,2 GHz. Durante la carga y los videos la deja libre. Al salir, todo vuelve a la normalidad.

El límite final es 1,2 GHz y no 1,1 porque en interiores el freno pasa a ser la CPU. Con ese valor medí de 28,5 a 29,1 fps bajo techo; en exteriores las mediciones de la tabla son con 1,0 GHz.

### 3. Steam más liviano

- **Interfaz > Ventana de inicio: Biblioteca**, para que no cargue la tienda.
- **Biblioteca > Modo de ancho de banda bajo** y **Modo de bajo rendimiento**, activados.
- Precarga de sombreadores, desactivada. Antes de abrir el juego usaba tres núcleos y en dos minutos solo había avanzado al 8 %. A cambio, puede haber algún tirón la primera vez que aparece un efecto.

### 4. Voces en español

El doblaje es de **[IG Studios](https://www.igstudios.tv/re4)** (versión 5.0 para Steam). Este repositorio no lo incluye: descárgalo de su página.

1. Extrae el archivo y usa **solo la carpeta `BIO4`**. El paquete trae también ejecutables y una DLL que no hicieron falta.
2. Instálalo guardando los originales:

   ```bash
   bash scripts/instalar-doblaje.sh CARPETA_DEL_DOBLAJE/BIO4 "CARPETA_DEL_JUEGO/BIO4" ~/respaldo-re4
   ```

3. Descarga [re4_tweaks 1.9.1](https://github.com/nipkownix/re4_tweaks/releases/tag/1.9.1) y copia su contenido en la carpeta `Bin32` del juego. **Sin esto el juego se cierra al empezar una partida nueva.**
4. En `Bin32/dinput8.ini` deja `AllowHighResolutionSFD = true` (viene así). Para ahorrar gráfica, pon en `false` `EnableGCBlur`, `EnableGCScopeBlur` e `ImproveWater`.

Para que Proton cargue re4_tweaks hace falta `WINEDLLOVERRIDES="dinput8=n,b"`. El script `modo-juego` ya lo hace.

Para volver a las voces originales:

```bash
bash scripts/volver-a-ingles.sh "CARPETA_DEL_JUEGO/BIO4" ~/respaldo-re4
```

## Problemas que aparecieron

| Síntoma | Causa | Solución |
|---|---|---|
| Con el doblaje, el juego se cierra al elegir Partida nueva | Varios videos del doblaje son de 1920x1080 a 60 fps; los originales son de 512x336 y el juego no reserva memoria para más | re4_tweaks con `AllowHighResolutionSFD` |
| Texto roto en el video de introducción | Con la CPU limitada no alcanza a decodificar 1080p | El script levanta el límite mientras hay un video abierto |
| Al salir no volvían la barra ni los efectos | Restauraba el propio script de lanzamiento y no llegaba a completarlo | La restauración corre aparte, con `systemd-run` |

El archivo culpable del cierre se encontró registrando con `inotify` qué abría el juego: el último fue `movie/opening_pal.sfd`.

## Qué falta comprobar

- Se probó el comienzo del juego, no la campaña completa. En combates con muchos enemigos puede bajar.
- Se confirmó que la voz de la introducción está en español y corresponde a la escena. No se revisó cada diálogo.
- Los textos de la introducción siguen en inglés porque forman parte del video.
- El modo juego está hecho para XFCE. En otro escritorio hay que cambiar las líneas de `xfconf-query`.
- Los scripts de este repositorio son una versión sin rutas personales de los que se usaron en la notebook.

## Créditos y fuentes

- [IG Studios](https://www.igstudios.tv/re4), doblaje al español latino
- [re4_tweaks](https://github.com/nipkownix/re4_tweaks), de nipkownix y colaboradores
- [Guía de GONAY en Steam](https://steamcommunity.com/sharedfiles/filedetails/?id=3366245131), claves de `config.ini` para equipos modestos
- [Arata](https://arata.lat/juega-resident-evil-4-con-audio-en-espanol/), instalación del doblaje
- [ProtonDB](https://www.protondb.com/app/254700), compatibilidad del juego en Linux

Proyecto de aficionado, sin relación con Capcom, Valve ni IG Studios. *Resident Evil* es marca de Capcom. No se distribuyen archivos del juego ni del doblaje.
