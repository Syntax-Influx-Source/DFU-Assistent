# DFU Assistent

[English](../README.md) · [Nederlands](README.nl.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · [Licencia MIT](../LICENSE)

DFU Assistent te ayuda a poner un iPhone 12 en modo DFU. El Mac reinicia el iPhone en modo de recuperación. Durante el segundo reinicio, la app indica con señales visuales y sonoras cuándo pulsar y soltar el botón lateral y el de bajar volumen. Al final comprueba el modo por USB.

![Demostración con los dos botones resaltados](images/preview-es.png)

> [!IMPORTANT]
> Los botones deben funcionar. La app no borra datos ni instala firmware. **La opción Restaurar del Finder borra el iPhone.** Cierra ese aviso durante el proceso. [Información de Apple](https://support.apple.com/es-es/118106).

## Requisitos

Necesitas macOS 14 o posterior, un iPhone 12 y un cable Lightning de datos. La app precompilada para `arm64` es para Mac con chip de Apple. El procedimiento original funcionó en un iPhone 12. La app también reconoce el 12 mini, el 12 Pro y el 12 Pro Max. No se han probado por separado esos modelos ni los Mac con Intel.

## Compilar y abrir la app

1. En GitHub, selecciona **Code → Download ZIP**. Haz doble clic en el archivo para descomprimirlo. También puedes clonar el proyecto con GitHub Desktop.
2. Abre **Terminal** desde Spotlight. Si aún no tienes las [herramientas de línea de comandos de Apple](https://developer.apple.com/documentation/xcode/installing-the-command-line-tools/) con Swift 5.9 o posterior, ejecuta el siguiente comando y completa la instalación.

   ```bash
   xcode-select --install
   ```

3. Escribe `cd` y un espacio. Arrastra la carpeta descomprimida que contiene `build.sh` desde el Finder hasta Terminal y pulsa Retorno.
4. Ejecuta las dos líneas en orden y espera a que la primera muestre `Ready at` antes de ejecutar la segunda.

   ```bash
   bash build.sh
   open "build/DFU Assistent.app"
   ```

El script realiza las pruebas y firma la app localmente. Puedes arrastrarla desde **build** a **Aplicaciones**. No necesitas conectar el iPhone para compilar ni para ver la demostración. La app precompilada no está notarizada por Apple. Si macOS la bloquea, revisa el código y compílala en tu Mac.

## Pasar del modo de recuperación a DFU

1. Elige **Español** en el menú del globo. La app guardará la selección. Pulsa **Ver demostración** y deja el teléfono sobre la mesa. La demostración no envía órdenes.
2. Conecta solo el iPhone que vas a usar. Desbloquéalo y selecciona **Confiar** en ambos dispositivos si se solicita. Espera a que termine cualquier actualización o restauración en curso.
3. Pulsa **Reiniciar en modo de recuperación**. Deja el cable conectado y cierra el aviso del Finder sin restaurar. Si el iPhone ya está en modo de recuperación, ve al paso 4.
4. Coloca los dedos sobre el botón lateral derecho y el botón inferior de volumen de la izquierda. Pulsa **Iniciar cuenta atrás**. Cuando ambos se iluminen en verde, mantenlos pulsados. El Mac solicitará el reinicio.
5. Cuando aparezca **Suelta el botón lateral**, mantén pulsado solo el de bajar volumen hasta que la app indique que lo sueltes. Si ves el logotipo de Apple o la pantalla SOS, suelta ambos botones de inmediato.
6. **Modo DFU detectado** y el código `0x1227` confirman el resultado. La pantalla permanece negra. Es posible que el Finder indique «modo de recuperación».

**Para volver a iOS**, pulsa y suelta rápidamente el botón de subir volumen y luego el de bajar volumen. Mantén pulsado el botón lateral hasta ver el logotipo de Apple. En modo de recuperación también puedes elegir **Reiniciar normalmente**. Detener la guía no anula un reinicio ya solicitado.

## Ayuda

- Si Terminal no encuentra `build.sh`, usa `ls` para comprobar la carpeta. Ejecuta `bash build.sh --test` para hacer solo las pruebas.
- Consulta el **Registro USB**. Los códigos de `0x1280` a `0x1283` indican el modo de recuperación. Si es necesario, prueba un cable de datos de USB-A a Lightning con adaptador.
- Apple puede modificar el entorno privado MobileDevice. Al preparar el segundo reinicio, la app activa el arranque automático, aunque después canceles la cuenta atrás. Hay más información en la [guía en inglés](../README.md). Evita publicar números de serie o identificadores únicos.

## Licencia y exención de responsabilidad

[Licencia MIT](../LICENSE) · Copyright (c) 2026 Syntax-Influx-Source

DFU Assistent es un proyecto independiente. Apple Inc. no participa en el proyecto, no avala la app ni ofrece asistencia técnica para ella.

Usa la app bajo tu propia responsabilidad. Haz una copia de seguridad del iPhone antes de empezar. La app se ofrece sin garantías. No se garantiza que el iPhone entre en modo DFU.

En la medida en que lo permita la legislación aplicable, los autores y los titulares de los derechos de autor no se responsabilizan de la pérdida de datos, los daños al dispositivo, los problemas de arranque ni otros perjuicios derivados del uso de la app.

Puedes consultar el texto completo de la licencia en **DFU Assistent → Licencia MIT**.
