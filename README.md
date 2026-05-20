# Sistema Experto Prolog para Metodologías de Desarrollo

Sistema experto web que recomienda una metodología de desarrollo de software a partir de características del proyecto: tamaño del equipo, estabilidad de requisitos, participación del cliente, documentación, urgencia de entrega y experiencia del equipo.

La inferencia se realiza con SWI-Prolog. La interfaz HTML/CSS/JS consume un endpoint HTTP local y muestra tanto la recomendación como la traza de código Prolog que explica cómo se llegó al resultado.

## Ejecución

Requisitos:

- SWI-Prolog instalado.
- Navegador web moderno.

Arranque:

```bash
./start.sh
```

Puerto por defecto:

```text
http://localhost:8090/index.html
```

Para usar otro puerto:

```bash
PORT=9000 ./start.sh
```

## Arquitectura

El proyecto separa la base de conocimiento, el motor de inferencia, el módulo de explicaciones y el servidor web.

```text
index.html / style.css / app.js
        |
        v
GET /recomendar
        |
        v
server.pl
        |
        +--> motor_inferencia.pl
        |       |
        |       +--> base_conocimiento.pl
        |
        +--> explicaciones.pl
                |
                +--> motor_inferencia.pl + base_conocimiento.pl
```

Archivos principales:

- `base_conocimiento.pl`: hechos y reglas de peso para Scrum, Kanban, XP y Cascada.
- `motor_inferencia.pl`: carga hechos dinámicos, calcula compatibilidad y selecciona la mejor metodología.
- `explicaciones.pl`: genera la traza Prolog que se muestra en la interfaz.
- `server.pl`: servidor HTTP, endpoint `/recomendar` y archivos estáticos.
- `metodologias.pl`: wrapper de compatibilidad para cargar el motor desde un único archivo.
- `tests/test_metodologias.pl`: pruebas automatizadas con casos esperados.

## Base de conocimiento

La regla central es `peso(Metodologia, Criterio, Peso)`. Cada metodología suma puntos cuando un criterio del proyecto coincide con un criterio esperado por esa metodología.

Ejemplos:

```prolog
peso(scrum, requisitos_cambiantes, 25).
peso(kanban, equipo_grande, 20).
peso(xp, equipo_experimentado, 30).
peso(cascada, documentacion_alta, 30).
```

Hay 22 reglas de peso, suficientes para distinguir los perfiles principales de metodología ágil, flujo continuo, prácticas XP y enfoque secuencial/documentado.

## Motor de inferencia

El flujo lógico es:

1. Recibe parametros HTTP desde la interfaz.
2. Traduce cada parametro a un hecho interno.
3. Limpia la memoria dinámica con `retractall(hecho(_))`.
4. Inserta los hechos de la consulta con `assertz(hecho(...))`.
5. Para cada metodología, busca coincidencias entre `peso/3` y `hecho/1`.
6. Suma los pesos coincidentes.
7. Calcula el porcentaje de compatibilidad.
8. Ordena los resultados y selecciona la metodología con mayor porcentaje.
9. Genera una traza de explicación para la interfaz.

## Endpoint

Ejemplo:

```bash
curl 'http://localhost:8090/recomendar?tamaño=grande&requisitos=no&cliente=no&doc=alta&entrega=no&exp=si'
```

Respuesta resumida esperada:

```json
{
  "mejor": "cascada",
  "resultados": [
    { "metodologia": "cascada", "porcentaje": 100 }
  ],
  "traza": []
}
```

La respuesta real incluye todas las metodologías, razones y traza completa.

## Pruebas

Ejecutar:

```bash
swipl -q -s run_tests.pl
```

Casos cubiertos:

- Verifica que la base de conocimiento tenga al menos 20 reglas.
- Proyecto ágil con equipo pequeño, cambios frecuentes y cliente activo recomienda XP.
- Proyecto grande, estable y con documentación alta recomienda Cascada.
- Verifica que la memoria dinámica de hechos se limpie entre consultas.
- Verifica que `compatibilidad/3` devuelva los hechos coincidentes esperados.

## Predicados principales

- `metodologias/1`: lista las metodologías disponibles.
- `peso/3`: define el peso de un criterio para una metodología.
- `peso_maximo/2`: calcula el máximo posible de una metodología.
- `hecho_tamaño/2`, `hecho_requisitos/2`, `hecho_cliente/2`, `hecho_doc/2`, `hecho_entrega/2`, `hecho_exp/2`: traducen entradas del usuario a hechos internos.
- `cargar_hechos/6`: carga los hechos dinamicos de una consulta.
- `hecho/1`: hecho dinamico activo en la consulta actual.
- `compatibilidad/3`: calcula porcentaje y criterios coincidentes para una metodología.
- `calcular_entrada/2`: empaqueta una metodología como `Metodologia-Porcentaje-Razones`.
- `recomendar/8`: calcula todas las compatibilidades ordenadas y devuelve la mejor.
- `todas_compatibilidades/8`: devuelve compatibilidades en el orden base.
- `traza_json/9`: construye los bloques de explicación mostrados como código en la UI.
- `iniciar_servidor/1`: inicia el servidor HTTP.
- `puerto_servidor/1`: obtiene el puerto desde `PORT` o usa `8090`.

## Control de versiones

Repositorio remoto configurado:

```text
https://github.com/Tobdge/SISTEMA-EXPERTO-PROLOG.git
```
