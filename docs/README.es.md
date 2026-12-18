# DFU Assistent

[English](../README.md) · [Nederlands](README.nl.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · [Licencia MIT](../LICENSE)

**DFU Assistent te ayuda a poner un iPhone 8 o posterior en modo DFU.** El Mac reinicia el iPhone desde el modo de recuperación. La app usa señales visuales y sonoras para indicar cuándo pulsar y soltar el botón lateral y el de bajar volumen. Después comprueba el modo por USB.

[Compilar](#compilar-y-abrir-la-app) · [Usar la app](#usar-la-app) · [Modelos compatibles](#modelos-compatibles) · [Ayuda](#ayuda)

> [!IMPORTANT]
> Haz una copia de seguridad antes de empezar. Los botones deben funcionar. La app no borra datos ni instala firmware. **La opción Restaurar del Finder borra el iPhone.** Cierra ese aviso durante el proceso. [Información de Apple](https://support.apple.com/es-es/118106).

## Requisitos

Necesitas macOS 14 o posterior y un cable de datos Lightning o USB-C adecuado para tu iPhone. La app precompilada para `arm64` es para Mac con chip de Apple. No se ha probado en Mac con Intel.

## Compilar y abrir la app

1. En GitHub, selecciona **Code → Download ZIP**. Haz doble clic en el archivo ZIP en Finder para descomprimirlo. Si ya tienes el proyecto en GitHub Desktop, selecciona **DFU-Assistent** y abre la carpeta en Finder.
2. Abre **Terminal** desde Spotlight. Si aún no tienes las [herramientas de línea de comandos de Apple](https://developer.apple.com/documentation/xcode/installing-the-command-line-tools/) con Swift 5.9 o posterior, ejecuta el siguiente comando y completa la instalación.

   ```bash
   xcode-select --install
   ```

3. Escribe `cd` y un espacio. Arrastra la carpeta descomprimida que contiene `build.sh` desde el Finder hasta Terminal y pulsa Retorno. Comprueba con `ls` que aparezcan `build.sh`, `Sources` y `Resources`.
4. Compila la app y espera a que aparezca `Ready at`.

   ```bash
   bash build.sh
   ```

5. Abre la app desde la misma ventana de Terminal.

   ```bash
   open "build/DFU Assistent.app"
   ```

El script realiza las pruebas y firma la app localmente. Puedes arrastrarla desde **build** a **Aplicaciones**. No necesitas conectar el iPhone para compilar ni para ver la demostración. La app precompilada no está notarizada por Apple. Si macOS la bloquea, revisa el código y compílala en tu Mac.

## Usar la app

1. Elige **Español** en el menú del globo. La app guardará la selección. Pulsa **Ver demostración** y deja el teléfono sobre la mesa. La demostración no envía órdenes.
2. Conecta solo un iPhone y deja el cable conectado. Espera a que termine cualquier actualización o restauración en curso.

   - **Modo normal** — Desbloquea el iPhone y selecciona **Confiar** en ambos dispositivos si se solicita. Pulsa **Volver a comprobar** si hace falta. Comprueba el modelo y pulsa **Reiniciar en modo de recuperación**. No pulses ningún botón todavía.
   - **Modo de recuperación** — Si ya ves un cable y un ordenador, empieza aquí. Cierra el aviso del Finder sin restaurar y pasa al paso 3.
   - **Modo DFU detectado** con `0x1227` — Suelta los botones. Ya has terminado.

3. Coloca los dedos sobre el botón lateral y el de bajar volumen. En el iPhone Duo, es el botón de volumen de la parte superior más alejado del botón lateral. Pulsa **Iniciar cuenta atrás**. Espera cinco segundos y mantén pulsados ambos botones cuando se iluminen en verde. El Mac solicitará el reinicio.
4. Cuando aparezca **Suelta el botón lateral**, mantén pulsado solo el de bajar volumen hasta que la app indique que lo sueltes. Si ves el logotipo de Apple o la pantalla SOS, suelta ambos botones de inmediato.
5. **Modo DFU detectado** y el código `0x1227` confirman el resultado. La pantalla permanece negra. Es posible que el Finder indique «modo de recuperación».

**Para volver a iOS**, pulsa y suelta rápidamente el botón de subir volumen y luego el de bajar volumen. Mantén pulsado el botón lateral hasta ver el logotipo de Apple. En modo de recuperación también puedes elegir **Reiniciar normalmente**. Detener la guía no anula un reinicio ya solicitado.

![Demostración con los dos botones resaltados](images/preview-es.png)

## Modelos compatibles

La versión **1.2.0** reconoce los iPhone 8, 8 Plus, X, XR, XS, XS Max, SE (2020 y 2022), todas las series del 11 al 17, incluidos el 16e y el 17e, además de los iPhone Air, 18 Pro, 18 Pro Max y Duo. El botón de inicio no se usa. Se excluyen el SE original, el iPhone 7 y los anteriores.

Las pruebas simulan [45 variantes de hardware de 40 modelos](../Sources/IPhoneModel.swift). El procedimiento original funcionó en un iPhone 12 físico. Los tiempos aún no se han verificado en los demás modelos.

## Ayuda

- Si Terminal no encuentra `build.sh`, usa `ls` para comprobar la carpeta. Ejecuta `bash build.sh --test` para hacer solo las pruebas.
- Consulta el **Registro USB**. Los códigos de `0x1280` a `0x1283` indican el modo de recuperación. Prueba otro cable de datos o puerto USB. Si el iPhone tiene un puerto Lightning, prueba un cable de USB-A a Lightning con adaptador.
- Apple puede modificar el entorno privado MobileDevice. Al preparar el segundo reinicio, la app activa el arranque automático, aunque después canceles la cuenta atrás. Hay más información en la [guía en inglés](../README.md). Evita publicar números de serie o identificadores únicos.

## Licencia y exención de responsabilidad

[Licencia MIT](../LICENSE) · Copyright (c) 2026 Syntax-Influx-Source

DFU Assistent es un proyecto independiente. Apple Inc. no participa en el proyecto, no avala la app ni ofrece asistencia técnica para ella.

Usa la app bajo tu propia responsabilidad. Haz una copia de seguridad del iPhone antes de empezar. La app se ofrece sin garantías. No se garantiza que el iPhone entre en modo DFU.

En la medida en que lo permita la legislación aplicable, los autores y los titulares de los derechos de autor no se responsabilizan de la pérdida de datos, los daños al dispositivo, los problemas de arranque ni otros perjuicios derivados del uso de la app.

Puedes consultar el texto completo de la licencia en **DFU Assistent → Licencia MIT**.
