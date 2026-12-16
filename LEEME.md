# Palitos War (Godot 4.7)

Juego de imperios medievales con palitos (stickmen). Todo está dibujado con vectores
desde el código: no usa pixel art ni imágenes, así que se ve liso a cualquier zoom.

## Cómo jugarlo
1. Abrí Godot 4.7 y elegí este proyecto (`project.godot`).
2. Apretá **F5** (o el botón ▶ de arriba a la derecha).

## Controles en el mapa
- **W A S D** o flechas: moverte por el mundo (con **Shift** vas más rápido)
- **Q / E** o la rueda del ratón: zoom (de lejos ves todo el continente; bien de cerca, los palitos)
- **Clic** en una nación, un pueblo o una guarida: ver su información · **clic derecho**: cerrarla
- **TAB**: vista política (los colores de cada nación)
- Clic en el minimapa: saltar a ese lugar
- **F11** (o Alt+Enter): pantalla completa o ventana
- **Barra de abajo**: Construir (**B**), Mi aldea (**H**), Palitos (**P**), Comercio (**C**),
  Ajustes (**O**) y Ayuda (**F1**, Celeste te vuelve a explicar). Aliados, Mejoras, Villanos y Ranking tienen candado (próximamente).
- El mapa ocupa toda la pantalla; la info aparece a la derecha solo cuando hacés clic en algo (también en un palito)
- **Ajustes**: ver tu territorio en celeste de lejos (sí/no) y calidad Baja (solo colores), Estándar o Ultra
- Construyendo: clic para poner el edificio, **Shift** + clic para poner varios, clic derecho o ESC para cancelar
- **F5**: guardar · **ESC**: pausa (o cerrar una ventana)

## Qué hay en el juego
- **Menú y cinemática**: el palito de bufanda roja camina por el bosque nevado mientras Rojo
  narra la caída del Gran Imperio Palitos. Después le ponés nombre a tu imperio.
- **Un solo continente enorme** (12000 x 8000), con un Mar Central, cordilleras, ríos que bajan
  de las montañas, bosques, playas y el norte nevado. El terreno lo pinta la placa de video:
  cuanto más te acercás, más detalle aparece (costas, relieve, pastito, flores y piedritas).
- **Naciones chicas y separadas**: Vittcity, Chochocity (con las Grandes Murallas Cho, de donde sus
  palitos no pueden salir), Hertrodos, la isla de Magigatasand y las dos naciones sin nombre,
  tapadas por niebla. Entre ellas hay tierras salvajes.
- **Unos 170 pueblos con nombres elegidos a mano**: los de cada reino y unos 70 **pueblos libres**
  que no son de nadie. Cada uno tiene campos, caminos, habitantes y algo por lo que es famoso.
- **Palitos con oficio y ropa distinta**: campesinos, mineros, soldados, leñadores, mercaderes,
  damas, monjes y chicos. Pasan por detrás de los árboles y no pueden cruzar montañas ni agua.
- **Ciclo de día y noche**: cada hora dura 3 segundos; de noche se prenden las luces de los pueblos.
- Los palitos solo se ven cuando te acercás mucho.
- **Guaridas de villanos en el mapa**: la prisión en ruinas de Ouster, la casa de las muñecas y
  la Fortaleza de Cristal (en una isla en medio del mar). Marrón ahora es un héroe.
- **Tu aldea**: empezás con 2 palitos en un lugar libre al azar (nunca en un pueblo, montaña,
  reino ni agua). Celeste (el inventor) te guía paso a paso con el juego en pausa: Ayuntamiento,
  Contenedor de oro, campo y granjero.
  - **Casa** (1 habitante; nivel 2 = 4), **Campo**, **Minita** (para tener mineros), **Contenedor de oro**,
    **Sala de entrenamiento** (entrena a 2) y **Ayuntamiento**. Si salteás el tutorial, el Ayuntamiento, el
    Contenedor y un Campo se ponen solos.
  - Cada palito nace con prosperidad de guerrero, granjero y minero (0 a 100). Con el Ayuntamiento
    en nivel 1: 90% entre 0 y 9, 8% entre 10 y 19, 2% entre 20 y 29, nunca más de 30.
    Entrenar: 5 niveles, 8 horas cada uno, +5 de guerrero.
  - Sin lugar en las casas no nacen más palitos. De noche las ventanas se iluminan.
