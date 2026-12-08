Comprobado que el juego se compila con exito, a dia 06/10/2026 en windows 11 26h2

# Practica UT 2.3
* **Prueba:** Interacción con el objetivo.
* **Fallo:** Con `interaction_radius = 5.0`, al pulsar la tecla cerca del objetivo no sumaba puntos por ser un radio muy pequeño.
* **Solución:** Se cambió el valor de `interaction_radius` a `48.0` en el Inspector de `Main`.
* **Resultado:** Al pulsar la tecla cerca del objetivo suma 1 punto y el objetivo cambia de sitio correctamente.


# Pruebas del prototipo 0.2

Estas son las pruebas que voy a hacer al nivel. La columna "Resultado real" la relleno al ir probando el juego en Godot.

| Nº | Qué hago | Resultado esperado | Resultado real |
|---|---|---|---|
| 1 | Abrir el juego con F5 | Carga sin errores y el samurái sale sobre el suelo | No da error |
| 2 | Moverse con las flechas | El samurái se mueve y mira hacia donde va | Si lo hace  |
| 3 | Pulsar Espacio poco rato y mucho rato | Con el toque corto salta menos que con el largo | Si lo hace ||
| 4 | Pulsar X cerca de un enemigo | Se ve el tajo y el enemigo desaparece | Si lo hace |
| 5 | Caer encima de un enemigo | El enemigo desaparece y el samurái rebota | Si lo hace  |
| 6 | Tocar a un enemigo por un lado | Pierdo una vida, me empuja y parpadeo un rato sin recibir más daño | Si lo hace |
| 7 | Tocar un gato | Sube el contador de gatos y el gato da un saltito | Si lo hace  |
| 8 | Subir a las plataformas | Se llega saltando desde el suelo | Si lo hace |
| 9 | Caer por un hueco | Pierdo una vida y reaparezco en el último gato rescatado | Si lo hace |
| 10 | Perder las 3 vidas | Sale el mensaje de derrota y con R se reinicia | Si lo hace |
| 11 | Rescatar los 3 gatos | Sale el mensaje de victoria y con R se reinicia | Si lo hace |


# Pruebas del tema 3.1: punto de control

| Nº | Qué hago | Resultado esperado | Resultado real |
|---|---|---|---|
| 12 | Pasar con el samurái por el punto de control | La bandera se pone verde y sale el aviso | Por probar |
| 13 | Dejar que el enemigo pase por encima sin que yo esté cerca | No pasa nada, la bandera sigue gris | Por probar |
| 14 | Activarlo y caerme por un hueco | Pierdo una vida y reaparezco en el punto de control | Por probar |
| 15 | Volver a pasar por el punto ya activado | No pasa nada | Por probar |
| 16 | Añadir la capa 2 a la máscara y dejar pasar al enemigo | El enemigo lo activa (así compruebo que la máscara funciona). Luego lo dejo como estaba | Por probar |