- **Cómo se gana oro**: no aparece por esperar. Sale de ganar guerras, de las Minitas y de vender trigo.
  Cada Campo da 1 de trigo por hora y cada Minita 1 de oro; con granjeros y mineros, mucho más.
- **Transformar**: en **Palitos** (**P**) tocá uno sin oficio y elegí Guerrero, Granjero (necesita un Campo)
  o Minero (necesita una Minita). También se puede tocándolo en el mapa.
- **Madera**: se gana en las guerras. Sirve para casas (10) y salas de entrenamiento (20).
- **Comercio** (**C**): mandá carritos con comida a los pueblos cercanos y te pagan en oro al llegar.
- **Casas**: cada palito vive en una ("Casa de Roberto"). Nivel 2 = 4 palitos. Con el Ayuntamiento en
  nivel 1 podés tener 3 casas; mejorarlo a nivel 2 permite 6.
- **Ayuntamiento**: es lo primero que construís (no hay fogata) y pasa a ser el centro de tu aldea.
  Mejorarlo a nivel 2 cuesta 15000 de oro y 1500 de piedra. Los héroes de la Ruleta cuestan 1500.
- **Contenedor de oro**: el primero es gratis y por ahora hay uno solo. Guarda 1000 (nivel 2: 2000; mejorarlo
  cuesta 2000). Sin Contenedor solo entran 300. Las mejoras que cuestan más de lo que te entra se pagan de a poco.
- **Poder**: en una batalla se suma el poder (prosperidad de guerrero) de todos los de cada lado. Iguales = 50%;
  con el doble, 83%; siempre entre 5% y 95%.
- **Guerras**: se pelea uno contra uno. Si perdés, se llevan la mitad de tu oro y muere entre el 30 y el
  60% de tus guerreros. Muy de vez en cuando (desde el día 12, con 12 días entre ataques) un pueblo vecino
  te ataca. Tocá una aldea chica y Atacar. Los pueblos tienen sus guerreros y casas de distintos
  niveles. Si ganás, el pueblo es tuyo y te llevás la mitad de su oro, más madera y trigo (la mitad de eso si
  te defendiste de un ataque). Pueblos grandes y naciones: más nivel.
- **Sonido**: pájaros de día, grillos de noche, agua cerca del río o el mar, espadas y gritos en las
  batallas. Volumen en Ajustes.
- **Árbol de mejoras**: convertí palitos en granjeros, mineros y guerreros, y a los guerreros en
  espadachines, caballeros, arqueros y magos.
- **Ruleta de héroes** (con candado por ahora): Cian, Celeste, Marrón, Naranja, Rojo, Verde, Amarillo, Oshi y El Maestro.
  Los más fuertes son los más difíciles de sacar. Cada héroe da un bonus; Cian cambia según
  la piedra que le pongas (Ataque, Minería, Agricultura o Construcción).
- **Villanos** y **Ranking de poder**, con los dibujos de cada uno.
- **Guardado**: F5, automático cada 2 minutos y al cerrar.
  Se guarda en `%APPDATA%\Godot\app_userdata\Palitos war\partida1.json`.

## Archivos
- `escenas/`: menu, cinematica, nombre y juego
- `scripts/datos.gd`: naciones, héroes, villanos, árbol de mejoras y colores
- `scripts/mundo.gd`: genera y dibuja el mapa (el terreno con un shader, los objetos por pedazos)
- `scripts/pincel.gd`: junta miles de dibujos en una sola malla para que el mapa no se trabe
- `scripts/palito_mapa.gd`: los palitos que pasean por el mapa
- `scripts/figuras.gd`: dibuja a todos los palitos, héroes y villanos
- `scripts/juego.gd`: la pantalla del mapa y el panel
- `scripts/pantallas.gd`: Árbol, Héroes, Ruleta, Villanos y Ranking
- `scripts/aldea.gd`: reglas de tu aldea (edificios, prosperidad, entrenamiento, oficios)
- `scripts/edificios.gd`: dibujos de tus edificios y de los íconos de la barra
- `scripts/barra_recursos.gd`: la barra de arriba (moneda, trigo, piedra, espadas, palitos)
- `scripts/imperio.gd`: recursos, mejoras, bonus de héroes y poder militar
- `scripts/escena_nieve.gd`: el bosque nevado del menú y la cinemática
- `scripts/guardado.gd`: el sistema de guardado
- `scripts/captura.gd`: herramienta de prueba para sacar fotos (no hace nada al jugar)
